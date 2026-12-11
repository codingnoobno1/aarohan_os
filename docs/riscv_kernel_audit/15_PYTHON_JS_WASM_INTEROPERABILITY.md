# 15 — Python, JavaScript and WebAssembly interoperability

| Runtime | RISC-V upstream | On StarryOS | Interop with the C ABI | Notes |
|---|---|---|---|---|
| CPython | Builds on riscv64 Linux; Alpine ships `python3` for riscv64 | NOT TESTED (cheapest next test: `apk add python3` in the Alpine rootfs) | `ctypes`, `cffi`, PyO3 (Rust extension modules), CPython stable ABI (`abi3`) | Needs `dlopen` for extension modules |
| Node.js / V8 | V8 has a riscv64 backend; Node publishes riscv64 builds via unofficial-builds | NOT TESTED | Node-API (stable C ABI for native addons); `napi-rs` for Rust | JIT: needs W^X flips, icache flush, `membarrier` |
| WebAssembly | Wasmtime supports riscv64 (Cranelift); WAMR and wasm3 are lighter interpreters/AOT | NOT TESTED | WASI preview 2, Component Model with WIT interfaces | **Recommended sandbox for untrusted plugins and agent tools** (see [17](17_AGENT_AND_MCP_API_ARCHITECTURE.md)) |

WebAssembly is the one place where a "plugin" model fits: components run in a userspace runtime with capability-scoped WASI imports,
so the OS can offer one stable WIT API instead of one binding per language.
