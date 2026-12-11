#!/usr/bin/env bash
# One-shot, reproducible pilot: build, run on the Linux reference, run on StarryOS, compare,
# and write build/test_results.json.  Run from WSL/Linux.  CPU=rva23s64 to try the RVA23 profile.
# First time: ../scripts/setup-ubuntu.sh, ../scripts/build-musl-toolchain.sh
set -uo pipefail
here=$(cd "$(dirname "$0")" && pwd)
cd "$here"
mkdir -p build
rm -rf build/logs build/test_results.json   # never compare against an earlier run
mkdir -p build/logs
./scripts/build.sh > build/build.log 2>&1 || { cat build/build.log; exit 1; }
./scripts/run_linux_reference.sh > /dev/null
../scripts/tgoskits.sh prepare > build/logs/tgoskits.log 2>&1 || { cat build/logs/tgoskits.log; exit 1; }
./scripts/run_starry.sh > build/logs/run_starry.log 2>&1
starry_rc=$?
# No guest output at all: show why (build error, download error, QEMU missing).
[ -s build/logs/starry.log ] || { tail -n 60 build/logs/run_starry.log; exit 1; }
./scripts/compare.sh | tee build/logs/compare.txt
cmp_rc=${PIPESTATUS[0]}
python3 - "$here" "$starry_rc" "$cmp_rc" <<'PY'
import json, re, sys, subprocess
here, starry_rc, cmp_rc = sys.argv[1], int(sys.argv[2]), int(sys.argv[3])
def parse(path):
    prog, res = None, {}
    for line in open(path, errors="replace"):
        line = re.sub(r"\x1b\[[0-9;]*m", "", line.rstrip("\r\n"))
        if line.startswith("=== "): prog = line[4:].strip(); res.setdefault(prog, {"checks": {}, "exit": None})
        elif line.startswith(("PASS ", "FAIL ")) and prog: res[prog]["checks"][line[5:]] = line[:4]
        elif line.startswith("EXIT "): p, rc = line.split()[1:3]; res.setdefault(p, {"checks": {}, "exit": None})["exit"] = int(rc)
    return res
lin, tgt = parse(f"{here}/build/logs/linux-reference.log"), parse(f"{here}/build/logs/starry.log")
env = next((l.split(" ", 1)[1].strip() for l in open(f"{here}/build/logs/starry.log", errors="replace") if l.startswith("PILOT_MEM")), None)
dur = next((l.strip() for l in open(f"{here}/build/logs/starry.log", errors="replace") if l.startswith("STARRY_RUN")), None)
known = {l.split()[0] for l in open(f"{here}/known_failures.txt") if l.strip() and not l.startswith("#")}
programs = []
for p in lin:
    t = tgt.get(p, {"checks": {}, "exit": None})
    status = "VERIFIED WORKING" if t["exit"] == 0 and t["checks"] == lin[p]["checks"] else ("BLOCKED" if p in known else "PARTIALLY WORKING")
    programs.append({"program": p, "linux_exit": lin[p]["exit"], "starry_exit": t["exit"],
                     "checks_total": len(lin[p]["checks"]), "checks_passed_on_starry": sum(v == "PASS" for v in t["checks"].values()),
                     "known_failure": p in known, "status": status})
def git(*a): return subprocess.run(["git", "-C", f"{here}/..", *a], capture_output=True, text=True).stdout.strip()
pin = git("ls-files", "-s", "third_party/tgoskits").split()[1]
patches = len(git("ls-files", "patches/tgoskits/*.patch").split())
ok = cmp_rc == 0 and starry_rc == 0
commit = git("rev-parse", "--short=12", "HEAD")
out = {"suite": "aarohan-pilot", "aarohan_commit": commit, "kernel": f"StarryOS (tgoskits@{pin[:12]}, {patches} patches)", "qemu_run": dur,
       "guest_memory": env, "harness_exit": starry_rc, "compare_exit": cmp_rc,
       "verdict": ("PASS (with known failures)" if known else "PASS") if ok else "FAIL", "programs": programs}
json.dump(out, open(f"{here}/build/test_results.json", "w"), indent=2)
print(f"test_results.json written: verdict={out['verdict']}")
PY
[ "$cmp_rc" -eq 0 ] && [ "$starry_rc" -eq 0 ]
