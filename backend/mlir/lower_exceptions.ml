open Omlir
open Helpers
open Runtime_calls

let operand ctx_env op i = Value_map.find (Operation.get_operand op i) ctx_env

let result_llvm_type builder op =
  convert_type
    (OpBuilder.get_context builder)
    (Value.get_type (Operation.get_result op 0))

let zero_value builder loc ty =
  Llvm_ops.Zero_op.create_value builder ~result_type:ty loc

let yielded_value env region =
  Operation.Block.fold_ops
    (fun acc op ->
      if Operation.get_name op = "ocaml.yield"
      then Some (Value_map.find (Operation.get_operand op 0) env)
      else acc)
    None
    (Operation.Region.get_first_block region)
  |> Option.get

(* Values of the enclosing function that [region] uses, in order of first use.
   Values defined inside the region are not lowered yet, so they are absent from
   [env]. *)
let free_values env region =
  let rec of_region acc region =
    Operation.Region.fold_blocks
      (fun acc block -> Operation.Block.fold_ops of_op acc block)
      acc region
  and of_op acc op =
    let acc =
      List.fold_left
        (fun ((order, seen) as acc) v ->
          if Value_map.mem v env && not (Value_map.mem v seen)
          then v :: order, Value_map.add v () seen
          else acc)
        acc
        (Operation.get_operands op)
    in
    List.fold_left of_region acc
      (List.init (Operation.get_num_regions op) (Operation.get_region op))
  in
  List.rev (fst (of_region ([], Value_map.empty) region))

let trap_handler_stub = "caml_mlir_trap_handler"

(* Entered by [caml_raise_exn] after it popped the trap's link and handler
   words: the stack pointer of the trampoline is recovered from the offset saved
   in the trap, which stays valid if the runtime moves the stack. *)
let trap_handler_asm =
  [ "\t.text";
    "\t.p2align 4";
    trap_handler_stub ^ ":";
    "\tmovq 8(%rsp), %r11";
    "\tsubq (%rsp), %rsp";
    "\tsubq $16, %rsp";
    "\tjmpq *%r11" ]

let all_gprs_but_runtime =
  [ "rbx";
    "rcx";
    "rdx";
    "rsi";
    "rdi";
    "rbp";
    "r8";
    "r9";
    "r10";
    "r11";
    "r12";
    "r13" ]

(* The body of a [try] runs in [body_sym], called from a dedicated trampoline
   that pushes an OCaml trap frame [link; handler; sp offset; resume]. Both the
   normal entry and the raise path reach [resume], with [rax] = 0 and [rax] =
   exn respectively; nothing the handler path needs lives in a register across
   it. *)
let define_trampoline state builder loc ~sym_name ~body_sym ~arg_types
    ~result_types =
  let ctx = OpBuilder.get_context builder in
  let i64 = Type.i64 ctx in
  let ptr = llvm_ptr_type ctx in
  let value_ty = llvm_value_type ctx in
  add_module_asm state ~name:trap_handler_stub trap_handler_asm;
  define_ocaml_function state builder loc ~linkage:"internal" ~noinline:true
    ~sym_name ~arg_types
    ~result_types:((i64 :: result_types) @ [value_ty])
    (fun params ->
      let trap =
        Llvm_ops.Alloca_op.create_value builder ~elem_type:i64
          ~array_size:(llvm_i64_const builder loc 4L)
          ~result_type:ptr loc
      in
      let trap_word i =
        llvm_gep_const builder loc ~elem_type:i64 ~base:trap ~index:i
      in
      let asm_value ~asm ~constraints =
        Operation.get_result
          (inline_asm builder loc ~asm ~constraints ~operands:[] ~results:[i64])
          0
      in
      (* Touching the frame here keeps the prologue in the entry block, so that
         resuming does not run it again. *)
      create_llvm_store builder loc
        ~value:(function_address state builder loc trap_handler_stub)
        ~addr:(trap_word 1);
      ignore (asm_value ~asm:"xorl %eax, %eax" ~constraints:"={rax}" : Value.t);
      let resume = append_block builder loc in
      let body = append_block builder loc in
      let handler = append_block builder loc in
      create_llvm_br builder loc ~dest:resume ~operands:[];
      OpBuilder.set_insertion_point_to_end builder resume;
      let tag = Attribute.parse ctx "#llvm.blocktag<id = 1>" in
      ignore (Llvm_ops.Block_tag_op.create builder ~tag loc : Operation.t);
      let exn_bits =
        asm_value ~asm:""
          ~constraints:
            (String.concat ","
               ("={rax}"
               :: List.map (Printf.sprintf "~{%s}") all_gprs_but_runtime))
      in
      let raised =
        Llvm_ops.Icmp_op.create_value builder
          ~predicate:(OpBuilder.get_i64_integer_attr builder 1L)
          ~lhs:exn_bits
          ~rhs:(llvm_i64_const builder loc 0L)
          ~result_type:(Type.i1 ctx) loc
      in
      create_llvm_cond_br builder loc ~cond:raised ~true_dest:handler
        ~true_operands:[] ~false_dest:body ~false_operands:[];
      OpBuilder.set_insertion_point_to_end builder body;
      let exn_handler_addr =
        domain_field_addr state builder loc Domainstate.Domain_exn_handler
      in
      let sp = asm_value ~asm:"movq %rsp, $0" ~constraints:"=r" in
      let trap_addr = value_to_int builder loc trap in
      let resume_addr =
        Llvm_ops.Block_address_op.create_value builder
          ~block_addr:
            (Attribute.parse ctx
               (Printf.sprintf
                  "#llvm.blockaddress<function = @%s, tag = <id = 1>>" sym_name))
          ~result_type:ptr loc
      in
      create_llvm_store builder loc
        ~value:
          (Llvm_ops.Sub_op.create_value builder ~lhs:trap_addr ~rhs:sp
             ~result_type:i64 loc)
        ~addr:(trap_word 2);
      create_llvm_store builder loc ~value:resume_addr ~addr:(trap_word 3);
      create_llvm_store builder loc
        ~value:
          (create_llvm_load builder loc ~addr:exn_handler_addr ~result_type:i64)
        ~addr:(trap_word 0);
      create_llvm_store builder loc ~value:trap ~addr:exn_handler_addr;
      let results =
        call_ocaml_multi state builder loc (Symbol body_sym) ~args:params
          ~result_types
      in
      create_llvm_store builder loc
        ~value:
          (create_llvm_load builder loc ~addr:(trap_word 0) ~result_type:i64)
        ~addr:
          (domain_field_addr state builder loc Domainstate.Domain_exn_handler);
      return_ocaml_multi state builder loc
        ((llvm_i64_const builder loc 0L :: results)
        @ [zero_value builder loc value_ty]);
      OpBuilder.set_insertion_point_to_end builder handler;
      let runtime =
        inline_asm builder loc ~asm:"" ~constraints:"={r14},={r15}" ~operands:[]
          ~results:[llvm_struct_type ctx [i64; i64]]
      in
      let runtime = Operation.get_result runtime 0 in
      let frame = current_frame state in
      create_llvm_store builder loc
        ~value:(extract_value builder loc runtime 0 i64)
        ~addr:frame.ds_slot;
      create_llvm_store builder loc
        ~value:(extract_value builder loc runtime 1 i64)
        ~addr:frame.young_slot;
      return_ocaml_multi state builder loc
        (llvm_i64_const builder loc 1L
         :: List.map (zero_value builder loc) result_types
        @ [block_at_address builder loc exn_bits]))

module Try_op : PATTERN = struct
  let op_name = "ocaml.try"

  let lower ctx loc op env =
    let state = ctx.state in
    let builder = ctx.builder in
    let mlir_ctx = OpBuilder.get_context builder in
    let i64 = Type.i64 mlir_ctx in
    let value_ty = llvm_value_type mlir_ctx in
    let result_type = result_llvm_type builder op in
    let body_region = Operation.get_region op 0 in
    let handler_region = Operation.get_region op 1 in
    let free = free_values env body_region in
    let free_llvm = List.map (fun v -> Value_map.find v env) free in
    let arg_types = List.map Value.get_type free_llvm in
    state.try_index <- state.try_index + 1;
    let body_sym =
      Printf.sprintf "caml%s__try_body_%d" state.module_name state.try_index
    in
    let trampoline_sym =
      Printf.sprintf "caml%s__try_%d" state.module_name state.try_index
    in
    define_ocaml_function state builder loc ~linkage:"internal" ~noinline:true
      ~sym_name:body_sym ~arg_types ~result_types:[result_type] (fun params ->
        let body_env =
          List.fold_left2
            (fun acc v p -> Value_map.add v p acc)
            Value_map.empty free params
        in
        let body_env = ctx.lower_region ctx body_env body_region in
        return_ocaml state builder loc
          (box_if_f64 state builder loc (yielded_value body_env body_region)));
    define_trampoline state builder loc ~sym_name:trampoline_sym ~body_sym
      ~arg_types ~result_types:[result_type];
    let results =
      call_ocaml_multi state builder loc (Symbol trampoline_sym)
        ~args:(List.map (box_if_f64 state builder loc) free_llvm)
        ~result_types:[i64; result_type; value_ty]
    in
    let raised, body_result, exn =
      match results with
      | [raised; body_result; exn] -> raised, body_result, exn
      | _ -> invalid_arg "Try_op: trampoline result arity"
    in
    let handler = append_block builder loc in
    let merge = append_block builder ~arg_types:[result_type] loc in
    let is_raised =
      Llvm_ops.Icmp_op.create_value builder
        ~predicate:(OpBuilder.get_i64_integer_attr builder 1L)
        ~lhs:raised
        ~rhs:(llvm_i64_const builder loc 0L)
        ~result_type:(Type.i1 mlir_ctx) loc
    in
    create_llvm_cond_br builder loc ~cond:is_raised ~true_dest:handler
      ~true_operands:[] ~false_dest:merge ~false_operands:[body_result];
    OpBuilder.set_insertion_point_to_end builder handler;
    let handler_block = Operation.Region.get_first_block handler_region in
    let handler_env =
      ctx.lower_region ctx
        (Value_map.add (Operation.Block.get_argument handler_block 0) exn env)
        handler_region
    in
    create_llvm_br builder loc ~dest:merge
      ~operands:[yielded_value handler_env handler_region];
    OpBuilder.set_insertion_point_to_end builder merge;
    Value_map.add
      (Operation.get_result op 0)
      (Operation.Block.get_argument merge 0)
      env
end

module Raise_op : PATTERN = struct
  let op_name = "ocaml.raise"

  let lower ctx loc op env =
    let builder = ctx.builder in
    let kind =
      match
        Attribute.get_string_value (Option.get (Operation.get_attr op "kind"))
      with
      | "regular" -> Raise_regular
      | "reraise" -> Raise_reraise
      | "notrace" -> Raise_notrace
      | other -> invalid_arg ("ocaml.raise: unknown kind " ^ other)
    in
    raise_exn ctx.state builder loc kind (operand env op 0);
    continue_in_dead_block builder loc;
    Value_map.add
      (Operation.get_result op 0)
      (zero_value builder loc (result_llvm_type builder op))
      env
end

let patterns : (module PATTERN) list = [(module Try_op); (module Raise_op)]
