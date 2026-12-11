# AAROHAN OS

[![CI](https://github.com/codingnoobno1/aarohan_os/actions/workflows/ci.yml/badge.svg)](https://github.com/codingnoobno1/aarohan_os/actions/workflows/ci.yml)

A RISC-V 64-bit operating system that runs unmodified Linux riscv64 programs.

Aarohan is built on **StarryOS**, a Linux-compatible kernel written in Rust, from the
[TGOSKits](https://github.com/rcore-os/tgoskits) repository. Aarohan pins an exact upstream commit,
keeps its own kernel changes as a small patch queue, and adds its userland on top.
The reasons are in the [kernel audit](docs/riscv_kernel_audit/00_EXECUTIVE_SUMMARY.md).

## Status

Milestone F1 (adopt the foundation) is in progress; the plan is in the
[roadmap](docs/riscv_kernel_audit/24_IMPLEMENTATION_ROADMAP.md).

C programs built with musl, POSIX threads, Rust `std` programs and C/Rust calls in both directions behave
the same as on Linux in the [pilot](pilot/README.md). Programs linked with a glibc built for the RVA23
profile, such as Ubuntu 26.04's, do not work yet. No other language runtime has been tested.

## Layout

| Path | Purpose |
|---|---|
| `third_party/tgoskits` | StarryOS, as a git submodule at the pinned commit |
| `third_party/pins.env` | Pinned versions of the rootfs, toolchains and tools |
| `patches/tgoskits/` | Aarohan's kernel patch queue (empty today) |
| `scripts/` | Setup, toolchain build and patch-queue tooling |
| `pilot/` | Programs run on StarryOS and Linux, compared check by check |
| `kernel-c/` | The original C kernel, kept for bring-up and teaching |
| `docs/` | Audit and design documents |

## Build and test

On Ubuntu 26.04, including WSL (clone into the Linux home folder, not `/mnt/c`):

```sh
scripts/setup-ubuntu.sh           # once: packages, Rust (uses sudo)
scripts/build-musl-toolchain.sh   # once: musl cross toolchain from source, 10-40 minutes
pilot/run_all.sh                  # build StarryOS, boot it in QEMU, compare with Linux
```

You do not need to initialise the submodule by hand; `pilot/run_all.sh` does it.
For the C kernel, see [kernel-c/README.md](kernel-c/README.md).

## CI/CD

| Workflow | Runs on | Does |
|---|---|---|
| [ci.yml](.github/workflows/ci.yml) | pull requests, pushes to `main`, `v*` tags | Builds the C kernel on Linux and Windows and boot-tests it; tags publish a release |
| [pilot.yml](.github/workflows/pilot.yml) | nightly, on demand, and pull requests that touch the foundation | Builds StarryOS and runs the pilot against Linux |

GitHub runs the nightly schedule only once `pilot.yml` is on the default branch.
