#!/bin/bash
set +e
echo "=== DIAG EE1445-4 FOXVISION CODE + BASELINE ==="
cd ~/nf-repo || exit 1
echo "--- cdp fox vision section 1700,1780 demo88 ---"
sed -n '1700,1780p' builds/demo88/cdp_test3.mjs
echo "--- game3 inHall / foxVisionState ---"
grep -n "inHall\|foxVisionState" builds/demo88/game3.js | head -30
echo "--- crossHome call sites context lines ---"
for ln in 1717 1875 1944 1996; do echo "== around $ln =="; sed -n "$((ln-6)),$((ln+2))p" builds/demo88/cdp_test3.mjs; done
echo "--- #82 console files on hub ---"
ls -la /tmp/*82* /tmp/*1440* /tmp/*1438*console* 2>&1 | head -30
for f in /tmp/nf1438-console.txt /tmp/e2e82-console.txt; do if [ -f "$f" ]; then echo "== $f =="; grep -c "crossHomeToNova attempt" "$f"; grep -n "crossHomeToNova attempt.*failed\|E2E-SUMMARY\|fox vision: the deep\|veer probe crosses\|slope probe crosses" "$f" | head -30; fi; done
echo "--- all tmp consoles crossHome failed counts ---"
for f in /tmp/*console*.txt; do echo "$f failed_attempts=$(grep -c 'crossHomeToNova attempt.*failed' "$f" 2>/dev/null) summary=$(grep 'E2E-SUMMARY' "$f" 2>/dev/null | tail -1)"; done
echo "DIAG4_DONE"
