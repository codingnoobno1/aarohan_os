# 01 — Existing project audit (Aarohan OS)

Audited branch: `m2-traps-timer` (commit `2a28a8c`), audit branch `riscv-kernel-audit`.
Language: C11 + RISC-V assembly, built with LLVM (clang/ld.lld). 1,316 lines in the repository in total.

## Evidence used

| Evidence | Result |
|---|---|
| GitHub Actions run [48794971854](https://github.com/codingnoobno1/aarohan_os/actions/runs/48794971854) (Ubuntu 24.04, clang 18) | build `-Werror`, `make check`, `make check-fault`: all pass |
| GitHub Actions, Windows, `build.ps1` `-Werror` | pass |
| Local WSL Ubuntu 26.04, clang 21.1.8, QEMU 10.2.1 (this audit) | `make check` and `make check-fault`: all checks `ok`; `-march` probe selected `rv64imac_zicsr_zifencei` |
| Local Windows, clang 16.0.6, QEMU 9.2 | boot, breakpoint, timer and fault tests pass (see PR #1, #2) |
| Kernel image size | text 5,600 B, bss 16,448 B (16 KiB boot stack) |

## Component status

| # | Component | Status | Files / symbols | Findings |
|---|---|---|---|---|
| 1 | Kernel architecture, language | IMPLEMENTED AND VERIFIED | `kernel/*.c`, `boot/start.S` | Single-hart S-mode kernel in C, no modules, no isolation |
| 2 | RISC-V support / ISA | IMPLEMENTED AND VERIFIED | `Makefile` `MARCH`, `build.ps1` `Get-March` | RV64IMAC (+Zicsr/Zifencei when supported), `lp64` soft-float, `medany`. No F/D, no V. Not compatible with RV64GC userland FP state until FPU context exists |
| 3 | Firmware | IMPLEMENTED AND VERIFIED | `kernel/sbi.c` | OpenSBI fw_dynamic via QEMU `-bios default`; SBI base, DBCN console (legacy putchar fallback untested), TIME (legacy fallback untested). RustSBI not used |
| 4 | HAL | PARTIALLY IMPLEMENTED | `kernel/riscv.h`, `kernel/sbi.c` | CSR macros and SBI wrappers only; no driver model |
| 5 | Physical memory management | MISSING | `kernel/memory.c` (empty) | |
| 6 | Sv39/Sv48 page tables | MISSING | — | `satp` never written; kernel runs with paging off |
| 7 | Traps, exceptions, timer | IMPLEMENTED AND VERIFIED | `kernel/trap_entry.S` `trap_vector`, `kernel/trap.c` `trap_handler`, `kernel/timer.c` | Direct-mode `stvec`, full register save, breakpoint step-over, panic with register dump, 100 Hz SBI timer with late-tick accounting. No external interrupts (PLIC/AIA) |
| 8 | Kernel heap, page allocator | MISSING | — | |
| 9 | Processes, scheduling | MISSING | `kernel/scheduler.c` (empty) | |
| 10 | U/S isolation | MISSING | — | `trap.c` reports `SPP` but no U-mode exists |
| 11 | ELF loading | MISSING | — | |
| 12 | System calls | MISSING | — | `EXC_ECALL_U` defined only |
| 13 | Filesystem / VFS | MISSING | — | |
| 14 | Drivers / VirtIO | MISSING | — | Console through SBI only; no UART driver, no input |
| 15 | Networking / IPC | MISSING | — | |
| 16 | Libraries | PARTIALLY IMPLEMENTED | `kernel/printf.c` (`kprintf`, `panic`), `kernel/fdt.c` (`fdt_getprop`) | Kernel-internal only; `fdt.c` replaceable by `libfdt` or the `fdt` crate |
| 17 | Compiler/runtime integrations | MISSING | — | |
| 18 | APIs, ABIs, FFI | MISSING | — | Only the C calling convention inside the kernel |
| 19 | Build system, toolchain | IMPLEMENTED AND VERIFIED | `Makefile`, `build.ps1`, `linker.ld` | clang 16–21, GNU make or PowerShell |
| 20 | Tests, QEMU configs | IMPLEMENTED AND VERIFIED | `scripts/qemu-smoke.sh`, `.github/workflows/ci.yml` | Boot, trap self-test, timer and panic path in CI on every PR |

Paths are as they were at the time of the audit; milestone F1 moved these files into `kernel-c/`.

Other items: `os.bat` is REDUNDANT (generates the original empty skeleton). `kernel/fdt.c` and `kernel/printf.c` are REPLACEABLE WITH UPSTREAM COMPONENT.

## Conclusion

The existing kernel is a correct, tested bring-up kernel (milestones M0–M2) with none of the
facilities language runtimes need: memory management, user mode, system calls, files, threads.
Everything in rows 5–18 would have to be written. It should be kept as the project's teaching and
bring-up kernel and as the source of its CI conventions, not extended into the product kernel
(see [04](04_KERNEL_INTEGRATION_STRATEGY.md)).
