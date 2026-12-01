#!/bin/bash
set +e
cd ~/nf-repo || exit 1
echo "=== all credits += / creditsMinted sites game3+world+economy demo77 ==="
grep -n -E "credits \+=|creditsMinted|dailyPrizeDraw|checkDaily" builds/demo77/game3.js builds/demo77/world.js builds/demo77/economy.js | head -40
echo "=== tokens -= / tokens spent sites ==="
grep -n -E "tokens -=|tokens =|spendTokens" builds/demo77/game3.js builds/demo77/economy.js | head -30
echo "=== cdp sections before ladder that touch economy/daily/prize/solver (lines <1193) ==="
grep -n -E "ecoAccrue|ecoState|daily|prize|solver|place of the day|checkDaily|btn-" builds/demo77/cdp_test3.mjs | awk -F: '$1<1193' | head -50
echo "=== durations ==="
for bn in 59 62 64 65 66; do python3 -c "import json; d=json.load(open('/tmp/nf1385/api-$bn.json')); print($bn, d.get('duration'), d.get('result'))"; done
echo "=== first 134 console lines diff 64 vs 65 (names only) ==="
for bn in 64 65 66 62; do grep -oE "(ok|FAIL)  .*" /tmp/nf1385/console-$bn.txt | sed 's/ {.*//' > /tmp/nf1385/names-$bn.txt; done
diff /tmp/nf1385/names-64.txt /tmp/nf1385/names-65.txt; echo "diff64-65 exit=$?"
diff /tmp/nf1385/names-65.txt /tmp/nf1385/names-66.txt; echo "diff65-66 exit=$?"
diff /tmp/nf1385/names-59.txt /tmp/nf1385/names-62.txt 2>/dev/null | head; grep -oE "(ok|FAIL)  .*" /tmp/nf1385/console-59.txt | sed 's/ {.*//' > /tmp/nf1385/names-59.txt; diff /tmp/nf1385/names-59.txt /tmp/nf1385/names-62.txt | head -20
