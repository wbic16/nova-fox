#!/bin/bash
set -u
cd /home/wbic16/nf-repo || exit 99
echo "=== form anim check ==="
for d in demo36 demo42; do echo "--- $d ---"; sed -n "$(( $(grep -n 'form: the worn form animates' builds/$d/cdp_test3.mjs | cut -d: -f1) - 2 )),+12p" builds/$d/cdp_test3.mjs; done
echo "=== fox vision cross-back preamble ==="
for d in demo36 demo42; do echo "--- $d ---"; sed -n "$(( $(grep -n 'FOX VISION' builds/$d/cdp_test3.mjs | cut -d: -f1) )),+70p" builds/$d/cdp_test3.mjs | head -80; done
echo "=== standing door stance preamble ==="
for d in demo36 demo42; do echo "--- $d ---"; sed -n "$(( $(grep -n 'THE DOOR STANDS' builds/$d/cdp_test3.mjs | cut -d: -f1) )),+50p" builds/$d/cdp_test3.mjs | head -60; done
echo "=== keys-home leg ==="
for d in demo36 demo42; do echo "--- $d ---"; sed -n "$(( $(grep -n 'keys still cross home' builds/$d/cdp_test3.mjs | cut -d: -f1) - 35 )),+40p" builds/$d/cdp_test3.mjs; done
echo "=== console terrain inline vs measureTerrain step rule ==="
for d in demo36 demo42; do echo "--- $d terrain def ---"; grep -n "measureTerrain\|const terrain" builds/$d/cdp_test3.mjs; sed -n "$(( $(grep -n 'const terrain = \|const measureTerrain' builds/$d/cdp_test3.mjs | head -1 | cut -d: -f1) )),+40p" builds/$d/cdp_test3.mjs; done
echo "=== python exact set diffs ==="
python3 - <<'PY'
import re,pathlib
def s(d):
    t=pathlib.Path(f"builds/{d}/cdp_test3.mjs").read_text(errors="replace")
    return set(re.findall(r'check\(\s*"([^"]+)"',t))
for a,b in [("demo36","demo42"),("demo39","demo42"),("demo41","demo42"),("demo36","demo39")]:
    A,B=s(a),s(b); print(a,b,"onlyA",len(A-B),"onlyB",len(B-A),"common",len(A&B))
    if a=="demo39":
        print(" only39:",sorted(A-B)); print(" only42vs39 count",len(B-A))
PY
echo "=== DONE3 ==="
