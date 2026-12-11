# 25 — Blockers and open decisions

## Blockers found

| ID | Blocker | Impact | Next step |
|---|---|---|---|
| AAR-K1 | StarryOS saves FP state but not vector (V) state for user tasks: no `sstatus.VS` handling in `components/axcpu/src/arch/riscv64` | Any RVA23-built userland (Ubuntu 25.10+, its glibc, likely future vendor SDK builds) dies with SIGILL | Implement V context save/restore; upstream PR |
| AAR-B1 | Upstream build needs `riscv64-linux-musl-gcc`; the official container downloads it prebuilt from musl.cc | Supply-chain risk; no Docker in this environment | Build from source with musl-cross-make (done: GCC 14.3.0; GCC 9.4.0 default fails on host GCC 15; `-j28` ran out of RAM on 7 GB, `-j6` worked) |
| AAR-B2 | Undocumented host dependencies: `libudev-dev`; `cargo-binutils` needed for `rust-objcopy` | First-build failures | Documented in [03](03_UPSTREAM_REPOSITORY_ANALYSIS.md); send README fix upstream |
| AAR-B3 | `riscv64gc-unknown-linux-musl` (Rust) does not default to static linking | Rust binaries came out dynamic and failed (exit 127) | `-C target-feature=+crt-static` in `pilot/scripts/build.sh` |
| AAR-T1 | QEMU 10.2.1 used; upstream recommends 11.1.1 | None observed | Re-run with 11.1.1 before relying on timing data |
| AAR-T2 | Asterinas not booted (Docker-only official build) | Comparison is source-level for Asterinas | Run its riscv64 CI workflow locally if it becomes a candidate again |
| AAR-T3 | StarryOS's own riscv64 suite results | See [20](20_TEST_AND_BENCHMARK_RESULTS.md) | — |

## Open decisions for the team

| # | Decision | Recommendation | Status |
|---|---|---|---|
| D1 | Adopt StarryOS (TGOSKits) as the foundation | Yes (doc 04) | **Accepted 2026-12-12** |
| D2 | Licence for Aarohan's own code | Apache-2.0, to match the foundation | **Open**: the copyright holder has to choose; blocks nothing technical, but needed before outside contributions or binary releases |
| D3 | Target ISA profile for the userland | RV64GC now; RVA23 after AAR-K1 | Open |
| D4 | Rootfs base | Alpine (musl) now; consider Debian riscv64 (glibc, RV64GC) for SDK compatibility | Open |
| D5 | What to do with the C kernel and PRs #1/#2 | Merge them, then move the C kernel to `kernel-c/` as the teaching/bring-up kernel | Moved on the F1 branch; PRs not merged yet |
| D6 | Is VEGA hardware a target for the general-purpose OS? | Only RV64GC-class VEGA parts; RV32/no-FPU parts are embedded targets | Open |
| D7 | Push the `riscv-kernel-audit` branch and open a PR | — | **Done 2026-12-12**: PR #3 |
