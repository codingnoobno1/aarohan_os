#!/usr/bin/env bash
# Install what the foundation build and pilot need on Ubuntu 26.04 (bare, WSL or container).
# Uses sudo only when not already root. Installs Ubuntu packages and rustup toolchains.
set -euo pipefail
. "$(dirname "$0")/env.sh"
sudo=; [ "$(id -u)" -eq 0 ] || sudo=sudo

$sudo apt-get update
$sudo env DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
    ca-certificates curl git wget xz-utils bzip2 patch file python3 e2fsprogs \
    build-essential cmake pkg-config clang libclang-dev lld libssl-dev libudev-dev \
    gcc-riscv64-linux-gnu libc6-dev-riscv64-cross \
    qemu-system-riscv qemu-user qemu-utils opensbi
command -v rustup >/dev/null || $sudo env DEBIAN_FRONTEND=noninteractive apt-get install -y rustup

# Userspace programs. The kernel's nightly is installed by scripts/tgoskits.sh prepare.
rustup toolchain install "$RUST_STABLE" --no-self-update --profile minimal --target riscv64gc-unknown-linux-musl
command -v rust-objcopy >/dev/null ||
    cargo "+$RUST_STABLE" install cargo-binutils --version "$CARGO_BINUTILS_VER" --locked
