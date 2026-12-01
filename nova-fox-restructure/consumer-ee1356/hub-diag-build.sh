#!/bin/bash
set +e
echo "unit log tail:"; tail -60 /tmp/unit-stamped-1356.log
echo "--- build3 around 400-450 ---"
sed -n '380,460p' ~/nf-ship-ee1356/builds/demo73/build3.py
echo "--- git diff stat ---"
git -C ~/nf-ship-ee1356 status --porcelain
git -C ~/nf-ship-ee1356 diff --stat
echo "--- compare build3 at f8edfcd vs 0cd784f ---"
git -C ~/nf-repo diff 0cd784f f8edfcd -- builds/demo73/build3.py | head -120
echo "--- parts ---"
grep -n "PART_NAMES\|PARTS\|module_names" ~/nf-ship-ee1356/builds/demo73/build3.py | head -60
