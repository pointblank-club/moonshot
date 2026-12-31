open Omlir
open Helpers
open Runtime_calls

module Binop_op : PATTERN = struct
  let op_name = "ocaml.binop"

  let i64_ty builder = Type.i64 (OpBuilder.get_context builder)

  let lower_add builder loc lhs rhs =
    let i64 = i64_ty builder in
    let sum =
      Llvm_ops.Add_op.create_value builder ~lhs ~rhs ~result_type:i64 loc
    in
    let one = llvm_i64_const builder loc 1L in
    Llvm_ops.Sub_op.create_value builder ~lhs:sum ~rhs:one ~result_type:i64 loc

  let lower_sub builder loc lhs rhs =
    let i64 = i64_ty builder in
    let diff =
      Llvm_ops.Sub_op.create_value builder ~lhs ~rhs ~result_type:i64 loc
    in
    let one = llvm_i64_const builder loc 1L in
    Llvm_ops.Add_op.create_value builder ~lhs:diff ~rhs:one ~result_type:i64 loc

  let lower_mul builder loc lhs rhs =
    let i64 = i64_ty builder in
    let one = llvm_i64_const builder loc 1L in
    let lhs_m1 =
      Llvm_ops.Sub_op.create_value builder ~lhs ~rhs:one ~result_type:i64 loc
    in
    let rhs_u =
      Llvm_ops.Ashr_op.create_value builder ~lhs:rhs ~rhs:one ~result_type:i64
        loc
    in
    let mul =
      Llvm_ops.Mul_op.create_value builder ~lhs:lhs_m1 ~rhs:rhs_u
        ~result_type:i64 loc
    in
    Llvm_ops.Add_op.create_value builder ~lhs:mul ~rhs:one ~result_type:i64 loc

  (* Native semantics: [Division_by_zero] for a zero divisor. Untagged operands
     fit in 63 bits, so [min_int / -1] cannot overflow. *)
  let lower_divmod state builder loc ~div lhs rhs =
    let mlir_ctx = OpBuilder.get_context builder in
    let i64 = i64_ty builder in
    let one = llvm_i64_const builder loc 1L in
    let is_zero =
      Llvm_ops.Icmp_op.create_value builder
        ~predicate:(OpBuilder.get_i64_integer_attr builder 0L)
        ~lhs:rhs ~rhs:one ~result_type:(Type.i1 mlir_ctx) loc
    in
    let zero_block = append_block builder loc in
    let divide_block = append_block builder loc in
    create_llvm_cond_br builder loc ~cond:is_zero ~true_dest:zero_block
      ~true_operands:[] ~false_dest:divide_block ~false_operands:[];
    OpBuilder.set_insertion_point_to_end builder zero_block;
    raise_predef_exn state builder loc "Division_by_zero";
    OpBuilder.set_insertion_point_to_end builder divide_block;
    let lhs_u =
      Llvm_ops.Ashr_op.create_value builder ~lhs ~rhs:one ~result_type:i64 loc
    in
    let rhs_u =
      Llvm_ops.Ashr_op.create_value builder ~lhs:rhs ~rhs:one ~result_type:i64
        loc
    in
    let res =
      if div
      then
        Llvm_ops.Sdiv_op.create_value builder ~lhs:lhs_u ~rhs:rhs_u
          ~result_type:i64 loc
      else
        Llvm_ops.Srem_op.create_value builder ~lhs:lhs_u ~rhs:rhs_u
          ~result_type:i64 loc
    in
    let shifted =
      Llvm_ops.Shl_op.create_value builder ~lhs:res ~rhs:one ~result_type:i64
        loc
    in
    Llvm_ops.Add_op.create_value builder ~lhs:shifted ~rhs:one ~result_type:i64
      loc

  let lower_land builder loc lhs rhs =
    Llvm_ops.And_op.create_value builder ~lhs ~rhs ~result_type:(i64_ty builder)
      loc

  let lower_lor builder loc lhs rhs =
    Llvm_ops.Or_op.create_value builder ~lhs ~rhs ~result_type:(i64_ty builder)
      loc

  let lower_lxor builder loc lhs rhs =
    let i64 = i64_ty builder in
    let one = llvm_i64_const builder loc 1L in
    let xored =
      Llvm_ops.Xor_op.create_value builder ~lhs ~rhs ~result_type:i64 loc
    in
    Llvm_ops.Or_op.create_value builder ~lhs:xored ~rhs:one ~result_type:i64 loc

  let lower_lsl builder loc lhs rhs =
    let i64 = i64_ty builder in
    let one = llvm_i64_const builder loc 1L in
    let count =
      Llvm_ops.Ashr_op.create_value builder ~lhs:rhs ~rhs:one ~result_type:i64
        loc
    in
    let lhs_u =
      Llvm_ops.Sub_op.create_value builder ~lhs ~rhs:one ~result_type:i64 loc
    in
    let shifted =
      Llvm_ops.Shl_op.create_value builder ~lhs:lhs_u ~rhs:count
        ~result_type:i64 loc
    in
    Llvm_ops.Or_op.create_value builder ~lhs:shifted ~rhs:one ~result_type:i64
      loc

  let lower_shift_right shift_op builder loc lhs rhs =
    let i64 = i64_ty builder in
    let one = llvm_i64_const builder loc 1L in
    let count =
      Llvm_ops.Ashr_op.create_value builder ~lhs:rhs ~rhs:one ~result_type:i64
        loc
    in
    let lhs_u = shift_op builder ~lhs ~rhs:one ~result_type:i64 loc in
    let shifted = shift_op builder ~lhs:lhs_u ~rhs:count ~result_type:i64 loc in
    let retagged =
      Llvm_ops.Shl_op.create_value builder ~lhs:shifted ~rhs:one
        ~result_type:i64 loc
    in
    Llvm_ops.Or_op.create_value builder ~lhs:retagged ~rhs:one ~result_type:i64
      loc

  let lower_lsr =
    lower_shift_right (fun builder ~lhs ~rhs ~result_type loc ->
        Llvm_ops.Lshr_op.create_value builder ~lhs ~rhs ~result_type loc)

  let lower_asr =
    lower_shift_right (fun builder ~lhs ~rhs ~result_type loc ->
        Llvm_ops.Ashr_op.create_value builder ~lhs ~rhs ~result_type loc)

  let lower_int_binop state builder loc (kind : Ocaml_ops.Bin_op_kind.t) lhs rhs
      =
    match kind with
    | Add -> lower_add builder loc lhs rhs
    | Sub -> lower_sub builder loc lhs rhs
    | Mul -> lower_mul builder loc lhs rhs
    | Div -> lower_divmod state builder loc ~div:true lhs rhs
    | Mod -> lower_divmod state builder loc ~div:false lhs rhs
    | Land -> lower_land builder loc lhs rhs
    | Lor -> lower_lor builder loc lhs rhs
    | Lxor -> lower_lxor builder loc lhs rhs
    | Lsl -> lower_lsl builder loc lhs rhs
    | Lsr -> lower_lsr builder loc lhs rhs
    | Asr -> lower_asr builder loc lhs rhs

  let lower ctx loc op env =
    let state = ctx.state in
    let builder = ctx.builder in
    let mlir_ctx = OpBuilder.get_context builder in
    let kind =
      Option.get (Operation.get_attr op "op_name")
      |> Ocaml_ops.Bin_op_kind.of_attr
    in
    let orig_lhs = Operation.get_operand op 0 in
    let orig_rhs = Operation.get_operand op 1 in
    let is_float =
      Type.equal (Value.get_type orig_lhs) (Ocaml_ops.float_type mlir_ctx)
    in
    let lhs = unbox_if_ptr builder loc (Value_map.find orig_lhs env) in
    let rhs = unbox_if_ptr builder loc (Value_map.find orig_rhs env) in
    let res =
      if is_float
      then
        let f64 = Type.f64 mlir_ctx in
        let fm = llvm_fastmath_none mlir_ctx in
        let computed =
          match kind with
          | Add ->
            Llvm_ops.Fadd_op.create_value builder ~fastmath_flags:fm ~lhs ~rhs
              ~result_type:f64 loc
          | Sub ->
            Llvm_ops.Fsub_op.create_value builder ~fastmath_flags:fm ~lhs ~rhs
              ~result_type:f64 loc
          | Mul ->
            Llvm_ops.Fmul_op.create_value builder ~fastmath_flags:fm ~lhs ~rhs
              ~result_type:f64 loc
          | Div ->
            Llvm_ops.Fdiv_op.create_value builder ~fastmath_flags:fm ~lhs ~rhs
              ~result_type:f64 loc
          | _ -> failwith "Unsupported float binop"
        in
        computed
      else lower_int_binop state builder loc kind lhs rhs
    in
    Value_map.add (Operation.get_result op 0) res env
end

module Cmp_op : PATTERN = struct
  let op_name = "ocaml.cmp"

  let lower ctx loc op env =
    let builder = ctx.builder in
    let mlir_ctx = OpBuilder.get_context builder in
    let pred_str =
      Option.get (Operation.get_attr op "predicate")
      |> Attribute.get_string_value
    in
    let orig_lhs = Operation.get_operand op 0 in
    let orig_rhs = Operation.get_operand op 1 in
    let is_float =
      Type.equal (Value.get_type orig_lhs) (Ocaml_ops.float_type mlir_ctx)
    in
    let lhs = unbox_if_ptr builder loc (Value_map.find orig_lhs env) in
    let rhs = unbox_if_ptr builder loc (Value_map.find orig_rhs env) in
    let i1 = Type.i1 mlir_ctx in
    let i64 = Type.i64 mlir_ctx in
    let cmp_res =
      if is_float
      then
        let pred_val =
          match pred_str with
          | "lt" -> 4L
          | "gt" -> 2L
          | "le" -> 5L
          | "ge" -> 3L
          | "eq" -> 1L
          | "ne" -> 13L
          | _ -> failwith ("Unknown float cmp predicate: " ^ pred_str)
        in
        let predicate = OpBuilder.get_i64_integer_attr builder pred_val in
        Llvm_ops.Fcmp_op.create_value builder ~predicate
          ~fastmath_flags:(llvm_fastmath_none mlir_ctx)
          ~lhs ~rhs ~result_type:i1 loc
      else
        let pred_val =
          match pred_str with
          | "lt" -> 2L
          | "gt" -> 4L
          | "le" -> 3L
          | "ge" -> 5L
          | "eq" -> 0L
          | "ne" -> 1L
          | _ -> failwith ("Unknown int cmp predicate: " ^ pred_str)
        in
        let predicate = OpBuilder.get_i64_integer_attr builder pred_val in
        Llvm_ops.Icmp_op.create_value builder ~predicate ~lhs ~rhs
          ~result_type:i1 loc
    in
    let true_val = llvm_i64_const builder loc 3L in
    let false_val = llvm_i64_const builder loc 1L in
    let res =
      Llvm_ops.Select_op.create_value builder
        ~fastmath_flags:(llvm_fastmath_none mlir_ctx)
        ~condition:cmp_res ~true_value:true_val ~false_value:false_val
        ~result_type:i64 loc
    in
    Value_map.add (Operation.get_result op 0) res env
end

module And_op : PATTERN = struct
  let op_name = "ocaml.and"

  let lower ctx loc op env =
    let builder = ctx.builder in
    let lhs = Value_map.find (Operation.get_operand op 0) env in
    let rhs = Value_map.find (Operation.get_operand op 1) env in
    let i64 = Type.i64 (OpBuilder.get_context builder) in
    let res =
      Llvm_ops.And_op.create_value builder ~lhs ~rhs ~result_type:i64 loc
    in
    Value_map.add (Operation.get_result op 0) res env
end

module Or_op : PATTERN = struct
  let op_name = "ocaml.or"

  let lower ctx loc op env =
    let builder = ctx.builder in
    let lhs = Value_map.find (Operation.get_operand op 0) env in
    let rhs = Value_map.find (Operation.get_operand op 1) env in
    let i64 = Type.i64 (OpBuilder.get_context builder) in
    let res =
      Llvm_ops.Or_op.create_value builder ~lhs ~rhs ~result_type:i64 loc
    in
    Value_map.add (Operation.get_result op 0) res env
end

module Not_op : PATTERN = struct
  let op_name = "ocaml.not"

  let lower ctx loc op env =
    let builder = ctx.builder in
    let v = Value_map.find (Operation.get_operand op 0) env in
    let i64 = Type.i64 (OpBuilder.get_context builder) in
    let two = llvm_i64_const builder loc 2L in
    let res =
      Llvm_ops.Xor_op.create_value builder ~lhs:v ~rhs:two ~result_type:i64 loc
    in
    Value_map.add (Operation.get_result op 0) res env
end

module Neg_float_op : PATTERN = struct
  let op_name = "ocaml.negfloat"

  let lower ctx loc op env =
    let builder = ctx.builder in
    let mlir_ctx = OpBuilder.get_context builder in
    let f64 = Type.f64 mlir_ctx in
    let fm = llvm_fastmath_none mlir_ctx in
    let arg =
      unbox_if_ptr builder loc (Value_map.find (Operation.get_operand op 0) env)
    in
    let neg =
      Llvm_ops.Fneg_op.create_value builder ~fastmath_flags:fm ~operand:arg
        ~result_type:f64 loc
    in
    Value_map.add (Operation.get_result op 0) neg env
end

module Abs_float_op : PATTERN = struct
  let op_name = "ocaml.absfloat"

  let lower ctx loc op env =
    let builder = ctx.builder in
    let mlir_ctx = OpBuilder.get_context builder in
    let f64 = Type.f64 mlir_ctx in
    let i64 = Type.i64 mlir_ctx in
    let arg =
      unbox_if_ptr builder loc (Value_map.find (Operation.get_operand op 0) env)
    in
    let bits =
      Llvm_ops.Bitcast_op.create_value builder ~arg ~result_type:i64 loc
    in
    let mask = llvm_i64_const builder loc 0x7fff_ffff_ffff_ffffL in
    let cleared =
      Llvm_ops.And_op.create_value builder ~lhs:bits ~rhs:mask ~result_type:i64
        loc
    in
    let abs =
      Llvm_ops.Bitcast_op.create_value builder ~arg:cleared ~result_type:f64 loc
    in
    Value_map.add (Operation.get_result op 0) abs env
end

module Float_of_int_op : PATTERN = struct
  let op_name = "ocaml.float_of_int"

  let lower ctx loc op env =
    let builder = ctx.builder in
    let mlir_ctx = OpBuilder.get_context builder in
    let f64 = Type.f64 mlir_ctx in
    let i64 = Type.i64 mlir_ctx in
    let tagged = Value_map.find (Operation.get_operand op 0) env in
    let untagged =
      Llvm_ops.Ashr_op.create_value builder ~lhs:tagged
        ~rhs:(llvm_i64_const builder loc 1L)
        ~result_type:i64 loc
    in
    let fval =
      OpBuilder.create_op builder ~attrs:[] ~operands:[untagged] ~results:[f64]
        ~regions:[] "llvm.sitofp" loc
      |> fun o -> Operation.get_result o 0
    in
    Value_map.add (Operation.get_result op 0) fval env
end

module Int_of_float_op : PATTERN = struct
  let op_name = "ocaml.int_of_float"

  let lower ctx loc op env =
    let builder = ctx.builder in
    let mlir_ctx = OpBuilder.get_context builder in
    let i64 = Type.i64 mlir_ctx in
    let one = llvm_i64_const builder loc 1L in
    let arg =
      unbox_if_ptr builder loc (Value_map.find (Operation.get_operand op 0) env)
    in
    let ival =
      OpBuilder.create_op builder ~attrs:[] ~operands:[arg] ~results:[i64]
        ~regions:[] "llvm.fptosi" loc
      |> fun o -> Operation.get_result o 0
    in
    let shifted =
      Llvm_ops.Shl_op.create_value builder ~lhs:ival ~rhs:one ~result_type:i64
        loc
    in
    let tagged =
      Llvm_ops.Or_op.create_value builder ~lhs:shifted ~rhs:one ~result_type:i64
        loc
    in
    Value_map.add (Operation.get_result op 0) tagged env
end

let patterns : (module PATTERN) list =
  [ (module Binop_op);
    (module Cmp_op);
    (module And_op);
    (module Or_op);
    (module Not_op);
    (module Neg_float_op);
    (module Abs_float_op);
    (module Float_of_int_op);
    (module Int_of_float_op) ]
