#!/bin/bash
set +e
echo "=== PRODUCER EE1625 WORLD DIFF VERIFY + APPLY + BUILD + UNIT ==="
echo "strikeFlinchTicks occurrences: resolved=$(grep -o 'strikeFlinchTicks' /tmp/ee1625/resolved-world.js | wc -l) current=$(grep -o 'strikeFlinchTicks' /tmp/ee1625/current-world.js | wc -l) other=$(grep -o 'strikeFlinchTicks' /tmp/ee1625/other-world.js | wc -l)"
echo "--- diff current -> resolved (world) hunk headers ---"
diff /tmp/ee1625/current-world.js /tmp/ee1625/resolved-world.js | grep -c '^[<>]'
diff /tmp/ee1625/current-world.js /tmp/ee1625/resolved-world.js | grep '^[<>]' | grep -v 'F-GAME-96\|hitsTaken\|STRIKE_RECOIL\|AGGRESSION\|monsterAggression\|aggressionLevel\|_monsterStrikeRecoil\|monsterActionInterval\|monsterAccelFor\|_monsterStepBack\|hits' | head -40
echo "--- diff base -> other (world) changed-line count ---"
diff /tmp/ee1625/base-world.js /tmp/ee1625/other-world.js | grep -c '^[<>]'
echo "--- diff current -> resolved (test3) summary ---"
diff /tmp/ee1625/current-test3.mjs /tmp/ee1625/resolved-test3.mjs | grep -c '^[<>]'
diff /tmp/ee1625/current-test3.mjs /tmp/ee1625/resolved-test3.mjs | grep '^<' | head -10
echo "removed_lines_above (expect none except possibly none)"
echo "--- APPLY ---"
WT=~/nf-producer-ee1625-f96
cp /tmp/ee1625/resolved-world.js "$WT/builds/demo139/world.js"
cp /tmp/ee1625/resolved-test3.mjs "$WT/builds/demo139/test3.mjs"
cp "$WT/builds/demo139/world.js" /tmp/ee1625/world-final.mjs
node --check /tmp/ee1625/world-final.mjs; echo "world_final_check=$?"
node --check "$WT/builds/demo139/test3.mjs"; echo "test3_final_check=$?"
node --check "$WT/builds/demo139/game3.js"; echo "game3_final_check=$?"
echo "--- BUILD ---"
cd "$WT/builds/demo139" || exit 1
python3 build3.py > /tmp/ee1625-build.log 2>&1; echo "build_exit=$?"
tail -5 /tmp/ee1625-build.log
grep -i "beat\|narration\|embedded" /tmp/ee1625-build.log | head -5
echo "index_bytes=$(wc -c < index.html) index_sha=$(sha256sum index.html | awk '{print $1}')"
echo "NF_SHIP_EE occurrences: $(grep -o 'NF_SHIP_EE:[0-9]*' index.html | sort | uniq -c)"
echo "_monsterStrikeRecoil in index: $(grep -c '_monsterStrikeRecoil' index.html) in built_module: $(grep -c '_monsterStrikeRecoil' _built_module3.mjs)"
echo "--- UNIT ---"
node test3.mjs > /tmp/ee1625-unit.log 2>&1; echo "unit_exit=$?"
tail -3 /tmp/ee1625-unit.log
echo "=== VERIFY DONE ==="
