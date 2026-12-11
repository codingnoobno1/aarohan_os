#!/usr/bin/env bash
# Differential check: per-check PASS/FAIL and per-program EXIT on Linux vs the target OS.
# Each check is labelled with its program (from the "=== name" lines of run_tests.sh).
set -uo pipefail
here=$(cd "$(dirname "$0")/.." && pwd)
target_log=${1:-$here/build/logs/starry.log}
norm() {
    tr -d '\r' < "$1" | sed 's/\x1b\[[0-9;]*m//g' | awk '
        /^=== / { prog = $2; next }
        /^(PASS|FAIL) / { print prog ": " $0; next }
        /^EXIT / { print $2 ": EXIT " $3 }' | sort
}
known=$(grep -v '^#' "$here/known_failures.txt" | awk 'NF {print $1}' | paste -sd'|' -)
split() {  # $1 = normalised file; keeps known-failure programs out of the strict diff
    if [ -n "$known" ]; then grep -E -v "^($known): " "$1"; else cat "$1"; fi
}
norm "$here/build/logs/linux-reference.log" > "$here/build/logs/linux.all"
norm "$target_log" > "$here/build/logs/target.all"
split "$here/build/logs/linux.all" > "$here/build/logs/linux.norm"
split "$here/build/logs/target.all" > "$here/build/logs/target.norm"
for k in ${known//|/ }; do
    t=$(grep -E "^$k: EXIT" "$here/build/logs/target.all" | awk '{print $3}')
    echo "XFAIL $k (target exit ${t:-missing}): $(grep -E "^$k " "$here/known_failures.txt" | cut -d' ' -f2- | sed 's/^ *//' | cut -c1-110)..."
done
count() { grep -c ": $2" "$1"; }
echo "linux:  $(count "$here/build/logs/linux.norm" PASS) PASS, $(count "$here/build/logs/linux.norm" FAIL) FAIL"
echo "target: $(count "$here/build/logs/target.norm" PASS) PASS, $(count "$here/build/logs/target.norm" FAIL) FAIL"
if diff "$here/build/logs/linux.norm" "$here/build/logs/target.norm" > "$here/build/logs/diff.txt"; then
    echo "DIFF: identical results"
else
    echo "DIFF: results differ:"
    grep -E '^[<>]' "$here/build/logs/diff.txt" | sed 's/^</  linux only: /; s/^>/  target only:/' | head -40
    exit 1
fi
