#!/bin/bash
set +e
echo "=== PRODUCER EE1627 APPLY + BUILD + UNIT ==="
WT=~/nf-producer-ee1627-f97
cp /tmp/ee1627/resolved-world.js "$WT/builds/demo140/world.js"
cp /tmp/ee1627/resolved-game3.js "$WT/builds/demo140/game3.js"
cp /tmp/ee1627/resolved-test3.mjs "$WT/builds/demo140/test3.mjs"
cp "$WT/builds/demo140/world.js" /tmp/ee1627/world-final.mjs
node --check /tmp/ee1627/world-final.mjs; echo "world_final_check=$?"
node --check "$WT/builds/demo140/game3.js"; echo "game3_final_check=$?"
node --check "$WT/builds/demo140/test3.mjs"; echo "test3_final_check=$?"
echo "--- footprint vs demo139 ---"
cd "$WT/builds" || exit 1
for f in world.js game3.js test3.mjs page3.html; do if cmp -s demo139/$f demo140/$f; then echo "$f IDENTICAL"; else echo "$f DIFFERS"; fi; done
echo "--- BUILD ---"
cd "$WT/builds/demo140" || exit 1
python3 build3.py > /tmp/ee1627-build.log 2>&1; echo "build_exit=$?"
tail -5 /tmp/ee1627-build.log
grep -i "beat\|narration\|embedded" /tmp/ee1627-build.log | head -5
echo "index_bytes=$(wc -c < index.html) index_sha=$(sha256sum index.html | awk '{print $1}')"
echo "NF_SHIP_EE occurrences: $(grep -o 'NF_SHIP_EE:[0-9]*' index.html | sort | uniq -c)"
echo "monsterThreatStance in index: $(grep -c 'monsterThreatStance' index.html) in built_module: $(grep -c 'monsterThreatStance' _built_module3.mjs)"
echo "--- UNIT ---"
node test3.mjs > /tmp/ee1627-unit.log 2>&1; echo "unit_exit=$?"
tail -3 /tmp/ee1627-unit.log
echo "=== VERIFY DONE ==="
