#!/bin/bash
set -u
cd /home/wbic16/nf-repo || exit 99
echo "=== HOST ==="; hostname; date -Is; node --version; echo "EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
echo "=== HEAD ==="; git rev-parse HEAD; git rev-parse origin/exo 2>/dev/null || echo "no origin/exo ref locally"
echo "=== ANCESTOR 621608c ==="
git merge-base --is-ancestor 621608cb234366bbedce02f5c37b3ef463700cfb HEAD && echo "ANCESTOR_HEAD: yes" || echo "ANCESTOR_HEAD: NO"
git merge-base --is-ancestor 621608cb234366bbedce02f5c37b3ef463700cfb origin/exo 2>/dev/null && echo "ANCESTOR_ORIGIN_EXO: yes" || echo "ANCESTOR_ORIGIN_EXO: NO_or_no_ref"
git log --oneline -5 621608cb234366bbedce02f5c37b3ef463700cfb 2>/dev/null | head -5
echo "=== STATUS demo43 ==="; git status --porcelain -- builds/demo43; echo "(end status demo43)"
echo "=== INDEX demo43 ==="; sha256sum builds/demo43/index.html; stat -c '%s' builds/demo43/index.html
echo "expected_sha=ce03600a2765e6f01bb0c2323c9e23e978fee18dcbccc298c28adfe655013265 expected_bytes=7222576"
[ "$(sha256sum builds/demo43/index.html | awk '{print $1}')" = "ce03600a2765e6f01bb0c2323c9e23e978fee18dcbccc298c28adfe655013265" ] && echo "INDEX_SHA_MATCH: yes" || echo "INDEX_SHA_MATCH: NO"
[ "$(stat -c '%s' builds/demo43/index.html)" = "7222576" ] && echo "INDEX_BYTES_MATCH: yes" || echo "INDEX_BYTES_MATCH: NO"
echo "NF1081_count=$(grep -o 'NF_SHIP_EE:1081' builds/demo43/index.html | wc -l)"
grep -o 'NF_SHIP_EE:[0-9]*' builds/demo43/index.html | sort | uniq -c
echo "=== CDP ==="; grep -n '9463' builds/demo43/cdp_test3.mjs | head -5
node --check builds/demo43/cdp_test3.mjs; echo "node_check_exit=$?"
echo "=== DIFF vs demo42 (names) ==="; git diff --name-only 621608cb234366bbedce02f5c37b3ef463700cfb^ 621608cb234366bbedce02f5c37b3ef463700cfb 2>/dev/null | head -20; echo "(diff end)"
echo "=== UNIT ==="
cd /home/wbic16/nf-repo/builds/demo43
node test3.mjs > /tmp/demo43-test-unit.log 2>&1; echo "unit_exit=$?"
tail -n 30 /tmp/demo43-test-unit.log
echo "passed_failed:"; grep -E 'passed|failed' /tmp/demo43-test-unit.log | tail -10
echo "FAIL_lines:"; grep 'FAIL' /tmp/demo43-test-unit.log || echo "none"
echo "=== AFTER ==="
cd /home/wbic16/nf-repo; git status --porcelain -- builds/demo43; echo "(end after)"
sha256sum builds/demo43/index.html
echo "=== DONE ==="
