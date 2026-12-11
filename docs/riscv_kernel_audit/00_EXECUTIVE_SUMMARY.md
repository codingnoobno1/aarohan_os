# 00 — Executive summary

**Date:** 2026-12-11 · **Branch:** `riscv-kernel-audit` (local, not pushed) · **Scope:** audit, upstream evaluation, foundation pilot. No runtime porting.

## Findings

1. **The existing Aarohan kernel** (C, about 600 lines of kernel code) correctly boots on OpenSBI, prints, handles traps and runs a timer, all tested in CI.
   It has no memory management, user mode, system calls, files or threads, so it cannot run any standard program ([01](01_EXISTING_PROJECT_AUDIT.md)).
2. **StarryOS, now developed inside the TGOSKits monorepo** (Apache-2.0, RISC-V as its default target, Linux system-call ABI with 302 dispatch entries),
   is the best foundation. Asterinas is the runner-up: RISC-V is Tier 2 there, and it lacks `riscv_flush_icache` and `membarrier`. Redox and rCore use their own ABIs ([02](02_RUST_KERNEL_COMPARISON.md)).
3. **The pilot ran unmodified riscv64 Linux binaries on StarryOS** and compared them check by check with Linux ([20](20_TEST_AND_BENCHMARK_RESULTS.md)):

| Requirement (Phase 12) | Result |
|---|---|
| 1. Rust kernel boots on RV64 QEMU | ✅ VERIFIED |
| 2. Physical memory allocation | ✅ VERIFIED (all programs run; 455 MB free of 511 MB at test start) |
| 3. Sv39 virtual memory | ✅ VERIFIED (per-process spaces, W^X, NX) |
| 4. User-mode execution | ✅ VERIFIED |
| 5. Static C program | ✅ 22/22 checks |
| 6. stdin/stdout (`printf`, `scanf`, `getchar`, `fgets`) | ✅ |
| 7. `malloc`/`free` (incl. 1 MiB `realloc`, 2,000-alloc churn) | ✅ |
| 8. Process termination (`exit`, signals, `wait4`) | ✅ |
| 9. Rust userspace program (std: threads, fs, env, time, process) | ✅ 9/9 |
| 10. C calls Rust through the C ABI | ✅ 5/5 |
| 11. Rust calls a C library (with callback) | ✅ 2/2 |
| 12. Bad user memory access cannot harm the kernel | ✅ 4/4 fault cases kill only the process |
| 13. Reproducible automated tests | ✅ `pilot/run_all.sh` → `test_results.json` |
| Extra: dynamic musl | ✅ 22/22 |
| Extra: pthreads + TLS | ✅ 4/4 |
| Extra: JIT code pattern (`mprotect` RX + `riscv_flush_icache`) | ✅ single hart |
| Extra: dynamic glibc (Ubuntu, RVA23) | ❌ BLOCKED: StarryOS has no user vector-extension state (AAR-K1) |

4. **StarryOS's own riscv64 suite** on this machine: 5/6 cases pass; 455/458 system tests pass, including 268 LTP system-call tests. The 3 failures are USB device tests, probably caused by the QEMU version.
5. **Main kernel gap:** vector (V) context for user tasks. Without it, RVA23 userlands (Ubuntu 25.10+) cannot run. RV64GC userlands (Alpine, Debian) work.
6. **Supply chain:** upstream's container downloads a prebuilt musl cross compiler from musl.cc. This audit built it from source instead (musl-cross-make, GCC 14.3.0).

## Recommendation

Adopt **StarryOS (TGOSKits, pinned `47cadea4`)** as the kernel foundation. Keep the C kernel as the bring-up/teaching kernel.
Build Aarohan's value in userspace: the C ABI, the Rust SDK, the SDK manager and the agent broker ([04](04_KERNEL_INTEGRATION_STRATEGY.md), [16](16_NATIVE_API_ARCHITECTURE.md)–[18](18_SDK_PLUGIN_ARCHITECTURE.md)).
The first kernel contribution should be AAR-K1 (vector context), sent upstream.

## Next milestones

F1: adopt (submodule, patch queue, licence, nightly pilot CI) → F2: vector context (AAR-K1) → F3: libc-test/LTP, C++, RV64GC glibc →
F4: `dlopen` + `libaarohan` C ABI → F5: Go and Python → F6: JIT readiness (signals, `membarrier`, multi-hart icache) → F7: OpenJDK.
Details: [24](24_IMPLEMENTATION_ROADMAP.md); blockers and decisions: [25](25_BLOCKERS_AND_OPEN_DECISIONS.md).

## Not claimed

No language runtime other than C and Rust binaries has been run on StarryOS. JVM, .NET, Go, Python, Node, Dart and Flutter are NOT TESTED ([19](19_RUNTIME_CAPABILITY_MATRIX.md)).
Asterinas was evaluated from source only.
