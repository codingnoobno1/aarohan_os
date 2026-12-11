//! Rust standard library on the target: heap, collections, env, fs,
//! threads, sync, time and process spawning.
use std::collections::HashMap;
use std::sync::{Arc, Mutex};
use std::time::{Duration, Instant};
use std::{env, fs, process, thread};

fn main() {
    let mut failures = 0;
    let mut check = |ok: bool, name: &str| {
        println!("{} {}", if ok { "PASS" } else { "FAIL" }, name);
        if !ok {
            failures += 1;
        }
    };

    println!("hello_std: hello from Rust std");

    let v: Vec<u64> = (1..=100_000).collect();
    check(v.iter().sum::<u64>() == 5_000_050_000, "Vec + iterator sum");
    let mut m = HashMap::new();
    for i in 0..1000 {
        m.insert(format!("k{i}"), i);
    }
    check(m.len() == 1000 && m["k999"] == 999, "HashMap + String");

    check(env::var("AAROHAN_PILOT").as_deref() == Ok("1"), "env::var");
    check(!env::args().next().unwrap_or_default().is_empty(), "env::args");

    let path = "/tmp/aarohan_pilot_rust.txt";
    let ok = fs::write(path, "rust fs").is_ok()
        && fs::read_to_string(path).map(|s| s == "rust fs").unwrap_or(false)
        && fs::remove_file(path).is_ok();
    check(ok, "fs write/read/remove");
    check(fs::metadata("/nonexistent-dir").is_err(), "fs error path");

    let counter = Arc::new(Mutex::new(0u64));
    let handles: Vec<_> = (0..4)
        .map(|_| {
            let c = Arc::clone(&counter);
            thread::spawn(move || {
                for _ in 0..10_000 {
                    *c.lock().unwrap() += 1;
                }
            })
        })
        .collect();
    let joined = handles.into_iter().all(|h| h.join().is_ok());
    check(joined && *counter.lock().unwrap() == 40_000, "threads + Mutex");

    let t0 = Instant::now();
    thread::sleep(Duration::from_millis(20));
    let el = t0.elapsed();
    check(el >= Duration::from_millis(20) && el < Duration::from_secs(2), "Instant + sleep");

    let status = process::Command::new("/bin/sh").args(["-c", "exit 3"]).status();
    check(status.map(|s| s.code() == Some(3)).unwrap_or(false), "process::Command exit code");

    println!("RESULT hello_std failures={failures}");
    process::exit(if failures == 0 { 0 } else { 1 });
}
