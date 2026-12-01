#!/bin/bash
set -eu
cd /home/wbic16/nf-repo
echo "=== HOST/EE ==="; hostname; date -Is; echo "EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
git fetch origin exo
echo "HEAD=$(git rev-parse HEAD) origin=$(git rev-parse origin/exo)"
[ "$(git rev-parse HEAD)" = "7d2ec4ae16cff8d6752efd51c0360ce542630a20" ] || { echo "HEAD_NOT_EXPECTED — STOP"; exit 3; }
[ "$(git rev-parse HEAD)" = "$(git rev-parse origin/exo)" ] || { echo "HEAD_NOT_AT_ORIGIN — STOP"; exit 3; }
[ ! -e builds/demo43 ] || { echo "demo43 EXISTS — STOP"; exit 4; }
echo "demo42 index sha:"; sha256sum builds/demo42/index.html
[ "$(sha256sum builds/demo42/index.html | cut -d' ' -f1)" = "ce03600a2765e6f01bb0c2323c9e23e978fee18dcbccc298c28adfe655013265" ] || { echo "DEMO42 INDEX SHA MISMATCH — STOP"; exit 5; }
[ -f builds/demo36/cdp_test3.mjs ] || { echo "demo36 harness missing — STOP"; exit 6; }
echo "=== COPY demo42 -> demo43 ==="
cp -a builds/demo42 builds/demo43
echo "=== PORT ==="
python3 /home/wbic16/hub-build-item5-port.py
echo "=== SYNTAX ==="
node --check builds/demo43/cdp_test3.mjs && echo "node_check_ok cdp_test3.mjs"
echo "=== TREE DIFF vs demo42 (must be ONLY cdp_test3.mjs) ==="
diff -rq builds/demo42 builds/demo43 || true
echo "=== ARTIFACT INVARIANTS demo43 ==="
sha256sum builds/demo43/index.html; stat -c '%s' builds/demo43/index.html
grep -o 'NF_SHIP_EE:[0-9]*' builds/demo43/index.html | sort | uniq -c
grep -n 'NF_PORT' builds/demo43/cdp_test3.mjs | head -2
echo "=== CHECK NAMES ==="
python3 - <<'PY'
import re, pathlib
def names(d):
    t=pathlib.Path(f"builds/{d}/cdp_test3.mjs").read_text()
    return set(re.findall(r'check\(\s*"([^"]+)"', t))
a, b = names("demo42"), names("demo43")
print("demo42", len(a), "demo43", len(b))
print("removed:", sorted(a-b))
print("added:", sorted(b-a))
PY
echo "=== UNIT demo43 ==="
(cd builds/demo43 && node test3.mjs > /tmp/demo43-unit.log 2>&1; echo "unit_exit=$?") || true
tail -3 /tmp/demo43-unit.log
grep -c 'FAIL' /tmp/demo43-unit.log || echo "no FAIL lines"
echo "=== DONE BUILD ==="
