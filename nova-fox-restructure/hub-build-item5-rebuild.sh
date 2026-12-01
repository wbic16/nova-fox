#!/bin/bash
set -eu
cd /home/wbic16/nf-repo
echo "EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
git fetch origin exo
[ "$(git rev-parse HEAD)" = "7d2ec4ae16cff8d6752efd51c0360ce542630a20" ] || { echo "HEAD MOVED — STOP"; exit 3; }
# demo43 is this builder's own uncommitted tree from the failed first port; verify untracked before removing
git status --porcelain -- builds/demo43 | head -3
git ls-files --error-unmatch builds/demo43/cdp_test3.mjs 2>/dev/null && { echo "demo43 TRACKED — STOP"; exit 4; } || echo "demo43 untracked (ours) — safe to rebuild"
rm -rf builds/demo43
cp -a builds/demo42 builds/demo43
python3 /home/wbic16/hub-build-item5-port.py
node --check builds/demo43/cdp_test3.mjs && echo "NODE_CHECK_OK"
diff -rq builds/demo42 builds/demo43 || true
sha256sum builds/demo43/index.html
grep -o 'NF_SHIP_EE:[0-9]*' builds/demo43/index.html | sort | uniq -c
python3 - <<'PY'
import re, pathlib
def names(d):
    t=pathlib.Path(f"builds/{d}/cdp_test3.mjs").read_text()
    return set(re.findall(r'check\(\s*"([^"]+)"', t))
a,b=names("demo42"),names("demo43")
print("checks demo42", len(a), "demo43", len(b)); print("removed", sorted(a-b)); print("added", sorted(b-a))
PY
(cd builds/demo43 && node test3.mjs > /tmp/demo43-unit.log 2>&1; echo "unit_exit=$?") || true
tail -2 /tmp/demo43-unit.log
echo "=== DONE REBUILD ==="
