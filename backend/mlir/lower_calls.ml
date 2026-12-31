open Omlir
open Helpers
open Runtime_calls

let operand_values op env =
  Operation.get_operands op |> List.map (fun v -> Value_map.find v env)

module Extern_call_op : PATTERN = struct
  let op_name = "ocaml.extern_call"

  let lower ctx loc op env =
    let state = ctx.state in
    let builder = ctx.builder in
    let mlir_ctx = OpBuilder.get_context builder in
    let callee =
      Option.get (Operation.get_attr op "callee")
      |> Attribute.get_flat_symbol_ref_value
    in
    let res = Operation.get_result op 0 in
    let result_type = convert_type mlir_ctx (Value.get_type res) in
    let symbol = Hashtbl.find state.extern_targets callee in
    let args =
      List.map (box_if_f64 state builder loc) (operand_values op env)
    in
    let noalloc =
      match Operation.get_attr op "noalloc" with
      | Some attr -> Attribute.get_int64_value attr <> 0L
      | None -> false
    in
    let unboxed_float =
      match Operation.get_attr op "unboxed_float" with
      | Some attr -> Attribute.get_int64_value attr <> 0L
      | None -> false
    in
    let llvm_val =
      if unboxed_float
      then
        let f64 = Type.f64 mlir_ctx in
        call_c ~alloc:(not noalloc) state builder loc ~symbol
          ~args:(List.map (unbox_if_ptr builder loc) args)
          ~result_type:f64
      else
        let args = List.map (box_if_f64 state builder loc) args in
        call_c ~alloc:(not noalloc) state builder loc ~symbol ~args ~result_type
    in
    Value_map.add res llvm_val env
end

(* Native code passes the first ten arguments of a call in registers and the
   others in the [extra_params] area of the domain state. *)
let max_register_args = 10

let extra_param_addr state builder loc index =
  llvm_gep_const builder loc
    ~elem_type:(Type.i64 (OpBuilder.get_context builder))
    ~base:(domain_field_addr state builder loc Domainstate.Domain_extra_params)
    ~index

(* A full application of a function of another compilation unit goes through its
   static closure, like native code: the code pointer is field 0 for unary
   functions and field 2 otherwise, and the closure is the last argument. *)
let call_through_closure state builder loc ~closure_symbol ~args ~result_type =
  let ctx = OpBuilder.get_context builder in
  let closure = static_value state builder loc closure_symbol in
  let code_field = if List.length args = 1 then 0 else 2 in
  let code =
    create_llvm_load builder loc
      ~addr:
        (llvm_gep_const builder loc ~elem_type:(Type.i64 ctx) ~base:closure
           ~index:code_field)
      ~result_type:(llvm_ptr_type ctx)
  in
  let in_registers, in_domain_state =
    split_at max_register_args (args @ [closure])
  in
  List.iteri
    (fun index value ->
      create_llvm_store builder loc ~value
        ~addr:(extra_param_addr state builder loc index))
    in_domain_state;
  call_ocaml state builder loc (Pointer code) ~args:in_registers ~result_type

module Call_op : PATTERN = struct
  let op_name = "ocaml.call"

  let lower ctx loc op env =
    let state = ctx.state in
    let builder = ctx.builder in
    let mangled_name =
      Option.get (Operation.get_attr op "mangled_name")
      |> Attribute.get_string_value
    in
    let args =
      List.map (box_if_f64 state builder loc) (operand_values op env)
    in
    let res = Operation.get_result op 0 in
    let result_type =
      convert_type (OpBuilder.get_context builder) (Value.get_type res)
    in
    let llvm_val =
      match Operation.get_attr op "module_name" with
      | Some _ ->
        call_through_closure state builder loc ~closure_symbol:mangled_name
          ~args ~result_type
      | None when Value_map.mem res state.tail_calls ->
        tail_call_ocaml state builder loc mangled_name ~args ~result_type
      | None ->
        call_ocaml state builder loc (Symbol mangled_name) ~args ~result_type
    in
    Value_map.add res llvm_val env
end

let emit_gc_globals state builder loc =
  let ctx = OpBuilder.get_context builder in
  at_module_level state builder (fun () ->
      List.iter
        (fun suffix ->
          ignore
            (Llvm_ops.Global_op.create builder ~global_type:(Type.i64 ctx)
               ~sym_name:(Printf.sprintf "caml%s__%s" state.module_name suffix)
               ~linkage:(Attribute.parse ctx "#llvm.linkage<external>")
               ~value:(OpBuilder.get_i64_integer_attr builder 0L)
               ~addr_space:(Attribute.parse ctx "0 : i32")
               ~visibility_:(Attribute.parse ctx "0 : i64")
               ~initializer_:(Operation.Region.create ())
               loc
              : Operation.t))
        ["data_begin"; "data_end"; "code_begin"; "code_end"])

module Module_op : PATTERN = struct
  let op_name = "ocaml.module"

  let lower ctx loc op env =
    let region = Operation.get_first_region op in
    let env = ctx.lower_region ctx env region in
    emit_gc_globals ctx.state ctx.builder loc;
    env
end

module Extern_op : PATTERN = struct
  let op_name = "ocaml.extern"

  let lower _ctx _loc _op env = env
end

module Entry_op : PATTERN = struct
  let op_name = "ocaml.entry"

  let lower ctx loc op env =
    let state = ctx.state in
    let builder = ctx.builder in
    let i64 = Type.i64 (OpBuilder.get_context builder) in
    let entry_env = ref env in
    define_ocaml_function state builder loc
      ~sym_name:(Printf.sprintf "caml%s__entry" state.module_name)
      ~arg_types:[] ~result_types:[i64] (fun _ ->
        entry_env := ctx.lower_region ctx env (Operation.get_first_region op);
        return_ocaml state builder loc (llvm_i64_const builder loc 1L));
    !entry_env
end

(* The results of the local calls whose value the function returns directly: the
   last operation before [ocaml.return], looking through the branches of a final
   [ocaml.if_then_else]. A call returning a different representation than the
   function, or passing more arguments on the stack than the function received,
   cannot reuse its frame. *)
let tail_calls mlir_ctx ~result_type ~num_args region =
  let stack_args n = max 0 (n - max_register_args) in
  let rec of_block acc block =
    let ops = Operation.Block.fold_ops (fun acc op -> op :: acc) [] block in
    match ops with
    | terminator :: last :: _
      when Operation.get_num_operands terminator = 1
           && Operation.get_num_results last = 1
           && compare_values
                (Operation.get_operand terminator 0)
                (Operation.get_result last 0)
              = 0 -> (
      let res = Operation.get_result last 0 in
      match Operation.get_name last with
      | "ocaml.call"
        when Operation.get_attr last "module_name" = None
             && stack_args (Operation.get_num_operands last)
                <= stack_args num_args
             && Type.equal
                  (convert_type mlir_ctx (Value.get_type res))
                  result_type ->
        Value_map.add res () acc
      | "ocaml.if_then_else" ->
        List.fold_left
          (fun acc region ->
            of_block acc (Operation.Region.get_first_block region))
          acc
          [Operation.get_region last 0; Operation.get_region last 1]
      | _ -> acc)
    | _ -> acc
  in
  of_block Value_map.empty (Operation.Region.get_first_block region)

module Function_op : PATTERN = struct
  let op_name = "ocaml.function"

  let lower ctx loc op env =
    let state = ctx.state in
    let builder = ctx.builder in
    let mlir_ctx = OpBuilder.get_context builder in
    let mangled_name =
      Option.get (Operation.get_attr op "mangled_name")
      |> Attribute.get_string_value
    in
    let ocaml_ft =
      Option.get (Operation.get_attr op "function_type")
      |> Attribute.get_type_value
    in
    let arg_types =
      Type.function_inputs ocaml_ft |> List.map (convert_type mlir_ctx)
    in
    let result_type =
      match Type.function_results ocaml_ft with
      | [r] -> convert_type mlir_ctx r
      | _ -> failwith "Expected single result type in ocaml.function"
    in
    let src_region = Operation.get_first_region op in
    let src_args =
      Operation.Block.get_arguments
        (Operation.Region.get_first_block src_region)
    in
    let saved_tail_calls = state.tail_calls in
    state.tail_calls
      <- tail_calls mlir_ctx ~result_type ~num_args:(List.length arg_types)
           src_region;
    define_ocaml_function state builder loc ~sym_name:mangled_name ~arg_types
      ~result_types:[result_type] (fun params ->
        let fn_env =
          List.fold_left2
            (fun acc s d -> Value_map.add s d acc)
            env src_args params
        in
        ignore (ctx.lower_region ctx fn_env src_region : Value.t Value_map.t));
    state.tail_calls <- saved_tail_calls;
    env
end

let patterns : (module PATTERN) list =
  [ (module Module_op);
    (module Extern_op);
    (module Entry_op);
    (module Function_op);
    (module Extern_call_op);
    (module Call_op) ]
