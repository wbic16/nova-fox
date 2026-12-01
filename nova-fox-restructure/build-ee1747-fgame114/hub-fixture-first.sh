#!/bin/bash
set -u
cd ~/nf-build-ee1747/builds/demo171
python3 /tmp/hub-edit-test.py
node --check test3.mjs && echo "test syntax OK"
node --check world.js && echo "world syntax OK (unfixed)"
echo "== full unit suite on UNFIXED world.js =="
node test3.mjs > /tmp/unit-prefix.log 2>&1; echo "unit_exit=$?"
tail -5 /tmp/unit-prefix.log
echo "== fgame114 lines =="
grep -n "fgame114" /tmp/unit-prefix.log | head -40
grep -c "fgame114" /tmp/unit-prefix.log || true
