# 20 — Test and benchmark results

Environment: Windows 11 + WSL2 Ubuntu 26.04 (28 CPUs, 7 GB RAM), QEMU 10.2.1, OpenSBI from QEMU, run on 2026-12-11.

## 1. Aarohan pilot on StarryOS (`pilot/run_all.sh`)

Same unmodified ELF binaries on the Linux reference (`qemu-riscv64`) and on StarryOS (`qemu-system-riscv64 -machine virt -cpu rv64 -smp 4 -m 512M`), compared check by check.

| Program | Linux | StarryOS | Checks | Status |
|---|---|---|---|---|
| `stdio_static` (musl, static) | exit 0 | exit 0 | 22/22 identical | VERIFIED WORKING |
| `stdio_musl_dynamic` | exit 0 | exit 0 | 22/22 identical | VERIFIED WORKING |
| `stdio_glibc_dynamic` (Ubuntu glibc 2.43, RVA23) | exit 0 | **exit 132 (SIGILL)** | 0/22 | BLOCKED (AAR-K1) |
| `pthread_static` | exit 0 | exit 0 | 4/4 | VERIFIED WORKING |
| `isolation_static` | exit 0 | exit 0 | 11/11 | VERIFIED WORKING |
| `rust_std` (Rust 1.100.1, static musl) | exit 0 | exit 0 | 9/9 | VERIFIED WORKING |
| `c_calls_rust` | exit 0 | exit 0 | 5/5 | VERIFIED WORKING |
| `rust_calls_c` | exit 0 | exit 0 | 2/2 | VERIFIED WORKING |

Verdict: **PASS with one known failure** (`pilot/known_failures.txt`). 75/75 comparable checks identical; 97 checks run on Linux.

### The glibc failure, isolated

| Run | Result |
|---|---|
| Linux reference, default CPU (`max`) | pass |
| Linux reference, `-cpu rv64` | SIGILL: same failure, so the binary needs newer ISA extensions |
| Linux reference, `-cpu rva23u64` | pass |
| StarryOS, `-cpu rva23s64` | boots; still SIGILL at `vsetivli` (`0xcd817057`), `kind=IllegalInstruction` in `starry_kernel::task::user` |
| Source check | `components/axcpu/src/arch/riscv64` handles `sstatus.FS` but has no `VS` (vector) state handling |

Conclusion: StarryOS does not yet support the vector extension for user tasks, so RVA23-built userlands cannot run. RV64GC userlands (Alpine; Debian) are unaffected.

### Measurements

| Metric | Value |
|---|---|
| StarryOS cold kernel build (release, riscv64) | 225 s |
| Pilot QEMU run (cached build, boot + all programs) | 23–46 s wall |
| Guest time to network up | ~0.45 s after kernel start (`eth0: DHCP acquired address`) |
| Guest memory at test start | MemTotal 511,431 kB, MemFree 454,754 kB, MemAvailable 461,550 kB (≈57 MB used by kernel + Alpine shell) |
| Linux syscalls used by the pilot | 42 distinct (`syscall_coverage.json`); all present in StarryOS dispatch |

## 2. StarryOS's own riscv64 suite (`cargo xtask starry test qemu --arch riscv64`)

| Case | Result | Time |
|---|---|---|
| openrc | PASS | 193 s |
| pid1 | PASS | 214 s |
| pid1-exit | PASS | 174 s |
| pid1-exit-thread | PASS | 207 s |
| pid1-fault | PASS | 135 s |
| system | FAIL: 455 of 458 tests passed (268 LTP syscall tests passed); failed: `usb-audio-iso-test`, `usb-storage-test`, `usbfs-alternate-urb-lifecycle` (`libusb_init failed (-99)`) | 559 s |

Total 1,779 s, 5/6 cases pass. The three USB failures are in emulated-USB tests; Ubuntu's QEMU 10.2.1 differs from the upstream CI's 11.1.1, which is the likely cause (NOT VERIFIED). They do not affect the pilot.

## 3. Existing Aarohan C kernel

| Test | Result |
|---|---|
| `make check` (clang 21.1.8, WSL) | pass |
| `make check-fault` | pass |
| GitHub Actions (Ubuntu make, Windows build.ps1) | pass (run 48794971854) |

## Not done

Asterinas was not booted (official build requires Docker). libc-test, the full LTP, Rust std's own test suite and any SDK runtime were not run;
they are milestones F3–F7 in [24](24_IMPLEMENTATION_ROADMAP.md).
