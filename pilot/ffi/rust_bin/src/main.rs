//! Rust program calling a C library through FFI, including a callback.
use std::ffi::c_void;

extern "C" {
    fn cgeom_dot(a: *const i64, b: *const i64, n: usize) -> i64;
    fn cgeom_for_each(xs: *const i64, n: usize, cb: extern "C" fn(i64, *mut c_void), ctx: *mut c_void);
}

extern "C" fn accumulate(v: i64, ctx: *mut c_void) {
    // SAFETY: ctx is the &mut Vec<i64> passed below and outlives the call.
    let out = unsafe { &mut *(ctx as *mut Vec<i64>) };
    out.push(v * 2);
}

fn main() {
    let mut failures = 0;
    let mut check = |ok: bool, name: &str| {
        println!("{} {}", if ok { "PASS" } else { "FAIL" }, name);
        failures += usize::from(!ok);
    };

    let a = [1i64, 2, 3];
    let b = [4i64, 5, 6];
    // SAFETY: both slices have 3 elements.
    let dot = unsafe { cgeom_dot(a.as_ptr(), b.as_ptr(), a.len()) };
    check(dot == 32, "Rust->C dot(int64*)");

    let mut seen: Vec<i64> = Vec::new();
    // SAFETY: callback and ctx are valid for the duration of the call.
    unsafe { cgeom_for_each(a.as_ptr(), a.len(), accumulate, &mut seen as *mut _ as *mut c_void) };
    check(seen == vec![2, 4, 6], "Rust->C->Rust callback");

    println!("RESULT rust_calls_c failures={failures}");
    std::process::exit(i32::from(failures != 0));
}
