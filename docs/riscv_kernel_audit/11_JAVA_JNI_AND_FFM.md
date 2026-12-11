# 11 — Java: JNI and FFM

| Question | Answer |
|---|---|
| Upstream RISC-V | OpenJDK Linux/RISC-V port since JDK 19 (JEP 422): interpreter, C1, C2, all GCs. Builds target **glibc** (Alpine/musl builds also exist upstream) |
| Runs on StarryOS? | NOT TESTED. The pilot verifies the prerequisites it can: threads, TLS, `mprotect` W^X flip, `riscv_flush_icache`, SIGSEGV delivery to a child |
| Still needed before trying | `dlopen` of `libjvm.so`, glibc dynamic apps with many libs, `membarrier`, safepoint polling via SIGSEGV *handlers* (not just process death), `/proc/self/maps`, large reservations |
| Interop with Rust | JNI (`jni` crate) or Java FFM API (`java.lang.foreign`, final in JDK 22) calling the Aarohan C ABI |
| GC / threads | Native code must not hold Java object pointers across calls; JNI attach for Rust-created threads |
| Exceptions | Java exceptions must not cross into Rust; Rust panics must not cross into Java (abort or catch_unwind at the boundary) |
| Complexity | High. First milestone after the foundation: run `java -Xint -version` (interpreter only), then enable C1/C2 |

Do not confuse "JNI works" with "JVM runs on the OS": JNI needs a working JVM first.
