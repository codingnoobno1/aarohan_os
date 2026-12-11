#!/usr/bin/env bash
# Boot a kernel in QEMU for a few seconds and check its serial output.
#
# Usage: qemu-smoke.sh <kernel.elf> <seconds> [--expect TEXT]... [--reject TEXT]...
#
# Fails if QEMU cannot start, if any --expect text is missing from the output,
# or if any --reject text appears. Env: QEMU (binary), QEMU_BIOS (default: "default").
set -u

if [ $# -lt 2 ]; then
    echo "usage: $0 <kernel.elf> <seconds> [--expect TEXT]... [--reject TEXT]..." >&2
    exit 2
fi

elf=$1
seconds=$2
shift 2

qemu=${QEMU:-qemu-system-riscv64}
bios=${QEMU_BIOS:-default}
log="$(dirname "$elf")/serial.log"

rm -f "$log"
timeout "$seconds" "$qemu" -machine virt -smp 2 -m 128M -bios "$bios" -kernel "$elf" \
    -nographic -display none -monitor none -serial "file:$log" </dev/null
status=$?

# 124: stopped by timeout, which is normal for a kernel that idles forever.
if [ "$status" -ne 0 ] && [ "$status" -ne 124 ]; then
    echo "FAIL: QEMU exited with status $status" >&2
    [ -f "$log" ] && cat "$log"
    exit 1
fi

if [ ! -s "$log" ]; then
    echo "FAIL: no serial output in $log" >&2
    exit 1
fi

echo "----- serial output ($log) -----"
tr -d '\r' < "$log"
echo "--------------------------------"

failed=0
while [ $# -gt 0 ]; do
    case $1 in
    --expect)
        if grep -qF -- "$2" "$log"; then echo "ok:   found '$2'"; else echo "FAIL: missing '$2'"; failed=1; fi
        shift 2 ;;
    --reject)
        if grep -qF -- "$2" "$log"; then echo "FAIL: found '$2'"; failed=1; else echo "ok:   no '$2'"; fi
        shift 2 ;;
    *)
        echo "unknown option: $1" >&2
        exit 2 ;;
    esac
done

exit "$failed"
