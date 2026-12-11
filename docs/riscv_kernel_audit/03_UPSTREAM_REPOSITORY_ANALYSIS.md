# 03 — Upstream repository analysis

All clones made 2026-12-11 in WSL (`~/aarohan-lab/upstream`), shallow (`--depth 1`). Pins are the HEAD commits below.

| Repository | Pinned commit | Commit date | Licence | Notes |
|---|---|---|---|---|
| [rcore-os/tgoskits](https://github.com/rcore-os/tgoskits) | `47cadea430a68928049d7396cef4b01284233dcd` | 2026-12-11 | Apache-2.0 | **Selected.** Monorepo: `os/StarryOS`, `os/arceos`, `os/axvisor`, `components/`, `drivers/`, `fs/`, `net/`, `memory/`, `platforms/`, `test-suit/`, `xtask/` |
| [Starry-OS/StarryOS](https://github.com/Starry-OS/StarryOS) | `2e075accf4fb0aefdd1d252ebd9ccf29727d9923` | 2026-03-09 | Apache-2.0 | Superseded by TGOSKits (crate metadata points there) |
| [arceos-org/arceos](https://github.com/arceos-org/arceos) | `8d2e6f97efc4a67359b99db5e519a55b7067b524` | 2026-04-29 | GPL-3.0 / Apache-2.0 / MulanPSL-2.0 | Also vendored in TGOSKits as `os/arceos` |
| [asterinas/asterinas](https://github.com/asterinas/asterinas) | `b995536e38d08dd850ff82ef6146aa8e63cbba47` | 2026-12-11 | MPL-2.0 | `.github/workflows/test_riscv.yml` exists; RISC-V Tier 2 |
| [rcore-os/rCore-Tutorial-v3](https://github.com/rcore-os/rCore-Tutorial-v3) | `c91bd3752b53ff48555aef4e3c7b8d5ddc8ee6e1` | 2026-07-03 | GPL-3.0 | Teaching reference |
| [redox-os/kernel](https://gitlab.redox-os.org/redox-os/kernel) | `85743b656f69ced98f0236d08f284ef12f2620ab` | 2026-12-01 | MIT | `src/arch/riscv64` present |
| [richfelker/musl-cross-make](https://github.com/richfelker/musl-cross-make) | `33ed1915d664` | — | MIT | Builds the musl cross toolchain from source (GCC 14.3.0, binutils 2.44, musl 1.2.6) |

## How the TGOSKits pieces fit

```
tgoskits/
  os/StarryOS/kernel      Linux syscall layer, processes, signals, VFS glue  (158k lines)
  os/arceos               ArceOS runtime modules used by Starry              (53k)
  components/             axcpu (incl. riscv64 Sv39 paging), sync, alloc...  (240k)
  memory/ fs/ net/ drivers/ platforms/                                       (468k)
  test-suit/starryos      QEMU system tests (C programs, LTP subset, OpenRC)
  xtask/ scripts/axbuild  `cargo xtask starry {build,qemu,test,rootfs}`
```

## Build findings (WSL Ubuntu 26.04, no Docker)

| Step | Result | Fix / note |
|---|---|---|
| `cargo xtask starry --help` | Failed first: `libudev-sys` needs `libudev.pc` | `apt install libudev-dev` (not in README's non-container steps) |
| `cargo xtask starry rootfs --arch riscv64` | OK | Downloads Alpine riscv64 rootfs from `rcore-os/tgosimages` registry |
| `cargo xtask starry test qemu --arch riscv64` | Failed first: `lwprintf-rs` build script runs `riscv64-linux-musl-gcc -print-sysroot` | The official container downloads prebuilt `*-linux-musl-cross.tgz` from musl.cc. This audit builds the toolchain from source with musl-cross-make instead |
| musl-cross-make default (GCC 9.4.0) | Failed: does not build with host GCC 15.2 | Pinned `GCC_VER = 14.3.0` |
| QEMU version | Ubuntu 10.2.1 (project recommends 11.1.1) | See [20](20_TEST_AND_BENCHMARK_RESULTS.md) for whether this mattered |

## Policy

- Upstream source is never edited in place. Aarohan changes live in `patches/tgoskits/` (none needed so far)
  and Aarohan code lives in this repository.
- Every upstream is referenced by full commit hash in `upstream_dependencies.json`.
