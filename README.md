# AAROHAN OS – Prototype 0.1

A small RISC-V 64-bit kernel that runs in S-mode on top of OpenSBI, built with LLVM
and tested on the QEMU `virt` machine.

## Status

- Boots from OpenSBI at `0x80200000`, sets up a stack, zeroes `.bss`, calls `kmain(hartid, dtb)`
- Prints to the console through SBI (debug console extension, with the legacy putchar as fallback)
- `kprintf` with `%c %s %d %u %x %p`
- Supervisor trap handling: saves all registers, steps over `ebreak`, and on any other
  exception prints the cause, `sepc`, `stval` and a register dump, then panics
- 100 Hz timer tick through the SBI TIME extension, with the timebase read from the
  device tree (`/cpus/timebase-frequency`)

Next: memory management (M3), scheduler (M4).

## Requirements

- LLVM: `clang`, `ld.lld`
- QEMU with `qemu-system-riscv64` (its bundled OpenSBI is used through `-bios default`)

## Build and run

Linux, macOS, WSL or MSYS2:

```sh
make          # builds build/aarohan.elf
make run      # boots in QEMU; quit with Ctrl-A then X
make debug    # waits for gdb on :1234
make clean
```

Windows (PowerShell, no make needed):

```powershell
.\build.ps1          # build
.\build.ps1 run      # boot in QEMU; quit with Ctrl-A then X
.\build.ps1 clean
```

Set `QEMU` to point at another QEMU binary.

To check the panic path, build with `-DAAROHAN_TEST_FAULT` added to the C flags: the
kernel then reads address 0 at boot and should print a load access fault and halt.

## Layout

| Path | Purpose |
|---|---|
| `boot/start.S` | Entry point: stack, `.bss`, jump to `kmain` |
| `kernel/main.c` | `kmain`: boot info, trap self-test, starts the timer, idles |
| `kernel/trap_entry.S` | Trap vector: save/restore registers, call `trap_handler` |
| `kernel/trap.c`, `trap.h` | Interrupt and exception dispatch, register dump |
| `kernel/timer.c`, `timer.h` | Periodic tick, uptime |
| `kernel/fdt.c`, `fdt.h` | Minimal device-tree property lookup |
| `kernel/riscv.h` | CSR access macros and bit definitions |
| `kernel/sbi.c`, `sbi.h` | SBI calls (base, console) |
| `kernel/printf.c`, `kernel.h` | `kputs`, `kprintf`, `panic` |
| `kernel/memory.c`, `kernel/scheduler.c` | Placeholders for M3 and M4 |
| `linker.ld` | Memory layout |
