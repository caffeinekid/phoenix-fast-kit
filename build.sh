#!/bin/sh
# Builds clang and lld from LLVM's own source, unchanged, with nothing a plain computer lacks.
#   sh build.sh <LLVM version> <folder for clang and lld> [more cmake settings]
set -e
V=$1; K=$2; shift 2; mkdir -p src "$K"
curl -fsSL --retry 3 "https://github.com/llvm/llvm-project/releases/download/llvmorg-$V/llvm-project-$V.src.tar.xz" | tar -xJ -C src --strip-components=1
off=""; for n in LLVM_ENABLE_TERMINFO LLVM_ENABLE_ZLIB LLVM_ENABLE_ZSTD LLVM_ENABLE_LIBXML2 LLVM_ENABLE_LIBEDIT LLVM_ENABLE_LIBPFM LLVM_ENABLE_CURL LLVM_ENABLE_ASSERTIONS LLVM_ENABLE_PLUGINS LLVM_ENABLE_BINDINGS \
  LLVM_INCLUDE_TESTS LLVM_INCLUDE_EXAMPLES LLVM_INCLUDE_BENCHMARKS LLVM_INCLUDE_DOCS CLANG_ENABLE_STATIC_ANALYZER CLANG_PLUGIN_SUPPORT CLANG_INCLUDE_TESTS; do off="$off -D$n=OFF"; done
cmake -G Ninja -S src/llvm -B b -DCMAKE_BUILD_TYPE=Release "-DLLVM_ENABLE_PROJECTS=clang;lld" "-DLLVM_TARGETS_TO_BUILD=X86;AArch64;WebAssembly" $off "$@" > cmake.log 2>&1 || { tail -40 cmake.log; exit 1; }
ninja -C b clang lld > ninja.log 2>&1 || { grep -nE "error|FAILED" ninja.log | head -20; tail -20 ninja.log; exit 1; }
cp -L b/bin/clang "$K/clang"; cp -L b/bin/lld "$K/lld"; ls -l "$K"
