#!/bin/bash
set +e
cd ~/nf-repo/builds/demo116 || exit 9
node test3.mjs > /tmp/unit116.log 2>&1; echo "unit_exit=$?"
tail -3 /tmp/unit116.log
grep -E "^[0-9]+ passed" /tmp/unit116.log
echo "mesa checks:"; grep -c "ok  mesa:" /tmp/unit116.log; grep "FAIL" /tmp/unit116.log | head -20
grep "mesa:" /tmp/unit116.log | head -50
