#!/bin/bash
set +e
echo "=== DIAG EE1641 START ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
echo "--- hub HEADs ---"
cd ~/nf-repo 2>/dev/null && echo "nf-repo HEAD=$(git rev-parse HEAD) branch=$(git branch --show-current) dirty=$(git status --porcelain | wc -l)"
git ls-remote origin exo 2>&1 | head
echo "consumer-ee1638: $(git -C ~/nf-consumer-ee1638 rev-parse HEAD 2>&1) status=$(git -C ~/nf-consumer-ee1638 status --porcelain 2>&1 | wc -l)"
echo "producer-ee1640: $(git -C ~/nf-producer-ee1640-f98fresh rev-parse HEAD 2>&1) branch=$(git -C ~/nf-producer-ee1640-f98fresh branch --show-current 2>&1)"
ls -d ~/nf-consumer-ee1638/builds/demo145 ~/nf-producer-ee1640-f98fresh/builds/demo146 2>&1
for d in ~/nf-consumer-ee1638/builds/demo145 ~/nf-producer-ee1640-f98fresh/builds/demo146; do echo "== $d =="; sha256sum $d/index.html $d/cdp_test3.mjs $d/game3.js $d/world.js 2>&1; grep -o "NF_SHIP_EE:[0-9]*" $d/index.html | sort | uniq -c; wc -l $d/cdp_test3.mjs $d/game3.js $d/world.js; done
echo "--- diff demo145 vs demo146 cdp/game/world (expect cdp identical, game differs only F98) ---"
diff -q ~/nf-consumer-ee1638/builds/demo145/cdp_test3.mjs ~/nf-producer-ee1640-f98fresh/builds/demo146/cdp_test3.mjs; echo "cdp_diff_rc=$?"
diff ~/nf-consumer-ee1638/builds/demo145/game3.js ~/nf-producer-ee1640-f98fresh/builds/demo146/game3.js | head -n 80
echo "--- cdp: function index ---"
grep -n "function \|const.*=.*async\|walkThroughRift\|crossHome\|standing door\|same door\|one link\|link return" ~/nf-consumer-ee1638/builds/demo145/cdp_test3.mjs | head -n 200
