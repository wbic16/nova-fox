#!/bin/bash
set -u
echo "=== LOG32 FULL ==="
cat /tmp/item5-e2e-32.log
echo "=== HARNESS GREP ==="
cd /home/wbic16/nf-repo/builds/demo43 || exit 99
wc -l cdp_test3.mjs; sha256sum cdp_test3.mjs index.html
grep -n "walkUntilRealm\|walkThroughRift\|crossToRealm\|crossInstrumented\|pulse\|500" cdp_test3.mjs | head -80
echo "=== EE1051 ==="
grep -n "1051\|cross-back\|realm premise" cdp_test3.mjs | head -40
grep -rn "1051" /home/wbic16/nf-repo/builds/demo43/*.mjs /home/wbic16/nf-repo/builds/demo43/*.js 2>/dev/null | head -40
