# Aarohan foundation pilot

Runs the same unmodified riscv64 Linux ELF programs on two systems and compares the results check by check:

- **Linux reference**: `qemu-riscv64` user mode (Linux riscv64 syscall ABI, host kernel)
- **Target**: StarryOS from [TGOSKits](https://github.com/rcore-os/tgoskits) at the commit pinned by `third_party/tgoskits` plus `patches/tgoskits/`, booted in `qemu-system-riscv64` (virt, OpenSBI, 4 harts, 512 MiB) with its Alpine riscv64 rootfs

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

Needs Ubuntu 26.04 (bare, WSL or a container), about 25 GB of disk and 8 GB of RAM. On WSL, clone into the
Linux home folder rather than `/mnt/c`: the kernel build is far slower on Windows drives.

```sh
../scripts/setup-ubuntu.sh          # once: Ubuntu packages, Rust, cargo-binutils
../scripts/build-musl-toolchain.sh  # once: musl cross toolchain from source, 10-40 minutes
./run_all.sh                 # build, Linux reference, StarryOS, compare, write build/test_results.json
CPU=rva23s64 ./run_all.sh    # same on the RVA23 CPU profile
```

`run_all.sh` prepares the kernel tree itself (`scripts/tgoskits.sh prepare`) and downloads the pinned rootfs.
All versions are in `third_party/pins.env`. To reuse an existing toolchain, set `MUSL_CROSS`.

The run fails if any check differs from Linux, if either run is cut short, or if a program listed in
`known_failures.txt` starts matching Linux (XPASS: remove it from the list). Programs that are listed and
still fail are reported as XFAIL with the reason. Logs are in `build/logs/`.
