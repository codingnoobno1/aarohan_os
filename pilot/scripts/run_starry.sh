#!/usr/bin/env bash
# Inject the bundle into a copy of the StarryOS Alpine rootfs and run it in QEMU.
# Upstream sources are not modified: rootfs and QEMU config are passed by option.
# CPU=rv64 (upstream test default) or CPU=rva23s64 (needed by Ubuntu-built glibc, which uses RVA23 instructions).
set -euo pipefail
here=$(cd "$(dirname "$0")/.." && pwd)
. "$here/../scripts/env.sh"
base="$TGOS/target/axbuild/rootfs/rootfs-riscv64-alpine.img"
CPU=${CPU:-rv64}
img="$here/build/starry-pilot-rootfs.img"
cfg="$here/build/starry-pilot-qemu.toml"
mkdir -p "$here/build/logs"

# Download (or re-check) the pinned rootfs; see ROOTFS_REGISTRY in third_party/pins.env.
(cd "$TGOS" && cargo xtask starry rootfs --arch riscv64)
cp --sparse=always "$base" "$img"
{
    echo "mkdir /opt"
    echo "mkdir /opt/aarohan-pilot"
    echo "mkdir /opt/aarohan-pilot/lib-glibc"
    for f in "$here"/build/bundle/*; do
        [ -f "$f" ] && echo "write $f /opt/aarohan-pilot/$(basename "$f")"
    done
    for f in "$here"/build/bundle/lib-glibc/*; do
        echo "write $f /opt/aarohan-pilot/lib-glibc/$(basename "$f")"
    done
} > "$here/build/debugfs.cmds"
debugfs -w -f "$here/build/debugfs.cmds" "$img" >/dev/null 2>&1
# debugfs does not keep the executable bit: set mode 0100755 on every file.
for f in "$here"/build/bundle/* "$here"/build/bundle/lib-glibc/*; do
    [ -f "$f" ] || continue
    rel=${f#"$here"/build/bundle/}
    echo "sif /opt/aarohan-pilot/$rel mode 0100755"
done > "$here/build/debugfs-mode.cmds"
debugfs -w -f "$here/build/debugfs-mode.cmds" "$img" >/dev/null 2>&1

cat > "$cfg" <<CFG
args = [
    "-nographic", "-m", "512M", "-cpu", "$CPU", "-smp", "4",
    "-device", "nvme,serial=deadbeef,drive=nvm,max_ioqpairs=64,msix_qsize=65",
    "-drive", "id=nvm,if=none,format=raw,file=$img",
    "-device", "virtio-net-pci,netdev=net0", "-netdev", "user,id=net0",
]
uefi = false
to_bin = true
shell_check_steps = [
  { shell_prefix = "root@starry:", shell_cmd = "/opt/aarohan-pilot/run_tests.sh", timeout = 600, success_regex = ["(?m)^AAROHAN_PILOT_DONE\\\\s*\$"] },
]
fail_regex = ['(?i)\\bkernel panic', '(?i)\\bpanicked at']
timeout = 900
CFG

cd "$TGOS"
start=$(date +%s)
set +e
cargo xtask starry qemu --arch riscv64 --qemu-config "$cfg" --rootfs "$img" 2>&1 | tee "$here/build/logs/starry.log"
rc=${PIPESTATUS[0]}
echo "STARRY_RUN cpu=$CPU exit=$rc duration=$(( $(date +%s) - start ))s" | tee -a "$here/build/logs/starry.log"
exit "$rc"
