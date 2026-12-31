open Omlir
open Helpers

(* When [alloc] is true, route through [caml_c_call], which switches to the C
   stack and publishes the young pointer so the callee may allocate, raise or
   trigger a collection. The call is a safepoint described in the frametable.
   When [alloc] is false, emit a direct C-ABI call: callee-saved %r14/%r15 are
   preserved by the System V AMD64 ABI, and the callee must not allocate or
   raise. *)
let call_c ?(alloc = true) state builder loc ~symbol ~args ~result_type =
  let ctx = OpBuilder.get_context builder in
  if alloc
  then
    let target = function_address state builder loc symbol in
    let c_call = function_address state builder loc "caml_c_call" in
    let runtime = [load_ds state builder loc; load_young state builder loc] in
    let no_stack_args = llvm_i64_const builder loc 0L in
    let res =
      create_llvm_call builder loc ~cconv:c_call_cconv
        ~args:((c_call :: runtime) @ (target :: no_stack_args :: args))
        ~result_type:(ocaml_results_type ctx [result_type])
        ()
    in
    List.hd
      (unpack_runtime_results state builder loc res ~result_types:[result_type])
  else
    let fn_ty =
      llvm_func_type ctx
        ~inputs:(List.map Value.get_type args)
        ~result:result_type
    in
    ensure_extern_func state builder loc ~sym_name:symbol ~function_type:fn_ty;
    create_llvm_call builder loc ~callee:symbol ~args ~result_type ()

(* Allocation in the minor heap, as native code does it: the young pointer goes
   down by the size of the block, and when it crosses the young limit the
   runtime is entered as from OCaml code, which may run a minor collection and
   asynchronous callbacks (signal handlers, finalisers, memprof) before it makes
   room. Fields are left for the caller to fill. *)
let alloc_small state builder loc ~tag ~wosize =
  let ctx = OpBuilder.get_context builder in
  let i64 = Type.i64 ctx in
  let new_young =
    Llvm_ops.Sub_op.create_value builder
      ~lhs:(load_young state builder loc)
      ~rhs:(llvm_i64_const builder loc (Int64.of_int ((wosize + 1) * 8)))
      ~result_type:i64 loc
  in
  let limit =
    create_llvm_load builder loc
      ~addr:(domain_field_addr state builder loc Domainstate.Domain_young_limit)
      ~result_type:i64
  in
  let fits =
    Llvm_ops.Icmp_op.create_value builder
      ~predicate:(OpBuilder.get_i64_integer_attr builder 9L (* uge *))
      ~lhs:new_young ~rhs:limit ~result_type:(Type.i1 ctx) loc
  in
  store_young state builder loc new_young;
  let slow = append_block builder loc in
  let allocated = append_block builder loc in
  create_llvm_cond_br builder loc ~cond:fits ~true_dest:allocated
    ~true_operands:[] ~false_dest:slow ~false_operands:[];
  OpBuilder.set_insertion_point_to_end builder slow;
  let from_caml_and_track = 3 in
  ignore
    (call_c ~alloc:true state builder loc ~symbol:"caml_alloc_small_dispatch"
       ~args:
         [ load_ds state builder loc;
           llvm_i64_const builder loc (Int64.of_int wosize);
           llvm_i32_const builder loc from_caml_and_track;
           llvm_i32_const builder loc 1;
           llvm_i64_const builder loc 0L ]
       ~result_type:i64
      : Value.t);
  create_llvm_br builder loc ~dest:allocated ~operands:[];
  OpBuilder.set_insertion_point_to_end builder allocated;
  let header_addr = load_young state builder loc in
  let header = Int64.(logor (shift_left (of_int wosize) 10) (of_int tag)) in
  create_llvm_store builder loc
    ~value:(llvm_i64_const builder loc header)
    ~addr:
      (Llvm_ops.Int_to_ptr_op.create_value builder ~arg:header_addr
         ~result_type:(llvm_ptr_type ctx) loc);
  block_at_address builder loc
    (Llvm_ops.Add_op.create_value builder ~lhs:header_addr
       ~rhs:(llvm_i64_const builder loc 8L)
       ~result_type:i64 loc)

(* Allocates a block of [tag] whose one-word fields are [fields] (LLVM values of
   type i64, f64 or GC pointer). This is the single allocation path of the
   backend. *)
let alloc_block state builder loc ~tag fields =
  let ctx = OpBuilder.get_context builder in
  let wosize = List.length fields in
  let field_addr block i =
    llvm_gep_const builder loc ~elem_type:(Type.i64 ctx) ~base:block ~index:i
  in
  if wosize = 0
  then (
    (* A block without fields is static data, like the runtime's atoms: in the
       minor heap its zero header would read as a forwarding mark. *)
    let header = Buffer.create 8 in
    encode_le64 header (create_boxed_header ~tag ~data_words:0);
    static_block_value builder loc
      (define_static_block state builder loc (Buffer.contents header)))
  else if wosize <= max_young_wosize
  then (
    let block = alloc_small state builder loc ~tag ~wosize in
    List.iteri
      (fun i value ->
        create_llvm_store builder loc ~value ~addr:(field_addr block i))
      fields;
    block)
  else
    let block =
      call_c ~alloc:true state builder loc ~symbol:"caml_alloc_shr_check_gc"
        ~args:
          [ llvm_i64_const builder loc (Int64.of_int wosize);
            llvm_i32_const builder loc tag ]
        ~result_type:(llvm_value_type ctx)
    in
    List.iteri
      (fun i value ->
        if tag >= no_scan_tag
        then create_llvm_store builder loc ~value ~addr:(field_addr block i)
        else
          ignore
            (call_c ~alloc:false state builder loc ~symbol:"caml_initialize"
               ~args:[field_addr block i; value]
               ~result_type:(Type.i64 ctx)
              : Value.t))
      fields;
    block

let box_if_f64 state builder loc v =
  let ctx = OpBuilder.get_context builder in
  if Type.equal (Value.get_type v) (Type.f64 ctx)
  then alloc_block state builder loc ~tag:Obj.double_tag [v]
  else v

(* Storing a value that may be a pointer goes through the write barrier:
   [caml_initialize] for the first write of a field, [caml_modify] otherwise.
   For [caml_modify], if both the new and existing words are immediates we store
   directly without entering the runtime (checking the old word preserves OCaml
   5's SATB deletion barrier when overwriting a pointer with an immediate).
   Words statically known to be immediates or raw data are stored directly
   without a tag check. *)
let store_field ?(initialize = false) state builder loc ~addr ~value =
  let ctx = OpBuilder.get_context builder in
  let value = box_if_f64 state builder loc value in
  if Type.equal (Value.get_type value) (llvm_value_type ctx)
  then (
    if initialize
    then
      ignore
        (call_c ~alloc:false state builder loc ~symbol:"caml_initialize"
           ~args:[addr; value] ~result_type:(Type.i64 ctx)
          : Value.t)
    else
      let i64 = Type.i64 ctx in
      let new_word = value_to_int builder loc value in
      let old_word = create_llvm_load builder loc ~addr ~result_type:i64 in
      let both =
        Llvm_ops.And_op.create_value builder ~lhs:new_word ~rhs:old_word
          ~result_type:i64 loc
      in
      let tag_bit =
        Llvm_ops.And_op.create_value builder ~lhs:both
          ~rhs:(llvm_i64_const builder loc 1L)
          ~result_type:i64 loc
      in
      let is_imm =
        Llvm_ops.Icmp_op.create_value builder
          ~predicate:(OpBuilder.get_i64_integer_attr builder 1L (* ne *))
          ~lhs:tag_bit
          ~rhs:(llvm_i64_const builder loc 0L)
          ~result_type:(Type.i1 ctx) loc
      in
      let imm_bb = append_block builder loc in
      let ptr_bb = append_block builder loc in
      let cont_bb = append_block builder loc in
      create_llvm_cond_br builder loc ~cond:is_imm ~true_dest:imm_bb
        ~true_operands:[] ~false_dest:ptr_bb ~false_operands:[];
      OpBuilder.set_insertion_point_to_end builder imm_bb;
      create_llvm_store builder loc ~value ~addr;
      create_llvm_br builder loc ~dest:cont_bb ~operands:[];
      OpBuilder.set_insertion_point_to_end builder ptr_bb;
      ignore
        (call_c ~alloc:false state builder loc ~symbol:"caml_modify"
           ~args:[addr; value] ~result_type:i64
          : Value.t);
      create_llvm_br builder loc ~dest:cont_bb ~operands:[];
      OpBuilder.set_insertion_point_to_end builder cont_bb)
  else create_llvm_store builder loc ~value ~addr

type raise_kind =
  | Raise_regular
  | Raise_reraise
  | Raise_notrace

let raise_notrace_stub state =
  "caml" ^ state.module_name ^ "__mlir_raise_notrace"

let raise_exn state builder loc kind exn =
  let ctx = OpBuilder.get_context builder in
  let raise_with symbol =
    ignore
      (call_ocaml state builder loc
         (Pointer (function_address state builder loc symbol))
         ~args:[exn] ~result_type:(Type.i64 ctx)
        : Value.t)
  in
  (match kind with
  | Raise_regular ->
    create_llvm_store builder loc
      ~value:(llvm_i64_const builder loc 0L)
      ~addr:
        (domain_field_addr state builder loc Domainstate.Domain_backtrace_pos);
    raise_with "caml_raise_exn"
  | Raise_reraise -> raise_with "caml_reraise_exn"
  | Raise_notrace ->
    let stub = raise_notrace_stub state in
    let exn_handler = domain_field_offset Domainstate.Domain_exn_handler in
    add_module_asm state ~name:stub
      [ "\t.text";
        "\t.p2align 4";
        stub ^ ":";
        Printf.sprintf "\tmovq %d(%%r14), %%rsp" exn_handler;
        Printf.sprintf "\tpopq %d(%%r14)" exn_handler;
        "\tret" ];
    raise_with stub);
  ignore (Llvm_ops.Unreachable_op.create builder loc : Operation.t)

let raise_predef_exn state builder loc name =
  raise_exn state builder loc Raise_regular
    (static_value state builder loc ("caml_exn_" ^ name))
