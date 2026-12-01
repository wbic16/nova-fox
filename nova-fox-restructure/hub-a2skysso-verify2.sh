#!/bin/bash
set -u
cd ~/nf-repo || exit 1
python3 - <<'PY'
import subprocess, difflib
from collections import Counter
def show(rev,path): return subprocess.check_output(["git","show",f"{rev}:{path}"]).decode("utf-8",errors="surrogateescape")
def lineset(a,b):
    d=difflib.unified_diff(a.splitlines(),b.splitlines(),lineterm="",n=0)
    add=Counter(); rem=Counter()
    for line in d:
        if line.startswith("+++") or line.startswith("---"): continue
        if line.startswith("+"): add[line[1:]]+=1
        elif line.startswith("-"): rem[line[1:]]+=1
    return add,rem
files=["_built_module3.mjs","assets/1207/nova-fox.phext","economy.js","game3.js","index.html","page3.html","test3.mjs","world.js","lite.html"]
for rel in files:
    base=show("6931bc2",f"builds/demo68/{rel}")
    theirs=show("74bc378",f"builds/demo69/{rel}")
    stack=show("c166396",f"builds/demo69/{rel}")
    merged=open(f"/home/wbic16/nf-a2-skysso/builds/demo69/{rel}",encoding="utf-8",errors="surrogateescape").read()
    ba,br=lineset(base,theirs)
    ma,mr=lineset(stack,merged)
    print(f"{rel}: base-delta +{sum(ba.values())}/-{sum(br.values())} merged-vs-stack +{sum(ma.values())}/-{sum(mr.values())} addSetsEqual={ba==ma} remSetsEqual={br==mr}")
    if ba!=ma:
        print("  add only-in-skysso-delta:", list((ba-ma).elements())[:5])
        print("  add only-in-merged:", list((ma-ba).elements())[:5])
    if br!=mr:
        print("  rem only-in-skysso-delta:", list((br-mr).elements())[:5])
        print("  rem only-in-merged:", list((mr-br).elements())[:5])
PY
echo "=== PIN INVENTORY (resolved test3.mjs) ==="
python3 - <<'PY'
import re
t=open("/home/wbic16/nf-a2-skysso/builds/demo69/test3.mjs").read()
print("total check( calls:", t.count("check("))
for name,pat in [("MOVE",'check\\("A2 '),("LOAD",'check\\("a2-load'),("SKY",'check\\("sky:'),("AUTH",'check\\("auth:'),("SKY/AUTH-VIEW",'check\\("sky/auth'),("MONSTER",'check\\("monster:'),("LOWHP",'check\\("lowhp:'),("VIEW(monster)",'check\\("view:')]:
    print(name, len(re.findall(pat,t)))
for kw in ["A2-PORTAL","A2-GRAV","portal","grav"]:
    print(kw,"occurrences:",len(re.findall(kw,t)))
PY
grep -n "A2-PORTAL\|A2-GRAV" ~/nf-a2-skysso/builds/demo69/test3.mjs | head -n 20
echo "=== UNIT SUITE (rebased) ==="
cd ~/nf-a2-skysso/builds/demo69 && node test3.mjs > /tmp/skysso-post-test.log 2>&1; echo "exit=$?"
tail -n 5 /tmp/skysso-post-test.log
grep -i -E "✗|FAIL" /tmp/skysso-post-test.log | head -n 40
