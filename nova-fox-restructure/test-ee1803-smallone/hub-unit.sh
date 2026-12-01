#!/bin/bash
set -u
cd ~/nf-build-ee1797/builds/demo179 || exit 1
rm -f /tmp/unit-t1803.exit /tmp/unit-t1803.log
nohup bash -c 'cd ~/nf-build-ee1797/builds/demo179 && node test3.mjs > /tmp/unit-t1803.log 2>&1; echo $? > /tmp/unit-t1803.exit' >/dev/null 2>&1 &
echo "unit launched in background"
for i in $(seq 1 60); do [ -f /tmp/unit-t1803.exit ] && break; sleep 5; done
if [ -f /tmp/unit-t1803.exit ]; then echo "unit_exit=$(cat /tmp/unit-t1803.exit)"; else echo "unit still running after poll window"; exit 4; fi
wc -l /tmp/unit-t1803.log
tail -5 /tmp/unit-t1803.log
echo "--- summary grep ---"
grep -iE 'passed|failed' /tmp/unit-t1803.log | tail -5
echo "smallone_ok_count: $(grep -c 'ok.*smallone:' /tmp/unit-t1803.log || true)"
echo "smallone_any_count: $(grep -c 'smallone:' /tmp/unit-t1803.log || true)"
echo "smallone_fail_count: $(grep 'smallone:' /tmp/unit-t1803.log | grep -ci 'fail' || true)"
grep "smallone:" /tmp/unit-t1803.log | head -60
echo "--- FAIL lines ---"
grep -i "FAIL" /tmp/unit-t1803.log | head -40 || echo "no FAIL lines"
