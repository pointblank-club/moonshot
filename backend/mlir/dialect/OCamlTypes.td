#ifndef OCAML_TYPES
#define OCAML_TYPES

include "mlir/IR/AttrTypeBase.td"
include "mlir/IR/OpBase.td"

include "OCamlDialect.td"

def BoxedTypeInterface : TypeInterface<"BoxedTypeInterface"> {
  let cppNamespace = "::ocaml";
  let methods =
      [InterfaceMethod<
           /*description=*/"Get the tag of the boxed type",
           /*retTy=*/"unsigned",
           /*methodName=*/"getTag",
           /*args=*/(ins),
           /*methodBody=*/"",
           /*defaultImplementation=*/"return 0;">];
}

def UnboxedTypeInterface : TypeInterface<"UnboxedTypeInterface"> {
  let cppNamespace = "::ocaml";
}

class BoxedType<string name, string typeMnemonic, int typeTag, list<Trait> traits = []>
    : TypeDef<OCaml_Dialect, name, !listconcat(traits, [BoxedTypeInterface])> {
  let mnemonic = typeMnemonic;
  let extraClassDeclaration = [{
    unsigned getTag() const { return }] # typeTag # [{; }
  }];
}

class UnboxedType<string name, string typeMnemonic, list<Trait> traits = []>
    : TypeDef<OCaml_Dialect, name, !listconcat(traits, [UnboxedTypeInterface])> {
  let mnemonic = typeMnemonic;
}

def ValueType : TypeDef<OCaml_Dialect, "Value"> {
  let mnemonic = "value";
  let summary = "Any OCaml value";
  let description = [{
    A uniform OCaml value: a tagged immediate or a pointer to a heap block,
    scanned by the GC like a boxed value. It is the type of type variables,
    abstract types, and of data whose shape is not tracked statically
    (tuples, variants, lists, options, boxed integers, exceptions).
    Conversions between `!ocaml.value` and the concrete OCaml types are
    explicit, through `ocaml.coerce`.
  }];
}

def BoxedIntType : TypeDef<OCaml_Dialect, "BoxedInt"> {
  let mnemonic = "boxed_int";
  let summary = "Generic OCaml boxed integer type parameterized by width and kind";
  let parameters = (ins
    "unsigned":$width,
    StringRefParameter<"">:$kind
  );
  let assemblyFormat = "`<` $width `,` $kind `>`";
}

def Ocaml_Type : Type<CPred<"::llvm::isa<::ocaml::BoxedTypeInterface, ::ocaml::UnboxedTypeInterface, ::ocaml::ValueType, ::ocaml::BoxedIntType>($_self)">, "OCaml type">;

def StringType : BoxedType<"String", "string", 252> {
  let summary = "OCaml string type";
}

def FloatType : BoxedType<"Float", "float", 253> {
  let summary = "OCaml float type";
}

def ArrayType : BoxedType<"Array", "array", 0> {
  let summary = "OCaml array type";
}

def FloatArrayType : BoxedType<"FloatArray", "float_array", 254> {
  let summary = "OCaml float array type";
}

def RecordType : BoxedType<"Record", "record", 0> {
  let summary = "OCaml boxed record type";
}

def ClosureType : BoxedType<"Closure", "closure", 247> {
  let summary = "OCaml closure (function value) type";
}

def IntType : UnboxedType<"Int", "int"> {
  let summary = "OCaml int type";
}

def BoolType : UnboxedType<"Bool", "bool"> {
  let summary = "OCaml bool type";
}

def UnitType : UnboxedType<"Unit", "unit"> {
  let summary = "OCaml unit type";
}

def Int64UType : UnboxedType<"Int64U", "int64_u"> {
  let summary = "Unboxed 64-bit integer type (int64#)";
}

def AnyIntType : AnyTypeOf<[IntType, BoxedIntType, Int64UType], "OCaml integer type">;
def AnyIntOrFloatType : AnyTypeOf<[AnyIntType, FloatType], "OCaml integer or float type">;

#endif // OCAML_TYPES
