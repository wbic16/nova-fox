#!/bin/bash
set +e
cd ~/nf-moss-ee1608/builds/demo127 || exit 9
python3 build3.py > /tmp/build127.log 2>&1; echo "build_exit=$?"
cat /tmp/build127.log
sha256sum index.html; wc -c index.html
grep -o "NF_SHIP_EE:[0-9]*" index.html | sort | uniq -c
grep -o "NF_SHIP_EE:[0-9]*" index-lite.html 2>/dev/null | sort | uniq -c
echo "=== unit demo127 ==="
node test3.mjs > /tmp/unit127.log 2>&1; echo "unit_exit=$?"
tail -4 /tmp/unit127.log
grep -c "^ok" /tmp/unit127.log; grep -i "FAIL\|not ok" /tmp/unit127.log | head -10
echo "=== moss section results ==="
sed -n '/== THE MOSS ==/,/== A2-MOVE/p' /tmp/unit127.log | grep -c "ok "
sed -n '/== THE MOSS ==/,/== A2-MOVE/p' /tmp/unit127.log | grep -v "ok " | head -10
