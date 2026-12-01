#!/bin/bash
set +e
echo "=== VERIFY EE1576 demo111 START ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
node --check builds/demo111/cdp_test3.mjs; echo "node_check_exit=$?"
echo "--- diff -rq demo110 vs demo111 ---"
diff -rq builds/demo110 builds/demo111; echo "diffrq_exit=$?"
diff -u builds/demo110/cdp_test3.mjs builds/demo111/cdp_test3.mjs > /tmp/demo111.diff; echo "diff_lines=$(wc -l < /tmp/demo111.diff)"
cat /tmp/demo111.diff
echo "--- game byte hashes demo110 vs demo111 ---"
for f in game3.js world.js test3.mjs build3.py index.html page3.html; do
  a=$(sha256sum builds/demo110/$f | cut -d' ' -f1); b=$(sha256sum builds/demo111/$f | cut -d' ' -f1)
  if [ "$a" = "$b" ]; then echo "$f IDENTICAL $a"; else echo "$f DIFFER demo110=$a demo111=$b"; fi
done
echo "--- NF_SHIP_EE demo111 ---"
grep -o "NF_SHIP_EE:[0-9]*" builds/demo111/index.html | sort | uniq -c
echo "--- assertion byte-check ---"
grep -n "play resumes unbroken" builds/demo111/cdp_test3.mjs
grep -F 'Math.hypot(resumePos2.x - resumePos.x, resumePos2.z - resumePos.z) > 0.5,' builds/demo111/cdp_test3.mjs && echo "assertion_line_present"
grep -F '${JSON.stringify(resumePos)} -> ${JSON.stringify(resumePos2)}' builds/demo111/cdp_test3.mjs && echo "detail_line_present"
echo "--- leg context demo111 ---"
grep -n "resumePos\|resumeT0\|resumePoll" builds/demo111/cdp_test3.mjs
awk 'NR>=2178 && NR<=2205 {printf "%d: %s\n", NR, $0}' builds/demo111/cdp_test3.mjs
echo "--- fixed hold gone from this leg (sleep(900) count total, expect only the other leg at ~1734) ---"
grep -n "sleep(900)" builds/demo111/cdp_test3.mjs
git status --porcelain | head -20
echo "=== VERIFY DONE ==="
