#!/bin/bash
set +e
cd ~/nf-repo || exit 9
echo "===TIME EE==="
date -Is; echo "unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
echo "===DEMO93 vs DEMO94 diff -r brief (excluding assets?) full brief count==="
diff -rq builds/demo93 builds/demo94 > /tmp/nf1484-d93d94.txt 2>&1; echo "diff_exit=$?"
wc -l /tmp/nf1484-d93d94.txt; cat /tmp/nf1484-d93d94.txt
echo "===PER-FILE diff stat for key sources==="
for f in world.js game3.js test3.mjs index.html lite.html _built_module3.mjs cdp_test3.mjs; do echo "--- $f ---"; if [ -f builds/demo93/$f ] && [ -f builds/demo94/$f ]; then diff -q builds/demo93/$f builds/demo94/$f; echo "lines_demo93=$(wc -l < builds/demo93/$f) lines_demo94=$(wc -l < builds/demo94/$f)"; diff builds/demo93/$f builds/demo94/$f | grep -c '^[<>]'; else echo "missing in one tree"; ls -l builds/demo93/$f builds/demo94/$f 2>&1; fi; done
echo "===GIT DIFF STAT SUMMARY LINE==="
git diff --stat bbd9f323ef4240afae909982fa662651f3235e8e..07965ff7449bb439004b035b0ac3e3a350223a30 | tail -5
echo "===GIT DIFF SHORTSTAT==="
git diff --shortstat bbd9f323ef4240afae909982fa662651f3235e8e..07965ff7449bb439004b035b0ac3e3a350223a30
echo "===CLEANUP COMMIT FILES==="
git show --stat --oneline 07965ff7449bb439004b035b0ac3e3a350223a30 | head -40
git show --name-status --format='' 07965ff7449bb439004b035b0ac3e3a350223a30
echo "===BUILD COMMIT FILES NON-ASSET COUNT==="
git show --name-only --format='' 1593c00eb9c474118cd02548f9a33f8093adb7d7 | grep -v '^$' | wc -l
git show --name-only --format='' 1593c00eb9c474118cd02548f9a33f8093adb7d7 | grep -v '/assets/' | head -80
