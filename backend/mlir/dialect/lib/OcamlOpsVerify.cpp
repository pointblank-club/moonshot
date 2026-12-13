#include "OCamlDialect.h"
#include "mlir/IR/Builders.h"
#include "mlir/IR/OpImplementation.h"

using namespace mlir;

LogicalResult ocaml::IfThenElseOp::verify() {
  auto check_region = [&](Region &region, const char *name) -> LogicalResult {
    if (region.empty())
      return emitOpError(std::string(name) + " region cannot be empty");
    Block &block = region.front();
    if (block.empty())
      return emitOpError(std::string(name) +
                         " region entry block cannot be empty");
    auto yieldOp = dyn_cast<ocaml::YieldOp>(&block.back());
    if (!yieldOp)
      return emitOpError(std::string(name) +
                         " region terminator must be ocaml.yield");
    if (yieldOp.getValue().getType() != getResult().getType())
      return emitOpError(std::string(name) +
                         " region yield type must match the op result type");
    return success();
  };

  if (failed(check_region(getThenRegion(), "then")))
    return failure();
  if (failed(check_region(getElseRegion(), "else")))
    return failure();

  return success();
}

LogicalResult ocaml::ForOp::verify() {
  StringRef dir = getDirection();
  if (dir != "upto" && dir != "downto")
    return emitOpError("direction must be \"upto\" or \"downto\"");

  Region &body = getBodyRegion();
  if (body.empty())
    return emitOpError("body region cannot be empty");

  Block &block = body.front();
  if (block.getNumArguments() != 1)
    return emitOpError(
        "body region must have exactly one induction variable argument");

  if (!llvm::isa<ocaml::IntType>(block.getArgument(0).getType()))
    return emitOpError(
        "body region induction variable argument must have !ocaml.int type");

  return success();
}

LogicalResult ocaml::WhileOp::verify() {
  Region &cond = getCondRegion();
  if (cond.empty())
    return emitOpError("cond region cannot be empty");
  Block &condBlock = cond.front();
  if (condBlock.empty())
    return emitOpError("cond region entry block cannot be empty");
  auto yieldOp = dyn_cast<ocaml::YieldOp>(&condBlock.back());
  if (!yieldOp)
    return emitOpError("cond region terminator must be ocaml.yield");
  if (!llvm::isa<ocaml::BoolType>(yieldOp.getValue().getType()))
    return emitOpError("cond region yield value must have !ocaml.bool type");

  if (getBodyRegion().empty())
    return emitOpError("body region cannot be empty");

  return success();
}
