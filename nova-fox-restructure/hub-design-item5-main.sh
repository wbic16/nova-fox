#!/bin/bash
set -u
cd /home/wbic16/nf-repo || exit 99
echo "=== HOST/EE ==="; hostname; date -Is; echo "EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
echo "=== 1 HEAD ==="
echo "HEAD=$(git rev-parse HEAD)"
echo "origin_exo=$(git rev-parse origin/exo)"
git log --oneline -5
echo "--- fetch check (read-only ls-remote? no fetch to avoid mutation) ---"
echo "status_all:"; git status --porcelain | head -n 50; echo "(end status_all)"
for d in demo42 demo41 demo36 demo39; do echo "--- status $d ---"; git status --porcelain -- builds/$d; echo "(clean if empty)"; done
echo "--- demo42 invariants ---"
sha256sum builds/demo42/index.html; stat -c '%s %n' builds/demo42/index.html
grep -o 'NF_SHIP_EE:[0-9]*' builds/demo42/index.html | sort | uniq -c
grep -n '9455\|CDP.*port\|PORT.*9455' builds/demo42/cdp_test3.mjs | head -20
grep -n 'gravityCoord\|formCoord\|ideaCoord' builds/demo42/game3.js | head -10

echo "=== 2 INVENTORY cdp_test3.mjs ==="
for d in demo36 demo39 demo41 demo42; do f=builds/$d/cdp_test3.mjs; if [ -f "$f" ]; then echo "--- $d ---"; stat -c '%s bytes %n' "$f"; sha256sum "$f"; wc -l "$f"; grep -n 'NF_CHROME\|NF_URL\|NF_PORT\|NF_POLICY' "$f" | head -20; echo "port_lines:"; grep -n '93[0-9][0-9]\|94[0-9][0-9]\|PORT' "$f" | head -20; else echo "--- $d MISSING ---"; fi; done

echo "=== 2b CHECK NAMES via python ==="
python3 - <<'PY'
import re, pathlib
for d in ["demo36","demo39","demo41","demo42"]:
    p=pathlib.Path(f"builds/{d}/cdp_test3.mjs")
    t=p.read_text(errors="replace")
    names=re.findall(r'check\(\s*"([^"]+)"', t)
    names2=re.findall(r"check\(\s*'([^']+)'", t)
    alln=names+names2
    pathlib.Path(f"/tmp/checks-{d}.txt").write_text("\n".join(sorted(set(alln)))+"\n")
    print(d, "check_calls_total", len(alln), "unique", len(set(alln)))
    # counts by prefix
    from collections import Counter
    pref=Counter(n.split(":")[0].strip() if ":" in n else n.split(" ")[0] for n in set(alln))
    # section-ish counts
    for kw in ["idea door","form:","roadmap","console","touch","portal","standing","door"]:
        c=sum(1 for n in set(alln) if kw.lower() in n.lower())
        print(f"  contains '{kw}': {c}")
PY
echo "--- checks only in demo42 (gate) vs demo36 ---"
comm -13 /tmp/checks-demo36.txt /tmp/checks-demo42.txt > /tmp/checks-only42.txt; wc -l /tmp/checks-only42.txt; cat /tmp/checks-only42.txt
echo "--- checks only in demo36 (loop) vs demo42 ---"
comm -23 /tmp/checks-demo36.txt /tmp/checks-demo42.txt > /tmp/checks-only36.txt; wc -l /tmp/checks-only36.txt; cat /tmp/checks-only36.txt
echo "--- common ---"
comm -12 /tmp/checks-demo36.txt /tmp/checks-demo42.txt > /tmp/checks-common.txt; wc -l /tmp/checks-common.txt
echo "--- demo39 vs demo42 only counts ---"
comm -13 /tmp/checks-demo39.txt /tmp/checks-demo42.txt | wc -l; comm -23 /tmp/checks-demo39.txt /tmp/checks-demo42.txt | wc -l
echo "--- demo41 vs demo42 check diff ---"
diff /tmp/checks-demo41.txt /tmp/checks-demo42.txt; echo "diff_exit=$?"

echo "=== 3 FUNCTION INVENTORY ==="
for d in demo36 demo42; do echo "--- $d functions ---"; grep -n "function \|const [A-Za-z_]* =.*=>\|async function\|const [A-Za-z_]* = async" builds/$d/cdp_test3.mjs; done

echo "=== 4 CANDIDATE PRESENCE (grep -n, counts) ==="
for pat in walkUntilRealm crossToRealm walkVeer crossInstrumented portalDetail measureTerrain conCrossBack faceTheRing "setDeviceMetricsOverride" "1280" gravityReadback "teleportTo(8" "teleportTo(9" "Arrival" "pulse" "NF_SHIP_EE" "setTimeout" "onclose" "m.error" "evalJs"; do echo "### PATTERN: $pat"; for d in demo36 demo42 demo41 demo39; do c=$(grep -c -F "$pat" builds/$d/cdp_test3.mjs); echo "$d count=$c"; done; echo "-- demo36 lines --"; grep -n -F "$pat" builds/demo36/cdp_test3.mjs | head -12; echo "-- demo42 lines --"; grep -n -F "$pat" builds/demo42/cdp_test3.mjs | head -12; done

echo "=== 4b SPECIFIC SNIPPETS ==="
echo "--- demo36 send() ---"; grep -n -A 30 "function send" builds/demo36/cdp_test3.mjs | head -45
echo "--- demo42 send() ---"; grep -n -A 30 "function send" builds/demo42/cdp_test3.mjs | head -45
echo "--- demo36 evalJs ---"; grep -n -A 12 "async function evalJs" builds/demo36/cdp_test3.mjs
echo "--- demo42 evalJs ---"; grep -n -A 12 "async function evalJs" builds/demo42/cdp_test3.mjs
echo "--- walkThroughRift both ---"
grep -n -A 6 "walkThroughRift" builds/demo36/cdp_test3.mjs | head -30; echo "~~42~~"; grep -n -A 6 "walkThroughRift" builds/demo42/cdp_test3.mjs | head -30
echo "--- triangle / pointer lock / mid-edge ---"
for d in demo36 demo42; do echo "-- $d --"; grep -n "pointer\|triangle\|mid-edge\|midEdge\|exitPointer\|movementX" builds/$d/cdp_test3.mjs | head -40; done
echo "--- idea flush loop ---"
for d in demo36 demo42; do echo "-- $d idea section flush --"; grep -n "backendFlush\|idea.*flush\|flush.*idea\|backlog\|windows=\|outbox" builds/$d/cdp_test3.mjs | head -40; done
echo "--- eco delta ---"
for d in demo36 demo42; do echo "-- $d eco --"; grep -n "ecoAccrue\|purse\|fresh fox" builds/$d/cdp_test3.mjs | head -30; done
echo "--- veer premise / console version ---"
for d in demo36 demo42; do echo "-- $d console veer/version --"; grep -n "veer probe\|version.*ship\|NF_SHIP_EE\|reports the dead band\|dead band" builds/$d/cdp_test3.mjs | head -30; done
echo "--- board close before touch ---"
for d in demo36 demo42; do echo "-- $d board/touch order --"; grep -n "board.*close\|close.*board\|touch:" builds/$d/cdp_test3.mjs | head -40; done
echo "--- slope tune bridge ---"
for d in demo36 demo42; do echo "-- $d slope --"; grep -n "slope\|destRealm" builds/$d/cdp_test3.mjs | head -50; done

echo "=== 5 SECTION HEADERS / COMMENTS ==="
for d in demo36 demo42; do echo "--- $d section comments ---"; grep -n "^  // \|^  //-\|^  // =\|// ----\|// ---" builds/$d/cdp_test3.mjs; done

echo "=== 6 SECTION ORDER demo42 (line numbers of key checks) ==="
grep -n 'check("' builds/demo42/cdp_test3.mjs | grep -i "standing door\|standing-door\|subspace span\|far-side door\|same door\|one link\|portal veer\|keys still cross\|keys-cross\|form:\|idea door\|roadmap" | head -80
echo "--- demo42 form/idea/roadmap check counts ---"
grep -c 'check("form:' builds/demo42/cdp_test3.mjs; grep -c 'check("idea door' builds/demo42/cdp_test3.mjs; grep -c 'check("roadmap' builds/demo42/cdp_test3.mjs
grep -n 'check("form:\|check("idea door\|check("roadmap' builds/demo42/cdp_test3.mjs
echo "--- demo36 same counts ---"
grep -c 'check("form:' builds/demo36/cdp_test3.mjs; grep -c 'check("idea door' builds/demo36/cdp_test3.mjs; grep -c 'check("roadmap' builds/demo36/cdp_test3.mjs
echo "--- abort site context demo42: faceTheRing / rift.x ---"
grep -n "rift\.x\|rift\.z\|state\.rift\|\.rift" builds/demo42/cdp_test3.mjs | head -40
grep -n "rift\.x\|rift\.z\|state\.rift\|\.rift" builds/demo36/cdp_test3.mjs | head -40
echo "--- total check line order: first/last form idea roadmap vs standing ---"
python3 - <<'PY'
import re,pathlib
for d in ["demo42","demo36"]:
    lines=pathlib.Path(f"builds/{d}/cdp_test3.mjs").read_text(errors="replace").splitlines()
    for i,l in enumerate(lines,1):
        m=re.search(r'check\("([^"]+)',l)
        if m and any(k in m.group(1).lower() for k in ["standing","far-side","same door","one link","portal veer","form:","idea door","roadmap","keys still cross","keys-cross"]):
            print(d,i,m.group(1)[:110])
    print("---")
PY

echo "=== 7 DIFF SIZES cdp ==="
echo "diff_36_vs_42=$(diff builds/demo36/cdp_test3.mjs builds/demo42/cdp_test3.mjs | wc -l)"
echo "diff_41_vs_42=$(diff builds/demo41/cdp_test3.mjs builds/demo42/cdp_test3.mjs | wc -l)"
echo "diff_39_vs_42=$(diff builds/demo39/cdp_test3.mjs builds/demo42/cdp_test3.mjs | wc -l)"
echo "diff_36_vs_41=$(diff builds/demo36/cdp_test3.mjs builds/demo41/cdp_test3.mjs | wc -l)"
echo "--- diff 41 vs 42 full ---"; diff builds/demo41/cdp_test3.mjs builds/demo42/cdp_test3.mjs
echo "--- diffstat summary via diff --stat-ish (numstat not for untracked? use wc) ---"
for pair in "demo36 demo42" "demo41 demo42" "demo39 demo42"; do set -- $pair; echo "$1 vs $2 unified0 changed lines:"; diff --unified=0 builds/$1/cdp_test3.mjs builds/$2/cdp_test3.mjs | grep -c '^[+-]'; done
echo "=== DONE ==="
