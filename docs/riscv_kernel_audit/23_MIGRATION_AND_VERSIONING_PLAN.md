# 23 — Migration and versioning plan

## Branches

| Branch | Purpose | Status |
|---|---|---|
| `main` | untouched original upload | unchanged |
| `m0-m1-boot-to-c`, `m2-traps-timer` | the C bring-up kernel (PRs #1, #2) | kept; the C kernel continues in `kernel-c/` |
| `riscv-kernel-audit` | this audit, the pilot scripts and docs (PR #3) | pushed |
| `f1-adopt-starryos` | milestone F1: submodule, patch queue, pinned build, nightly pilot | stacked on `riscv-kernel-audit` |

## Repository layout after adoption

```
aarohan_os/
  kernel-c/             existing C kernel (moved, still built and tested in CI)
  third_party/tgoskits  git submodule pinned to an exact commit
  patches/tgoskits/     numbered patch queue applied on top (empty today)
  userland/             Aarohan userspace: sdk CLI, agentd, libaarohan (C ABI), Rust SDK
  pilot/                foundation tests (this milestone)
  docs/                 audit and design docs
```

## How the pin works

| Input | Pinned by |
|---|---|
| StarryOS source | submodule commit `third_party/tgoskits`, plus `patches/tgoskits/` |
| Kernel Rust nightly and crates | upstream's `rust-toolchain.toml` and `Cargo.lock` at that commit |
| Guest rootfs | `ROOTFS_REGISTRY` in `third_party/pins.env`. Upstream's default registry is a file on the moving `main` branch of `tgosimages`, so without this the same kernel commit could boot a different userland later |
| musl toolchain, Rust stable, cargo-binutils | `third_party/pins.env` |
| QEMU, OpenSBI, glibc cross packages | **not pinned**: whatever Ubuntu 26.04 currently ships |

To bump the kernel: check out the new commit in `third_party/tgoskits`, `git add` it, run
`scripts/tgoskits.sh prepare` (it stops if a patch no longer applies), then `pilot/run_all.sh`.

## Upstream tracking

- Bump the TGOSKits pin deliberately (monthly), re-run the full pilot and the upstream riscv64 suite, and record results in `test_results.json`.
- Keep the patch queue small; send fixes upstream.
- Version Aarohan releases as `aarohan-<semver>` with the kernel pin recorded in the release notes.
- The C ABI (L2) uses ELF symbol versions; RPC methods carry `vN` in their names (doc 16).
