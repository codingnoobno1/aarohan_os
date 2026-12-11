#!/usr/bin/env bash
# Run the bundle under QEMU user-mode Linux emulation (riscv64 Linux syscall ABI on the host kernel).
set -uo pipefail
here=$(cd "$(dirname "$0")/.." && pwd)
mkdir -p "$here/build/logs"
"$here/build/bundle/run_tests.sh" qemu-riscv64 -L "$here/build/refroot" 2>&1 | tee "$here/build/logs/linux-reference.log"
