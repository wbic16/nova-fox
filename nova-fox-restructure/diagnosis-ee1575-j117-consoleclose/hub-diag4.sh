#!/bin/bash
set +e
echo "=== DIAG4 CROSS-RUN + HUM + DIFFS ==="
cd ~/nf-repo || exit 1
echo "--- prior consoles present ---"
ls -l /tmp/c107.txt /tmp/c112.txt /tmp/c113.txt /tmp/c114.txt /tmp/e2e115-console.txt /tmp/e2e116-console.txt /tmp/e2e117-console.txt 2>&1
for f in /tmp/c107.txt /tmp/c112.txt /tmp/c113.txt /tmp/c114.txt /tmp/e2e115-console.txt /tmp/e2e116-console.txt /tmp/e2e117-console.txt; do
  if [ -f "$f" ]; then
    echo "== $f lines=$(wc -l < $f) sha=$(sha256sum $f | cut -c1-16) =="
    grep -n "play resumes unbroken" "$f"
    grep -n "E2E-SUMMARY" "$f"
  else
    echo "== $f MISSING =="
  fi
done
echo "--- harness leg diff across trees (console-close section) ---"
for d in demo107 demo108 demo109 demo110; do
  if [ -f builds/$d/cdp_test3.mjs ]; then
    echo "== $d sha=$(sha256sum builds/$d/cdp_test3.mjs) =="
    grep -n "play resumes unbroken" builds/$d/cdp_test3.mjs
  else echo "== $d absent =="; fi
done
echo "--- full cdp diff demo109 vs demo110 ---"
diff -u builds/demo109/cdp_test3.mjs builds/demo110/cdp_test3.mjs
echo "--- game sha demo107..110 ---"
for d in demo107 demo108 demo109 demo110; do echo "$d game3=$(sha256sum builds/$d/game3.js 2>/dev/null | cut -d' ' -f1) world=$(sha256sum builds/$d/world.js 2>/dev/null | cut -d' ' -f1) index=$(sha256sum builds/$d/index.html 2>/dev/null | cut -d' ' -f1)"; done
echo "--- hum diff demo107->demo108 grep console/pos/vel/pause terms ---"
diff builds/demo107/game3.js builds/demo108/game3.js > /tmp/humdiff.txt 2>&1; echo "hum game3 diff lines=$(wc -l < /tmp/humdiff.txt)"
grep -n "console\|Backquote\|state.pos\|state.vel\|paused\|requestAnimation" /tmp/humdiff.txt | head -n 40
echo "humdiff grep done"
diff builds/demo107/world.js builds/demo108/world.js > /tmp/humdiffw.txt 2>&1; echo "hum world diff lines=$(wc -l < /tmp/humdiffw.txt)"
grep -n "console\|Backquote\|pos\|vel\|paused" /tmp/humdiffw.txt | head -n 40
echo "--- hum functions ---"
grep -n "humNoteFoxAction\|humTick\|function hum" builds/demo110/game3.js | head -n 20
echo "=== DIAG4 DONE ==="
