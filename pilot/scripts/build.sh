#!/usr/bin/env bash
# Build every pilot program for riscv64 Linux ABI into pilot/build/bundle.
# Needs: riscv64-linux-musl-gcc (MUSL_CROSS=<toolchain root>), riscv64-linux-gnu-gcc,
#        Rust stable with targets riscv64gc-unknown-linux-musl.
set -euo pipefail
here=$(cd "$(dirname "$0")/.." && pwd)
MUSL_CROSS=${MUSL_CROSS:-$HOME/aarohan-lab/toolchains/riscv64-linux-musl-cross}
export PATH="$MUSL_CROSS/bin:$PATH"
CC=riscv64-linux-musl-gcc
GNUCC=riscv64-linux-gnu-gcc
out="$here/build/bundle"
obj="$here/build/obj"
rm -rf "$out" "$obj"
mkdir -p "$out" "$obj" "$out/lib-glibc"

CFLAGS="-O2 -Wall -Wextra -Werror"

# C: static musl, dynamic musl, dynamic glibc
$CC $CFLAGS -static -o "$out/stdio_test.static" "$here/apps/c/stdio_test.c"
$CC $CFLAGS        -o "$out/stdio_test.dyn"    "$here/apps/c/stdio_test.c"
$GNUCC $CFLAGS     -o "$out/stdio_test.glibc"  "$here/apps/c/stdio_test.c"
$CC $CFLAGS -static -pthread -o "$out/pthread_test.static" "$here/apps/c/pthread_test.c"
$CC $CFLAGS -static -o "$out/isolation_test.static" "$here/apps/c/isolation_test.c"

# glibc runtime for the dynamic glibc test, run through its loader explicitly
gnulib=/usr/riscv64-linux-gnu/lib   # Ubuntu/Debian cross packages
[ -e "$gnulib/libc.so.6" ] || gnulib=$($GNUCC -print-sysroot)/lib
cp -L "$gnulib/ld-linux-riscv64-lp64d.so.1" "$gnulib/libc.so.6" "$out/lib-glibc/"

# Rust std program (static musl, linked with our musl toolchain)
export CARGO_TARGET_RISCV64GC_UNKNOWN_LINUX_MUSL_LINKER=$CC
# This target does not default to static linking (unlike x86_64 musl); force it.
export CARGO_TARGET_RISCV64GC_UNKNOWN_LINUX_MUSL_RUSTFLAGS="-C target-feature=+crt-static"
RT=riscv64gc-unknown-linux-musl
cargo +stable build -q --release --target $RT --manifest-path "$here/apps/rust/hello_std/Cargo.toml" \
    --target-dir "$obj/cargo"
cp "$obj/cargo/$RT/release/hello_std" "$out/hello_std"

# C -> Rust: Rust staticlib linked into a static C program
cargo +stable build -q --release --target $RT --manifest-path "$here/ffi/rust_lib/Cargo.toml" \
    --target-dir "$obj/cargo"
$CC $CFLAGS -static -I"$here/ffi/rust_lib" -o "$out/c_calls_rust" "$here/ffi/c_bin/c_calls_rust.c" \
    "$obj/cargo/$RT/release/libaarohan_ffi.a" -lm

# Rust -> C: C static library linked into a Rust program
$CC $CFLAGS -c -o "$obj/cgeom.o" "$here/ffi/c_lib/cgeom.c"
riscv64-linux-musl-ar rcs "$obj/libcgeom.a" "$obj/cgeom.o"
CGEOM_LIB_DIR="$obj" cargo +stable build -q --release --target $RT \
    --manifest-path "$here/ffi/rust_bin/Cargo.toml" --target-dir "$obj/cargo"
cp "$obj/cargo/$RT/release/rust_calls_c" "$out/rust_calls_c"

cp "$here/scripts/run_tests.sh" "$out/run_tests.sh"
chmod +x "$out"/*

# Reference sysroot for qemu-user (dynamic musl loader path /lib/ld-musl-riscv64.so.1)
ref="$here/build/refroot/lib"
mkdir -p "$ref"
cp -L "$MUSL_CROSS/riscv64-linux-musl/lib/libc.so" "$ref/ld-musl-riscv64.so.1"

file "$out"/* | sed "s|$out/||" | cut -c1-150
