#include "OCaml/OCamlDialect.h"

#include <memory>

#include "mlir/Dialect/Func/IR/FuncOps.h"
#include "mlir/Dialect/LLVMIR/LLVMDialect.h"
#include "mlir/IR/BuiltinTypes.h"
#include "mlir/Transforms/DialectConversion.h"

#include "llvm/ADT/SmallVector.h"

using namespace mlir;

namespace {

/// Assures the presence of an LLVM function declaration in the parent module.
LLVM::LLVMFuncOp ensureFunction(OpBuilder &builder, Location loc,
                                StringRef name, LLVM::LLVMFunctionType type) {
  Block *moduleBlock = nullptr;
  Operation *parent =
      builder.getBlock() ? builder.getBlock()->getParentOp() : nullptr;
  while (parent) {
    if (auto mod = dyn_cast<ocaml::ModuleOp>(parent)) {
      moduleBlock = &mod.getBody().front();
      break;
    }
    if (auto mod = dyn_cast<ModuleOp>(parent)) {
      moduleBlock = mod.getBody();
      break;
    }
    parent = parent->getParentOp();
  }

  if (moduleBlock) {
    for (Operation &op : *moduleBlock) {
      if (auto func = dyn_cast<LLVM::LLVMFuncOp>(op)) {
        if (func.getName() == name) {
          return func;
        }
      }
    }
    OpBuilder::InsertionGuard guard(builder);
    builder.setInsertionPointToStart(moduleBlock);
    return LLVM::LLVMFuncOp::create(builder, loc, name, type,
                                    LLVM::Linkage::External);
  }

  return LLVM::LLVMFuncOp::create(builder, loc, name, type,
                                  LLVM::Linkage::External);
}

/// Dereferences the pointer value if it is boxed, otherwise returns it.
Value getValue(ConversionPatternRewriter &rewriter, Location loc, Value val) {
  if (llvm::isa<LLVM::LLVMPointerType>(val.getType())) {
    return LLVM::LoadOp::create(rewriter, loc, rewriter.getF64Type(), val);
  }
  return val;
}

struct EntryOpLowering : public OpConversionPattern<ocaml::EntryOp> {
  using OpConversionPattern<ocaml::EntryOp>::OpConversionPattern;

  EntryOpLowering(const TypeConverter &typeConverter, MLIRContext *context,
                  std::shared_ptr<ocaml::LoweringState> state)
      : OpConversionPattern<ocaml::EntryOp>(typeConverter, context),
        state(std::move(state)) {}

  LogicalResult
  matchAndRewrite(ocaml::EntryOp op, OpAdaptor,
                  ConversionPatternRewriter &rewriter) const override {
    std::string sym_name_str = state->moduleName;
    if (auto parent_module = op->getParentOfType<ocaml::ModuleOp>()) {
      if (auto symName = parent_module.getSymName()) {
        sym_name_str = symName->str();
      }
      rewriter.setInsertionPoint(parent_module);
    } else {
      rewriter.setInsertionPoint(op);
    }
    std::string entry_name = "caml" + sym_name_str + "__entry";

    Location loc = op.getLoc();
    auto i64Type = rewriter.getI64Type();
    auto funcType = LLVM::LLVMFunctionType::get(i64Type, {}, false);
    auto entryFunc = LLVM::LLVMFuncOp::create(
        rewriter, loc, entry_name, funcType, LLVM::Linkage::External);

    // Inline the entire multi-block region of ocaml.entry into entryFunc
    rewriter.inlineRegionBefore(op.getBody(), entryFunc.getBody(),
                                entryFunc.end());

    // Append LLVM return to the last block of the function body
    Block *lastBlock = &entryFunc.getBody().back();
    rewriter.setInsertionPointToEnd(lastBlock);
    Value unit = LLVM::ConstantOp::create(rewriter, loc, i64Type, 1);
    LLVM::ReturnOp::create(rewriter, loc, unit);

    rewriter.eraseOp(op);
    return success();
  }

private:
  std::shared_ptr<ocaml::LoweringState> state;
};

// Lowers `ocaml.if_then_else`.
struct IfThenElseOpLowering : public OpConversionPattern<ocaml::IfThenElseOp> {
  IfThenElseOpLowering(const TypeConverter &typeConverter, MLIRContext *context,
                       std::shared_ptr<ocaml::LoweringState> = nullptr)
      : OpConversionPattern<ocaml::IfThenElseOp>(typeConverter, context) {}

  LogicalResult
  matchAndRewrite(ocaml::IfThenElseOp op, OpAdaptor adaptor,
                  ConversionPatternRewriter &rewriter) const override {
    Location loc = op.getLoc();
    auto i64Type = rewriter.getI64Type();

    // Convert the result type (i64 for ints/bools, ptr for floats).
    Type convertedResultType =
        getTypeConverter()->convertType(op.getResult().getType());
    if (!convertedResultType)
      return rewriter.notifyMatchFailure(op, "failed to convert result type");

    Value cond = adaptor.getCond();
    auto trueConst = LLVM::ConstantOp::create(rewriter, loc, i64Type, 3LL);
    Value llvmCond = LLVM::ICmpOp::create(
        rewriter, loc, LLVM::ICmpPredicate::eq, cond, trueConst.getResult());

    // Split the current block at the op to get the merge block.
    // All ops after the if_then_else go into mergeBlock.
    Block *currentBlock = op->getBlock();
    Block *mergeBlock = rewriter.splitBlock(currentBlock, op->getIterator());
    mergeBlock->addArgument(convertedResultType, loc);

    // Create placeholder then/else blocks before mergeBlock.
    Block *thenBlock = rewriter.createBlock(mergeBlock->getParent(),
                                            Region::iterator(mergeBlock));
    Block *elseBlock = rewriter.createBlock(mergeBlock->getParent(),
                                            Region::iterator(mergeBlock));

    // Emit cond_br at end of the original block.
    rewriter.setInsertionPointToEnd(currentBlock);
    LLVM::CondBrOp::create(rewriter, loc, llvmCond, thenBlock, ValueRange{},
                           elseBlock, ValueRange{});

    // Process then-region:
    // 1. Extract yield value (dyn_cast fail gracefully, not abort).
    // 2. mergeBlocks moves region ops into parent region.
    // 3. Only then emit llvm.br, now in parent region, valid target.
    Block *thenRegionBlock = &op.getThenRegion().front();
    if (thenRegionBlock->empty())
      return rewriter.notifyMatchFailure(op, "then region is empty");
    auto thenYield = dyn_cast<ocaml::YieldOp>(&thenRegionBlock->back());
    if (!thenYield)
      return rewriter.notifyMatchFailure(
          op, "then region terminator is not ocaml.yield");
    Value thenVal = rewriter.getRemappedValue(thenYield.getValue());
    rewriter.eraseOp(thenYield);
    rewriter.mergeBlocks(thenRegionBlock, thenBlock, {});
    rewriter.setInsertionPointToEnd(thenBlock);
    LLVM::BrOp::create(rewriter, loc, ValueRange{thenVal}, mergeBlock);

    // Process else-region: same pattern.
    Block *elseRegionBlock = &op.getElseRegion().front();
    if (elseRegionBlock->empty())
      return rewriter.notifyMatchFailure(op, "else region is empty");
    auto elseYield = dyn_cast<ocaml::YieldOp>(&elseRegionBlock->back());
    if (!elseYield)
      return rewriter.notifyMatchFailure(
          op, "else region terminator is not ocaml.yield");
    Value elseVal = rewriter.getRemappedValue(elseYield.getValue());
    rewriter.eraseOp(elseYield);
    rewriter.mergeBlocks(elseRegionBlock, elseBlock, {});
    rewriter.setInsertionPointToEnd(elseBlock);
    LLVM::BrOp::create(rewriter, loc, ValueRange{elseVal}, mergeBlock);

    // Replace the op result with the merge block argument.
    rewriter.replaceOp(op, mergeBlock->getArgument(0));
    return success();
  }
};

// Lowers `ocaml.for`.
struct ForOpLowering : public OpConversionPattern<ocaml::ForOp> {
  ForOpLowering(const TypeConverter &typeConverter, MLIRContext *context,
                std::shared_ptr<ocaml::LoweringState> = nullptr)
      : OpConversionPattern<ocaml::ForOp>(typeConverter, context) {}

  LogicalResult
  matchAndRewrite(ocaml::ForOp op, OpAdaptor adaptor,
                  ConversionPatternRewriter &rewriter) const override {
    Location loc = op.getLoc();
    auto i64Type = rewriter.getI64Type();

    Value lower = adaptor.getLower();
    Value upper = adaptor.getUpper();
    bool isUpto = op.getDirection() == "upto";

    Block *currentBlock = op->getBlock();
    Block *exitBlock = rewriter.splitBlock(currentBlock, op->getIterator());

    Block *bodyBlock = rewriter.createBlock(exitBlock->getParent(),
                                            Region::iterator(exitBlock));
    bodyBlock->addArgument(i64Type, loc);
    Block *stepBlock = rewriter.createBlock(exitBlock->getParent(),
                                            Region::iterator(exitBlock));

    rewriter.setInsertionPointToEnd(currentBlock);
    auto enterPred =
        isUpto ? LLVM::ICmpPredicate::sle : LLVM::ICmpPredicate::sge;
    Value enterCond =
        LLVM::ICmpOp::create(rewriter, loc, enterPred, lower, upper);
    LLVM::CondBrOp::create(rewriter, loc, enterCond, bodyBlock,
                           ValueRange{lower}, exitBlock, ValueRange{});

    Block *bodyRegionBlock = &op.getBodyRegion().front();
    Value iv = bodyBlock->getArgument(0);
    rewriter.mergeBlocks(bodyRegionBlock, bodyBlock, ValueRange{iv});

    rewriter.setInsertionPointToEnd(bodyBlock);
    Value doneCond =
        LLVM::ICmpOp::create(rewriter, loc, LLVM::ICmpPredicate::eq, iv, upper);
    LLVM::CondBrOp::create(rewriter, loc, doneCond, exitBlock, ValueRange{},
                           stepBlock, ValueRange{});

    rewriter.setInsertionPointToEnd(stepBlock);
    auto two = LLVM::ConstantOp::create(rewriter, loc, i64Type, 2LL);
    Value nextIv = isUpto ? Value(LLVM::AddOp::create(rewriter, loc, i64Type,
                                                      iv, two.getResult()))
                          : Value(LLVM::SubOp::create(rewriter, loc, i64Type,
                                                      iv, two.getResult()));
    LLVM::BrOp::create(rewriter, loc, ValueRange{nextIv}, bodyBlock);

    rewriter.setInsertionPointToStart(exitBlock);
    auto unitVal = LLVM::ConstantOp::create(rewriter, loc, i64Type, 1LL);
    rewriter.replaceOp(op, unitVal.getResult());
    return success();
  }
};

struct ExternCallOpLowering : public OpConversionPattern<ocaml::ExternCallOp> {
  using OpConversionPattern<ocaml::ExternCallOp>::OpConversionPattern;

  ExternCallOpLowering(const TypeConverter &typeConverter, MLIRContext *context,
                       std::shared_ptr<ocaml::LoweringState> state)
      : OpConversionPattern<ocaml::ExternCallOp>(typeConverter, context),
        state(std::move(state)) {}

  LogicalResult
  matchAndRewrite(ocaml::ExternCallOp op, OpAdaptor adaptor,
                  ConversionPatternRewriter &rewriter) const override {
    StringRef callee = op.getCallee().getRootReference();
    auto targetIt = state->externTargets.find(callee);
    if (targetIt == state->externTargets.end()) {
      return rewriter.notifyMatchFailure(op, "extern target not found");
    }
    std::string target = targetIt->second;

    SmallVector<Value> args(adaptor.getArgs().begin(), adaptor.getArgs().end());

    auto i64Type = rewriter.getI64Type();
    auto typeIt = state->externTypes.find(callee);
    if (typeIt != state->externTypes.end()) {
      Type t = typeIt->second.getValue();
      if (mlir::isa<FunctionType>(t)) {
        auto funcType = mlir::cast<FunctionType>(t);
        size_t n = std::min<size_t>(args.size(), funcType.getNumInputs());
        OpBuilder::InsertionGuard argGuard(rewriter);
        rewriter.setInsertionPoint(op);
        for (size_t i = 0; i < n; ++i) {
          Type expected = funcType.getInput(i);
          if (expected.isInteger(64)) {
            auto oneConst =
                LLVM::ConstantOp::create(rewriter, op.getLoc(), i64Type, 1ULL);
            auto untag = LLVM::AShrOp::create(rewriter, op.getLoc(), i64Type,
                                              args[i], oneConst.getResult());
            args[i] = untag.getResult();
          }
        }
      }
    }

    SmallVector<Type> argTypes;
    argTypes.reserve(args.size());
    for (Value arg : args) {
      argTypes.push_back(arg.getType());
    }
    Type resultType = getTypeConverter()->convertType(op.getType());
    auto targetType = LLVM::LLVMFunctionType::get(resultType, argTypes, false);
    OpBuilder::InsertionGuard guard(rewriter);
    if (auto parent_module = op->getParentOfType<ocaml::ModuleOp>()) {
      rewriter.setInsertionPoint(parent_module);
    } else {
      auto stdModule = op->getParentOfType<ModuleOp>();
      if (stdModule) {
        rewriter.setInsertionPointToStart(stdModule.getBody());
      } else {
        rewriter.setInsertionPoint(op);
      }
    }
    auto targetFunc = ensureFunction(rewriter, op.getLoc(), target, targetType);

    rewriter.setInsertionPoint(op);
    Location loc = op.getLoc();

    auto ptrType = LLVM::LLVMPointerType::get(rewriter.getContext());

    // Ensure caml_state is declared as external thread-local global ptr
    LLVM::GlobalOp camlStateGlobal;
    auto stdModule = op->getParentOfType<ModuleOp>();
    if (stdModule) {
      camlStateGlobal = dyn_cast_or_null<LLVM::GlobalOp>(
          SymbolTable::lookupSymbolIn(stdModule, "caml_state"));
    }
    if (!camlStateGlobal) {
      OpBuilder::InsertionGuard guard(rewriter);
      if (auto parent_module = op->getParentOfType<ocaml::ModuleOp>()) {
        rewriter.setInsertionPoint(parent_module);
      } else if (stdModule) {
        rewriter.setInsertionPointToStart(stdModule.getBody());
      } else {
        rewriter.setInsertionPoint(op);
      }
      camlStateGlobal = LLVM::GlobalOp::create(
          rewriter, loc, ptrType, /*isConstant=*/false, LLVM::Linkage::External,
          "caml_state", /*value=*/nullptr);
      camlStateGlobal.setThreadLocal_(true);
    }

    // Load Caml_state pointer (R14)
    auto camlStateSymbol =
        LLVM::AddressOfOp::create(rewriter, loc, ptrType, "caml_state");
    auto camlState =
        LLVM::LoadOp::create(rewriter, loc, ptrType, camlStateSymbol);
    auto camlStateInt =
        LLVM::PtrToIntOp::create(rewriter, loc, i64Type, camlState);

    // Load young_ptr value (R15) at offset 8 bytes inside domain state
    auto youngPtrAddr =
        LLVM::GEPOp::create(rewriter, loc, ptrType, rewriter.getI8Type(),
                            camlState, ArrayRef<LLVM::GEPArg>{8});
    auto youngPtrPtr =
        LLVM::LoadOp::create(rewriter, loc, ptrType, youngPtrAddr);
    auto youngPtr =
        LLVM::PtrToIntOp::create(rewriter, loc, i64Type, youngPtrPtr);

    SmallVector<Value> callArgs;
    callArgs.push_back(camlStateInt); // R14
    callArgs.push_back(youngPtr);     // R15

    auto addrOf =
        LLVM::AddressOfOp::create(rewriter, loc, ptrType, targetFunc.getName());
    callArgs.push_back(addrOf); // RAX

    // TODO: use 0 value for unimplemented R12 register for now
    auto zeroConst = LLVM::ConstantOp::create(rewriter, loc, i64Type, 0ULL);
    callArgs.push_back(zeroConst); // R12

    callArgs.append(args.begin(), args.end()); // C args

    auto cCallDeclType = LLVM::LLVMFunctionType::get(
        i64Type, {i64Type, i64Type, ptrType, i64Type}, false);
    if (auto parent_module = op->getParentOfType<ocaml::ModuleOp>()) {
      rewriter.setInsertionPoint(parent_module);
    } else if (stdModule) {
      rewriter.setInsertionPointToStart(stdModule.getBody());
    } else {
      rewriter.setInsertionPoint(op);
    }
    auto cCallFunc =
        ensureFunction(rewriter, loc, "caml_c_call", cCallDeclType);

    rewriter.setInsertionPoint(op);
    auto cCallAddr =
        LLVM::AddressOfOp::create(rewriter, loc, ptrType, cCallFunc.getName());

    SmallVector<Value> operands;
    operands.push_back(cCallAddr.getResult());
    operands.append(callArgs.begin(), callArgs.end());

    auto callOp = LLVM::CallOp::create(rewriter, loc, TypeRange{i64Type},
                                       ValueRange{operands});
    SmallVector<int32_t> segmentSizes = {static_cast<int32_t>(operands.size()),
                                         0};
    callOp->setAttr("operandSegmentSizes",
                    rewriter.getDenseI32ArrayAttr(segmentSizes));
    callOp->setAttr("op_bundle_sizes", rewriter.getDenseI32ArrayAttr({}));

    Value result = callOp.getResult();
    if (resultType != i64Type) {
      if (llvm::isa<LLVM::LLVMPointerType>(resultType)) {
        result = LLVM::IntToPtrOp::create(rewriter, loc, resultType, result);
      } else {
        result = LLVM::BitcastOp::create(rewriter, loc, resultType, result);
      }
    }

    rewriter.replaceOp(op, result);
    return success();
  }

private:
  std::shared_ptr<ocaml::LoweringState> state;
};

struct CallOpLowering : public OpConversionPattern<ocaml::CallOp> {
  CallOpLowering(const TypeConverter &typeConverter, MLIRContext *context,
                 std::shared_ptr<ocaml::LoweringState> = nullptr)
      : OpConversionPattern<ocaml::CallOp>(typeConverter, context) {}

  LogicalResult
  matchAndRewrite(ocaml::CallOp op, OpAdaptor adaptor,
                  ConversionPatternRewriter &rewriter) const override {
    if (op.getModuleName()) {
      op->emitError("calling " + op.getMangledName().str() +
                    " is unimplemented");
      return failure();
    }

    Type resultType = getTypeConverter()->convertType(op.getType());
    if (!resultType) {
      return rewriter.notifyMatchFailure(op, "unsupported call result type");
    }

    // The callee is defined by an ocaml.function in this module, so refer to
    // it by symbol rather than emitting a clashing declaration.
    rewriter.replaceOpWithNewOp<LLVM::CallOp>(
        op, TypeRange{resultType},
        SymbolRefAttr::get(rewriter.getContext(), op.getMangledName()),
        adaptor.getArgs());
    return success();
  }
};

struct FunctionOpLowering : public OpConversionPattern<ocaml::FunctionOp> {
  FunctionOpLowering(const TypeConverter &typeConverter, MLIRContext *context,
                     std::shared_ptr<ocaml::LoweringState> = nullptr)
      : OpConversionPattern<ocaml::FunctionOp>(typeConverter, context) {}

  LogicalResult
  matchAndRewrite(ocaml::FunctionOp op, OpAdaptor,
                  ConversionPatternRewriter &rewriter) const override {
    Location loc = op.getLoc();
    if (auto parent_module = op->getParentOfType<ocaml::ModuleOp>()) {
      rewriter.setInsertionPoint(parent_module);
    } else {
      rewriter.setInsertionPoint(op);
    }

    FunctionType funcType = op.getFunctionType();
    SmallVector<Type> argTypes;
    argTypes.reserve(funcType.getNumInputs());
    for (Type input : funcType.getInputs()) {
      Type converted = getTypeConverter()->convertType(input);
      if (!converted) {
        return rewriter.notifyMatchFailure(op, "unsupported parameter type");
      }
      argTypes.push_back(converted);
    }
    Type resultType = getTypeConverter()->convertType(funcType.getResult(0));
    if (!resultType) {
      return rewriter.notifyMatchFailure(op, "unsupported result type");
    }

    auto llvmFuncType =
        LLVM::LLVMFunctionType::get(resultType, argTypes, false);
    auto func = LLVM::LLVMFuncOp::create(rewriter, loc, op.getMangledName(),
                                         llvmFuncType, LLVM::Linkage::External);

    Region &body = op.getBody();
    TypeConverter::SignatureConversion signature(funcType.getNumInputs());
    for (auto [index, type] : llvm::enumerate(argTypes)) {
      signature.addInputs(index, type);
    }
    rewriter.applySignatureConversion(&body.front(), signature,
                                      getTypeConverter());
    rewriter.inlineRegionBefore(body, func.getBody(), func.end());

    rewriter.eraseOp(op);
    return success();
  }
};

struct ReturnOpLowering : public OpConversionPattern<ocaml::ReturnOp> {
  ReturnOpLowering(const TypeConverter &typeConverter, MLIRContext *context,
                   std::shared_ptr<ocaml::LoweringState> = nullptr)
      : OpConversionPattern<ocaml::ReturnOp>(typeConverter, context) {}

  LogicalResult
  matchAndRewrite(ocaml::ReturnOp op, OpAdaptor adaptor,
                  ConversionPatternRewriter &rewriter) const override {
    rewriter.replaceOpWithNewOp<LLVM::ReturnOp>(op, adaptor.getValue());
    return success();
  }
};

struct ExternOpLowering : public OpConversionPattern<ocaml::ExternOp> {
  ExternOpLowering(const TypeConverter &typeConverter, MLIRContext *context,
                   std::shared_ptr<ocaml::LoweringState> = nullptr)
      : OpConversionPattern<ocaml::ExternOp>(typeConverter, context) {}

  LogicalResult
  matchAndRewrite(ocaml::ExternOp op, OpAdaptor,
                  ConversionPatternRewriter &rewriter) const override {
    rewriter.eraseOp(op);
    return success();
  }
};

struct ModuleOpLowering : public OpConversionPattern<ocaml::ModuleOp> {
  using OpConversionPattern<ocaml::ModuleOp>::OpConversionPattern;

  ModuleOpLowering(const TypeConverter &typeConverter, MLIRContext *context,
                   std::shared_ptr<ocaml::LoweringState> state)
      : OpConversionPattern<ocaml::ModuleOp>(typeConverter, context),
        state(std::move(state)) {}

  LogicalResult
  matchAndRewrite(ocaml::ModuleOp op, OpAdaptor,
                  ConversionPatternRewriter &rewriter) const override {
    std::string sym_name_str = state->moduleName;
    if (auto symName = op.getSymName()) {
      sym_name_str = symName->str();
    }
    Location loc = op.getLoc();

    std::string gc_roots_name = "caml" + sym_name_str + "__gc_roots";
    std::string data_begin_name = "caml" + sym_name_str + "__data_begin";
    std::string data_end_name = "caml" + sym_name_str + "__data_end";
    std::string code_begin_name = "caml" + sym_name_str + "__code_begin";
    std::string code_end_name = "caml" + sym_name_str + "__code_end";

    Block &moduleBlock = op.getBody().front();
    rewriter.setInsertionPointToEnd(&moduleBlock);

    auto i64Type = rewriter.getI64Type();
    auto zeroAttr = rewriter.getI64IntegerAttr(0);

    LLVM::GlobalOp::create(rewriter, loc, i64Type, false,
                           LLVM::Linkage::External, gc_roots_name, zeroAttr);
    LLVM::GlobalOp::create(rewriter, loc, i64Type, false,
                           LLVM::Linkage::External, data_begin_name, zeroAttr);
    LLVM::GlobalOp::create(rewriter, loc, i64Type, false,
                           LLVM::Linkage::External, data_end_name, zeroAttr);
    LLVM::GlobalOp::create(rewriter, loc, i64Type, false,
                           LLVM::Linkage::External, code_begin_name, zeroAttr);
    LLVM::GlobalOp::create(rewriter, loc, i64Type, false,
                           LLVM::Linkage::External, code_end_name, zeroAttr);

    rewriter.inlineBlockBefore(&moduleBlock, op);
    rewriter.eraseOp(op);
    return success();
  }

private:
  std::shared_ptr<ocaml::LoweringState> state;
};

struct ConstantOpLowering : public OpConversionPattern<ocaml::ConstantOp> {
  using OpConversionPattern<ocaml::ConstantOp>::OpConversionPattern;

  ConstantOpLowering(const TypeConverter &typeConverter, MLIRContext *context,
                     std::shared_ptr<ocaml::LoweringState> state)
      : OpConversionPattern<ocaml::ConstantOp>(typeConverter, context),
        state(std::move(state)) {}

  LogicalResult
  matchAndRewrite(ocaml::ConstantOp op, OpAdaptor,
                  ConversionPatternRewriter &rewriter) const override {
    Type resultType = op.getType();
    if (auto unboxedType =
            llvm::dyn_cast<ocaml::UnboxedTypeInterface>(resultType)) {
      Value resultVal;
      if (failed(unboxedType.constLowering(rewriter, op.getValue(), op.getLoc(),
                                           resultVal)))
        return failure();
      rewriter.replaceOp(op, resultVal);
      return success();
    }
    if (auto boxedType =
            llvm::dyn_cast<ocaml::BoxedTypeInterface>(resultType)) {
      StringRef symNameVal = state->moduleName;
      if (auto parent_module = op->getParentOfType<ocaml::ModuleOp>()) {
        if (auto symName = parent_module.getSymName()) {
          symNameVal = *symName;
        }
      }
      Value resultVal;
      if (failed(boxedType.constLowering(rewriter, op.getValue(), op.getLoc(),
                                         resultVal, state->stringIndex,
                                         symNameVal)))
        return failure();
      rewriter.replaceOp(op, resultVal);
      return success();
    }
    return failure();
  }

private:
  std::shared_ptr<ocaml::LoweringState> state;
};

struct BinOpLowering : public OpConversionPattern<ocaml::BinOp> {
  using OpConversionPattern<ocaml::BinOp>::OpConversionPattern;

  BinOpLowering(const TypeConverter &typeConverter, MLIRContext *context,
                std::shared_ptr<ocaml::LoweringState> state)
      : OpConversionPattern<ocaml::BinOp>(typeConverter, context),
        state(std::move(state)) {}

  LogicalResult
  matchAndRewrite(ocaml::BinOp op, OpAdaptor adaptor,
                  ConversionPatternRewriter &rewriter) const override {
    Location loc = op.getLoc();
    StringRef opName = op.getOpName();
    Value lhs = getValue(rewriter, loc, adaptor.getLhs());
    Value rhs = getValue(rewriter, loc, adaptor.getRhs());
    bool isFloat = llvm::isa<ocaml::FloatType>(op.getLhs().getType());

    if (isFloat) {
      auto f64Type = rewriter.getF64Type();
      Value computed;
      if (opName == "+") {
        computed = LLVM::FAddOp::create(rewriter, loc, f64Type, lhs, rhs);
      } else if (opName == "-") {
        computed = LLVM::FSubOp::create(rewriter, loc, f64Type, lhs, rhs);
      } else if (opName == "*") {
        computed = LLVM::FMulOp::create(rewriter, loc, f64Type, lhs, rhs);
      } else if (opName == "/") {
        computed = LLVM::FDivOp::create(rewriter, loc, f64Type, lhs, rhs);
      } else {
        return failure();
      }

      auto i64Type = rewriter.getI64Type();
      auto copyType = LLVM::LLVMFunctionType::get(i64Type, {f64Type}, false);
      if (!state->copyDoubleDeclared) {
        OpBuilder::InsertionGuard guard(rewriter);
        if (auto parent_module =
                op->template getParentOfType<ocaml::ModuleOp>()) {
          rewriter.setInsertionPoint(parent_module);
        } else if (auto stdModule = op->template getParentOfType<ModuleOp>()) {
          rewriter.setInsertionPointToStart(stdModule.getBody());
        } else {
          rewriter.setInsertionPoint(op);
        }
        LLVM::LLVMFuncOp::create(rewriter, loc, "caml_copy_double", copyType,
                                 LLVM::Linkage::External);
        state->copyDoubleDeclared = true;
      }
      auto boxed = LLVM::CallOp::create(
          rewriter, loc, copyType, "caml_copy_double", ValueRange{computed});
      auto ptrType = LLVM::LLVMPointerType::get(op.getContext());
      auto asPtr =
          LLVM::IntToPtrOp::create(rewriter, loc, ptrType, boxed.getResult());
      rewriter.replaceOp(op, asPtr.getResult());
      return success();
    } else {
      auto i64Type = rewriter.getI64Type();
      if (opName == "+") {
        auto sum = LLVM::AddOp::create(rewriter, loc, i64Type, lhs, rhs);
        auto one = LLVM::ConstantOp::create(rewriter, loc, i64Type, 1ULL);
        auto res = LLVM::SubOp::create(rewriter, loc, i64Type, sum.getResult(),
                                       one.getResult());
        rewriter.replaceOp(op, res.getResult());
        return success();
      } else if (opName == "-") {
        auto diff = LLVM::SubOp::create(rewriter, loc, i64Type, lhs, rhs);
        auto one = LLVM::ConstantOp::create(rewriter, loc, i64Type, 1ULL);
        auto res = LLVM::AddOp::create(rewriter, loc, i64Type, diff.getResult(),
                                       one.getResult());
        rewriter.replaceOp(op, res.getResult());
        return success();
      } else if (opName == "*") {
        auto one = LLVM::ConstantOp::create(rewriter, loc, i64Type, 1ULL);
        auto lhsMinusOne =
            LLVM::SubOp::create(rewriter, loc, i64Type, lhs, one.getResult());
        auto rhsUntagged =
            LLVM::AShrOp::create(rewriter, loc, i64Type, rhs, one.getResult());
        auto mul =
            LLVM::MulOp::create(rewriter, loc, i64Type, lhsMinusOne.getResult(),
                                rhsUntagged.getResult());
        auto res = LLVM::AddOp::create(rewriter, loc, i64Type, mul.getResult(),
                                       one.getResult());
        rewriter.replaceOp(op, res.getResult());
        return success();
      } else if (opName == "/") {
        auto one = LLVM::ConstantOp::create(rewriter, loc, i64Type, 1ULL);
        auto lhsUntagged =
            LLVM::AShrOp::create(rewriter, loc, i64Type, lhs, one.getResult());
        auto rhsUntagged =
            LLVM::AShrOp::create(rewriter, loc, i64Type, rhs, one.getResult());
        auto div = LLVM::SDivOp::create(rewriter, loc, i64Type,
                                        lhsUntagged.getResult(),
                                        rhsUntagged.getResult());
        auto divShifted = LLVM::ShlOp::create(rewriter, loc, i64Type,
                                              div.getResult(), one.getResult());
        auto res = LLVM::AddOp::create(rewriter, loc, i64Type,
                                       divShifted.getResult(), one.getResult());
        rewriter.replaceOp(op, res.getResult());
        return success();
      } else if (opName == "land") {
        auto res = LLVM::AndOp::create(rewriter, loc, i64Type, lhs, rhs);
        rewriter.replaceOp(op, res.getResult());
        return success();
      } else if (opName == "lor") {
        auto res = LLVM::OrOp::create(rewriter, loc, i64Type, lhs, rhs);
        rewriter.replaceOp(op, res.getResult());
        return success();
      } else if (opName == "lxor") {
        auto one = LLVM::ConstantOp::create(rewriter, loc, i64Type, 1ULL);
        auto xored = LLVM::XOrOp::create(rewriter, loc, i64Type, lhs, rhs);
        auto res = LLVM::OrOp::create(rewriter, loc, i64Type, xored.getResult(),
                                      one.getResult());
        rewriter.replaceOp(op, res.getResult());
        return success();
      } else if (opName == "lsl") {
        auto one = LLVM::ConstantOp::create(rewriter, loc, i64Type, 1ULL);
        auto count =
            LLVM::AShrOp::create(rewriter, loc, i64Type, rhs, one.getResult());
        auto lhsUntagged =
            LLVM::SubOp::create(rewriter, loc, i64Type, lhs, one.getResult());
        auto shifted = LLVM::ShlOp::create(
            rewriter, loc, i64Type, lhsUntagged.getResult(), count.getResult());
        auto res = LLVM::OrOp::create(rewriter, loc, i64Type,
                                      shifted.getResult(), one.getResult());
        rewriter.replaceOp(op, res.getResult());
        return success();
      } else if (opName == "lsr" || opName == "asr") {
        auto one = LLVM::ConstantOp::create(rewriter, loc, i64Type, 1ULL);
        auto count =
            LLVM::AShrOp::create(rewriter, loc, i64Type, rhs, one.getResult());
        Value lhsUntagged = opName == "lsr"
                                ? LLVM::LShrOp::create(rewriter, loc, i64Type,
                                                       lhs, one.getResult())
                                      .getResult()
                                : LLVM::AShrOp::create(rewriter, loc, i64Type,
                                                       lhs, one.getResult())
                                      .getResult();
        Value shifted =
            opName == "lsr"
                ? LLVM::LShrOp::create(rewriter, loc, i64Type, lhsUntagged,
                                       count.getResult())
                      .getResult()
                : LLVM::AShrOp::create(rewriter, loc, i64Type, lhsUntagged,
                                       count.getResult())
                      .getResult();
        auto retagged = LLVM::ShlOp::create(rewriter, loc, i64Type, shifted,
                                            one.getResult());
        auto res = LLVM::OrOp::create(rewriter, loc, i64Type,
                                      retagged.getResult(), one.getResult());
        rewriter.replaceOp(op, res.getResult());
        return success();
      }
      return failure();
    }
  }

private:
  std::shared_ptr<ocaml::LoweringState> state;
};

struct CmpOpLowering : public OpConversionPattern<ocaml::CmpOp> {
  CmpOpLowering(const TypeConverter &typeConverter, MLIRContext *context,
                std::shared_ptr<ocaml::LoweringState> = nullptr)
      : OpConversionPattern<ocaml::CmpOp>(typeConverter, context) {}

  LogicalResult
  matchAndRewrite(ocaml::CmpOp op, OpAdaptor adaptor,
                  ConversionPatternRewriter &rewriter) const override {
    Location loc = op.getLoc();
    StringRef predicateStr = op.getPredicate();
    Value lhs = getValue(rewriter, loc, adaptor.getLhs());
    Value rhs = getValue(rewriter, loc, adaptor.getRhs());
    bool isFloat = llvm::isa<ocaml::FloatType>(op.getLhs().getType());

    Value cmpResult;
    if (isFloat) {
      LLVM::FCmpPredicate pred;
      if (predicateStr == "lt") {
        pred = LLVM::FCmpPredicate::olt;
      } else if (predicateStr == "gt") {
        pred = LLVM::FCmpPredicate::ogt;
      } else if (predicateStr == "le") {
        pred = LLVM::FCmpPredicate::ole;
      } else if (predicateStr == "ge") {
        pred = LLVM::FCmpPredicate::oge;
      } else if (predicateStr == "eq") {
        pred = LLVM::FCmpPredicate::oeq;
      } else if (predicateStr == "ne") {
        pred = LLVM::FCmpPredicate::une;
      } else {
        return rewriter.notifyMatchFailure(op, "unknown float cmp predicate");
      }
      auto cmp = LLVM::FCmpOp::create(rewriter, loc, pred, lhs, rhs);
      cmpResult = cmp.getResult();
    } else {
      LLVM::ICmpPredicate pred;
      if (predicateStr == "lt") {
        pred = LLVM::ICmpPredicate::slt;
      } else if (predicateStr == "gt") {
        pred = LLVM::ICmpPredicate::sgt;
      } else if (predicateStr == "le") {
        pred = LLVM::ICmpPredicate::sle;
      } else if (predicateStr == "ge") {
        pred = LLVM::ICmpPredicate::sge;
      } else if (predicateStr == "eq") {
        pred = LLVM::ICmpPredicate::eq;
      } else if (predicateStr == "ne") {
        pred = LLVM::ICmpPredicate::ne;
      } else {
        return rewriter.notifyMatchFailure(op, "unknown cmp predicate");
      }
      auto cmp = LLVM::ICmpOp::create(rewriter, loc, pred, lhs, rhs);
      cmpResult = cmp.getResult();
    }

    auto i64Type = rewriter.getI64Type();
    auto trueVal = LLVM::ConstantOp::create(rewriter, loc, i64Type, 3ULL);
    auto falseVal = LLVM::ConstantOp::create(rewriter, loc, i64Type, 1ULL);
    auto select = LLVM::SelectOp::create(
        rewriter, loc, cmpResult, trueVal.getResult(), falseVal.getResult());
    rewriter.replaceOp(op, select.getResult());
    return success();
  }
};

struct AndOpLowering : public OpConversionPattern<ocaml::AndOp> {
  AndOpLowering(const TypeConverter &typeConverter, MLIRContext *context,
                std::shared_ptr<ocaml::LoweringState> = nullptr)
      : OpConversionPattern<ocaml::AndOp>(typeConverter, context) {}

  LogicalResult
  matchAndRewrite(ocaml::AndOp op, OpAdaptor adaptor,
                  ConversionPatternRewriter &rewriter) const override {
    auto result =
        LLVM::AndOp::create(rewriter, op.getLoc(), rewriter.getI64Type(),
                            adaptor.getLhs(), adaptor.getRhs());
    rewriter.replaceOp(op, result.getResult());
    return success();
  }
};

struct OrOpLowering : public OpConversionPattern<ocaml::OrOp> {
  OrOpLowering(const TypeConverter &typeConverter, MLIRContext *context,
               std::shared_ptr<ocaml::LoweringState> = nullptr)
      : OpConversionPattern<ocaml::OrOp>(typeConverter, context) {}

  LogicalResult
  matchAndRewrite(ocaml::OrOp op, OpAdaptor adaptor,
                  ConversionPatternRewriter &rewriter) const override {
    auto result =
        LLVM::OrOp::create(rewriter, op.getLoc(), rewriter.getI64Type(),
                           adaptor.getLhs(), adaptor.getRhs());
    rewriter.replaceOp(op, result.getResult());
    return success();
  }
};

struct NotOpLowering : public OpConversionPattern<ocaml::NotOp> {
  NotOpLowering(const TypeConverter &typeConverter, MLIRContext *context,
                std::shared_ptr<ocaml::LoweringState> = nullptr)
      : OpConversionPattern<ocaml::NotOp>(typeConverter, context) {}

  LogicalResult
  matchAndRewrite(ocaml::NotOp op, OpAdaptor adaptor,
                  ConversionPatternRewriter &rewriter) const override {
    auto i64Type = rewriter.getI64Type();
    auto two = LLVM::ConstantOp::create(rewriter, op.getLoc(), i64Type, 2ULL);
    auto result = LLVM::XOrOp::create(rewriter, op.getLoc(), i64Type,
                                      adaptor.getValue(), two.getResult());
    rewriter.replaceOp(op, result.getResult());
    return success();
  }
};

struct AllocArrayOpLowering : public OpConversionPattern<ocaml::AllocArrayOp> {
  AllocArrayOpLowering(const TypeConverter &typeConverter, MLIRContext *context,
                       std::shared_ptr<ocaml::LoweringState> = nullptr)
      : OpConversionPattern<ocaml::AllocArrayOp>(typeConverter, context) {}

  LogicalResult
  matchAndRewrite(ocaml::AllocArrayOp op, OpAdaptor adaptor,
                  ConversionPatternRewriter &rewriter) const override {
    Location loc = op.getLoc();
    auto ptrType = LLVM::LLVMPointerType::get(getContext());
    auto i64Type = rewriter.getI64Type();
    auto i32Type = rewriter.getI32Type();

    size_t numElements = op.getElements().size();
    auto sizeConst =
        LLVM::ConstantOp::create(rewriter, loc, i64Type, numElements);
    auto tagConst = LLVM::ConstantOp::create(rewriter, loc, i32Type, 0);

    auto allocFuncType =
        LLVM::LLVMFunctionType::get(ptrType, {i64Type, i32Type}, false);
    auto allocFunc = ensureFunction(rewriter, loc, "caml_alloc", allocFuncType);

    auto callAlloc = LLVM::CallOp::create(rewriter, loc, allocFunc,
                                          ValueRange{sizeConst, tagConst});
    Value arrayPtr = callAlloc.getResult();

    for (size_t i = 0; i < numElements; ++i) {
      Value elemVal = adaptor.getElements()[i];
      auto idxConst = LLVM::ConstantOp::create(rewriter, loc, i64Type, i);
      auto gep = LLVM::GEPOp::create(
          rewriter, loc, ptrType, i64Type, arrayPtr,
          ArrayRef<LLVM::GEPArg>{LLVM::GEPArg(idxConst.getResult())},
          LLVM::GEPNoWrapFlags::none, {});
      LLVM::StoreOp::create(rewriter, loc, elemVal, gep.getResult());
    }

    rewriter.replaceOp(op, arrayPtr);
    return success();
  }
};

struct ArrayGetOpLowering : public OpConversionPattern<ocaml::ArrayGetOp> {
  ArrayGetOpLowering(const TypeConverter &typeConverter, MLIRContext *context,
                     std::shared_ptr<ocaml::LoweringState> = nullptr)
      : OpConversionPattern<ocaml::ArrayGetOp>(typeConverter, context) {}

  LogicalResult
  matchAndRewrite(ocaml::ArrayGetOp op, OpAdaptor adaptor,
                  ConversionPatternRewriter &rewriter) const override {
    Location loc = op.getLoc();
    auto ptrType = LLVM::LLVMPointerType::get(getContext());
    auto i64Type = rewriter.getI64Type();

    auto one = LLVM::ConstantOp::create(rewriter, loc, i64Type, 1ULL);
    auto untaggedIdx = LLVM::LShrOp::create(
        rewriter, loc, i64Type, adaptor.getIndex(), one.getResult());

    auto gep = LLVM::GEPOp::create(
        rewriter, loc, ptrType, i64Type, adaptor.getArray(),
        ArrayRef<LLVM::GEPArg>{LLVM::GEPArg(untaggedIdx.getResult())},
        LLVM::GEPNoWrapFlags::none, {});

    Type resultType = typeConverter->convertType(op.getResult().getType());
    if (!resultType)
      resultType = i64Type;

    auto loadedVal =
        LLVM::LoadOp::create(rewriter, loc, resultType, gep.getResult());
    rewriter.replaceOp(op, loadedVal.getResult());
    return success();
  }
};

struct ArraySetOpLowering : public OpConversionPattern<ocaml::ArraySetOp> {
  ArraySetOpLowering(const TypeConverter &typeConverter, MLIRContext *context,
                     std::shared_ptr<ocaml::LoweringState> = nullptr)
      : OpConversionPattern<ocaml::ArraySetOp>(typeConverter, context) {}

  LogicalResult
  matchAndRewrite(ocaml::ArraySetOp op, OpAdaptor adaptor,
                  ConversionPatternRewriter &rewriter) const override {
    Location loc = op.getLoc();
    auto ptrType = LLVM::LLVMPointerType::get(getContext());
    auto i64Type = rewriter.getI64Type();

    auto one = LLVM::ConstantOp::create(rewriter, loc, i64Type, 1ULL);
    auto untaggedIdx = LLVM::LShrOp::create(
        rewriter, loc, i64Type, adaptor.getIndex(), one.getResult());

    auto gep = LLVM::GEPOp::create(
        rewriter, loc, ptrType, i64Type, adaptor.getArray(),
        ArrayRef<LLVM::GEPArg>{LLVM::GEPArg(untaggedIdx.getResult())},
        LLVM::GEPNoWrapFlags::none, {});

    LLVM::StoreOp::create(rewriter, loc, adaptor.getValue(), gep.getResult());

    Value unitVal = LLVM::ConstantOp::create(rewriter, loc, i64Type, 1ULL);
    rewriter.replaceOp(op, unitVal);
    return success();
  }
};

struct ArrayLenOpLowering : public OpConversionPattern<ocaml::ArrayLenOp> {
  ArrayLenOpLowering(const TypeConverter &typeConverter, MLIRContext *context,
                     std::shared_ptr<ocaml::LoweringState> = nullptr)
      : OpConversionPattern<ocaml::ArrayLenOp>(typeConverter, context) {}

  LogicalResult
  matchAndRewrite(ocaml::ArrayLenOp op, OpAdaptor adaptor,
                  ConversionPatternRewriter &rewriter) const override {
    Location loc = op.getLoc();
    auto ptrType = LLVM::LLVMPointerType::get(getContext());
    auto i64Type = rewriter.getI64Type();

    auto minusOne = LLVM::ConstantOp::create(rewriter, loc, i64Type, -1LL);
    auto headerGep = LLVM::GEPOp::create(
        rewriter, loc, ptrType, i64Type, adaptor.getArray(),
        ArrayRef<LLVM::GEPArg>{LLVM::GEPArg(minusOne.getResult())},
        LLVM::GEPNoWrapFlags::none, {});

    auto headerVal =
        LLVM::LoadOp::create(rewriter, loc, i64Type, headerGep.getResult());

    auto nine = LLVM::ConstantOp::create(rewriter, loc, i64Type, 9ULL);
    auto shifted = LLVM::LShrOp::create(
        rewriter, loc, i64Type, headerVal.getResult(), nine.getResult());
    auto one = LLVM::ConstantOp::create(rewriter, loc, i64Type, 1ULL);
    auto taggedLen = LLVM::OrOp::create(rewriter, loc, i64Type,
                                        shifted.getResult(), one.getResult());

    rewriter.replaceOp(op, taggedLen.getResult());
    return success();
  }
};

struct AllocFloatArrayOpLowering
    : public OpConversionPattern<ocaml::AllocFloatArrayOp> {
  AllocFloatArrayOpLowering(const TypeConverter &typeConverter,
                            MLIRContext *context,
                            std::shared_ptr<ocaml::LoweringState> = nullptr)
      : OpConversionPattern<ocaml::AllocFloatArrayOp>(typeConverter, context) {}

  LogicalResult
  matchAndRewrite(ocaml::AllocFloatArrayOp op, OpAdaptor adaptor,
                  ConversionPatternRewriter &rewriter) const override {
    Location loc = op.getLoc();
    auto ptrType = LLVM::LLVMPointerType::get(getContext());
    auto i64Type = rewriter.getI64Type();
    auto i32Type = rewriter.getI32Type();
    auto f64Type = rewriter.getF64Type();

    size_t numElements = op.getElements().size();
    auto sizeConst =
        LLVM::ConstantOp::create(rewriter, loc, i64Type, numElements);
    auto tagConst = LLVM::ConstantOp::create(rewriter, loc, i32Type, 254);

    auto allocFuncType =
        LLVM::LLVMFunctionType::get(ptrType, {i64Type, i32Type}, false);
    auto allocFunc = ensureFunction(rewriter, loc, "caml_alloc", allocFuncType);

    auto callAlloc = LLVM::CallOp::create(rewriter, loc, allocFunc,
                                          ValueRange{sizeConst, tagConst});
    Value arrayPtr = callAlloc.getResult();

    for (size_t i = 0; i < numElements; ++i) {
      Value elemVal = getValue(rewriter, loc, adaptor.getElements()[i]);
      auto idxConst = LLVM::ConstantOp::create(rewriter, loc, i64Type, i);
      auto gep = LLVM::GEPOp::create(
          rewriter, loc, ptrType, f64Type, arrayPtr,
          ArrayRef<LLVM::GEPArg>{LLVM::GEPArg(idxConst.getResult())},
          LLVM::GEPNoWrapFlags::none, {});
      LLVM::StoreOp::create(rewriter, loc, elemVal, gep.getResult());
    }

    rewriter.replaceOp(op, arrayPtr);
    return success();
  }
};

struct FloatArrayGetOpLowering
    : public OpConversionPattern<ocaml::FloatArrayGetOp> {
  FloatArrayGetOpLowering(const TypeConverter &typeConverter,
                          MLIRContext *context,
                          std::shared_ptr<ocaml::LoweringState> state = nullptr)
      : OpConversionPattern<ocaml::FloatArrayGetOp>(typeConverter, context),
        state(std::move(state)) {}

  LogicalResult
  matchAndRewrite(ocaml::FloatArrayGetOp op, OpAdaptor adaptor,
                  ConversionPatternRewriter &rewriter) const override {
    Location loc = op.getLoc();
    auto ptrType = LLVM::LLVMPointerType::get(getContext());
    auto i64Type = rewriter.getI64Type();
    auto f64Type = rewriter.getF64Type();

    auto one = LLVM::ConstantOp::create(rewriter, loc, i64Type, 1ULL);
    auto untaggedIdx = LLVM::LShrOp::create(
        rewriter, loc, i64Type, adaptor.getIndex(), one.getResult());

    auto gep = LLVM::GEPOp::create(
        rewriter, loc, ptrType, f64Type, adaptor.getArray(),
        ArrayRef<LLVM::GEPArg>{LLVM::GEPArg(untaggedIdx.getResult())},
        LLVM::GEPNoWrapFlags::none, {});

    auto loadedVal =
        LLVM::LoadOp::create(rewriter, loc, f64Type, gep.getResult());

    auto copyType = LLVM::LLVMFunctionType::get(i64Type, {f64Type}, false);
    auto copyFunc = ensureFunction(rewriter, loc, "caml_copy_double", copyType);
    if (state)
      state->copyDoubleDeclared = true;

    auto boxed = LLVM::CallOp::create(rewriter, loc, copyFunc,
                                      ValueRange{loadedVal.getResult()});
    auto asPtr =
        LLVM::IntToPtrOp::create(rewriter, loc, ptrType, boxed.getResult());
    rewriter.replaceOp(op, asPtr.getResult());
    return success();
  }

private:
  std::shared_ptr<ocaml::LoweringState> state;
};

struct FloatArraySetOpLowering
    : public OpConversionPattern<ocaml::FloatArraySetOp> {
  FloatArraySetOpLowering(const TypeConverter &typeConverter,
                          MLIRContext *context,
                          std::shared_ptr<ocaml::LoweringState> = nullptr)
      : OpConversionPattern<ocaml::FloatArraySetOp>(typeConverter, context) {}

  LogicalResult
  matchAndRewrite(ocaml::FloatArraySetOp op, OpAdaptor adaptor,
                  ConversionPatternRewriter &rewriter) const override {
    Location loc = op.getLoc();
    auto ptrType = LLVM::LLVMPointerType::get(getContext());
    auto i64Type = rewriter.getI64Type();
    auto f64Type = rewriter.getF64Type();

    auto one = LLVM::ConstantOp::create(rewriter, loc, i64Type, 1ULL);
    auto untaggedIdx = LLVM::LShrOp::create(
        rewriter, loc, i64Type, adaptor.getIndex(), one.getResult());

    auto gep = LLVM::GEPOp::create(
        rewriter, loc, ptrType, f64Type, adaptor.getArray(),
        ArrayRef<LLVM::GEPArg>{LLVM::GEPArg(untaggedIdx.getResult())},
        LLVM::GEPNoWrapFlags::none, {});

    Value elemVal = getValue(rewriter, loc, adaptor.getValue());
    LLVM::StoreOp::create(rewriter, loc, elemVal, gep.getResult());

    Value unitVal = LLVM::ConstantOp::create(rewriter, loc, i64Type, 1ULL);
    rewriter.replaceOp(op, unitVal);
    return success();
  }
};

struct FloatArrayLenOpLowering
    : public OpConversionPattern<ocaml::FloatArrayLenOp> {
  FloatArrayLenOpLowering(const TypeConverter &typeConverter,
                          MLIRContext *context,
                          std::shared_ptr<ocaml::LoweringState> = nullptr)
      : OpConversionPattern<ocaml::FloatArrayLenOp>(typeConverter, context) {}

  LogicalResult
  matchAndRewrite(ocaml::FloatArrayLenOp op, OpAdaptor adaptor,
                  ConversionPatternRewriter &rewriter) const override {
    Location loc = op.getLoc();
    auto ptrType = LLVM::LLVMPointerType::get(getContext());
    auto i64Type = rewriter.getI64Type();

    auto minusOne = LLVM::ConstantOp::create(rewriter, loc, i64Type, -1LL);
    auto headerGep = LLVM::GEPOp::create(
        rewriter, loc, ptrType, i64Type, adaptor.getArray(),
        ArrayRef<LLVM::GEPArg>{LLVM::GEPArg(minusOne.getResult())},
        LLVM::GEPNoWrapFlags::none, {});

    auto headerVal =
        LLVM::LoadOp::create(rewriter, loc, i64Type, headerGep.getResult());

    auto nine = LLVM::ConstantOp::create(rewriter, loc, i64Type, 9ULL);
    auto shifted = LLVM::LShrOp::create(
        rewriter, loc, i64Type, headerVal.getResult(), nine.getResult());
    auto one = LLVM::ConstantOp::create(rewriter, loc, i64Type, 1ULL);
    auto taggedLen = LLVM::OrOp::create(rewriter, loc, i64Type,
                                        shifted.getResult(), one.getResult());

    rewriter.replaceOp(op, taggedLen.getResult());
    return success();
  }
};

struct YieldOpLowering : public OpConversionPattern<ocaml::YieldOp> {
  YieldOpLowering(const TypeConverter &typeConverter, MLIRContext *context,
                  std::shared_ptr<ocaml::LoweringState> = nullptr)
      : OpConversionPattern<ocaml::YieldOp>(typeConverter, context) {}

  LogicalResult matchAndRewrite(ocaml::YieldOp, OpAdaptor,
                                ConversionPatternRewriter &) const override {
    return failure();
  }
};

struct AllocRecordOpLowering
    : public OpConversionPattern<ocaml::AllocRecordOp> {
  AllocRecordOpLowering(const TypeConverter &typeConverter,
                        MLIRContext *context,
                        std::shared_ptr<ocaml::LoweringState> = nullptr)
      : OpConversionPattern<ocaml::AllocRecordOp>(typeConverter, context) {}

  LogicalResult
  matchAndRewrite(ocaml::AllocRecordOp op, OpAdaptor adaptor,
                  ConversionPatternRewriter &rewriter) const override {
    Location loc = op.getLoc();
    auto ptrType = LLVM::LLVMPointerType::get(getContext());
    auto i64Type = rewriter.getI64Type();
    auto i32Type = rewriter.getI32Type();

    size_t numFields = op.getFields().size();
    auto sizeConst =
        LLVM::ConstantOp::create(rewriter, loc, i64Type, numFields);
    auto tagConst = LLVM::ConstantOp::create(rewriter, loc, i32Type, 0);

    auto allocFuncType =
        LLVM::LLVMFunctionType::get(ptrType, {i64Type, i32Type}, false);
    auto allocFunc = ensureFunction(rewriter, loc, "caml_alloc", allocFuncType);

    auto callAlloc = LLVM::CallOp::create(rewriter, loc, allocFunc,
                                          ValueRange{sizeConst, tagConst});
    Value recPtr = callAlloc.getResult();

    for (size_t i = 0; i < numFields; ++i) {
      Value fieldVal = adaptor.getFields()[i];
      auto idxConst = LLVM::ConstantOp::create(rewriter, loc, i64Type, i);
      auto gep = LLVM::GEPOp::create(
          rewriter, loc, ptrType, i64Type, recPtr,
          ArrayRef<LLVM::GEPArg>{LLVM::GEPArg(idxConst.getResult())},
          LLVM::GEPNoWrapFlags::none, {});
      LLVM::StoreOp::create(rewriter, loc, fieldVal, gep.getResult());
    }

    rewriter.replaceOp(op, recPtr);
    return success();
  }
};

struct RecordGetOpLowering : public OpConversionPattern<ocaml::RecordGetOp> {
  RecordGetOpLowering(const TypeConverter &typeConverter, MLIRContext *context,
                      std::shared_ptr<ocaml::LoweringState> = nullptr)
      : OpConversionPattern<ocaml::RecordGetOp>(typeConverter, context) {}

  LogicalResult
  matchAndRewrite(ocaml::RecordGetOp op, OpAdaptor adaptor,
                  ConversionPatternRewriter &rewriter) const override {
    Location loc = op.getLoc();
    auto ptrType = LLVM::LLVMPointerType::get(getContext());
    auto i64Type = rewriter.getI64Type();

    auto idxConst = LLVM::ConstantOp::create(
        rewriter, loc, i64Type, static_cast<int64_t>(op.getIndex()));
    auto gep = LLVM::GEPOp::create(
        rewriter, loc, ptrType, i64Type, adaptor.getRecord(),
        ArrayRef<LLVM::GEPArg>{LLVM::GEPArg(idxConst.getResult())},
        LLVM::GEPNoWrapFlags::none, {});

    Type resultType = typeConverter->convertType(op.getResult().getType());
    if (!resultType)
      resultType = i64Type;

    auto loadedVal =
        LLVM::LoadOp::create(rewriter, loc, resultType, gep.getResult());
    rewriter.replaceOp(op, loadedVal.getResult());
    return success();
  }
};

struct RecordSetOpLowering : public OpConversionPattern<ocaml::RecordSetOp> {
  RecordSetOpLowering(const TypeConverter &typeConverter, MLIRContext *context,
                      std::shared_ptr<ocaml::LoweringState> = nullptr)
      : OpConversionPattern<ocaml::RecordSetOp>(typeConverter, context) {}

  LogicalResult
  matchAndRewrite(ocaml::RecordSetOp op, OpAdaptor adaptor,
                  ConversionPatternRewriter &rewriter) const override {
    Location loc = op.getLoc();
    auto ptrType = LLVM::LLVMPointerType::get(getContext());
    auto i64Type = rewriter.getI64Type();

    auto idxConst = LLVM::ConstantOp::create(
        rewriter, loc, i64Type, static_cast<int64_t>(op.getIndex()));
    auto gep = LLVM::GEPOp::create(
        rewriter, loc, ptrType, i64Type, adaptor.getRecord(),
        ArrayRef<LLVM::GEPArg>{LLVM::GEPArg(idxConst.getResult())},
        LLVM::GEPNoWrapFlags::none, {});

    LLVM::StoreOp::create(rewriter, loc, adaptor.getValue(), gep.getResult());

    Value unitVal = LLVM::ConstantOp::create(rewriter, loc, i64Type, 1ULL);
    rewriter.replaceOp(op, unitVal);
    return success();
  }
};

} // namespace

/// Populates the rewrite pattern set with lowering patterns for OCaml
/// operations.
void ocaml::populateOcamlOpsPatterns(
    RewritePatternSet &patterns, const TypeConverter &typeConverter,
    MLIRContext *context, std::shared_ptr<ocaml::LoweringState> state) {
  patterns.add<
#define GET_OCAML_LOWERING_PATTERNS_LIST
#include "OCaml/OCamlLowering.inc"
#undef GET_OCAML_LOWERING_PATTERNS_LIST
      >(typeConverter, context, state);
}
