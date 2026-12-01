#!/bin/bash
set +e
echo "=== DIAG2 CONSOLE-CLOSE LEG demo110 harness ==="
cd ~/nf-repo || exit 1
F=builds/demo110/cdp_test3.mjs
echo "--- grep console leg markers ---"
grep -n "resumes unbroken\|Backquote\|console" "$F" | head -n 120
echo "--- find leg start ---"
START=$(grep -n "play resumes unbroken" "$F" | head -1 | cut -d: -f1)
echo "leg_line=$START"
if [ -n "$START" ]; then
  sed -n "$((START-120)),$((START+30))p" "$F" | cat -n
  echo "--- raw with line numbers ---"
  awk -v s=$((START-120)) -v e=$((START+30)) 'NR>=s && NR<=e {printf "%d: %s\n", NR, $0}' "$F"
fi
echo "=== DIAG2 DONE ==="
