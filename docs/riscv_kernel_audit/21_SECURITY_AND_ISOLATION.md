# 21 — Security and isolation

| Boundary | Mechanism | Evidence |
|---|---|---|
| Firmware ↔ kernel | OpenSBI in M-mode, PMP protects firmware | Standard; not separately tested |
| Kernel ↔ user | Sv39 page tables with `U` bit; `SUM` off except during explicit user copies | Pilot `isolation_test`: user reads/writes of kernel addresses must kill only the process (see 20) |
| Process ↔ process | Separate address spaces | `fork` + child faults do not affect the parent |
| W^X | `mprotect` transitions; writing RX memory faults | Pilot `isolation_test` |
| NX stack | Stack mapped without `X` | Pilot `isolation_test` |
| Agents/tools ↔ system | Unprivileged uid, capability tokens, approval gates, WebAssembly sandbox (doc 17) | Design only |

Known gaps to examine before production: Asterinas's framekernel confines unsafe Rust to a small TCB; StarryOS does not claim an
equivalent boundary, so its unsafe code needs an audit (count and locate `unsafe` blocks per crate) before security claims are made.
Spectre-class and side-channel defences: NOT TESTED.
