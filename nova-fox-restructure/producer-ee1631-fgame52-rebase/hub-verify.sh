#!/bin/bash
set +e
echo "=== PRODUCER EE1631 APPLY + BUILD + UNIT ==="
WT=~/nf-producer-ee1631-f52
cp /tmp/ee1631/resolved-world.js "$WT/builds/demo142/world.js"
cp /tmp/ee1631/resolved-game3.js "$WT/builds/demo142/game3.js"
cp /tmp/ee1631/resolved-test3.mjs "$WT/builds/demo142/test3.mjs"
cp "$WT/builds/demo142/world.js" /tmp/ee1631/world-final.mjs
node --check /tmp/ee1631/world-final.mjs; echo "world_final_check=$?"
node --check "$WT/builds/demo142/game3.js"; echo "game3_final_check=$?"
node --check "$WT/builds/demo142/test3.mjs"; echo "test3_final_check=$?"
echo "--- footprint vs demo141 ---"
cd "$WT/builds" || exit 1
for f in world.js game3.js test3.mjs page3.html build3.py music.js; do if cmp -s demo141/$f demo142/$f; then echo "$f IDENTICAL"; else echo "$f DIFFERS"; fi; done
echo "--- BUILD ---"
cd "$WT/builds/demo142" || exit 1
python3 build3.py > /tmp/ee1631-build.log 2>&1; echo "build_exit=$?"
tail -5 /tmp/ee1631-build.log
grep -i "beat\|narration\|embedded" /tmp/ee1631-build.log | head -5
echo "index_bytes=$(wc -c < index.html) index_sha=$(sha256sum index.html | awk '{print $1}')"
echo "NF_SHIP_EE occurrences: $(grep -o 'NF_SHIP_EE:[0-9]*' index.html | sort | uniq -c)"
echo "arrivalBeatId in index: $(grep -c 'arrivalBeatId' index.html) in built_module: $(grep -c 'arrivalBeatId' _built_module3.mjs)"
echo "--- UNIT ---"
node test3.mjs > /tmp/ee1631-unit.log 2>&1; echo "unit_exit=$?"
tail -3 /tmp/ee1631-unit.log
echo "=== VERIFY DONE ==="
