#!/bin/sh
# Run the pilot bundle. Same script for both environments:
#   inside the target OS:      /opt/aarohan-pilot/run_tests.sh
#   Linux reference (host):    run_tests.sh qemu-riscv64 -L <refroot>
# Prints PASS/FAIL lines per check, EXIT lines per program, and a final verdict.
cd "$(dirname "$0")" || exit 1
RUN="$*"
export AAROHAN_PILOT=1
fails=0

t() {
    name=$1
    shift
    echo "=== $name"
    "$@"
    rc=$?
    echo "EXIT $name $rc"
    [ "$rc" = 0 ] || fails=$((fails + 1))
}


echo "PILOT_ENV $(uname -s -r -m 2>/dev/null)"
echo "PILOT_MEM $(grep -E "^(MemTotal|MemFree|MemAvailable):" /proc/meminfo 2>/dev/null | tr -s " " | tr "\n" " ")"
t stdio_static  sh -c "printf '42 aarohan\nline two\nZ' | $RUN ./stdio_test.static"
t stdio_musl_dynamic sh -c "printf '42 aarohan\nline two\nZ' | $RUN ./stdio_test.dyn"
t stdio_glibc_dynamic sh -c "printf '42 aarohan\nline two\nZ' | $RUN ./lib-glibc/ld-linux-riscv64-lp64d.so.1 --library-path ./lib-glibc ./stdio_test.glibc"
t pthread_static $RUN ./pthread_test.static
t isolation_static $RUN ./isolation_test.static
t rust_std $RUN ./hello_std
t c_calls_rust $RUN ./c_calls_rust
t rust_calls_c $RUN ./rust_calls_c

if [ "$fails" = 0 ]; then
    echo "AAROHAN_PILOT_PASSED"
else
    echo "AAROHAN_PILOT_FAILED programs=$fails"
fi
# Completion marker for the QEMU harness; pass/fail is judged by compare.sh.
echo "AAROHAN_PILOT_DONE"
