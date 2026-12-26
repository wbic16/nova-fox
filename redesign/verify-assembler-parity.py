#!/usr/bin/env python3
"""Parity verification for redesign/assemble-libphext.py (EE 7106).

Runs BOTH assemblers against the same checkout and compares the emitted
trees byte-for-byte (sha256 of every emitted file), then runs
node --check on the libphext assembler's whole file.

Prereq: an SQ host serving the checkout's nova-fox.phext (see
assemble-libphext.py: NF_SQ_BASE / NF_SQ_PHEXT).

Usage: python3 redesign/verify-assembler-parity.py [repo_root] [workdir]
Exit 0 iff both assemblers exit with the same code, the trees are
byte-identical, and node --check passes on the new whole file.
"""
import hashlib, json, pathlib, subprocess, sys

_here = pathlib.Path(__file__).resolve()
root = pathlib.Path(sys.argv[1]) if len(sys.argv) > 1 else _here.parent.parent
work = pathlib.Path(sys.argv[2]) if len(sys.argv) > 2 else root / "redesign" / "dist" / "parity-ee7106"
old_out, new_out = work / "old", work / "new"

def run(script, outdir):
    r = subprocess.run([sys.executable, str(root / "redesign" / script), str(root), str(outdir)],
                       capture_output=True, text=True)
    tail = [ln for ln in r.stdout.splitlines() if "seam conflicts" in ln or "files identical" in ln or "whole file" in ln]
    return {"script": script, "exit": r.returncode, "summary_lines": tail,
            "seam_conflicts_line": [ln for ln in tail if "seam" in ln]}

def tree_hashes(d):
    return {p.name: hashlib.sha256(p.read_bytes()).hexdigest()
            for p in sorted(d.glob("*")) if p.is_file()}

old = run("assemble.py", old_out)
new = run("assemble-libphext.py", new_out)
oh, nh = tree_hashes(old_out), tree_hashes(new_out)
names = sorted(set(oh) | set(nh))
diffs = [{"file": n, "old": oh.get(n), "new": nh.get(n)} for n in names if oh.get(n) != nh.get(n)]
chk = subprocess.run(["node", "--check", str(new_out / "nova-fox-assembled.js")],
                     capture_output=True, text=True)
result = {"old": old, "new": new, "files_compared": len(names),
          "byte_identical": not diffs, "diffs": diffs,
          "hashes": {n: {"old": oh.get(n), "new": nh.get(n)} for n in names},
          "node_check_new_whole": {"exit": chk.returncode, "stderr": chk.stderr.strip()[:500]}}
print(json.dumps(result, indent=1))
ok = old["exit"] == new["exit"] and not diffs and chk.returncode == 0
sys.exit(0 if ok else 1)
