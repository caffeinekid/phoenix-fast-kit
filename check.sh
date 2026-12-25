#!/bin/sh
# Does this kit do what Phoenix asks of it? Compiles and links one small file for each system, with Phoenix's own settings.
#   sh check.sh <folder with clang and lld> <work folder> [ending of the programs, .exe on Windows]
K=$1; W=$2; X=$3; mkdir -p "$W"; bad=0
cat > "$W/t.c" <<'C'
#ifdef _WIN32
#define OUT __declspec(dllexport)
int _fltused = 1; /* (Phoenix writes this one too) */
#else
#define OUT __attribute__((visibility("default")))
#endif
typedef struct { double v[64]; } Big;
OUT double px_t(int n) { double s = 0; for (int i = 1; i <= n; i++) s += (double)(i * i) / 2; return s; }
OUT int px_i(int a, int b) { return a % 7 * b + (a >> 1); }
C
cat > "$W/sys.tbd" <<'C'
--- !tapi-tbd
tbd-version: 4
targets: [ x86_64-macos, arm64-macos ]
install-name: '/usr/lib/libSystem.B.dylib'
exports:
  - targets: [ x86_64-macos, arm64-macos ]
    symbols: [ _memset, _memcpy, dyld_stub_binder ]
...
C
try() { n=$1; c=$2; l=$3; shift 3
  if "$K/clang$X" $c -O2 -w -c -o "$W/$n.o" "$W/t.c" > "$W/$n.txt" 2>&1 && "$K/lld$X" $l "$@" "$W/$n.o" >> "$W/$n.txt" 2>&1; then echo "ok   $n"; else echo "FAIL $n"; head -5 "$W/$n.txt"; bad=1; fi; }
C="-ffreestanding -fno-math-errno -ffp-contract=off"; P="-fPIC -fvisibility=hidden -fno-stack-protector"
try windows "--target=x86_64-pc-windows-msvc $C -fasynchronous-unwind-tables" "-flavor link /dll /noentry /nodefaultlib" "/out:$W/t.dll"
try web "--target=wasm32-unknown-emscripten $C -fPIC -fvisibility=hidden -mbulk-memory" "-flavor wasm -shared --experimental-pic --no-entry" -o "$W/t.wasm"
try linux "--target=x86_64-linux-gnu $C $P -fstack-clash-protection" "-flavor gnu -shared -z noexecstack --hash-style=both --strip-all" -o "$W/t.so"
try mac-intel "--target=x86_64-apple-macos10.13 $C $P" "-flavor darwin -arch x86_64 -platform_version macos 10.13 10.13 -bundle -x" -o "$W/t-intel.bundle" "$W/sys.tbd"
try mac-apple "--target=arm64-apple-macos11.0 $C $P" "-flavor darwin -arch arm64 -platform_version macos 11.0 11.0 -bundle -x" -o "$W/t-apple.bundle" "$W/sys.tbd"
exit $bad
