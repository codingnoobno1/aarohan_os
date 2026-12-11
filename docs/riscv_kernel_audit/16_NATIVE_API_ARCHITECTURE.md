# 16 — Native API architecture

```
 L8  SDK & runtime manager (sdk CLI, manifests)              userspace service
 L7  MCP server/client integrations                          userspace service
 L6  Agent function registry (capability-checked)            userspace service
 L5  IPC/RPC services (system services over UDS)             userspace daemons
 L4  Cross-language bindings (generated from one IDL)        per-language packages
 L3  Rust SDK (safe wrappers)                                crate `aarohan-sdk`
 L2  Native C ABI (libaarohan.so / .a, versioned symbols)    stable contract
 L1  Kernel system-call ABI = Linux riscv64 (StarryOS)       stable, not ours to change
```

## Rules

1. **L1 is Linux.** Aarohan adds no private system calls. Anything new goes in a userspace service (L5) first.
   If a kernel interface is unavoidable later, use a standard Linux mechanism (a device file, `ioctl`, netlink-style socket) with a versioned struct.
2. **L2 is the only cross-language contract.** Plain C: `#[repr(C)]` structs, explicit sizes, caller-allocated buffers, `int` error codes (negative errno),
   `aarohan_<area>_<verb>` names, ELF symbol versioning (`AAROHAN_1.0`), and a `struct_size` first field on extensible structs.
3. L3 wraps L2 safely in Rust; L4 bindings for Java (FFM), .NET (`LibraryImport`), Go (cgo), Dart (`dart:ffi`), Python (`cffi`), Node (N-API)
   are generated from the same header (`cbindgen` for the header, per-language generators from it).
4. L5 services speak **JSON-RPC 2.0 over Unix domain sockets** for control paths (debuggable, language-neutral) and
   **shared memory + eventfd/futex** for bulk data. Protocol Buffers/gRPC are optional for remote management; Cap'n Proto only if zero-copy RPC is proven necessary.
5. Versioning: semantic versioning on L2 symbols and on every RPC method (`aarohan.fs.v1.read`); additive changes only within a major version.

## What exists today

L1: provided by StarryOS (pilot). L2: one demonstration library (`pilot/ffi/rust_lib`, three functions) shows the conventions; not yet a real API.
L3–L8: design only.
