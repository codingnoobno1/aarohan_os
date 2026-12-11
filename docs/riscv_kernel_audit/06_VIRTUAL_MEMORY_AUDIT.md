# 06 — Virtual memory audit and runtime readiness

## Status

"Aarohan" = the existing C kernel. "StarryOS" = from source reading plus the pilot tests in [20](20_TEST_AND_BENCHMARK_RESULTS.md).

| Capability | Aarohan | StarryOS |
|---|---|---|
| Sv39 | MISSING | IMPLEMENTED (`axcpu/src/arch/riscv64/paging`) |
| Per-process address spaces | MISSING | IMPLEMENTED |
| Kernel/user isolation | MISSING | Pilot `isolation_test` (see 20) |
| `mmap`/`munmap`/`mprotect`/`brk` | MISSING | dispatch present; exercised by pilot |
| Shared memory (`shmget`, `MAP_SHARED`, `memfd_create`) | MISSING | dispatch present; NOT TESTED by pilot |
| File-backed mappings | MISSING | NOT TESTED by pilot |
| Guard pages, stack growth | MISSING | NOT TESTED by pilot |
| Copy-on-write (`fork`) | MISSING | `fork` exercised by pilot (`isolation_test`); COW not measured |
| Demand paging | MISSING | NOT TESTED |
| Executable memory, W^X | MISSING | Pilot: RW→RX `mprotect`, write-to-RX fault |
| TLB invalidation | MISSING | implicit in `mprotect`/`munmap` tests |
| Instruction-cache sync | MISSING | Pilot: `riscv_flush_icache` + call generated code |
| Multi-hart sync (remote fences) | MISSING | SMP 4 in tests; cross-hart JIT shootdown NOT TESTED |

## Which runtime needs what

✅ required · ◐ used if present / for full features · – not needed

| Capability | C apps | Rust std | Go | Python | JVM interp. | JVM JIT | Dart VM | V8 | CoreCLR | Native AOT | LLVM/GCC |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Sv39 + per-process spaces | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| `brk` | ✅ (musl malloc) | ✅ | – | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| anonymous `mmap`/`munmap` | ◐ (large allocs) | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| `mprotect` | ◐ | ✅ (stack guard) | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ◐ |
| Guard pages / stack growth | ◐ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ◐ |
| File-backed `mmap` | – | – | – | ✅ (shared libs) | ✅ (CDS, libs) | ✅ | ✅ | ◐ | ✅ | – | ✅ (dyn libs, lld) |
| `MAP_SHARED` / `memfd` | – | – | – | ◐ | ◐ | ◐ | ✅ (dual-mapped code) | ◐ | ✅ (double mapping) | – | – |
| COW `fork` | ◐ | ◐ | – | ✅ (subprocess) | ◐ | ◐ | – | – | – | – | ✅ (make, driver) |
| Executable memory + W^X flip | – | – | – | – | ◐ (template interp.) | ✅ | ✅ | ✅ | ✅ | – | – (except LLVM JIT) |
| icache flush (`riscv_flush_icache`) | – | – | – | – | ✅ | ✅ | ✅ | ✅ | ✅ | – | – |
| Remote fences (multi-hart) | – | – | ✅ | – | ✅ | ✅ | ✅ | ✅ | ✅ | ◐ | – |
| `membarrier` | – | – | – | – | ◐ | ✅ | ◐ | ✅ | ✅ | – | – |
| Demand paging | ◐ | ◐ | ✅ (large reservations) | ◐ | ✅ (heap reservation) | ✅ | ✅ | ✅ | ✅ | ◐ | ◐ |

Implementation rule for this milestone: only Sv39, per-process spaces, `brk`, anonymous `mmap`, `mprotect`, W^X and icache sync are needed,
and StarryOS already provides them, so the pilot verifies rather than implements.
