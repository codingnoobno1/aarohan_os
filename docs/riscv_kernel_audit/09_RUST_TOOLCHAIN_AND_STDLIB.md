# 09 — Rust toolchain and standard library

## Layer A: kernel Rust (`no_std`)

StarryOS is built for `riscv64gc-unknown-none-elf` with `core` + `alloc`, a global allocator and panic handler from
ArceOS modules, and arch assembly in `components/axcpu`. Pinned toolchain: `nightly-2026-11-13` (TGOSKits `rust-toolchain.toml`).
Aarohan adds no kernel Rust in this milestone.

## Layer B: userspace Rust

Decision: **use the existing upstream targets, no custom target.**

| Target | Upstream tier | Use |
|---|---|---|
| `riscv64gc-unknown-linux-musl` | Tier 2 (since 2025-11) | **Default**: static binaries, matches Alpine userland |
| `riscv64gc-unknown-linux-gnu` | Tier 2 with host tools | glibc systems; needed later for native `rustc`/`cargo` |

The pilot builds `hello_std` with Rust stable 1.100.1 for `riscv64gc-unknown-linux-musl`, linked by `riscv64-linux-musl-gcc`, and runs the
unmodified binary on Linux (QEMU user) and StarryOS. It covers heap, `HashMap`/`String`, `env::var`/`args`, `fs`, threads + `Mutex`,
`Instant`/`sleep` and `process::Command` (fork/exec/wait). Networking and `std::net` are NOT TESTED yet.

## Layer C: native Rust development on the OS

| Item | Requirement | Status |
|---|---|---|
| `rustc`/`cargo` on riscv64 | upstream ships `riscv64gc-unknown-linux-gnu` host tools | DOCUMENTED BUT UNVERIFIED on StarryOS |
| Needs | glibc dynamic linking, `dlopen` (proc macros), large file-backed `mmap`, threads, `fork`/`exec`, networking for crates.io | glibc dynamic start is tested; the rest is NOT TESTED |
| rustup | needs HTTPS + filesystem | NOT TESTED |
| Self-hosting | above + several GB RAM/disk | out of scope this milestone (Redox reports rustc/cargo running on its own OS, showing it is feasible) |

Recommendation: cross-compile on a Linux host until the glibc + `dlopen` + networking rows are verified on StarryOS.
