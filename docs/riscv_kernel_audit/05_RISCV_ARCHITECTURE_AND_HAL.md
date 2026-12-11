# 05 — RISC-V architecture and HAL

## ISA baseline

| Layer | Aarohan C kernel | StarryOS | Required by mainstream userlands |
|---|---|---|---|
| Kernel build target | `rv64imac` (+Zicsr/Zifencei), `lp64` | `riscv64gc-unknown-none-elf` | — |
| User programs | none | RV64GC, `lp64d` (Alpine riscv64) | RV64GC `lp64d` (Debian, Alpine, Fedora); Ubuntu 25.10+ requires **RVA23** |
| FPU context save/restore | no | yes (runs Alpine FP code) | required |
| Vector (V) | no | not audited | optional today; RVA23 includes V |

Decision: **target RV64GC / lp64d for userspace now, plan for RVA23**. 32-bit or FPU-less cores (for example a VEGA ET1031-class RV32IMAC part)
cannot run any of the runtimes in [19](19_RUNTIME_CAPABILITY_MATRIX.md); they are an embedded target, not the general-purpose OS target.

## Firmware and boot

| Item | Choice | Status |
|---|---|---|
| M-mode firmware | OpenSBI `fw_dynamic` (QEMU `-bios default`) | VERIFIED (Aarohan; StarryOS boots on QEMU default firmware) |
| RustSBI | Not needed on QEMU; consider for boards whose vendor firmware is poor | NOT TESTED |
| Bootloader for boards | U-Boot (`cargo xtask starry uboot` exists upstream) | NOT TESTED |
| SBI extensions used | base, TIME, DBCN, HSM (SMP), IPI/RFENCE (remote TLB/icache) | base/TIME/DBCN VERIFIED in Aarohan; HSM/RFENCE are StarryOS's |

## HAL

StarryOS uses ArceOS's layered HAL: `components/axcpu` (traps, context switch, Sv39 paging for riscv64 in
`src/arch/riscv64/paging/stage1.rs`), `platforms/` (QEMU virt, boards), `drivers/` (virtio, NVMe, serial, PLIC/AIA).
TGOSKits' riscv64 tests cover both interrupt controllers (`riscv64-serial-irq/{plic,aia}`).

Aarohan's `kernel/riscv.h` and `kernel/sbi.c` are a subset of this and are not carried over.
