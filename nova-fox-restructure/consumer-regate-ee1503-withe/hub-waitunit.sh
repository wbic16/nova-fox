#!/bin/bash
set +e
for i in $(seq 1 40); do
  if ! pgrep -f "node test3.mjs" >/dev/null; then echo "unit_process_done after ${i} checks"; break; fi
  sleep 10
done
pgrep -af "test3.mjs" || echo "no test3 running"
grep -E "passed|failed" /tmp/unit-regatewithe.log | tail -5
tail -3 /tmp/unit-regatewithe.log
