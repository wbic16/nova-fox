#!/bin/bash
set -u
cd ~/nf-audio-wt/builds/demo146 || exit 10
python3 - << 'PYEOF'
p = "build3.py"
src = open(p, encoding="utf-8").read()
old = '"feedback", "shiplog", "mp", "music", "game"]'
assert src.count(old) == 1, src.count(old)
src = src.replace(old, '"feedback", "shiplog", "mp", "music", "audiofx", "game"]')
open(p, "w", encoding="utf-8").write(src)
print("PART_NAMES gains audiofx")
PYEOF
python3 build3.py --lite > /tmp/build146.log 2>&1
echo "build exit: $?"
tail -6 /tmp/build146.log
echo '--- unit ---'
node test3.mjs > /tmp/unit146.log 2>&1
echo "unit exit: $?"
tail -4 /tmp/unit146.log
grep '^FAIL' /tmp/unit146.log | head -20
