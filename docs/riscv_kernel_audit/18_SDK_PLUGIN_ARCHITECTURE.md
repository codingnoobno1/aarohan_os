# 18 — SDK and runtime package architecture

SDKs are **installable userspace packages**, never kernel plugins. Because the kernel speaks the Linux ABI, the package is
normally the upstream riscv64 Linux build, plus a manifest describing what it needs.

## Manifest (`sdk.toml`)

```toml
[sdk]
name = "openjdk"
version = "21.0.5"
arch = "riscv64"
isa = ["rv64gc"]                 # e.g. "rva23" for Ubuntu-built SDKs
abi = "lp64d"
libc = "glibc"                   # or "musl", "none" (Go static)
source = "https://...tar.gz"     # upstream artifact
sha256 = "..."

[requires]
syscalls = ["mmap", "mprotect", "clone3", "futex", "rt_sigaction", "membarrier", "riscv_flush_icache"]
memory = ["anon-mmap", "file-mmap", "wx-flip", "icache-flush", "guard-pages"]
threads = "pthread"
dynamic_linking = true
jit = true
min_ram_mb = 512

[modes]
supported = ["jit", "interpreter"]   # "aot", "cross-only", ...

[tests]
smoke = ["java -Xint -version", "java -version"]
```

`sdk doctor` compares `[requires]` with the kernel capability report (`kernel_capabilities.json`, `syscall_coverage.json`)
and refuses installs that cannot work, explaining which row is missing.

## Commands

| Command | Action |
|---|---|
| `sdk list [--available]` | installed / installable SDKs and their verified status |
| `sdk install <name>@<ver>` | download, verify `sha256`, unpack under `/opt/sdk/<name>/<ver>`, run smoke tests, record result |
| `sdk remove <name>@<ver>` | remove files and shims |
| `sdk activate <name>@<ver>` | update `PATH` shims / alternatives |
| `sdk update` | refresh the catalogue |
| `sdk doctor [<name>]` | requirement check against the running kernel |
| `sdk test <name>` | run the manifest's tests and update `runtime_compatibility.json` |

## Per-SDK starting point

| SDK | Cross-compile to riscv64 | riscv64 Linux native | On StarryOS | JIT | AOT | Self-host |
|---|---|---|---|---|---|---|
| GCC | yes (built in this audit) | yes | NOT TESTED | – | yes | later |
| LLVM/Clang | yes (clang 21 used in this audit) | yes | NOT TESTED | ORC JIT | yes | later |
| Rust | yes (pilot) | yes, Tier 2 host tools | binaries VERIFIED (see 20); toolchain NOT TESTED | – | yes | later |
| OpenJDK | yes | yes (JDK 19+) | NOT TESTED | C1/C2 | GraalVM native-image: not confirmed for riscv64 | n/a |
| Go | yes | yes (1.14+, binaries 1.21+) | NOT TESTED | – | yes | yes |
| Python | yes | yes | NOT TESTED | – | – | – |
| Node.js | yes | unofficial builds | NOT TESTED | V8 | – | – |
| Dart | yes | yes (3.3+) | NOT TESTED | yes | yes | – |
| Flutter | partial | not upstream | NOT TESTED | – | – | – |
| .NET | community | community | NOT TESTED | RyuJIT | partial | – |
| Kotlin | via JVM | JVM only; no Kotlin/Native riscv64 target | NOT TESTED | via JVM | no | – |
| Zig | yes (bundles musl) | yes | NOT TESTED | – | yes | – |
| Wasmtime | yes | yes | NOT TESTED | Cranelift | yes | – |
