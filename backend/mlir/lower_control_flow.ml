open Omlir
open Helpers
open Runtime_calls

module If_then_else_op : PATTERN = struct
  let op_name = "ocaml.if_then_else"

  let lower ctx loc op env =
    let builder = ctx.builder in
    let mlir_ctx = OpBuilder.get_context builder in
    let res = Operation.get_result op 0 in
    let res_type = convert_type mlir_ctx (Value.get_type res) in
    let cond = Value_map.find (Operation.get_operand op 0) env in
    let three = llvm_i64_const builder loc 3L in
    let eq_pred = OpBuilder.get_i64_integer_attr builder 0L in
    let llvm_cond =
      Llvm_ops.Icmp_op.create_value builder ~predicate:eq_pred ~lhs:cond
        ~rhs:three ~result_type:(Type.i1 mlir_ctx) loc
    in
    let cur_block = Option.get (OpBuilder.get_insertion_block builder) in
    let cur_region = Operation.get_parent_region cur_block in
    let then_block = Operation.Block.create () in
    let else_block = Operation.Block.create () in
    OpBuilder.set_insertion_point_to_end builder cur_block;
    create_llvm_cond_br builder loc ~cond:llvm_cond ~true_dest:then_block
      ~true_operands:[] ~false_dest:else_block ~false_operands:[];
    let lower_branch src_region dst_block =
      Operation.Region.append_owned_block cur_region dst_block;
      OpBuilder.set_insertion_point_to_end builder dst_block;
      let branch_env = ctx.lower_region ctx env src_region in
      let src_block = Operation.Region.get_first_block src_region in
      let yield_val =
        Operation.Block.fold_ops
          (fun acc branch_op ->
            if Operation.get_name branch_op = "ocaml.yield"
            then
              Some
                (Value_map.find (Operation.get_operand branch_op 0) branch_env)
            else acc)
          None src_block
      in
      let cur_b = Option.get (OpBuilder.get_insertion_block builder) in
      cur_b, Option.get yield_val
    in
    let then_end, then_val =
      lower_branch (Operation.get_region op 0) then_block
    in
    let else_end, else_val =
      lower_branch (Operation.get_region op 1) else_block
    in
    let f64 = Type.f64 mlir_ctx in
    let is_f64 v = Type.equal (Value.get_type v) f64 in
    let merge_f64 =
      Type.equal (Value.get_type res) (Ocaml_ops.float_type mlir_ctx)
      && (is_f64 then_val || is_f64 else_val)
    in
    let merge_type = if merge_f64 then f64 else res_type in
    let merge_block =
      Operation.Block.create_with_args ~arg_types:[merge_type] ~loc
    in
    let finish_branch end_b v =
      OpBuilder.set_insertion_point_to_end builder end_b;
      let v =
        if merge_f64
        then unbox_if_ptr builder loc v
        else box_if_f64 ctx.state builder loc v
      in
      create_llvm_br builder loc ~dest:merge_block ~operands:[v]
    in
    finish_branch then_end then_val;
    finish_branch else_end else_val;
    Operation.Region.append_owned_block cur_region merge_block;
    OpBuilder.set_insertion_point_to_end builder merge_block;
    Value_map.add res (Operation.Block.get_argument merge_block 0) env
end

module For_op : PATTERN = struct
  let op_name = "ocaml.for"

  let lower ctx loc op env =
    let builder = ctx.builder in
    let mlir_ctx = OpBuilder.get_context builder in
    let i64 = Type.i64 mlir_ctx in
    let lower = Value_map.find (Operation.get_operand op 0) env in
    let upper = Value_map.find (Operation.get_operand op 1) env in
    let is_upto =
      Option.get (Operation.get_attr op "direction")
      |> Attribute.get_string_value = "upto"
    in
    let cur_block = Option.get (OpBuilder.get_insertion_block builder) in
    let cur_region = Operation.get_parent_region cur_block in
    let body_block = Operation.Block.create_with_args ~arg_types:[i64] ~loc in
    let step_block = Operation.Block.create () in
    let exit_block = Operation.Block.create () in
    Operation.Region.append_owned_block cur_region body_block;
    Operation.Region.append_owned_block cur_region step_block;
    Operation.Region.append_owned_block cur_region exit_block;
    OpBuilder.set_insertion_point_to_end builder cur_block;
    let enter_pred =
      OpBuilder.get_i64_integer_attr builder (if is_upto then 3L else 5L)
    in
    let enter_cond =
      Llvm_ops.Icmp_op.create_value builder ~predicate:enter_pred ~lhs:lower
        ~rhs:upper ~result_type:(Type.i1 mlir_ctx) loc
    in
    create_llvm_cond_br builder loc ~cond:enter_cond ~true_dest:body_block
      ~true_operands:[lower] ~false_dest:exit_block ~false_operands:[];
    let iv = Operation.Block.get_argument body_block 0 in
    let src_region = Operation.get_region op 0 in
    let src_block = Operation.Region.get_first_block src_region in
    let src_iv = Operation.Block.get_argument src_block 0 in
    let body_env = Value_map.add src_iv iv env in
    OpBuilder.set_insertion_point_to_end builder body_block;
    let _ = ctx.lower_region ctx body_env src_region in
    let body_end = Option.get (OpBuilder.get_insertion_block builder) in
    OpBuilder.set_insertion_point_to_end builder body_end;
    let eq_pred = OpBuilder.get_i64_integer_attr builder 0L in
    let done_cond =
      Llvm_ops.Icmp_op.create_value builder ~predicate:eq_pred ~lhs:iv
        ~rhs:upper ~result_type:(Type.i1 mlir_ctx) loc
    in
    create_llvm_cond_br builder loc ~cond:done_cond ~true_dest:exit_block
      ~true_operands:[] ~false_dest:step_block ~false_operands:[];
    OpBuilder.set_insertion_point_to_end builder step_block;
    let two = llvm_i64_const builder loc 2L in
    let next_iv =
      if is_upto
      then
        Llvm_ops.Add_op.create_value builder ~lhs:iv ~rhs:two ~result_type:i64
          loc
      else
        Llvm_ops.Sub_op.create_value builder ~lhs:iv ~rhs:two ~result_type:i64
          loc
    in
    create_llvm_br builder loc ~dest:body_block ~operands:[next_iv];
    OpBuilder.set_insertion_point_to_end builder exit_block;
    Value_map.add
      (Operation.get_result op 0)
      (llvm_i64_const builder loc 1L)
      env
end

module Yield_op : PATTERN = struct
  let op_name = "ocaml.yield"

  let lower _ctx _loc _op env = env
end

module Return_op : PATTERN = struct
  let op_name = "ocaml.return"

  let lower ctx loc op env =
    let v =
      box_if_f64 ctx.state ctx.builder loc
        (Value_map.find (Operation.get_operand op 0) env)
    in
    return_ocaml ctx.state ctx.builder loc v;
    env
end

module While_op : PATTERN = struct
  let op_name = "ocaml.while"

  let lower ctx loc op env =
    let builder = ctx.builder in
    let mlir_ctx = OpBuilder.get_context builder in
    let cur_block = Option.get (OpBuilder.get_insertion_block builder) in
    let cur_region = Operation.get_parent_region cur_block in
    let cond_block = Operation.Block.create () in
    let body_block = Operation.Block.create () in
    let exit_block = Operation.Block.create () in
    OpBuilder.set_insertion_point_to_end builder cur_block;
    create_llvm_br builder loc ~dest:cond_block ~operands:[];
    Operation.Region.append_owned_block cur_region cond_block;
    OpBuilder.set_insertion_point_to_end builder cond_block;
    let src_cond_region = Operation.get_region op 0 in
    let cond_env = ctx.lower_region ctx env src_cond_region in
    let src_cond_block = Operation.Region.get_first_block src_cond_region in
    let cond_val =
      Operation.Block.fold_ops
        (fun acc cond_op ->
          if Operation.get_name cond_op = "ocaml.yield"
          then Some (Value_map.find (Operation.get_operand cond_op 0) cond_env)
          else acc)
        None src_cond_block
      |> Option.get
    in
    let cond_end = Option.get (OpBuilder.get_insertion_block builder) in
    OpBuilder.set_insertion_point_to_end builder cond_end;
    let three = llvm_i64_const builder loc 3L in
    let eq_pred = OpBuilder.get_i64_integer_attr builder 0L in
    let llvm_cond =
      Llvm_ops.Icmp_op.create_value builder ~predicate:eq_pred ~lhs:cond_val
        ~rhs:three ~result_type:(Type.i1 mlir_ctx) loc
    in
    create_llvm_cond_br builder loc ~cond:llvm_cond ~true_dest:body_block
      ~true_operands:[] ~false_dest:exit_block ~false_operands:[];
    Operation.Region.append_owned_block cur_region body_block;
    OpBuilder.set_insertion_point_to_end builder body_block;
    let _ = ctx.lower_region ctx env (Operation.get_region op 1) in
    let body_end = Option.get (OpBuilder.get_insertion_block builder) in
    OpBuilder.set_insertion_point_to_end builder body_end;
    create_llvm_br builder loc ~dest:cond_block ~operands:[];
    Operation.Region.append_owned_block cur_region exit_block;
    OpBuilder.set_insertion_point_to_end builder exit_block;
    Value_map.add
      (Operation.get_result op 0)
      (llvm_i64_const builder loc 1L)
      env
end

let patterns : (module PATTERN) list =
  [ (module If_then_else_op);
    (module For_op);
    (module While_op);
    (module Yield_op);
    (module Return_op) ]
