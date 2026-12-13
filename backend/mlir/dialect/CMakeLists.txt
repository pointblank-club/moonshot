cmake_minimum_required(VERSION 3.20)
project(ocaml-mlir-dialect LANGUAGES C CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED YES)
set(CMAKE_CXX_EXTENSIONS NO)

add_compile_options(-Wall -Wextra -Werror)

set(BUILD_SHARED_LIBS OFF)

find_package(MLIR REQUIRED CONFIG)
find_package(LLVM REQUIRED CONFIG)

list(APPEND CMAKE_MODULE_PATH "${MLIR_CMAKE_DIR}")
list(APPEND CMAKE_MODULE_PATH "${LLVM_CMAKE_DIR}")

include(TableGen)
include(AddLLVM)
include(AddMLIR)
include(HandleLLVMOptions)

# Remove -Wl,-z,defs to allow OCaml runtime stubs to remain undefined during library link
string(REPLACE "-Wl,-z,defs" "" CMAKE_SHARED_LINKER_FLAGS "${CMAKE_SHARED_LINKER_FLAGS}")
set(CMAKE_SHARED_LINKER_FLAGS "${CMAKE_SHARED_LINKER_FLAGS}")

include_directories(${LLVM_INCLUDE_DIRS})
include_directories(${MLIR_INCLUDE_DIRS})
include_directories(${CMAKE_CURRENT_SOURCE_DIR})
include_directories(${CMAKE_CURRENT_BINARY_DIR})

if(OCAML_INCLUDE_DIR)
  include_directories(${OCAML_INCLUDE_DIR})
endif()

set(LLVM_TARGET_DEFINITIONS OCamlDialect.td)
mlir_tablegen(OCamlDialect.h.inc -gen-dialect-decls -dialect=ocaml)
mlir_tablegen(OCamlDialect.cpp.inc -gen-dialect-defs -dialect=ocaml)

set(LLVM_TARGET_DEFINITIONS OCamlTypes.td)
mlir_tablegen(OCamlTypes.h.inc -gen-typedef-decls)
mlir_tablegen(OCamlTypes.cpp.inc -gen-typedef-defs)
mlir_tablegen(OCamlTypeInterfaces.h.inc -gen-type-interface-decls)
mlir_tablegen(OCamlTypeInterfaces.cpp.inc -gen-type-interface-defs)

set(LLVM_TARGET_DEFINITIONS OCamlOps.td)
mlir_tablegen(OCamlEnums.h.inc -gen-enum-decls)
mlir_tablegen(OCamlEnums.cpp.inc -gen-enum-defs)
mlir_tablegen(OCamlOps.h.inc -gen-op-decls)
mlir_tablegen(OCamlOps.cpp.inc -gen-op-defs)

add_public_tablegen_target(MLIROCamlIncGen)

add_mlir_dialect_library(MLIROCaml
  lib/OCamlDialect.cpp
  lib/OcamlOpsVerify.cpp

  DEPENDS
  MLIROCamlIncGen

  LINK_LIBS PUBLIC
  MLIRIR
)

add_library(dllMLIROCaml SHARED
  lib/OCamlDialect.cpp
  lib/OcamlOpsVerify.cpp
)

set_target_properties(MLIROCaml PROPERTIES
  ARCHIVE_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/lib"
)
set_target_properties(dllMLIROCaml PROPERTIES
  PREFIX ""
  LIBRARY_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/lib"
)

add_dependencies(dllMLIROCaml MLIROCamlIncGen)

target_link_libraries(dllMLIROCaml PUBLIC
  MLIRIR
)
