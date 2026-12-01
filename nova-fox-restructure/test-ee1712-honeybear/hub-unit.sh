#!/bin/bash
set -u
cd ~/nf-build-ee1710/builds/demo163 || exit 1
if [ ! -f /tmp/unit-t1712.exit ]; then
  nohup bash -c 'cd ~/nf-build-ee1710/builds/demo163 && node test3.mjs > /tmp/unit-t1712.log 2>&1; echo $? > /tmp/unit-t1712.exit' >/dev/null 2>&1 &
  echo "unit launched in background"
fi
for i in $(seq 1 40); do [ -f /tmp/unit-t1712.exit ] && break; sleep 5; done
if [ -f /tmp/unit-t1712.exit ]; then echo "unit_exit=$(cat /tmp/unit-t1712.exit)"; else echo "unit still running after poll window"; exit 4; fi
tail -5 /tmp/unit-t1712.log
echo "--- summary grep ---"
grep -iE 'passed|failed' /tmp/unit-t1712.log | tail -5
echo "honeybear_ok_count: $(grep -c 'ok.*honeybear:' /tmp/unit-t1712.log || true)"
grep "honeybear:" /tmp/unit-t1712.log | head -35
