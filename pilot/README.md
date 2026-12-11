# Aarohan foundation pilot

Runs the same unmodified riscv64 Linux ELF programs on two systems and compares the results check by check:

- **Linux reference**: `qemu-riscv64` user mode (Linux riscv64 syscall ABI, host kernel)
- **Target**: StarryOS from [TGOSKits](https://github.com/rcore-os/tgoskits) @ `47cadea430a6`, booted in `qemu-system-riscv64` (virt, OpenSBI, 4 harts, 512 MiB) with its Alpine riscv64 rootfs

Upstream code is not modified: the programs are written into a copy of the rootfs, and a pilot QEMU config is passed with `--qemu-config`.

## Programs

| Program | Covers |
|---|---|
| `stdio_test` (static musl, dynamic musl, dynamic glibc) | `printf`, `puts`, `scanf`, `getchar`, `fgets`, `malloc`/`calloc`/`realloc`/`free`, `memcpy`/`memset`, `fopen`/`fread`/`fwrite`/`fclose`/`remove`, `errno`, `clock_gettime`/`nanosleep`, `getpid`, `write`, `exit` |
| `pthread_test` | 4 threads, mutex, condition variable, `__thread` TLS |
| `isolation_test` | NULL and kernel-address accesses kill only the child (SIGSEGV), NX stack, JIT pattern (RW → `mprotect` RX → `riscv_flush_icache` → call), W^X write fault, `munmap` |
| `hello_std` (Rust) | Rust std: heap, collections, env, fs, threads + Mutex, time, `process::Command` |
| `c_calls_rust` | C → Rust staticlib over the C ABI (pointers, struct-by-value with `double`, caller-owned buffers) |
| `rust_calls_c` | Rust → C static library, including a C → Rust callback |

## Run

Requirements (WSL/Linux): `qemu-system-riscv64`, `qemu-riscv64`, `riscv64-linux-gnu-gcc`, a `riscv64-linux-musl` toolchain
(`MUSL_CROSS`, built from source with musl-cross-make, GCC 14.3.0), Rust stable with `riscv64gc-unknown-linux-musl`,
`cargo-binutils`, `libudev-dev`, `e2fsprogs`, and a TGOSKits checkout (`TGOS`) with `cargo xtask starry rootfs --arch riscv64` done.

```sh
./run_all.sh                 # build, Linux reference, StarryOS, compare, write build/test_results.json
CPU=rva23s64 ./run_all.sh    # same on the RVA23 CPU profile
```

Programs listed in `known_failures.txt` are reported as XFAIL with the reason. Logs are in `build/logs/`.
