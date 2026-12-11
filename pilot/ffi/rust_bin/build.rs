// Link the C library built by pilot/scripts/build.sh (path in CGEOM_LIB_DIR).
fn main() {
    let dir = std::env::var("CGEOM_LIB_DIR").expect("set CGEOM_LIB_DIR to the folder holding libcgeom.a");
    println!("cargo:rustc-link-search=native={dir}");
    println!("cargo:rustc-link-lib=static=cgeom");
    println!("cargo:rerun-if-env-changed=CGEOM_LIB_DIR");
}
