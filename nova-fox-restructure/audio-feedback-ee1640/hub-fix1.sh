#!/bin/bash
set -u
cd ~/nf-audio-wt/builds/demo146 || exit 10
python3 - << 'PYEOF'
p = "game3.js"
src = open(p, encoding="utf-8").read()
old = 'if (ev.action === "roar") { sfx.monsterMorph(ev.kind); charPlay("keeper-call", { gain: 0.9 }); // F-GAME-37 damagePopup('
new = 'if (ev.action === "roar") { sfx.monsterMorph(ev.kind); charPlay("keeper-call", { gain: 0.9 }); /* F-GAME-37 */ damagePopup('
assert src.count(old) == 1, src.count(old)
src = src.replace(old, new)
open(p, "w", encoding="utf-8").write(src)
print("roar line fixed")
PYEOF
cp game3.js /tmp/g146.mjs
node --check /tmp/g146.mjs && echo 'game3 parses'
python3 build3.py --lite > /tmp/build146.log 2>&1
echo "build exit: $?"
tail -6 /tmp/build146.log
echo '--- unit ---'
node test3.mjs > /tmp/unit146.log 2>&1
echo "unit exit: $?"
tail -4 /tmp/unit146.log
grep '^FAIL' /tmp/unit146.log | head -20
