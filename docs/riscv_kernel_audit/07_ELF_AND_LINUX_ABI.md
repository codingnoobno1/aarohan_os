# 07 — ELF and Linux ABI

## Decision

Use the **standard RISC-V ELF psABI and the Linux riscv64 system-call ABI** unchanged. No custom ABI.
Existing `riscv64gc-unknown-linux-{musl,gnu}` binaries should run without modification; the pilot tests exactly that.

## psABI checklist (LP64D)

| Item | Rule | How it is exercised |
|---|---|---|
| Calling convention | args in `a0–a7`, FP args in `fa0–fa7`, return in `a0/a1` (`fa0/fa1`) | every pilot binary; `c_calls_rust` passes a two-`double` struct by value |
| Callee-saved | `s0–s11`, `fs0–fs11`, `sp` | compiler-generated code across C/Rust boundary |
| Stack alignment | 16 bytes at call | kernel sets up initial stack (`argc/argv/envp/auxv`) |
| FP ABI | `lp64d`: hard-float, needs FPU state save on context switch | `stdio_test` prints `%.2f`; `pthread_test` runs on several harts |
| Struct layout | C rules; Rust needs `#[repr(C)]` | `AarohanPoint` |
| TLS | variant I, `tp` points at TCB; kernel must honour `CLONE_SETTLS` | `pthread_test` `__thread` check, Rust threads |
| Relocations / PIC | static non-PIE (`ET_EXEC`, loads at `0x10000`), static-PIE, dynamic `ET_DYN` | static and dynamic musl, dynamic glibc variants |
| Dynamic linking | `PT_INTERP` = `/lib/ld-musl-riscv64.so.1` (musl) or `/lib/ld-linux-riscv64-lp64d.so.1` (glibc) | `stdio_test.dyn`, `stdio_test.glibc` |
| Auxiliary vector | `AT_PHDR`, `AT_ENTRY`, `AT_PAGESZ`, `AT_RANDOM`, `AT_HWCAP`, `AT_BASE` | required by both libcs; implicitly tested |
| vDSO | `__vdso_clock_gettime`, `__vdso_flush_icache` (optional; libcs fall back to syscalls) | not tested |

## System-call ABI

`ecall` with number in `a7`, args `a0–a5`, result in `a0` (negative errno). Numbers follow `asm-generic/unistd.h`
plus RISC-V `riscv_flush_icache` (259) and `riscv_hwprobe` (258). StarryOS dispatches 302 distinct numbers;
the coverage used by the pilot is recorded in `syscall_coverage.json`.
