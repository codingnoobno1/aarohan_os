# 24 — Implementation roadmap

Ordered by dependency. Each milestone ends with automated checks added to `pilot/` and run against Linux and StarryOS.

| # | Milestone | Work | Exit criteria |
|---|---|---|---|
| F0 | Foundation (this audit) | Pilot, audit docs, pinned upstream | **Done**: 7/8 programs verified, 1 known failure |
| F1 | Adopt the foundation | Submodule `third_party/tgoskits`, patch-queue tooling, licence choice for Aarohan, move C kernel to `kernel-c/`, nightly CI job running `pilot/run_all.sh` | CI green; reproducible from a clean checkout |
| F2 | RVA23 userlands (AAR-K1) | User V-extension context in `axcpu` riscv64; `riscv_hwprobe` reports V; upstream PR | `CPU=rva23s64 ./run_all.sh` → glibc case passes; remove from `known_failures.txt` |
| F3 | libc depth | libc-test (musl) and a LTP subset vs Linux; RV64GC glibc dynamic; C++ (`libstdc++`, exceptions) | pass rates recorded in `test_results.json`; regressions block bumps |
| F4 | Shared libraries and FFI | `dlopen`, Rust `cdylib`, symbol versioning; first `libaarohan` (C ABI) + `cbindgen` header + Rust SDK crate | C, Rust and Python (`cffi`) call the same `.so` |
| F5 | First managed runtimes | Go (pure, `CGO_ENABLED=0`), then CPython from Alpine (`apk add python3`) | language test suites' smoke subsets pass |
| F6 | JIT readiness | in-process SIGSEGV handlers + `sigaltstack`, `membarrier`, multi-hart icache shootdown test, `memfd_create` dual mapping | JIT stress test passes on 4 harts |
| F7 | JVM | OpenJDK `-Xint`, then C1/C2 | `java -version`, a jtreg smoke subset |
| F8 | Services | `aarohan-agentd` (JSON-RPC over UDS + MCP), `sdk` CLI with manifests, capability tokens, audit log | agent functions in doc 17 pass permission tests |
| F9 | More SDKs | Node.js, Dart, Wasmtime, .NET (as upstream allows), Flutter (after upstream support) | per-SDK manifest tests |

Do not start F7 or later before F2–F6 are verified.
