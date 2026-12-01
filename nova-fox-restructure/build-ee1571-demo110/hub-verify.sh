#!/bin/bash
set +e
echo "=== VERIFY EE1571 demo110 START ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
node --check builds/demo110/cdp_test3.mjs; echo "node_check_exit=$?"
echo "--- diff -rq demo109 vs demo110 ---"
diff -rq builds/demo109 builds/demo110; echo "diffrq_exit=$?"
diff -u builds/demo109/cdp_test3.mjs builds/demo110/cdp_test3.mjs > /tmp/demo110.diff; echo "diff_lines=$(wc -l < /tmp/demo110.diff)"
cat /tmp/demo110.diff
echo "--- game byte hashes demo109 vs demo110 ---"
for f in game3.js world.js test3.mjs build3.py index.html page3.html; do
  a=$(sha256sum builds/demo109/$f | cut -d' ' -f1); b=$(sha256sum builds/demo110/$f | cut -d' ' -f1)
  if [ "$a" = "$b" ]; then echo "$f IDENTICAL $a"; else echo "$f DIFFER demo109=$a demo110=$b"; fi
done
echo "--- NF_SHIP_EE demo110 ---"
grep -o "NF_SHIP_EE:[0-9]*" builds/demo110/index.html | sort | uniq -c
echo "--- pin present + context ---"
grep -n "state.hp = NOVA_FOX3.state.maxHp" builds/demo110/cdp_test3.mjs
awk 'NR>=2110 && NR<=2132 {printf "%d: %s\n", NR, $0}' builds/demo110/cdp_test3.mjs
echo "--- assertion line ---"
grep -n "PASS" builds/demo110/cdp_test3.mjs | grep -i crossed
git status --porcelain | head -20
echo "=== VERIFY DONE ==="
