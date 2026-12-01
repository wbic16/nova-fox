#!/bin/bash
set -u
cd ~/nf-build-ee1736/builds/demo169 || exit 1
rm -f /tmp/unit-t1739.exit
nohup bash -c 'cd ~/nf-build-ee1736/builds/demo169 && node test3.mjs > /tmp/unit-t1739.log 2>&1; echo $? > /tmp/unit-t1739.exit' >/dev/null 2>&1 &
echo "unit launched in background"
for i in $(seq 1 40); do [ -f /tmp/unit-t1739.exit ] && break; sleep 5; done
if [ -f /tmp/unit-t1739.exit ]; then echo "unit_exit=$(cat /tmp/unit-t1739.exit)"; else echo "unit still running after poll window"; exit 4; fi
tail -5 /tmp/unit-t1739.log
echo "--- summary grep ---"
grep -iE 'passed|failed' /tmp/unit-t1739.log | tail -5
echo "longears_ok_count: $(grep -c 'ok.*longears:' /tmp/unit-t1739.log || true)
echo "longears_any_count: $(grep -c 'longears:' /tmp/unit-t1739.log || true)""
grep "longears:" /tmp/unit-t1739.log | head -30
