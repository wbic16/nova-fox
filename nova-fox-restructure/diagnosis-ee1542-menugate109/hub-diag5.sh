#!/bin/bash
set +e
cd ~/nf-repo || exit 1
echo "=== PILLAR DELTA demo99 -> demo100 per file ==="
for f in world.js game3.js test3.mjs cdp_test3.mjs build3.py page3.html; do echo "$f diff_lines=$(diff builds/demo99/$f builds/demo100/$f 2>/dev/null | wc -l)"; done
cmp builds/demo99/cdp_test3.mjs builds/demo100/cdp_test3.mjs && echo CDP_BYTE_IDENTICAL
cmp builds/demo99/build3.py builds/demo100/build3.py && echo BUILD3_IDENTICAL
cmp builds/demo99/page3.html builds/demo100/page3.html && echo PAGE3_IDENTICAL
echo "--- keyword sweep in world.js+game3.js delta hunks ---"
for f in world.js game3.js; do echo "== $f =="; diff builds/demo99/$f builds/demo100/$f | grep -inE "menu|newGame|localStorage|standings|recordStandings|totalScore|wipe|confirm" ; echo "hits_exit=$?"; done
echo "--- full keyword counts in delta (broader) ---"
diff builds/demo99/world.js builds/demo100/world.js > /tmp/dw.txt; diff builds/demo99/game3.js builds/demo100/game3.js > /tmp/dg.txt
for kw in pillar menu standings score phase monsterVisible familiar; do echo "$kw world=$(grep -ci $kw /tmp/dw.txt) game3=$(grep -ci $kw /tmp/dg.txt)"; done
echo "--- delta hunk headers world ---"; grep -E "^[0-9]" /tmp/dw.txt | head -40
echo "--- delta hunk headers game3 ---"; grep -E "^[0-9]" /tmp/dg.txt | head -40
echo "--- test3 delta menu hits ---"; diff builds/demo99/test3.mjs builds/demo100/test3.mjs | grep -inE "menu|newGame|localStorage|wipe" | head; echo "exit=$?"
echo "=== DONE ==="
