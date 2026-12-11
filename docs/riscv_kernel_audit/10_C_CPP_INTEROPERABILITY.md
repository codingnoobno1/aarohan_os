# 10 — C/C++ and Rust interoperability

The **C ABI is the interoperability foundation** for every language (see [16](16_NATIVE_API_ARCHITECTURE.md)).

| Mechanism | Status on StarryOS | Notes |
|---|---|---|
| Rust `extern "C"` + `#[repr(C)]` exported from `staticlib` | Pilot `c_calls_rust` | sum over `int64_t*`, struct-by-value with `double`, string written into caller buffer |
| Rust calling C (`extern "C"` block, static `.a`) incl. callback | Pilot `rust_calls_c` | C calls back a Rust `extern "C" fn` with a context pointer |
| `cdylib` (shared `.so`) | NOT TESTED | needs `dlopen`; test with musl and glibc next |
| `cbindgen` / `bindgen` | not used (header hand-written) | adopt `cbindgen` once the SDK API exists so headers are generated |
| C++ (`libstdc++` from the musl toolchain, `libc++`) | NOT TESTED | toolchain built with `--enable-languages=c,c++` |
| Exceptions across the boundary | rule | never unwind through `extern "C"`; Rust uses `panic = "abort"` in pilot crates; C++ catches at the boundary |

Ownership rule used in the pilot and proposed for the SDK: the caller allocates; Rust never returns heap memory that C must free.
Where that is unavoidable, export a matching `*_free` function from the same library.
