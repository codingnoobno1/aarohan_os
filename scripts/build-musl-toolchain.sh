#!/usr/bin/env bash
# Build the riscv64-linux-musl cross toolchain from source into $MUSL_CROSS.
# Does nothing if that folder already holds the pinned version. Takes 10-40 minutes.
# JOBS limits parallelism; the default allows about 1 GB of RAM per job.
set -euo pipefail
. "$(dirname "$0")/env.sh"
want="musl-cross-make=$MUSL_CROSS_MAKE_COMMIT gcc=$MUSL_GCC_VER"
stamp="$MUSL_CROSS/aarohan-toolchain.txt"
if [ -f "$stamp" ] && [ "$(cat "$stamp")" = "$want" ]; then
    echo "musl toolchain up to date: $MUSL_CROSS"
    exit 0
fi
if [ -e "$MUSL_CROSS" ]; then
    echo "error: $MUSL_CROSS exists but is not the pinned build ($want)." >&2
    echo "Delete it to rebuild, or set MUSL_CROSS to another folder." >&2
    exit 1
fi

mem_gb=$(awk '/MemTotal/ {print int($2 / 1048576)}' /proc/meminfo)
jobs=${JOBS:-$(nproc)}
if [ -z "${JOBS:-}" ] && [ "$jobs" -gt "$mem_gb" ]; then jobs=$mem_gb; fi
[ "$jobs" -ge 1 ] || jobs=1

src="$AAROHAN_ROOT/build/musl-cross-make"
if [ ! -d "$src/.git" ]; then
    git init -q "$src"
    git -C "$src" remote add origin https://github.com/richfelker/musl-cross-make
fi
git -C "$src" fetch -q --depth 1 origin "$MUSL_CROSS_MAKE_COMMIT"
git -C "$src" checkout -q --detach "$MUSL_CROSS_MAKE_COMMIT"

# Install to a temporary name first, so an interrupted build is never taken for a good one.
cat > "$src/config.mak" <<MAK
TARGET = riscv64-linux-musl
OUTPUT = $MUSL_CROSS.partial
GCC_VER = $MUSL_GCC_VER
COMMON_CONFIG += CFLAGS="-g0 -O2" CXXFLAGS="-g0 -O2"
GCC_CONFIG += --enable-languages=c,c++
MAK
rm -rf "$MUSL_CROSS.partial"
echo "building musl toolchain with $jobs jobs"
make -C "$src" -j"$jobs"
make -C "$src" install
echo "$want" > "$MUSL_CROSS.partial/aarohan-toolchain.txt"
mv "$MUSL_CROSS.partial" "$MUSL_CROSS"
"$MUSL_CROSS/bin/riscv64-linux-musl-gcc" --version | head -n 1
