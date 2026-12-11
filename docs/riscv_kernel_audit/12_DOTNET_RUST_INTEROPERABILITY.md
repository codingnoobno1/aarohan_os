# 12 — .NET and Rust interoperability

| Question | Answer |
|---|---|
| Upstream RISC-V | Linux riscv64 code in `dotnet/runtime` since 2023; CI runs, but it is community-supported (Samsung, RISE), not an official Microsoft platform; Crossgen/AOT reported in progress |
| Runs on StarryOS? | NOT TESTED; BLOCKED on an official or community riscv64 SDK build plus glibc/ICU |
| CoreCLR PAL needs | glibc, `dlopen`, `mmap` double mapping (`memfd_create`), `membarrier`, signals with `sigaltstack`, `/proc` |
| Interop mechanism | `[LibraryImport]`/P/Invoke into a Rust `cdylib`; `[UnmanagedCallersOnly]` for callbacks; `NativeLibrary` for loading |
| NativeAOT | Produces a native executable; still needs the PAL's OS services; no riscv64 NativeAOT confirmed |
| Ownership / GC | Pin managed buffers (`fixed`, `GCHandle`) across calls; never store managed pointers in Rust |
| Complexity | Very high; depends on upstream progress more than on the kernel |
