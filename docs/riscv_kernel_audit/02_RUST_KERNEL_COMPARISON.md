# 02 — Rust kernel comparison

Sources were cloned and pinned on 2026-12-11 (see [03](03_UPSTREAM_REPOSITORY_ANALYSIS.md)).
"Code" columns come from reading the pinned source, not from documentation.
Boot and runtime results are in [20](20_TEST_AND_BENCHMARK_RESULTS.md).

## Overview

| | StarryOS (in TGOSKits) | ArceOS | Asterinas | rCore-Tutorial v3 | Redox OS |
|---|---|---|---|---|---|
| Kind | Monolithic, Linux-compatible, built from ArceOS components | Modular unikernel | "Framekernel", Linux-ABI compatible | Teaching kernel | Microkernel |
| Licence | Apache-2.0 | GPL-3.0 / Apache-2.0 / MulanPSL-2.0 (choice) | MPL-2.0 | GPL-3.0 | MIT |
| RISC-V 64 | Default build target; riscv64 in CI test budget | Yes | Tier 2 ("basic functionality works") | Only target | Yes (QEMU desktop reported) |
| Kernel target triple | `riscv64gc-unknown-none-elf` | same | `riscv64imac-unknown-none-elf` | `riscv64gc-unknown-none-elf` | own |
| Toolchain | nightly-2026-11-13 | nightly-2025-05-20 | nightly-2026-11-16 | stable | nightly-2026-05-24 |
| Rust code (kernel) | 158k lines (+ shared components) | 53k lines | 269k lines | small | not measured |
| System-call interface | **Linux**; 302 distinct `Sysno` arms in `kernel/src/syscall/mod.rs` | No user mode (apps link `axstd`/`axlibc`) | **Linux**; 210 entries in `kernel/core/src/syscall/arch/generic.rs` | Own, 34 calls | Own, ~35 calls; POSIX via relibc |
| Userland shipped | Alpine Linux rootfs (musl) | n/a | Own NixOS-based distro (x86 focus) | Own test apps | Own userland |
| Upstream activity | Daily (TGOSKits HEAD 2026-12-11) | Moved into TGOSKits; standalone repo last commit 2026-04-29 | Daily (HEAD 2026-12-11) | 2026-07-03 | 2026-12-01 |
| Build needs | Rust nightly, QEMU, `riscv64-linux-musl-gcc`, `libudev` | Rust nightly, QEMU | Docker image (official path) | Rust, QEMU | Redox build system |

Note: the standalone `Starry-OS/StarryOS` repository (last commit 2026-03-09) is no longer where development happens.
The `starry-kernel` crate (v0.12.1, 2026-09-22) points to `rcore-os/tgoskits`, which contains StarryOS, ArceOS and Axvisor in one workspace.

## Runtime-critical Linux system calls present in source

Presence of a dispatch entry, not proof of complete semantics.

| System call | Why runtimes need it | StarryOS | Asterinas |
|---|---|---|---|
| `mmap`/`munmap`/`mprotect`/`mremap`/`madvise` | heaps, GC, JIT code | ✅ | ✅ |
| `brk` | malloc | ✅ | ✅ |
| `clone`/`clone3`/`futex`/`set_tid_address` | threads (pthread, Go, JVM) | ✅ | ✅ |
| `rt_sigaction`/`rt_sigreturn` | JVM, .NET, Go, Dart fault handlers | ✅ | ✅ |
| `execve`/`wait4` | process management | ✅ | ✅ |
| `riscv_flush_icache` | JIT on RISC-V (glibc `__riscv_flush_icache`) | ✅ (`sys.rs:1167`) | ❌ |
| `membarrier` | .NET, OpenJDK, V8 | ✅ | ❌ |
| `shmget` | SysV shared memory | ✅ | ❌ |
| `io_uring_setup` | modern I/O runtimes | ✅ | ❌ |
| `memfd_create` | JIT dual-mapping, Wayland | ✅ | ✅ |
| `epoll_pwait`, `socket`, `prlimit64`, `sched_setaffinity` | event loops, networking, Go | ✅ | ✅ |

## Evaluation against the requested criteria

| Criterion | StarryOS | Asterinas | ArceOS alone | rCore | Redox |
|---|---|---|---|---|---|
| RV64 + QEMU virt + OpenSBI | ✅ documented, CI | ✅ Tier 2 | ✅ | ✅ | ✅ |
| Sv39, physical allocator | ✅ (`components/axcpu/src/arch/riscv64/paging`) | ✅ | ✅ | ✅ | ✅ |
| User mode, isolation, ELF | ✅ | ✅ | ❌ (unikernel) | ✅ | ✅ |
| Linux syscall compatibility | ✅ broad | ✅ broad, fewer RISC-V-specific calls | ❌ | ❌ | ❌ (own ABI) |
| musl static / dynamic | ✅ Alpine boots (see 20) | documented | ❌ | ❌ | relibc instead |
| glibc | see 20 | documented | ❌ | ❌ | ❌ |
| Threads, futex, TLS, signals | ✅ in source | ✅ in source | partial | partial | own |
| SMP | ✅ (`max_cpu_num = 4` in test config) | ✅ | ✅ | ❌ | ✅ |
| VirtIO, networking, filesystems | ✅ | ✅ | ✅ | partial | ✅ |
| JIT readiness (`mprotect`, icache flush, `membarrier`) | ✅ in source; tested in 20 | missing icache/membarrier | ❌ | ❌ | ❌ |
| Licence fit for a new project | Apache-2.0: permissive | MPL-2.0: file-level copyleft | permissive option | GPL-3.0 | MIT |
| Integration effort for RISC-V | Low: RISC-V is the default target | Medium: RISC-V is Tier 2, Docker build | High: no processes | High | Very high: every runtime needs porting |

## Recommendation

**A. Adopt StarryOS (from the TGOSKits monorepo) as the primary kernel foundation**, pinned to a commit,
with Aarohan-specific work kept in separate crates and a patch queue. Reasons:

1. It already speaks the Linux RISC-V system-call ABI, including the RISC-V and JIT-specific calls
   (`riscv_flush_icache`, `membarrier`) that Asterinas lacks.
2. RISC-V is its default and most-tested architecture; Asterinas lists RISC-V as Tier 2 and is prioritising x86-64 VMs in 2026.
3. It boots an unmodified Alpine (musl) userland, so existing riscv64 Linux binaries and toolchains apply directly.
4. Apache-2.0 is the most permissive licence among the Linux-compatible candidates.
5. The ArceOS component crates (paging, drivers, filesystems, networking) come with it, so option C happens inside option A without assembling a new kernel.

Asterinas is the strongest alternative (more mature security architecture, larger test suite on x86).
Revisit it if StarryOS stalls or if confidential-computing isolation becomes a requirement.
Options D (grow the Aarohan C kernel) and Redox are rejected for the "run existing SDKs" goal; see [04](04_KERNEL_INTEGRATION_STRATEGY.md).
