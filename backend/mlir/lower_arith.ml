open Omlir
open Helpers
open Runtime_calls

let i32_const builder loc n =
  Llvm_ops.Trunc_op.create_value builder
    ~arg:(llvm_i64_const builder loc (Int64.of_int32 n))
    ~result_type:(Type.i32 (OpBuilder.get_context builder))
    loc

let untag_i64 builder loc x =
  let i64 = Type.i64 (OpBuilder.get_context builder) in
  Llvm_ops.Ashr_op.create_value builder ~lhs:x
    ~rhs:(llvm_i64_const builder loc 1L)
    ~result_type:i64 loc

let tag_i64 builder loc x =
  let i64 = Type.i64 (OpBuilder.get_context builder) in
  let one = llvm_i64_const builder loc 1L in
  let s =
    Llvm_ops.Shl_op.create_value builder ~lhs:x ~rhs:one ~result_type:i64 loc
  in
  Llvm_ops.Or_op.create_value builder ~lhs:s ~rhs:one ~result_type:i64 loc

let load_custom_int builder loc ~width p =
  let ctx = OpBuilder.get_context builder in
  let i64 = Type.i64 ctx in
  let ty = if width = 32 then Type.i32 ctx else i64 in
  let addr = llvm_gep_const builder loc ~elem_type:i64 ~base:p ~index:1 in
  create_llvm_load builder loc ~addr ~result_type:ty

let box_custom_int state builder loc ~kind payload =
  let ctx = OpBuilder.get_context builder in
  let i32 = Type.i32 ctx in
  let i64 = Type.i64 ctx in
  let ops_sym = custom_ops_symbol kind in
  ensure_extern_global state builder loc ~sym_name:ops_sym;
  let block = alloc_small state builder loc ~tag:Obj.custom_tag ~wosize:2 in
  let ops_ptr =
    Llvm_ops.Address_of_op.create_value builder ~global_name:ops_sym
      ~result_type:(llvm_ptr_type ctx) loc
  in
  let ops_word =
    Llvm_ops.Ptr_to_int_op.create_value builder ~arg:ops_ptr ~result_type:i64
      loc
  in
  let a0 = llvm_gep_const builder loc ~elem_type:i64 ~base:block ~index:0 in
  create_llvm_store builder loc ~value:ops_word ~addr:a0;
  let word =
    if Type.equal (Value.get_type payload) i32
    then Llvm_ops.Sext_op.create_value builder ~arg:payload ~result_type:i64 loc
    else payload
  in
  let a1 = llvm_gep_const builder loc ~elem_type:i64 ~base:block ~index:1 in
  create_llvm_store builder loc ~value:word ~addr:a1;
  block

let bswap32 builder loc x =
  let i32 = Type.i32 (OpBuilder.get_context builder) in
  let b0 =
    Llvm_ops.Shl_op.create_value builder
      ~lhs:
        (Llvm_ops.And_op.create_value builder ~lhs:x
           ~rhs:(i32_const builder loc 0x000000ffl)
           ~result_type:i32 loc)
      ~rhs:(i32_const builder loc 24l)
      ~result_type:i32 loc
  in
  let b1 =
    Llvm_ops.Shl_op.create_value builder
      ~lhs:
        (Llvm_ops.And_op.create_value builder ~lhs:x
           ~rhs:(i32_const builder loc 0x0000ff00l)
           ~result_type:i32 loc)
      ~rhs:(i32_const builder loc 8l) ~result_type:i32 loc
  in
  let b2 =
    Llvm_ops.Lshr_op.create_value builder
      ~lhs:
        (Llvm_ops.And_op.create_value builder ~lhs:x
           ~rhs:(i32_const builder loc 0x00ff0000l)
           ~result_type:i32 loc)
      ~rhs:(i32_const builder loc 8l) ~result_type:i32 loc
  in
  let b3 =
    Llvm_ops.Lshr_op.create_value builder
      ~lhs:
        (Llvm_ops.And_op.create_value builder ~lhs:x
           ~rhs:(i32_const builder loc 0xff000000l)
           ~result_type:i32 loc)
      ~rhs:(i32_const builder loc 24l)
      ~result_type:i32 loc
  in
  let lo =
    Llvm_ops.Or_op.create_value builder ~lhs:b0 ~rhs:b1 ~result_type:i32 loc
  in
  let hi =
    Llvm_ops.Or_op.create_value builder ~lhs:b2 ~rhs:b3 ~result_type:i32 loc
  in
  Llvm_ops.Or_op.create_value builder ~lhs:lo ~rhs:hi ~result_type:i32 loc

let bswap64 builder loc x =
  let ctx = OpBuilder.get_context builder in
  let i32 = Type.i32 ctx in
  let i64 = Type.i64 ctx in
  let lo32 =
    Llvm_ops.Trunc_op.create_value builder ~arg:x ~result_type:i32 loc
  in
  let hi32 =
    Llvm_ops.Trunc_op.create_value builder
      ~arg:
        (Llvm_ops.Lshr_op.create_value builder ~lhs:x
           ~rhs:(llvm_i64_const builder loc 32L)
           ~result_type:i64 loc)
      ~result_type:i32 loc
  in
  let slo =
    Llvm_ops.Zext_op.create_value builder ~arg:(bswap32 builder loc hi32)
      ~result_type:i64 loc
  in
  let shi =
    Llvm_ops.Shl_op.create_value builder
      ~lhs:
        (Llvm_ops.Zext_op.create_value builder ~arg:(bswap32 builder loc lo32)
           ~result_type:i64 loc)
      ~rhs:(llvm_i64_const builder loc 32L)
      ~result_type:i64 loc
  in
  Llvm_ops.Or_op.create_value builder ~lhs:shi ~rhs:slo ~result_type:i64 loc

let lower_generic_int_binop state builder loc ~width ~kind
    (op : Ocaml_ops.Bin_op_kind.t) raw_lhs raw_rhs =
  let ctx = OpBuilder.get_context builder in
  let i1 = Type.i1 ctx in
  let i32 = Type.i32 ctx in
  let i64 = Type.i64 ctx in
  let is32 = width = 32 in
  let ty = if is32 then i32 else i64 in
  let a = load_custom_int builder loc ~width raw_lhs in
  let computed =
    match op with
    | Lsl | Lsr | Asr -> (
      let c64 = untag_i64 builder loc raw_rhs in
      let c =
        if is32
        then
          Llvm_ops.And_op.create_value builder
            ~lhs:
              (Llvm_ops.Trunc_op.create_value builder ~arg:c64 ~result_type:i32
                 loc)
            ~rhs:(i32_const builder loc 31l)
            ~result_type:i32 loc
        else
          Llvm_ops.And_op.create_value builder ~lhs:c64
            ~rhs:(llvm_i64_const builder loc 63L)
            ~result_type:i64 loc
      in
      match op with
      | Lsl ->
        Llvm_ops.Shl_op.create_value builder ~lhs:a ~rhs:c ~result_type:ty loc
      | Lsr ->
        Llvm_ops.Lshr_op.create_value builder ~lhs:a ~rhs:c ~result_type:ty loc
      | Asr ->
        Llvm_ops.Ashr_op.create_value builder ~lhs:a ~rhs:c ~result_type:ty loc
      | _ -> assert false)
    | _ -> (
      let b = load_custom_int builder loc ~width raw_rhs in
      match op with
      | Add ->
        Llvm_ops.Add_op.create_value builder ~lhs:a ~rhs:b ~result_type:ty loc
      | Sub ->
        Llvm_ops.Sub_op.create_value builder ~lhs:a ~rhs:b ~result_type:ty loc
      | Mul ->
        Llvm_ops.Mul_op.create_value builder ~lhs:a ~rhs:b ~result_type:ty loc
      | Land ->
        Llvm_ops.And_op.create_value builder ~lhs:a ~rhs:b ~result_type:ty loc
      | Lor ->
        Llvm_ops.Or_op.create_value builder ~lhs:a ~rhs:b ~result_type:ty loc
      | Lxor ->
        Llvm_ops.Xor_op.create_value builder ~lhs:a ~rhs:b ~result_type:ty loc
      | Div | Mod ->
        let is_div = match op with Div -> true | _ -> false in
        let zero =
          if is32
          then i32_const builder loc 0l
          else llvm_i64_const builder loc 0L
        in
        let min_val =
          if is32
          then i32_const builder loc Int32.min_int
          else llvm_i64_const builder loc Int64.min_int
        in
        let neg_one =
          if is32
          then i32_const builder loc (-1l)
          else llvm_i64_const builder loc (-1L)
        in
        let is_zero =
          Llvm_ops.Icmp_op.create_value builder
            ~predicate:(OpBuilder.get_i64_integer_attr builder 0L)
            ~lhs:b ~rhs:zero ~result_type:i1 loc
        in
        let zero_blk = append_block builder loc in
        let nz_blk = append_block builder loc in
        let ovf_blk = append_block builder loc in
        let div_blk = append_block builder loc in
        let done_blk = append_block builder ~arg_types:[ty] loc in
        create_llvm_cond_br builder loc ~cond:is_zero ~true_dest:zero_blk
          ~true_operands:[] ~false_dest:nz_blk ~false_operands:[];
        OpBuilder.set_insertion_point_to_end builder zero_blk;
        raise_predef_exn state builder loc "Division_by_zero";
        OpBuilder.set_insertion_point_to_end builder nz_blk;
        let is_min =
          Llvm_ops.Icmp_op.create_value builder
            ~predicate:(OpBuilder.get_i64_integer_attr builder 0L)
            ~lhs:a ~rhs:min_val ~result_type:i1 loc
        in
        let is_neg1 =
          Llvm_ops.Icmp_op.create_value builder
            ~predicate:(OpBuilder.get_i64_integer_attr builder 0L)
            ~lhs:b ~rhs:neg_one ~result_type:i1 loc
        in
        let is_ovf =
          Llvm_ops.And_op.create_value builder ~lhs:is_min ~rhs:is_neg1
            ~result_type:i1 loc
        in
        create_llvm_cond_br builder loc ~cond:is_ovf ~true_dest:ovf_blk
          ~true_operands:[] ~false_dest:div_blk ~false_operands:[];
        OpBuilder.set_insertion_point_to_end builder ovf_blk;
        create_llvm_br builder loc ~dest:done_blk
          ~operands:[(if is_div then min_val else zero)];
        OpBuilder.set_insertion_point_to_end builder div_blk;
        let res =
          if is_div
          then
            Llvm_ops.Sdiv_op.create_value builder ~lhs:a ~rhs:b ~result_type:ty
              loc
          else
            Llvm_ops.Srem_op.create_value builder ~lhs:a ~rhs:b ~result_type:ty
              loc
        in
        create_llvm_br builder loc ~dest:done_blk ~operands:[res];
        OpBuilder.set_insertion_point_to_end builder done_blk;
        Operation.Block.get_argument done_blk 0
      | Lsl | Lsr | Asr -> assert false)
  in
  box_custom_int state builder loc ~kind computed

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
    let lhs_ty = Value.get_type orig_lhs in
    let res =
      match parse_generic_int_type mlir_ctx lhs_ty with
      | Some (width, int_kind) ->
        lower_generic_int_binop state builder loc ~width ~kind:int_kind kind
          (Value_map.find orig_lhs env)
          (Value_map.find orig_rhs env)
      | None ->
        let is_float = Type.equal lhs_ty (Ocaml_ops.float_type mlir_ctx) in
        let lhs = unbox_if_ptr builder loc (Value_map.find orig_lhs env) in
        let rhs = unbox_if_ptr builder loc (Value_map.find orig_rhs env) in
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
    let pred =
      Option.get (Operation.get_attr op "predicate")
      |> Ocaml_ops.Cmp_pred.of_attr
    in
    let orig_lhs = Operation.get_operand op 0 in
    let orig_rhs = Operation.get_operand op 1 in
    let lhs_ty = Value.get_type orig_lhs in
    let is_float = Type.equal lhs_ty (Ocaml_ops.float_type mlir_ctx) in
    let lhs, rhs =
      match parse_generic_int_type mlir_ctx lhs_ty with
      | Some (width, _) ->
        ( load_custom_int builder loc ~width (Value_map.find orig_lhs env),
          load_custom_int builder loc ~width (Value_map.find orig_rhs env) )
      | None ->
        ( unbox_if_ptr builder loc (Value_map.find orig_lhs env),
          unbox_if_ptr builder loc (Value_map.find orig_rhs env) )
    in
    let i1 = Type.i1 mlir_ctx in
    let i64 = Type.i64 mlir_ctx in
    let res =
      match pred with
      | Compare ->
        let fm = llvm_fastmath_none mlir_ctx in
        let raw =
          if is_float
          then
            let fcmp pred x y =
              Llvm_ops.Fcmp_op.create_value builder
                ~predicate:(OpBuilder.get_i64_integer_attr builder pred)
                ~fastmath_flags:fm ~lhs:x ~rhs:y ~result_type:i1 loc
            in
            let gt =
              Llvm_ops.Zext_op.create_value builder
                ~arg:(fcmp 2L (* ogt *) lhs rhs)
                ~result_type:i64 loc
            in
            let lt =
              Llvm_ops.Zext_op.create_value builder
                ~arg:(fcmp 4L (* olt *) lhs rhs)
                ~result_type:i64 loc
            in
            let ord_cmp =
              Llvm_ops.Sub_op.create_value builder ~lhs:gt ~rhs:lt
                ~result_type:i64 loc
            in
            let a_nan = fcmp 14L (* uno *) lhs lhs in
            let b_nan = fcmp 14L (* uno *) rhs rhs in
            let any_nan =
              Llvm_ops.Or_op.create_value builder ~lhs:a_nan ~rhs:b_nan
                ~result_type:i1 loc
            in
            let a_nan64 =
              Llvm_ops.Zext_op.create_value builder ~arg:a_nan ~result_type:i64
                loc
            in
            let b_nan64 =
              Llvm_ops.Zext_op.create_value builder ~arg:b_nan ~result_type:i64
                loc
            in
            let nan_cmp =
              Llvm_ops.Sub_op.create_value builder ~lhs:b_nan64 ~rhs:a_nan64
                ~result_type:i64 loc
            in
            Llvm_ops.Select_op.create_value builder ~fastmath_flags:fm
              ~condition:any_nan ~true_value:nan_cmp ~false_value:ord_cmp
              ~result_type:i64 loc
          else
            let gt =
              Llvm_ops.Zext_op.create_value builder
                ~arg:
                  (Llvm_ops.Icmp_op.create_value builder
                     ~predicate:(OpBuilder.get_i64_integer_attr builder 4L)
                     ~lhs ~rhs ~result_type:i1 loc)
                ~result_type:i64 loc
            in
            let lt =
              Llvm_ops.Zext_op.create_value builder
                ~arg:
                  (Llvm_ops.Icmp_op.create_value builder
                     ~predicate:(OpBuilder.get_i64_integer_attr builder 2L)
                     ~lhs ~rhs ~result_type:i1 loc)
                ~result_type:i64 loc
            in
            Llvm_ops.Sub_op.create_value builder ~lhs:gt ~rhs:lt
              ~result_type:i64 loc
        in
        tag_i64 builder loc raw
      | Eq | Ne | Lt | Le | Gt | Ge ->
        let cmp_res =
          if is_float
          then
            let pred_val =
              match pred with
              | Lt -> 4L
              | Gt -> 2L
              | Le -> 5L
              | Ge -> 3L
              | Eq -> 1L
              | Ne -> 13L
              | Compare -> assert false
            in
            let predicate = OpBuilder.get_i64_integer_attr builder pred_val in
            Llvm_ops.Fcmp_op.create_value builder ~predicate
              ~fastmath_flags:(llvm_fastmath_none mlir_ctx)
              ~lhs ~rhs ~result_type:i1 loc
          else
            let pred_val =
              match pred with
              | Eq -> 0L
              | Ne -> 1L
              | Lt -> 2L
              | Le -> 3L
              | Gt -> 4L
              | Ge -> 5L
              | Compare -> assert false
            in
            let predicate = OpBuilder.get_i64_integer_attr builder pred_val in
            Llvm_ops.Icmp_op.create_value builder ~predicate ~lhs ~rhs
              ~result_type:i1 loc
        in
        let true_val = llvm_i64_const builder loc 3L in
        let false_val = llvm_i64_const builder loc 1L in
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

module Int_unop_op : PATTERN = struct
  let op_name = "ocaml.int_unop"

  let lower ctx loc op env =
    let state = ctx.state in
    let builder = ctx.builder in
    let mlir_ctx = OpBuilder.get_context builder in
    let i64 = Type.i64 mlir_ctx in
    let i32 = Type.i32 mlir_ctx in
    let op_kind =
      Option.get (Operation.get_attr op "op_name")
      |> Ocaml_ops.Int_un_op_kind.of_attr
    in
    let orig_arg = Operation.get_operand op 0 in
    let arg_val = Value_map.find orig_arg env in
    let res =
      match parse_generic_int_type mlir_ctx (Value.get_type orig_arg) with
      | Some (width, kind) ->
        let is32 = width = 32 in
        let ty = if is32 then i32 else i64 in
        let v = load_custom_int builder loc ~width arg_val in
        let r =
          match op_kind with
          | Neg ->
            let zero =
              if is32
              then i32_const builder loc 0l
              else llvm_i64_const builder loc 0L
            in
            Llvm_ops.Sub_op.create_value builder ~lhs:zero ~rhs:v
              ~result_type:ty loc
          | Bswap ->
            if is32 then bswap32 builder loc v else bswap64 builder loc v
        in
        box_custom_int state builder loc ~kind r
      | None ->
        (* Tagged !ocaml.int *)
        let v = untag_i64 builder loc arg_val in
        let r =
          match op_kind with
          | Neg ->
            Llvm_ops.Sub_op.create_value builder
              ~lhs:(llvm_i64_const builder loc 0L)
              ~rhs:v ~result_type:i64 loc
          | Bswap ->
            let ff = llvm_i64_const builder loc 0xffL in
            let eight = llvm_i64_const builder loc 8L in
            let lo =
              Llvm_ops.Shl_op.create_value builder
                ~lhs:
                  (Llvm_ops.And_op.create_value builder ~lhs:v ~rhs:ff
                     ~result_type:i64 loc)
                ~rhs:eight ~result_type:i64 loc
            in
            let hi =
              Llvm_ops.And_op.create_value builder
                ~lhs:
                  (Llvm_ops.Lshr_op.create_value builder ~lhs:v ~rhs:eight
                     ~result_type:i64 loc)
                ~rhs:ff ~result_type:i64 loc
            in
            Llvm_ops.Or_op.create_value builder ~lhs:lo ~rhs:hi ~result_type:i64
              loc
        in
        tag_i64 builder loc r
    in
    Value_map.add (Operation.get_result op 0) res env
end

module Int_cast_op : PATTERN = struct
  let op_name = "ocaml.int_cast"

  let lower ctx loc op env =
    let state = ctx.state in
    let builder = ctx.builder in
    let mlir_ctx = OpBuilder.get_context builder in
    let i32 = Type.i32 mlir_ctx in
    let i64 = Type.i64 mlir_ctx in
    let f64 = Type.f64 mlir_ctx in
    let orig_src = Operation.get_operand op 0 in
    let src_ty = Value.get_type orig_src in
    let dst_res = Operation.get_result op 0 in
    let dst_ty = Value.get_type dst_res in
    let src_val = Value_map.find orig_src env in
    let unbox_to_raw ty v =
      match parse_generic_int_type mlir_ctx ty with
      | Some (w, _) -> `Int (w, load_custom_int builder loc ~width:w v)
      | None when Type.equal ty (Ocaml_ops.float_type mlir_ctx) ->
        `Float (unbox_if_ptr builder loc v)
      | None -> `Int (64, untag_i64 builder loc v)
    in
    let res =
      match
        unbox_to_raw src_ty src_val, parse_generic_int_type mlir_ctx dst_ty
      with
      | `Int (sw, v), Some (dw, kind) ->
        let converted =
          if sw = dw
          then v
          else if sw = 32 && dw = 64
          then Llvm_ops.Sext_op.create_value builder ~arg:v ~result_type:i64 loc
          else
            Llvm_ops.Trunc_op.create_value builder ~arg:v ~result_type:i32 loc
        in
        box_custom_int state builder loc ~kind converted
      | `Float fv, Some (dw, kind) ->
        let ty = if dw = 32 then i32 else i64 in
        let iv =
          OpBuilder.create_op builder ~attrs:[] ~operands:[fv] ~results:[ty]
            ~regions:[] "llvm.fptosi" loc
          |> fun o -> Operation.get_result o 0
        in
        box_custom_int state builder loc ~kind iv
      | `Int (sw, v), None
        when Type.equal dst_ty (Ocaml_ops.float_type mlir_ctx) ->
        let v64 =
          if sw = 32
          then Llvm_ops.Sext_op.create_value builder ~arg:v ~result_type:i64 loc
          else v
        in
        OpBuilder.create_op builder ~attrs:[] ~operands:[v64] ~results:[f64]
          ~regions:[] "llvm.sitofp" loc
        |> fun o -> Operation.get_result o 0
      | `Int (sw, v), None ->
        let v64 =
          if sw = 32
          then Llvm_ops.Sext_op.create_value builder ~arg:v ~result_type:i64 loc
          else v
        in
        tag_i64 builder loc v64
      | `Float fv, None ->
        let iv =
          OpBuilder.create_op builder ~attrs:[] ~operands:[fv] ~results:[i64]
            ~regions:[] "llvm.fptosi" loc
          |> fun o -> Operation.get_result o 0
        in
        tag_i64 builder loc iv
    in
    Value_map.add dst_res res env
end

let patterns : (module PATTERN) list =
  [ (module Binop_op);
    (module Int_unop_op);
    (module Int_cast_op);
    (module Cmp_op);
    (module And_op);
    (module Or_op);
    (module Not_op);
    (module Neg_float_op);
    (module Abs_float_op) ]
