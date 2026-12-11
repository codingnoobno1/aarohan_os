# 08 — C standard library support

## Choice: musl first, glibc second

| libc | riscv64 | Fit | Decision |
|---|---|---|---|
| **musl** 1.2.6 | yes (`arch/riscv64`) | Linux syscall ABI, small, static linking first-class, Alpine userland already runs on StarryOS | **Primary userspace libc** |
| glibc | yes (`sysdeps/riscv`) | Needed for most vendor SDK binaries (OpenJDK builds, .NET, Dart, Flutter, Swift) | **Second**, tested via its own loader in the pilot |
| Newlib / Picolibc | yes | Bare-metal; you supply `_write`, `_sbrk`... | Only for firmware or kernel-side code; not for userspace |
| LLVM libc | partial | Still incomplete as a full hosted libc | Watch; not now |
| mlibc | ports exist | Designed for new kernels with their own ABI | Not needed: we keep the Linux ABI |

## Minimum OS interface for the requested headers (musl)

| Header / function group | System calls musl uses | Pilot coverage |
|---|---|---|
| `stdio.h` `printf`/`puts` | `writev`, `ioctl(TIOCGWINSZ)` | `stdio_test` |
| `scanf`/`getchar`/`fgets` | `read`, `readv` | `stdio_test` with piped stdin |
| `fopen`/`fread`/`fwrite`/`fclose`/`remove` | `openat`, `read`, `write`, `close`, `unlinkat`, `lseek` | `stdio_test` |
| `stdlib.h` `malloc`/`calloc`/`realloc`/`free` | `brk`, `mmap`, `munmap`, `mremap` | `stdio_test` (incl. 1 MiB realloc, 2,000-iteration churn) |
| `errno.h` | negative return mapping | `ENOENT` check |
| `time.h` | `clock_gettime`, `nanosleep` | `stdio_test` |
| `unistd.h` | `getpid`, `write`, `fork`, `getppid` | `stdio_test`, `isolation_test` |
| `pthread.h` | `clone` (`CLONE_SETTLS`), `futex`, `set_tid_address`, `exit` | `pthread_test` |
| `exit` | `exit_group` | every program's `EXIT` line |
| process start | kernel-built stack with `auxv` | every program |

Static and dynamic linking are both exercised (`stdio_test.static`, `.dyn`, `.glibc`). Results: [20](20_TEST_AND_BENCHMARK_RESULTS.md).
