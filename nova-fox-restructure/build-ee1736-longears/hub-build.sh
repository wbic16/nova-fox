#!/bin/bash
set -u
D=~/nf-build-ee1736/builds/demo169
cd "$D"
node --check world.js && echo "world syntax OK"
node --check game3.js && echo "game syntax OK"
node --check test3.mjs && echo "test syntax OK"
python3 build3.py; echo "build_full_exit:$?"
python3 build3.py --lite; echo "build_lite_exit:$?"
node test3.mjs > /tmp/test1736.log 2>&1; echo "unit_exit:$?"
tail -5 /tmp/test1736.log
grep -c "^ok" /tmp/test1736.log || true
grep "FAIL\|failed" /tmp/test1736.log | head -20
grep "longears" /tmp/test1736.log | head -40
