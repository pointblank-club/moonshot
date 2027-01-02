#ifndef OCAML_OPS
#define OCAML_OPS

include "mlir/IR/OpBase.td"
include "mlir/IR/EnumAttr.td"
include "mlir/IR/SymbolInterfaces.td"
include "mlir/Interfaces/SideEffectInterfaces.td"
include "mlir/Interfaces/ControlFlowInterfaces.td"

include "OCamlTypes.td"

class OCaml_Op<string mnemonic, list<Trait> traits = []>
    : Op<OCaml_Dialect, mnemonic, traits>;

def ModuleOp : OCaml_Op<"module", [
    NoRegionArguments,
    Symbol,
    SymbolTable,
    NoTerminator
]> {
  let summary = "The top-level OCaml module operation";
  let arguments = (ins OptionalAttr<SymbolNameAttr>:$sym_name);
  let regions = (region AnyRegion:$body);
  let assemblyFormat = "($sym_name^)? attr-dict-with-keyword $body";
}

def EntryOp : OCaml_Op<"entry", [
    NoRegionArguments,
    NoTerminator
]> {
  let summary = "The OCaml entry point operation";
  let regions = (region AnyRegion:$body);
  let assemblyFormat = "attr-dict-with-keyword $body";
}

def FunctionOp : OCaml_Op<"function", [
    Symbol,
    NoTerminator
]> {
  let summary = "An OCaml function definition";
  let arguments = (ins SymbolNameAttr:$sym_name,
                       StrAttr:$mangled_name,
                       TypeAttrOf<FunctionType>:$function_type);
  let regions = (region SizedRegion<1>:$body);
  let assemblyFormat =
      "$sym_name `(` $mangled_name `)` `:` $function_type "
      "attr-dict-with-keyword $body";
}

def ReturnOp : OCaml_Op<"return"> {
  let summary = "Returns a value from an OCaml function";
  let arguments = (ins Ocaml_Type:$value);
  let assemblyFormat = "$value attr-dict `:` type($value)";
}

def ExternOp : OCaml_Op<"extern", [
    Symbol
]> {
  let summary = "An OCaml external declaration";
  let arguments = (ins SymbolNameAttr:$sym_name,
                       TypeAttrOf<FunctionType>:$function_type,
                       StrAttr:$target);
  let assemblyFormat = "$sym_name attr-dict `:` $function_type";
}

def CmpPred : I64EnumAttr<"CmpPred", "OCaml comparison predicate", [
  I64EnumAttrCase<"Eq", 0, "eq">,
  I64EnumAttrCase<"Ne", 1, "ne">,
  I64EnumAttrCase<"Lt", 2, "lt">,
  I64EnumAttrCase<"Le", 3, "le">,
  I64EnumAttrCase<"Gt", 4, "gt">,
  I64EnumAttrCase<"Ge", 5, "ge">,
  I64EnumAttrCase<"Compare", 6, "compare">
]>;

def CmpOp : OCaml_Op<"cmp", [AllTypesMatch<["lhs", "rhs"]>]> {
  let summary = "Compare two OCaml values, yielding an OCaml bool (or tagged -1/0/1 for compare)";
  let arguments = (ins CmpPred:$predicate, Ocaml_Type:$lhs, Ocaml_Type:$rhs);
  let results = (outs BoolType:$result);
  let assemblyFormat =
      "$predicate $lhs `,` $rhs attr-dict `:` "
      "type($lhs) `->` type($result)";
}

def AndOp : OCaml_Op<"and", [AllTypesMatch<["lhs", "rhs", "result"]>]> {
  let summary = "Logical AND of two OCaml bools";
  let arguments = (ins BoolType:$lhs, BoolType:$rhs);
  let results = (outs BoolType:$result);
  let assemblyFormat = "$lhs `,` $rhs attr-dict `:` type($result)";
}

def OrOp : OCaml_Op<"or", [AllTypesMatch<["lhs", "rhs", "result"]>]> {
  let summary = "Logical OR of two OCaml bools";
  let arguments = (ins BoolType:$lhs, BoolType:$rhs);
  let results = (outs BoolType:$result);
  let assemblyFormat = "$lhs `,` $rhs attr-dict `:` type($result)";
}

def NotOp : OCaml_Op<"not", [AllTypesMatch<["value", "result"]>]> {
  let summary = "Logical NOT of an OCaml bool";
  let arguments = (ins BoolType:$value);
  let results = (outs BoolType:$result);
  let assemblyFormat = "$value attr-dict `:` type($result)";
}

def NegFloatOp : OCaml_Op<"negfloat"> {
  let summary = "Negates an OCaml float";
  let arguments = (ins FloatType:$value);
  let results = (outs FloatType:$result);
  let assemblyFormat = "$value attr-dict `:` type($value) `->` type($result)";
}

def AbsFloatOp : OCaml_Op<"absfloat"> {
  let summary = "Absolute value of an OCaml float";
  let arguments = (ins FloatType:$value);
  let results = (outs FloatType:$result);
  let assemblyFormat = "$value attr-dict `:` type($value) `->` type($result)";
}


def ExternCallOp : OCaml_Op<"extern_call"> {
  let summary = "A call to an OCaml external";
  let arguments = (ins SymbolRefAttr:$callee,
                       Variadic<Ocaml_Type>:$args,
                       OptionalAttr<I64Attr>:$noalloc,
                       OptionalAttr<I64Attr>:$unboxed_float);
  let results = (outs Ocaml_Type:$result);
  let assemblyFormat =
      "$callee `(` $args `)` attr-dict `:` functional-type($args, results)";
}

def CallOp : OCaml_Op<"call"> {
  let summary = "A call to an OCaml function";
  let arguments = (ins OptionalAttr<StrAttr>:$module_name,
                       StrAttr:$function_name,
                       StrAttr:$mangled_name,
                       Variadic<AnyType>:$args);
  let results = (outs AnyType:$result);
  let assemblyFormat =
      "(`[` $module_name^ `]`)? $function_name `(` $mangled_name `)` `(` $args `)` attr-dict `:` functional-type($args, results)";
}

def ClosuresOp : OCaml_Op<"closures"> {
  let summary = "Allocates a set of closures sharing one environment";
  let description = [{
    Allocates one heap block with `Closure_tag` holding a slot per function
    of `functions` (mangled names of `ocaml.function`s whose last parameter
    is the closure), followed by the captured `env` values. The layout is the
    native one: a slot is `code, closinfo` for arity 1 and
    `caml_curryN, closinfo, code` otherwise, slots after the first are
    preceded by an `Infix_tag` header. Each result points at its slot.
  }];
  let arguments = (ins StrArrayAttr:$functions,
                       Variadic<Ocaml_Type>:$env);
  let results = (outs Variadic<ClosureType>:$closures);
  let assemblyFormat =
      "$functions `(` $env `)` attr-dict `:` functional-type($env, results)";
}

def StaticClosureOp : OCaml_Op<"static_closure"> {
  let summary = "A statically allocated closure for a closed function";
  let description = [{
    Emits the closure of `function` (the mangled name of an `ocaml.function`
    that takes no closure parameter) as static data labelled `symbol`.
  }];
  let arguments = (ins StrAttr:$symbol, StrAttr:$function);
  let assemblyFormat = "$symbol `=` $function attr-dict";
}

def ClosureSymbolOp : OCaml_Op<"closure_symbol", [Pure]> {
  let summary = "The address of a statically allocated closure";
  let arguments = (ins StrAttr:$symbol);
  let results = (outs ClosureType:$result);
  let assemblyFormat = "$symbol attr-dict `:` type($result)";
}

def ClosureFieldOp : OCaml_Op<"closure_field", [Pure]> {
  let summary = "Reads a captured value, by word index from the closure slot";
  let arguments = (ins ClosureType:$closure, I64Attr:$index);
  let results = (outs Ocaml_Type:$result);
  let assemblyFormat =
      "$closure `[` $index `]` attr-dict `:` type($closure) `->` "
      "type($result)";
}

def ClosureOffsetOp : OCaml_Op<"closure_offset", [Pure]> {
  let summary = "Moves from one closure slot to a sibling slot, in words";
  let arguments = (ins ClosureType:$closure, I64Attr:$offset);
  let results = (outs ClosureType:$result);
  let assemblyFormat =
      "$closure `[` $offset `]` attr-dict `:` type($closure) `->` "
      "type($result)";
}

def ApplyOp : OCaml_Op<"apply"> {
  let summary = "Applies a closure of unknown arity to arguments";
  let description = [{
    Generic application with native semantics: partial application and
    over-application are resolved at run time by `caml_applyN`.
  }];
  let arguments = (ins ClosureType:$callee, Variadic<Ocaml_Type>:$args);
  let results = (outs Ocaml_Type:$result);
  let assemblyFormat =
      "$callee `(` $args `)` attr-dict `:` type($callee) `,` "
      "functional-type($args, results)";
}

def BinOpKind : I64EnumAttr<"BinOpKind", "OCaml binary operator", [
  I64EnumAttrCase<"Add", 0, "+">,
  I64EnumAttrCase<"Sub", 1, "-">,
  I64EnumAttrCase<"Mul", 2, "*">,
  I64EnumAttrCase<"Div", 3, "/">,
  I64EnumAttrCase<"Land", 4, "land">,
  I64EnumAttrCase<"Lor", 5, "lor">,
  I64EnumAttrCase<"Lxor", 6, "lxor">,
  I64EnumAttrCase<"Lsl", 7, "lsl">,
  I64EnumAttrCase<"Lsr", 8, "lsr">,
  I64EnumAttrCase<"Asr", 9, "asr">,
  I64EnumAttrCase<"Mod", 10, "mod">
]>;

def BinOp : OCaml_Op<"binop"> {
  let summary = "An OCaml binary operation";
  let arguments = (ins BinOpKind:$op_name, Ocaml_Type:$lhs, Ocaml_Type:$rhs);
  let results = (outs Ocaml_Type:$result);
  let assemblyFormat =
      "$op_name $lhs `,` $rhs attr-dict `:` "
      "type($lhs) `,` type($rhs) `->` type($result)";
}

def IntUnOpKind : I64EnumAttr<"IntUnOpKind", "OCaml integer unary operator", [
  I64EnumAttrCase<"Neg", 0, "neg">,
  I64EnumAttrCase<"Bswap", 1, "bswap">
]>;

def IntUnOp : OCaml_Op<"int_unop", [Pure]> {
  let summary = "A unary operation on an OCaml integer type";
  let arguments = (ins IntUnOpKind:$op_name, AnyIntType:$operand);
  let results = (outs AnyIntType:$result);
  let assemblyFormat =
      "$op_name $operand attr-dict `:` type($operand) `->` type($result)";
}

def IntCastOp : OCaml_Op<"int_cast", [Pure]> {
  let summary = "Converts between OCaml integer types (and float)";
  let arguments = (ins AnyIntOrFloatType:$value);
  let results = (outs AnyIntOrFloatType:$result);
  let assemblyFormat =
      "$value attr-dict `:` type($value) `->` type($result)";
}

def ConstantOp : OCaml_Op<"constant", [ConstantLike, Pure]> {
  let summary = "An OCaml constant definition";
  let arguments = (ins AnyAttr:$value);
  let results = (outs Ocaml_Type:$result);
  let hasCustomAssemblyFormat = 1;
  let hasFolder = 1;
}

def AllocArrayOp : OCaml_Op<"alloc_array"> {
  let summary = "Allocates an OCaml array block on the heap with initial values";
  let arguments = (ins Variadic<Ocaml_Type>:$elements);
  let results = (outs ArrayType:$result);
  let assemblyFormat =
      "`(` $elements `)` attr-dict `:` functional-type($elements, results)";
}

def ArrayGetOp : OCaml_Op<"array_get"> {
  let summary = "Gets an element from an OCaml array";
  let arguments = (ins ArrayType:$array, IntType:$index);
  let results = (outs Ocaml_Type:$result);
  let assemblyFormat =
      "$array `[` $index `]` attr-dict `:` type($array) `,` type($index) `->` type($result)";
}

def ArraySetOp : OCaml_Op<"array_set"> {
  let summary = "Sets an element in an OCaml array";
  let arguments = (ins ArrayType:$array, IntType:$index, Ocaml_Type:$value);
  let results = (outs UnitType:$result);
  let assemblyFormat =
      "$array `[` $index `]` `=` $value attr-dict `:` type($array) `,` type($index) `,` type($value) `->` type($result)";
}

def ArrayLenOp : OCaml_Op<"array_length"> {
  let summary = "Gets the length of an OCaml array as a tagged int";
  let arguments = (ins ArrayType:$array);
  let results = (outs IntType:$result);
  let assemblyFormat =
      "$array attr-dict `:` type($array) `->` type($result)";
}

def AllocFloatArrayOp : OCaml_Op<"alloc_float_array"> {
  let summary = "Allocates an OCaml float array block on the heap with initial values";
  let arguments = (ins Variadic<FloatType>:$elements);
  let results = (outs FloatArrayType:$result);
  let assemblyFormat =
      "`(` $elements `)` attr-dict `:` functional-type($elements, results)";
}

def FloatArrayGetOp : OCaml_Op<"float_array_get"> {
  let summary = "Gets an element from an OCaml float array";
  let arguments = (ins FloatArrayType:$array, IntType:$index);
  let results = (outs FloatType:$result);
  let assemblyFormat =
      "$array `[` $index `]` attr-dict `:` type($array) `,` type($index) `->` type($result)";
}

def FloatArraySetOp : OCaml_Op<"float_array_set"> {
  let summary = "Sets an element in an OCaml float array";
  let arguments = (ins FloatArrayType:$array, IntType:$index, FloatType:$value);
  let results = (outs UnitType:$result);
  let assemblyFormat =
      "$array `[` $index `]` `=` $value attr-dict `:` type($array) `,` type($index) `,` type($value) `->` type($result)";
}

def FloatArrayLenOp : OCaml_Op<"float_array_length"> {
  let summary = "Gets the length of an OCaml float array as a tagged int";
  let arguments = (ins FloatArrayType:$array);
  let results = (outs IntType:$result);
  let assemblyFormat =
      "$array attr-dict `:` type($array) `->` type($result)";
}

def BytesGetOp : OCaml_Op<"bytes_get"> {
  let summary = "Gets an unsigned byte from an OCaml string or bytes block";
  let arguments = (ins Ocaml_Type:$bytes, IntType:$index);
  let results = (outs IntType:$result);
  let assemblyFormat =
      "$bytes `[` $index `]` attr-dict `:` type($bytes) `,` type($index) `->` type($result)";
}

def BytesSetOp : OCaml_Op<"bytes_set"> {
  let summary = "Sets a byte in an OCaml bytes block";
  let arguments = (ins Ocaml_Type:$bytes, IntType:$index, IntType:$value);
  let results = (outs UnitType:$result);
  let assemblyFormat =
      "$bytes `[` $index `]` `=` $value attr-dict `:` type($bytes) `,` type($index) `,` type($value) `->` type($result)";
}

def BytesLenOp : OCaml_Op<"bytes_length"> {
  let summary = "Gets the length of an OCaml string or bytes block as a tagged int";
  let arguments = (ins Ocaml_Type:$bytes);
  let results = (outs IntType:$result);
  let assemblyFormat =
      "$bytes attr-dict `:` type($bytes) `->` type($result)";
}

def YieldOp : OCaml_Op<"yield", [Terminator, ReturnLike]> {
  let summary = "Yield a value from an if-then-else branch region";
  let arguments = (ins AnyType:$value);
  let assemblyFormat = "$value attr-dict `:` type($value)";
}

def IfThenElseOp : OCaml_Op<"if_then_else", [NoTerminator]> {
  let summary = "An OCaml if-then-else expression";
  let description = [{
    Evaluates `cond` (a tagged OCaml bool: false=1, true=3).
    Executes the then-region if true, else-region otherwise.
    Both regions must be single-block and end with ocaml.yield.
    Yields the result of whichever region ran.
  }];
  let arguments = (ins BoolType:$cond);
  let results = (outs AnyType:$result);
  let regions = (region SizedRegion<1>:$then_region,
                        SizedRegion<1>:$else_region);
  let assemblyFormat =
      "$cond attr-dict `:` type($cond) `->` type($result) `then` $then_region `else` $else_region";
  let hasVerifier = 1;
}

def AllocRecordOp : OCaml_Op<"alloc_record"> {
  let summary = "Allocates an OCaml boxed record block on the heap";
  let arguments = (ins Variadic<Ocaml_Type>:$fields);
  let results = (outs RecordType:$result);
  let assemblyFormat =
      "`(` $fields `)` attr-dict `:` functional-type($fields, results)";
}

def RecordGetOp : OCaml_Op<"record_get"> {
  let summary = "Gets a field from an OCaml boxed record";
  let arguments = (ins RecordType:$record, I64Attr:$index);
  let results = (outs Ocaml_Type:$result);
  let assemblyFormat =
      "$record `[` $index `]` attr-dict `:` type($record) `->` type($result)";
}

def RecordSetOp : OCaml_Op<"record_set"> {
  let summary = "Sets a mutable field in an OCaml boxed record";
  let arguments = (ins RecordType:$record, I64Attr:$index, Ocaml_Type:$value);
  let results = (outs UnitType:$result);
  let assemblyFormat =
      "$record `[` $index `]` `=` $value attr-dict `:` type($record) `,` type($value) `->` type($result)";
}

def ForOp : OCaml_Op<"for", [NoTerminator]> {
  let summary = "An OCaml for-loop expression";
  let description = [{
    Executes `body_region` for each tagged int `i` from `lower` to `upper`
    inclusive, incrementing (`direction = "upto"`) or decrementing
    (`direction = "downto"`). The body region takes a single `!ocaml.int`
    block argument for the loop index. Evaluates to `!ocaml.unit`.
  }];
  let arguments = (ins IntType:$lower, IntType:$upper, StrAttr:$direction);
  let results = (outs UnitType:$result);
  let regions = (region SizedRegion<1>:$body_region);
  let assemblyFormat =
      "$lower `to` $upper `dir` $direction attr-dict `:` "
      "type($lower) `,` type($upper) `->` type($result) $body_region";
  let hasVerifier = 1;
}

def WhileOp : OCaml_Op<"while", [NoTerminator]> {
  let summary = "An OCaml while-loop expression";
  let description = [{
    Evaluates `cond_region` (single-block, terminated by `ocaml.yield` of
    type `!ocaml.bool`). While the yielded condition is true (`3 : i64`),
    executes `body_region` and loops back to `cond_region`. Evaluates to
    `!ocaml.unit`.
  }];
  let results = (outs UnitType:$result);
  let regions = (region SizedRegion<1>:$cond_region,
                        SizedRegion<1>:$body_region);
  let assemblyFormat =
      "attr-dict `:` type($result) `cond` $cond_region `do` $body_region";
  let hasVerifier = 1;
}

def ModuleBlockOp : OCaml_Op<"module_block"> {
  let summary = "Defines the static module block of the compilation unit";
  let description = [{
    Defines `symbol` as a statically allocated block of `fields` fields,
    holding the unit's runtime components at the positions native ocamlopt
    gives them, and `private_symbol` as a block of `private_fields` fields
    for the structure-level values that are not exported. Both blocks start
    out filled with `()` and are registered as GC roots of the unit.
  }];
  let arguments = (ins StrAttr:$symbol, I64Attr:$fields,
                       StrAttr:$private_symbol, I64Attr:$private_fields);
  let assemblyFormat =
      "$symbol `(` $fields `)` `,` $private_symbol `(` $private_fields `)` "
      "attr-dict";
}

def GlobalOp : OCaml_Op<"global", [Pure]> {
  let summary = "A statically allocated OCaml value, referenced by symbol";
  let arguments = (ins StrAttr:$symbol);
  let results = (outs ValueType:$result);
  let assemblyFormat = "$symbol attr-dict `:` type($result)";
}

def EmptyBlockOp : OCaml_Op<"empty_block", [Pure]> {
  let summary = "The statically allocated block of size zero";
  let description = [{
    Blocks of size zero, such as empty arrays and modules without runtime
    components, cannot be allocated dynamically: like native code, the unit
    shares one static block of tag 0.
  }];
  let results = (outs ValueType:$result);
  let assemblyFormat = "attr-dict `:` type($result)";
}

def AllocBlockOp : OCaml_Op<"alloc_block"> {
  let summary = "Allocates an OCaml block with the given tag and fields";
  let arguments = (ins I64Attr:$tag, Variadic<Ocaml_Type>:$fields);
  let results = (outs ValueType:$result);
  let assemblyFormat =
      "$tag `(` $fields `)` attr-dict `:` functional-type($fields, results)";
}

def BlockGetOp : OCaml_Op<"block_get"> {
  let summary = "Reads a field of an OCaml block";
  let arguments = (ins Ocaml_Type:$block, I64Attr:$index);
  let results = (outs Ocaml_Type:$result);
  let assemblyFormat =
      "$block `[` $index `]` attr-dict `:` type($block) `->` type($result)";
}

def BlockSetOp : OCaml_Op<"block_set"> {
  let summary = "Writes a field of an OCaml block";
  let description = [{
    Stores `value` into field `index` of `block` through the runtime's write
    barrier: `caml_initialize` when `initialize` is set (first write of a
    field that holds no value yet), `caml_modify` otherwise.
  }];
  let arguments = (ins Ocaml_Type:$block, I64Attr:$index, Ocaml_Type:$value,
                       UnitAttr:$initialize);
  let results = (outs UnitType:$result);
  let assemblyFormat =
      "$block `[` $index `]` `=` $value attr-dict `:` type($block) `,` "
      "type($value) `->` type($result)";
}

def IsIntOp : OCaml_Op<"is_int", [Pure]> {
  let summary = "Tests whether an OCaml value is an immediate";
  let arguments = (ins ValueType:$value);
  let results = (outs BoolType:$result);
  let assemblyFormat = "$value attr-dict `:` type($value) `->` type($result)";
}

def GetTagOp : OCaml_Op<"get_tag"> {
  let summary = "Reads the tag of an OCaml block as a tagged int";
  let arguments = (ins ValueType:$value);
  let results = (outs IntType:$result);
  let assemblyFormat = "$value attr-dict `:` type($value) `->` type($result)";
}

def CoerceOp : OCaml_Op<"coerce", [Pure]> {
  let summary = "Reinterprets an OCaml value at another OCaml type";
  let description = [{
    Changes the static type of a value without changing its machine
    representation, e.g. between `!ocaml.value` and a concrete type.
  }];
  let arguments = (ins Ocaml_Type:$value);
  let results = (outs Ocaml_Type:$result);
  let assemblyFormat = "$value attr-dict `:` type($value) `->` type($result)";
}
def TryOp : OCaml_Op<"try", [NoTerminator]> {
  let summary = "An OCaml try-with expression";
  let description = [{
    Runs `body_region`; if it raises, runs `handler_region` with the
    exception value (an `!ocaml.value`) as its single block argument. Both
    regions are single-block and end with ocaml.yield.
  }];
  let results = (outs AnyType:$result);
  let regions = (region SizedRegion<1>:$body_region,
                        SizedRegion<1>:$handler_region);
  let assemblyFormat =
      "attr-dict `:` type($result) $body_region `with` $handler_region";
}

def RaiseOp : OCaml_Op<"raise"> {
  let summary = "Raises an exception; the result is never produced";
  let description = [{
    `kind` is `regular` (records a fresh backtrace), `reraise` (extends the
    current one) or `notrace`.
  }];
  let arguments = (ins ValueType:$exn, StrAttr:$kind);
  let results = (outs AnyType:$result);
  let assemblyFormat =
      "$kind $exn attr-dict `:` type($exn) `->` type($result)";
}

def BoxInt64Op : OCaml_Op<"box_int64"> {
  let summary = "Boxes an unboxed int64# into a custom int64 block";
  let arguments = (ins Int64UType:$value);
  let results = (outs ValueType:$result);
  let assemblyFormat = "$value attr-dict `:` type($value) `->` type($result)";
}

def UnboxInt64Op : OCaml_Op<"unbox_int64", [Pure]> {
  let summary = "Unboxes a boxed int64 custom block to int64#";
  let arguments = (ins ValueType:$value);
  let results = (outs Int64UType:$result);
  let assemblyFormat = "$value attr-dict `:` type($value) `->` type($result)";
}

def GetIdxInt64Op : OCaml_Op<"get_idx_int64"> {
  let summary = "Reads an unboxed int64# at a byte offset from a block";
  let arguments = (ins ValueType:$base, Int64UType:$offset);
  let results = (outs Int64UType:$result);
  let assemblyFormat =
      "$base `[` $offset `]` attr-dict `:` type($base) `,` type($offset) `->` type($result)";
}

def SetIdxInt64Op : OCaml_Op<"set_idx_int64"> {
  let summary = "Writes an unboxed int64# at a byte offset into a block";
  let arguments = (ins ValueType:$base, Int64UType:$offset, Int64UType:$value);
  let results = (outs UnitType:$result);
  let assemblyFormat =
      "$base `[` $offset `]` `=` $value attr-dict `:` type($base) `,` type($offset) `,` type($value) `->` type($result)";
}

def CpuRelaxOp : OCaml_Op<"cpu_relax"> {
  let summary = "Emits a CPU spin-wait hint (pause on x86-64, yield on arm64)";
  let results = (outs UnitType:$result);
  let assemblyFormat = "attr-dict `:` type($result)";
}

def DomainIndexOp : OCaml_Op<"domain_index"> {
  let summary = "Reads the current domain index as an untagged integer";
  let results = (outs Int64UType:$result);
  let assemblyFormat = "attr-dict `:` type($result)";
}

def TagIntOp : OCaml_Op<"tag_int", [Pure]> {
  let summary = "Tags an untagged integer into an OCaml int";
  let arguments = (ins Int64UType:$value);
  let results = (outs IntType:$result);
  let assemblyFormat = "$value attr-dict `:` type($value) `->` type($result)";
}
#endif // OCAML_OPS
