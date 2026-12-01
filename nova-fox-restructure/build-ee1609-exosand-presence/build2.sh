#!/bin/bash
cd ~/nf-presence-ee1609 || exit 9
python3 /tmp/edit-presence.py ~/nf-presence-ee1609/builds/demo127 || exit 8
for f in world.js game3.js test3.mjs; do (cd builds/demo127 && node --check $f && echo "check_ok $f") || exit 7; done
echo "=== rebuild ==="
(cd builds/demo127 && python3 build3.py > /tmp/build-presence.log 2>&1; echo "build_exit=$?")
tail -5 /tmp/build-presence.log
echo "=== final unit ==="
(cd builds/demo127 && node test3.mjs > /tmp/final-presence.log 2>&1; echo "final_exit=$?")
tail -3 /tmp/final-presence.log
grep "EE1609 pin" /tmp/final-presence.log
git status --porcelain | head -20
diff -rq builds/demo126 builds/demo127 || true
