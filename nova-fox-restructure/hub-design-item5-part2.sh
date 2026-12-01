#!/bin/bash
set -u
cd /home/wbic16/nf-repo || exit 99
echo "=== faceTheRing bodies ==="
for d in demo36 demo42; do echo "--- $d ---"; awk '/const faceTheRing/,/^  };/' builds/$d/cdp_test3.mjs | head -30; grep -n "const faceTheRing" builds/$d/cdp_test3.mjs; sed -n "$(grep -n 'const faceTheRing' builds/$d/cdp_test3.mjs | cut -d: -f1),+18p" builds/$d/cdp_test3.mjs; done
echo "=== carryIds + slope feetY null guards ==="
for d in demo36 demo42; do echo "--- $d carryIds region ---"; grep -n "carryIds" builds/$d/cdp_test3.mjs | head; echo "--- $d rift && feetY ---"; grep -n "rift && NOVA_FOX3.state.rift.feetY\|state.rift.feetY" builds/$d/cdp_test3.mjs; done
echo "=== triangle vertices ==="
for d in demo36 demo42; do echo "--- $d mouse triangle ---"; sed -n "$(grep -n 'THE GESTURE' builds/$d/cdp_test3.mjs | head -1 | cut -d: -f1),+45p" builds/$d/cdp_test3.mjs; done
echo "=== touch triangle vertices ==="
for d in demo36 demo42; do echo "--- $d ---"; grep -n "mid-edge\|MID-EDGE\|starting mid\|STARTING MID" builds/$d/cdp_test3.mjs; sed -n "$(grep -n 'drawn triangle is anchored' builds/$d/cdp_test3.mjs | cut -d: -f1),+25p" builds/$d/cdp_test3.mjs; done
echo "=== board close before touch code ==="
for d in demo36 demo42; do echo "--- $d touch preamble ---"; sed -n "$(grep -n '// TOUCH' builds/$d/cdp_test3.mjs | head -1 | cut -d: -f1),+45p" builds/$d/cdp_test3.mjs; done
echo "=== console version check ==="
for d in demo36 demo42; do echo "--- $d ---"; sed -n "$(grep -n 'console: version reports' builds/$d/cdp_test3.mjs | cut -d: -f1)p" builds/$d/cdp_test3.mjs; grep -n "EE 950\|950\|shipEE\|NF_SHIP_EE" builds/$d/cdp_test3.mjs | head -20; sed -n "$(( $(grep -n 'console: version reports' builds/$d/cdp_test3.mjs | cut -d: -f1) - 12 )),+14p" builds/$d/cdp_test3.mjs; done
echo "=== idea flush call site ==="
for d in demo36 demo42; do echo "--- $d ---"; sed -n "$(( $(grep -n 'idea door: signing in flushes' builds/$d/cdp_test3.mjs | cut -d: -f1) - 22 )),+24p" builds/$d/cdp_test3.mjs; done
echo "=== gate-only keywords ==="
for kw in tunnel guardian flight speedrun banter scheme menu "fox vision" strike shadow quest; do echo "kw=$kw demo36=$(grep -ci "$kw" builds/demo36/cdp_test3.mjs) demo42=$(grep -ci "$kw" builds/demo42/cdp_test3.mjs) demo39=$(grep -ci "$kw" builds/demo39/cdp_test3.mjs)"; done
echo "=== check prefix counts ==="
python3 - <<'PY'
import re,pathlib,collections
for d in ["demo36","demo39","demo41","demo42"]:
    t=pathlib.Path(f"builds/{d}/cdp_test3.mjs").read_text(errors="replace")
    names=re.findall(r'check\(\s*"([^"]+)"',t)
    pref=collections.Counter()
    for n in names:
        pref[n.split(":")[0] if ":" in n else "(no colon)"]+=1
    print(d, dict(sorted(pref.items())))
PY
echo "=== demo42 order landmarks (all section-ish checks first occurrence) ==="
python3 - <<'PY'
import re,pathlib
lines=pathlib.Path("builds/demo42/cdp_test3.mjs").read_text(errors="replace").splitlines()
seen={}
for i,l in enumerate(lines,1):
    m=re.search(r'check\("([^":]+):',l)
    if m and m.group(1) not in seen: seen[m.group(1)]=i
for k,v in sorted(seen.items(), key=lambda x:x[1]): print(v,k)
print("total lines",len(lines))
PY
echo "=== demo36 walkThroughRift call durations / form anim poll ==="
grep -n "walkThroughRift(\|form.*anim\|10 s\|10000" builds/demo36/cdp_test3.mjs | head -30; echo "--42--"; grep -n "walkThroughRift(" builds/demo42/cdp_test3.mjs | head -30
echo "=== stuck-hop / homing ==="
for d in demo36 demo42; do echo "--$d--"; grep -n "stuck\|hop" builds/$d/cdp_test3.mjs | head -20; done
echo "=== DONE2 ==="
