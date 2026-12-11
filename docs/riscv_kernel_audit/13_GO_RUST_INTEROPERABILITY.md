# 13 — Go and Rust interoperability

| Question | Answer |
|---|---|
| Upstream RISC-V | `linux/riscv64` supported since Go 1.14; official binaries since Go 1.21 |
| Runs on StarryOS? | NOT TESTED in this pilot. Go uses raw Linux system calls (no libc) for pure-Go programs, so it is the cheapest managed runtime to try next |
| Kernel needs | `clone` threads, `futex`, `rt_sigaction` + `sigaltstack` (async preemption uses signals), `mmap` large reservations, `epoll`, `tgkill` |
| Interop | `cgo` to call the Aarohan C ABI / Rust `staticlib`; `-buildmode=c-shared` for the reverse |
| Constraints | cgo needs a C toolchain for the target and switches Go to external linking; callbacks into Go must use `//export` |
| Complexity | Medium: pure Go first (`CGO_ENABLED=0`), cgo afterwards |
