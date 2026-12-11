# 04 — Kernel integration strategy

## Decision

**Status: accepted 2026-12-12 (D1).** Implemented in milestone F1.

**Adopt StarryOS, from the TGOSKits monorepo pinned at `47cadea430a68928049d7396cef4b01284233dcd`, as the kernel foundation (option A).**
Keep the existing Aarohan C kernel as a separate bring-up and teaching kernel. Build Aarohan's own value in userspace and in a small, upstreamable kernel patch queue.

## Evidence

| Claim | Evidence |
|---|---|
| Runs unmodified Linux riscv64 programs | Pilot: 7 of 8 programs identical to Linux, check by check, on StarryOS ([20](20_TEST_AND_BENCHMARK_RESULTS.md)) |
| Has every system call the pilot needs | 42/42 present in dispatch (`syscall_coverage.json`); Asterinas lacks 4 by name, including `riscv_flush_icache` |
| User/kernel isolation and W^X | `isolation_test` on StarryOS: all 11 checks pass |
| Builds reproducibly without the vendor container | This audit: built from a clean WSL with toolchains from source and Ubuntu packages |
| Active upstream with a RISC-V test suite | TGOSKits commits daily; riscv64 suite in `test-suit/starryos` |
| Permissive licence | Apache-2.0 |

## Options considered

| Option | Verdict | Reason |
|---|---|---|
| A. StarryOS (TGOSKits) | **Selected** | Above |
| B. Asterinas | Strong alternative, not now | RISC-V Tier 2; Docker-based build; lacks `riscv_flush_icache`/`membarrier`; 2026 priority is x86-64 VMs |
| C. Assemble from ArceOS components | Rejected as a separate effort | StarryOS already is ArceOS components plus a Linux syscall layer; assembling another would duplicate it |
| D. Grow the Aarohan C kernel | Rejected as the product kernel | Missing rows 5–18 of [01](01_EXISTING_PROJECT_AUDIT.md): years of work to reach what the pilot already shows |
| E. Linux kernel + Aarohan userland | Fallback | Fastest route to every SDK; not "from scratch". Keep as the reference and fallback if StarryOS stalls |

No combination of complete kernels is proposed.

## How Aarohan uses StarryOS

1. `third_party/tgoskits` as a git submodule at the pinned commit; `patches/tgoskits/` as a numbered patch queue (empty today).
2. Aarohan's first kernel contribution: **user vector-extension (V) context support** in `components/axcpu/src/arch/riscv64` (`sstatus.VS`, `v0–v31`, `vtype`, `vl`, `vstart`, `vcsr`; lazy save on `VS=Dirty`; report V in `riscv_hwprobe`). Needed for RVA23 userlands. Send upstream.
3. Aarohan userland on top: `libaarohan` (C ABI), `aarohan-sdk` (Rust), `sdk` manager, `aarohan-agentd` ([16](16_NATIVE_API_ARCHITECTURE.md)–[18](18_SDK_PLUGIN_ARCHITECTURE.md)).
4. CI: keep the existing C-kernel checks; add the pilot (`pilot/run_all.sh`) as a nightly job (kernel build takes about 4 minutes cold).
