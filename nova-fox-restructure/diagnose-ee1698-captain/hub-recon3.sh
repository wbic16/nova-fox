#!/bin/bash
set +e
cd ~/nf-consumer-ee1693/builds/demo160 || exit 1
echo "--- waitFor impl (lines 270-310) ---"
sed -n '270,310p' cdp_test3.mjs
echo "--- strike hint section ---"
grep -n "strike hint\|meetShadow\|encounter again\|raises the cap" cdp_test3.mjs | head -30
echo "--- diag idiom: how diag-dash differs from cdp_test3 (head + diff stat) ---"
head -30 diag-dash.mjs
diff <(cat cdp_test3.mjs) <(cat diag-dash.mjs) | head -40
echo "diff_lines=$(diff cdp_test3.mjs diag-dash.mjs | wc -l)"
echo "--- NOVA_FOX3 exposed helpers for guardian/monster ---"
grep -n "monsterWorldPos\|encounterState\|guardianState\|bossState" game3.js | head -20
grep -n "encounterState" cdp_test3.mjs | head
echo "=== RECON3 DONE ==="
