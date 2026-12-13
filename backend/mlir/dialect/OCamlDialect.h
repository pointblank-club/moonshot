#ifndef OCAML_OCAMLDIALECT_H
#define OCAML_OCAMLDIALECT_H

#include "mlir/Bytecode/BytecodeOpInterface.h"
#include "mlir/IR/BuiltinAttributes.h"
#include "mlir/IR/OpDefinition.h"
#include "mlir/IR/SymbolTable.h"
#include "mlir/Interfaces/ControlFlowInterfaces.h"
#include "mlir/Interfaces/SideEffectInterfaces.h"

#include "OCamlDialect.h.inc"

#include "OCamlEnums.h.inc"

#include "OCamlTypeInterfaces.h.inc"

#define GET_TYPEDEF_CLASSES
#include "OCamlTypes.h.inc"

#define GET_OP_CLASSES
#include "OCamlOps.h.inc"

#endif // OCAML_OCAMLDIALECT_H
