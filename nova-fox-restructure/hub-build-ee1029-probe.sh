#!/bin/bash
set -u
cd /home/wbic16/nf-repo || exit 99
echo "=== HEAD ==="; git log --oneline -3; git status --porcelain | head -30
echo "=== demo27 invariants ==="
cd builds/demo27
sha256sum index.html; ls -l index.html; grep -c "NF_SHIP_EE:974" index.html; grep -o "NF_SHIP_EE:[0-9]*" index.html | head -3
grep -E "gravityCoord|formCoord|ideaCoord" game3.js | head -6
grep -n "9393\|NF_PORT\|const PORT" cdp_test3.mjs | head -10
echo "=== builds listing with mtimes ==="
ls -ldt /home/wbic16/nf-repo/builds/demo* | head -40
echo "=== ports in use by cdp harnesses ==="
grep -rhoE "93[0-9][0-9]|94[0-9][0-9]" /home/wbic16/nf-repo/builds/demo*/cdp_test3.mjs 2>/dev/null | sort | uniq -c | sort -rn | head -30
echo "=== per-tree port defaults ==="
for d in /home/wbic16/nf-repo/builds/demo*/; do p=$(grep -oE "NF_PORT[^,)]*|default[^ ]* 9[0-9]{3}|PORT = [0-9]+" "$d/cdp_test3.mjs" 2>/dev/null | head -2 | tr '\n' ' '); echo "$(basename $d): $p"; done
echo "=== running cdp processes ==="
ps aux | grep -E "cdp_test3|chrome" | grep -v grep | head -10
echo "=== git tracked demo31/32 ==="
git ls-files builds/ | cut -d/ -f2 | sort -u | tr '\n' ' '; echo
echo "=== demo31 contents ==="
ls /home/wbic16/nf-repo/builds/demo31 | head; grep -E "ideaCoord" /home/wbic16/nf-repo/builds/demo31/game3.js 2>/dev/null | head -2
echo "=== jenkins jobs ==="
ls /var/lib/jenkins/jobs/ 2>/dev/null | grep -i nova
echo "=== DONE ==="
