#!/bin/bash
set -u
cd /home/wbic16/nf-repo || exit 99
echo "=== HOST ==="; hostname; uptime; node --version; date -u
echo "HEAD: $(git rev-parse HEAD)"
echo "expected: 8f8625ea6715df42164b266909870f4443a34ea3"
git log --oneline -3
echo "--- full status ---"
git status --porcelain
echo "--- builds list ---"
ls builds/
echo "--- demo24 exists? ---"
[ -e builds/demo24 ] && echo "demo24 EXISTS" || echo "demo24 absent"
[ -e builds/demo25 ] && echo "demo25 EXISTS" || echo "demo25 absent"
echo "--- demo23 invariants ---"
cd builds/demo23
sha256sum index.html; stat -c '%s' index.html
grep -o 'NF_SHIP_EE:[0-9]*' index.html | sort | uniq -c
grep -n 'gravityCoord\|formCoord\|ideaCoord' game3.js | grep '1\.1\.1' || true
echo "--- ports in use (93xx) ---"
ss -tlnp 2>/dev/null | grep -E ':93[0-9][0-9]' || echo "no 93xx listeners"
echo "--- chrome procs ---"
pgrep -af 'cdp_test|chrome' | head -n 20 || echo "none"
echo "--- e2e log (EE980) full ---"
cat /tmp/demo23-test-e2e.log | cut -c1-400
echo "=== DONE ==="
