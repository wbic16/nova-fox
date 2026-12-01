#!/bin/bash
set -u
cd ~/nf-build-ee1747/builds/demo171
python3 /tmp/hub-edit-test2.py
node --check test3.mjs && echo "test syntax OK"
node test3.mjs > /tmp/unit-prefix2.log 2>&1; echo "unit_exit=$?"
tail -2 /tmp/unit-prefix2.log
grep -n "fgame114" /tmp/unit-prefix2.log
