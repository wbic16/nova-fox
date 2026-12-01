#!/bin/bash
set +e
echo "=== INSPECT EE1567 demo108 cdp START ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "--- narration leg lines 380-400 (numbered) ---"
sed -n '380,400p' builds/demo108/cdp_test3.mjs | cat -n
echo "--- narration absolute line numbers ---"
awk 'NR>=385 && NR<=392 {printf "%d: %s\n", NR, $0}' builds/demo108/cdp_test3.mjs
echo "--- grep Joy beats / BEAT-dance in harness ---"
grep -n "Joy beats ready\|BEAT-dance\|BEAT-sandmelt" builds/demo108/cdp_test3.mjs
echo "--- slope leg: grep ---"
grep -n "slope probe\|rift-slope\|slopeSnap\|foxSnap\|conRun" builds/demo108/cdp_test3.mjs | head -60
echo "--- slope leg context (find line then show +-40) ---"
L=$(grep -n "slope probe crosses" builds/demo108/cdp_test3.mjs | head -1 | cut -d: -f1); echo "slope_check_line=$L"
if [ -n "$L" ]; then S=$((L-45)); E=$((L+10)); sed -n "${S},${E}p" builds/demo108/cdp_test3.mjs | cat -n; echo "--- absolute ---"; awk -v s=$S -v e=$E 'NR>=s && NR<=e {printf "%d: %s\n", NR, $0}' builds/demo108/cdp_test3.mjs; fi
echo "=== INSPECT DONE ==="
