//! Rust functions exported through the stable C ABI.
use std::ffi::{c_char, CStr};

/// Point passed by value: checks the floating-point (lp64d) struct ABI.
#[repr(C)]
pub struct AarohanPoint {
    pub x: f64,
    pub y: f64,
}

/// Sum `len` integers. `xs` may be NULL only when `len` is 0.
///
/// # Safety
/// `xs` must point to `len` readable `i64` values.
#[no_mangle]
pub unsafe extern "C" fn aarohan_sum(xs: *const i64, len: usize) -> i64 {
    if xs.is_null() || len == 0 {
        return 0;
    }
    std::slice::from_raw_parts(xs, len).iter().sum()
}

#[no_mangle]
pub extern "C" fn aarohan_point_len(p: AarohanPoint) -> f64 {
    (p.x * p.x + p.y * p.y).sqrt()
}

/// Copy a NUL-terminated greeting for `name` into `buf` (capacity `cap`).
/// Returns the greeting length without the NUL, or -1 on bad arguments.
/// The caller owns `buf`; Rust allocates nothing that crosses the boundary.
///
/// # Safety
/// `name` must be a valid C string; `buf` must have room for `cap` bytes.
#[no_mangle]
pub unsafe extern "C" fn aarohan_greet(name: *const c_char, buf: *mut c_char, cap: usize) -> isize {
    if name.is_null() || buf.is_null() || cap == 0 {
        return -1;
    }
    let name = CStr::from_ptr(name).to_string_lossy();
    let msg = format!("hello {name}, from Rust");
    let n = msg.len().min(cap - 1);
    std::ptr::copy_nonoverlapping(msg.as_ptr(), buf as *mut u8, n);
    *buf.add(n) = 0;
    n as isize
}
