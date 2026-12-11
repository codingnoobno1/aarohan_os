# Shared settings for the foundation scripts. Source it; do not run it.
# Override any of these in the environment:
#   TGOS        patched TGOSKits work tree        (default build/tgoskits)
#   MUSL_CROSS  riscv64-linux-musl toolchain root (default build/toolchain/riscv64-linux-musl-cross)
AAROHAN_ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
. "$AAROHAN_ROOT/third_party/pins.env"
TGOS=${TGOS:-$AAROHAN_ROOT/build/tgoskits}
MUSL_CROSS=${MUSL_CROSS:-$AAROHAN_ROOT/build/toolchain/riscv64-linux-musl-cross}
export PATH="$MUSL_CROSS/bin:$HOME/.cargo/bin:$PATH"
