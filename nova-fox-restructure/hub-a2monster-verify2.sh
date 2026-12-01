#!/bin/bash
set -u
cd /home/wbic16/nf-a2-monster
python3 - <<'PY'
import subprocess, collections
def show(spec):
    return subprocess.check_output(["git","-C","/home/wbic16/nf-repo","show",spec]).decode("utf-8",errors="surrogateescape").splitlines()
def diffsets(a,b):
    import difflib
    sm=difflib.SequenceMatcher(None,a,b,autojunk=False)
    add=[]; rem=[]
    for tag,i1,i2,j1,j2 in sm.get_opcodes():
        if tag in ("replace","delete"): rem.extend(a[i1:i2])
        if tag in ("replace","insert"): add.extend(b[j1:j2])
    return collections.Counter(add), collections.Counter(rem)
BASE="6931bc293153e889257a02bf217521c4ebd1026f"; ORIG="63f6e753c1e1b17936fd4c90a9ad117f16540caa"; GRAV="46869e4ec5a46ae978514d89697f4820bc296091"
ok=True
for rel in ["_built_module3.mjs","game3.js","index.html","page3.html","test3.mjs","world.js"]:
    base=show(f"{BASE}:builds/demo68/{rel}")
    theirs=show(f"{ORIG}:builds/demo69/{rel}")
    stack=show(f"{GRAV}:builds/demo69/{rel}")
    merged=open(f"builds/demo69/{rel}",encoding="utf-8",errors="surrogateescape").read().splitlines()
    a1,r1=diffsets(base,theirs)
    a2,r2=diffsets(stack,merged)
    same = (a1==a2 and r1==r2)
    ok = ok and same
    print(f"{rel}: base-delta +{sum(a1.values())}/-{sum(r1.values())} merged-vs-stack +{sum(a2.values())}/-{sum(r2.values())} EXACT={same}")
    if not same:
        print("  add-only-in-base-delta:", list((a1-a2).elements())[:5])
        print("  add-only-in-merged:", list((a2-a1).elements())[:5])
        print("  rem-only-in-base-delta:", list((r1-r2).elements())[:5])
        print("  rem-only-in-merged:", list((r2-r1).elements())[:5])
print("ALL_EXACT=",ok)
PY
echo "=== pin inventory in resolved test3.mjs ==="
for p in '"A2 ' '"A2-GRAV' '"a2-load' '"monster:' '"lowhp:' '"view: the hit flash' '"view: the low-HP'; do echo "prefix $p : $(grep -c "check($p" builds/demo69/test3.mjs)"; done
echo "MOVE checks: $(grep -c 'check("A2 ' builds/demo69/test3.mjs)"
echo "LOAD checks: $(grep -c 'check("a2-load' builds/demo69/test3.mjs)"
echo "GRAV checks: $(grep -c 'check("A2-GRAV' builds/demo69/test3.mjs)"
echo "PORTAL checks (rift/transit/portal): $(grep -cE 'check("(the rift is walked|transit|portals|portal colors|the transit)' builds/demo69/test3.mjs)"
echo "MONSTER checks (monster:/lowhp:/view: hit/low): $(grep -cE 'check("(monster:|lowhp:)' builds/demo69/test3.mjs) + view monster-related $(grep -cE 'check("view: (the hit flash|the low-HP|contact and slam)' builds/demo69/test3.mjs)"
grep -n 'check("view:' builds/demo69/test3.mjs | tail -6
echo "total check(): $(grep -c 'check(' builds/demo69/test3.mjs)"
echo "=== syntax ==="
node --check builds/demo69/test3.mjs && echo test3_syntax_ok
node --check builds/demo69/game3.js && echo game3_syntax_ok
node --check builds/demo69/world.js && echo world_syntax_ok
