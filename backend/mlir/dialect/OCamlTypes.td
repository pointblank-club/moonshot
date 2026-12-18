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

def Ocaml_Type : Type<CPred<"::llvm::isa<::ocaml::BoxedTypeInterface, ::ocaml::UnboxedTypeInterface>($_self)">, "OCaml type">;

def StringType : BoxedType<"String", "string", 252> {
  let summary = "OCaml string type";
}

def FloatType : BoxedType<"Float", "float", 253> {
  let summary = "OCaml float type";
}

def Int32Type : BoxedType<"Int32", "int32", 255> {
  let summary = "OCaml int32 type";
}

def Int64Type : BoxedType<"Int64", "int64", 255> {
  let summary = "OCaml int64 type";
}

def NativeintType : BoxedType<"Nativeint", "nativeint", 255> {
  let summary = "OCaml nativeint type";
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

def IntType : UnboxedType<"Int", "int"> {
  let summary = "OCaml int type";
}

def CharType : UnboxedType<"Char", "char"> {
  let summary = "OCaml char type";
}

def BoolType : UnboxedType<"Bool", "bool"> {
  let summary = "OCaml bool type";
}

def UnitType : UnboxedType<"Unit", "unit"> {
  let summary = "OCaml unit type";
}

#endif // OCAML_TYPES
