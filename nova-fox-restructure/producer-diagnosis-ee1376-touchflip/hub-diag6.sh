#!/bin/bash
set +e
cd ~/nf-repo
git diff ebd9b62..b6550d4 -- builds/demo73/world.js > /tmp/nf1376/world.diff
git diff ebd9b62..b6550d4 -- builds/demo73/game3.js > /tmp/nf1376/game.diff
echo "=== WORLD DIFF (first hunk inDungeon) ==="
sed -n '1,120p' /tmp/nf1376/world.diff
echo "=== GAME DIFF ==="
cat /tmp/nf1376/game.diff
echo "=== console diff 59 vs 60 check names ==="
grep -oE "(ok|FAIL)  .*" /tmp/nf1376/console59.txt | sed 's/.*\(ok\|FAIL\)  //' | sort > /tmp/nf1376/n59.txt
grep -oE "(ok|FAIL)  .*" /tmp/nf1376/console60.txt | sed 's/.*\(ok\|FAIL\)  //' | sort > /tmp/nf1376/n60.txt
diff /tmp/nf1376/n59.txt /tmp/nf1376/n60.txt | head -60
echo "=== console60 lines 140-185 raw ==="
sed -n '140,185p' /tmp/nf1376/console60.txt
echo "=== console59 same region ==="
grep -n "touch" /tmp/nf1376/console59.txt
