#!/bin/bash
set -u
cd ~/nf-build-ee1783/builds/demo177 || exit 1
rm -f /tmp/unit-t1788.exit /tmp/unit-t1788.log
nohup bash -c 'cd ~/nf-build-ee1783/builds/demo177 && node test3.mjs > /tmp/unit-t1788.log 2>&1; echo $? > /tmp/unit-t1788.exit' >/dev/null 2>&1 &
echo "unit launched in background"
for i in $(seq 1 60); do [ -f /tmp/unit-t1788.exit ] && break; sleep 5; done
if [ -f /tmp/unit-t1788.exit ]; then echo "unit_exit=$(cat /tmp/unit-t1788.exit)"; else echo "unit still running after poll window"; exit 4; fi
wc -l /tmp/unit-t1788.log
tail -5 /tmp/unit-t1788.log
echo "--- summary grep ---"
grep -iE 'passed|failed' /tmp/unit-t1788.log | tail -5
echo "bouncer_ok_count: $(grep -c 'ok.*bouncer:' /tmp/unit-t1788.log || true)"
echo "bouncer_any_count: $(grep -c 'bouncer:' /tmp/unit-t1788.log || true)"
echo "bouncer_fail_count: $(grep 'bouncer:' /tmp/unit-t1788.log | grep -ci 'fail' || true)"
grep "bouncer:" /tmp/unit-t1788.log | head -60
echo "--- FAIL lines ---"
grep -i "FAIL" /tmp/unit-t1788.log | head -40 || echo "no FAIL lines"
