# 19 — Runtime capability matrix

Status vocabulary: VERIFIED WORKING · PARTIALLY WORKING · BUILD ONLY · DOCUMENTED BUT UNVERIFIED · BLOCKED · UNSUPPORTED · NOT TESTED.
"Verified" means the pilot's checks ran on StarryOS and matched the Linux reference check by check. Hello World alone never counts.

## Foundation (StarryOS @ `47cadea430a6`, QEMU virt, `-cpu rv64`, 4 harts)

| Capability | Status | Evidence |
|---|---|---|
| Kernel boots on RV64 QEMU (OpenSBI) | VERIFIED WORKING | every pilot run; shell at ~0.5 s guest time |
| Boots on `rva23s64` CPU profile | VERIFIED WORKING | pilot run with `CPU=rva23s64` |
| Physical memory allocation, Sv39, user mode | VERIFIED WORKING | all programs run in their own address spaces |
| Static musl C (stdio, stdlib, string, errno, time, unistd) | VERIFIED WORKING | `stdio_static` 22/22 |
| Dynamic musl C (`/lib/ld-musl-riscv64.so.1`) | VERIFIED WORKING | `stdio_musl_dynamic` 22/22 |
| Dynamic glibc (Ubuntu 26.04 build, RVA23) | BLOCKED | SIGILL on first vector instruction: no user V-state support (AAR-K1) |
| Dynamic glibc (RV64GC build) | NOT TESTED | needs a non-RVA23 glibc (Debian/Alpine-glibc) |
| pthreads, mutex, condvar, TLS | VERIFIED WORKING | `pthread_static` 4/4 |
| Process creation/termination, `fork`, `wait4`, `execve` | VERIFIED WORKING | `isolation_test` forks; Rust `process::Command` runs `/bin/sh` |
| Invalid user access cannot harm the kernel | VERIFIED WORKING | 4 fault cases kill only the child with SIGSEGV; parent continues |
| W^X, NX stack | VERIFIED WORKING | `isolation_test` |
| JIT code pattern (RW→RX, `riscv_flush_icache`) | VERIFIED WORKING (single thread) | `isolation_test`; cross-hart JIT shootdown NOT TESTED |
| Rust std (static musl) | VERIFIED WORKING | `rust_std` 9/9 (no networking checks) |
| C → Rust over C ABI | VERIFIED WORKING | `c_calls_rust` 5/5 |
| Rust → C with callback | VERIFIED WORKING | `rust_calls_c` 2/2 |
| Rust `cdylib` / `dlopen` | NOT TESTED | |
| Networking (sockets, DHCP) | DOCUMENTED BUT UNVERIFIED by pilot | boot log shows `eth0: DHCP acquired address 10.0.2.15/24` |
| File-backed mmap, shared memory, signals handled in-process | NOT TESTED | |
| Vector extension in user mode | UNSUPPORTED | AAR-K1 |

## Languages and SDKs on StarryOS

| SDK / runtime | riscv64 Linux upstream | On StarryOS | Blocking items |
|---|---|---|---|
| C (musl) | yes | VERIFIED WORKING | — |
| C (glibc) | yes | BLOCKED (RVA23 build) / NOT TESTED (RV64GC build) | AAR-K1 or RV64GC glibc |
| C++ | yes | NOT TESTED | test `libstdc++` from the built toolchain |
| Rust binaries | Tier 2 | VERIFIED WORKING (std subset above) | networking checks |
| Rust toolchain (`rustc`, `cargo`) | Tier 2 host tools | NOT TESTED | glibc, `dlopen`, file mmap |
| Go | yes | NOT TESTED | signals with `sigaltstack`, futex at scale |
| Python (CPython) | yes | NOT TESTED | `dlopen` |
| OpenJDK (interpreter / C1/C2) | yes | NOT TESTED | in-process SIGSEGV handlers, `membarrier`, glibc |
| Node.js / V8 | unofficial builds | NOT TESTED | JIT rows above, glibc |
| Dart | yes | NOT TESTED | `memfd_create` dual mapping |
| Flutter | not upstream | UNSUPPORTED today | upstream Flutter, graphics stack |
| .NET | community | NOT TESTED | upstream SDK, glibc, ICU |
| Kotlin | JVM only | NOT TESTED | OpenJDK |
| Zig | yes | NOT TESTED | — |
| Wasmtime | yes | NOT TESTED | JIT rows above |

Machine-readable form: `kernel_capabilities.json`, `runtime_compatibility.json`.
