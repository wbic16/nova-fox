#!/bin/bash
set +e
cd ~/nf-gfix || exit 1
echo "branch=$(git branch --show-current) HEAD=$(git rev-parse HEAD)"
SHIP_EE=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))
echo "SHIP_EE=$SHIP_EE now=$(date -Is)"
echo "$SHIP_EE" > /tmp/consumer72-ship-ee.txt
cd builds/demo72 || exit 1
echo "=== NF_SHIP_EE source locations (pre) ==="
grep -rn "NF_SHIP_EE" game3.js page3.html | head -10
grep -o "Nova Fox (EE[0-9]*)" page3.html | head -3
sed -i "s/NF_SHIP_EE:1306/NF_SHIP_EE:$SHIP_EE/g; s/Nova Fox (EE1306)/Nova Fox (EE$SHIP_EE)/g" game3.js page3.html
echo "=== post ==="
grep -rn "NF_SHIP_EE" game3.js page3.html | head -10
grep -o "Nova Fox (EE[0-9]*)" page3.html | head -3
echo "count_1306_left=$(grep -c 'NF_SHIP_EE:1306' game3.js page3.html | paste -sd, -)"
echo "=== BUILD ==="
python3 build3.py --lite 2>&1 | tail -15; echo "build_exit=${PIPESTATUS[0]}"
echo "=== ARTIFACT CHECKS ==="
ls -la index.html lite.html; sha256sum index.html lite.html
echo "index_size=$(stat -c %s index.html) lite_size=$(stat -c %s lite.html)"
echo "index_NF_SHIP_EE:"; grep -o "NF_SHIP_EE:[0-9]*" index.html | sort | uniq -c
echo "index_NF_count=$(grep -o 'NF_SHIP_EE' index.html | wc -l)"
echo "lite_NF_SHIP_EE:"; grep -o "NF_SHIP_EE:[0-9]*" lite.html | sort | uniq -c
echo "title_full:"; grep -o "<title>[^<]*</title>" index.html | head -2
echo "title_lite:"; grep -o "<title>[^<]*</title>" lite.html | head -2
python3 -c "
t=open('index.html').read()
print('len=',len(t))
print('narration_beats=', t.count('beat-'))
print('has_narration_word=', 'narration' in t.lower())
print('phext_intro=', 'phext-intro' in t)
print('intro_video=', '__INTRO_VIDEO' in t or 'phext-intro.mp4' in t)
print('ship_token_count=', t.count('NF_SHIP_EE'))
"
ls assets/ | tail -5; ls assets/$SHIP_EE 2>/dev/null | head -5; echo "assets_ship_count=$(ls assets/$SHIP_EE 2>/dev/null | wc -l)"
echo "=== UNIT ==="
node test3.mjs > /tmp/consumer72-unit.txt 2>&1; echo "unit_exit=$?"
grep -E "passed|failed" /tmp/consumer72-unit.txt | tail -5
tail -5 /tmp/consumer72-unit.txt
echo "=== GIT STATUS ==="
cd ~/nf-gfix && git status --porcelain | head -30
echo "=== DONE STAMPBUILD ==="
