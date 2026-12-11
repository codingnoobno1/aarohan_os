# 23 — Migration and versioning plan

## Branches

| Branch | Purpose | Status |
|---|---|---|
| `main` | untouched original upload | unchanged |
| `m0-m1-boot-to-c`, `m2-traps-timer` | the C bring-up kernel (PRs #1, #2) | kept; becomes `legacy/c-kernel` after merge |
| `riscv-kernel-audit` | this audit, the pilot scripts and docs | local only, not pushed |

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

## Upstream tracking

- Bump the TGOSKits pin deliberately (monthly), re-run the full pilot and the upstream riscv64 suite, and record results in `test_results.json`.
- Keep the patch queue small; send fixes upstream.
- Version Aarohan releases as `aarohan-<semver>` with the kernel pin recorded in the release notes.
- The C ABI (L2) uses ELF symbol versions; RPC methods carry `vN` in their names (doc 16).
