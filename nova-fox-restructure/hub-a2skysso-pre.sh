#!/bin/bash
set -u
cd ~/nf-a2-skysso/builds/demo69 || exit 1
echo "=== PRE-REBASE HEAD ==="
git -C ~/nf-repo rev-parse a2-skysso
echo "=== PRE-REBASE TEST ==="
node test3.mjs > /tmp/skysso-pre-test.log 2>&1; echo "exit=$?"
tail -n 60 /tmp/skysso-pre-test.log
echo "--- FAIL lines ---"
grep -i -E "fail|✗|FAIL" /tmp/skysso-pre-test.log | head -n 100
echo "=== TRUE DELTA DISCOVERY ==="
cd ~/nf-repo || exit 1
python3 - <<'PY'
import subprocess
def ls(rev, prefix):
    out=subprocess.check_output(["git","ls-tree","-r",rev,"--",prefix]).decode()
    d={}
    for line in out.splitlines():
        meta,path=line.split("\t")
        parts=meta.split()
        d[path]=parts[2]
    return d
orig=ls("74bc378","builds/demo69")
base=ls("6931bc2","builds/demo68")
diff=[]
same=[]
missing_base=[]
for p,h in sorted(orig.items()):
    rel=p[len("builds/demo69/"):]
    bp="builds/demo68/"+rel
    if bp not in base:
        missing_base.append(p)
    elif base[bp]!=h:
        diff.append(p)
    else:
        same.append(p)
print(f"orig demo69 files={len(orig)} base demo68 files={len(base)} diff={len(diff)} same={len(same)} no-base-counterpart={len(missing_base)}")
print("DIFF FILES:")
for p in diff: print(" ",p)
print("NO-BASE-COUNTERPART FILES:")
for p in missing_base: print(" ",p)
PY
