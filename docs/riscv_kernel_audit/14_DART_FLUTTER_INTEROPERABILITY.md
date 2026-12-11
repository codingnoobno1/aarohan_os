# 14 — Dart and Flutter interoperability

| Question | Answer |
|---|---|
| Dart on RISC-V | riscv64 Linux in Dart stable since 3.3 (reported); cross-compiling to Linux riscv64 added 2025 |
| Flutter on RISC-V | Not supported upstream as of late 2026; Canonical's patches in review; Ubuntu ships its own riscv64 Flutter build |
| Runs on StarryOS? | NOT TESTED. Dart VM JIT needs dual-mapped code (`memfd_create` + `MAP_SHARED`), signals, threads; Flutter additionally needs a graphics stack (DRM/KMS or Wayland, GPU/GL or software renderer) and input |
| Interop | `dart:ffi` to the Aarohan C ABI; `flutter_rust_bridge` generates bindings over the same C ABI; native assets for packaging |
| Constraints | Dart objects are GC-managed; pass `Pointer` / `TypedData` with explicit lifetimes; callbacks via `NativeCallable` |
| Complexity | Dart AOT CLI: medium-high. Flutter: very high (also needs a Flutter embedder for the OS) |

StarryOS's 2026 releases mention Wayland app support; that is the path a Flutter embedder would use.
