#!/bin/bash
cd ~/nf-repo/builds/demo95 || exit 1
python3 build3.py --lite . > /tmp/demo95-build.log 2>&1; echo "BUILD_EXIT=$?"
cat /tmp/demo95-build.log
ls -l index.html lite.html _built_module3.mjs
sha256sum index.html
grep -o "NF_SHIP_EE:[0-9]*" index.html | sort | uniq -c
node --check _built_module3.mjs && echo "CHECK built module OK"
node test3.mjs > /tmp/demo95-unit.log 2>&1; echo "UNIT_EXIT=$?"
tail -5 /tmp/demo95-unit.log
grep -c "^  ok" /tmp/demo95-unit.log || true
grep "classifyStroke seam" /tmp/demo95-unit.log
grep "^FAIL" /tmp/demo95-unit.log || echo "NO FAIL LINES"
