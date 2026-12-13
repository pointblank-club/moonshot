#include "OCamlDialect.h"
#include "mlir/CAPI/IR.h"
#include "mlir/IR/Builders.h"
#include "mlir/IR/DialectImplementation.h"
#include "mlir/IR/OpImplementation.h"
#include "llvm/ADT/TypeSwitch.h"

#define CAML_NAME_SPACE
#include <caml/memory.h>
#include <caml/mlvalues.h>

using namespace mlir;

#include "OCamlDialect.cpp.inc"

#include "OCamlEnums.cpp.inc"

#include "OCamlTypeInterfaces.cpp.inc"

#define GET_TYPEDEF_CLASSES
#include "OCamlTypes.cpp.inc"

#define GET_OP_CLASSES
#include "OCamlOps.cpp.inc"

void ocaml::OCamlDialect::initialize() {
  addOperations<
#define GET_OP_LIST
#include "OCamlOps.cpp.inc"
      >();
  addTypes<
#define GET_TYPEDEF_LIST
#include "OCamlTypes.cpp.inc"
      >();
}

ParseResult ocaml::ConstantOp::parse(OpAsmParser &parser,
                                     OperationState &result) {
  Attribute valueAttr;
  Type type;
  if (parser.parseAttribute(valueAttr, "value", result.attributes) ||
      parser.parseColonType(type) || parser.addTypeToList(type, result.types))
    return failure();
  return success();
}

void ocaml::ConstantOp::print(OpAsmPrinter &p) {
  p << " ";
  if (auto intAttr = llvm::dyn_cast<IntegerAttr>(getValue())) {
    p << intAttr.getValue();
  } else {
    p << getValue();
  }
  p.printOptionalAttrDict((*this)->getAttrs(), {"value"});
  p << " : " << getType();
}

OpFoldResult ocaml::ConstantOp::fold(FoldAdaptor adaptor) { return getValue(); }

extern "C" CAMLprim value mlirContextRegisterOCamlDialect(value v_ctx_ptr) {
  CAMLparam1(v_ctx_ptr);
  MlirContext c_ctx = {(void *)Nativeint_val(v_ctx_ptr)};
  mlir::MLIRContext *context = unwrap(c_ctx);
  context->getOrLoadDialect<ocaml::OCamlDialect>();
  CAMLreturn(Val_unit);
}
