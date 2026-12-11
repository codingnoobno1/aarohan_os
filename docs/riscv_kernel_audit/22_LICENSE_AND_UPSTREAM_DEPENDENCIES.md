# 22 — Licences and upstream dependencies

| Component | Licence | Use in Aarohan | Obligations |
|---|---|---|---|
| Aarohan OS (this repo) | none declared yet | — | **Open decision**: choose a licence (Apache-2.0 recommended to match the kernel foundation) |
| TGOSKits / StarryOS / ArceOS components | Apache-2.0 (ArceOS standalone: choice of GPL-3.0/Apache-2.0/MulanPSL-2.0) | kernel foundation, unmodified, pinned | keep NOTICE/LICENSE, state changes in patches |
| Alpine Linux rootfs | many (GPL-2.0 busybox, MIT musl, ...) | test userland only | redistributing images carries each package's obligations |
| OpenSBI | BSD-2-Clause | firmware (from QEMU/distro) | attribution |
| musl | MIT | userspace libc, static linking | attribution |
| glibc | LGPL-2.1+ | dynamic only in tests | dynamic linking keeps app licences free; static linking would impose LGPL relinking terms |
| GCC (musl-cross-make build) | GPL-3.0 with runtime exception | build tool | none for compiled programs |
| LLVM/Clang | Apache-2.0 with LLVM exception | build tool | none for compiled programs |
| Rust std | MIT/Apache-2.0 | linked into Rust programs | attribution |
| Asterinas (not adopted) | MPL-2.0 | — | file-level copyleft if adopted later |
| rCore-Tutorial (reference only) | GPL-3.0 | no code copied | — |

All pinned commits are in `upstream_dependencies.json`.
