#!/bin/bash
# s2b-failnames2.sh — dig the suite log properly.
set -u
LOG=/tmp/nova-fox-e2e-s2bgate.log
wc -l "$LOG"
echo "== all FAIL (case-sensitive, anywhere) =="
grep -c 'FAIL' "$LOG" || true
grep 'FAIL' "$LOG"
echo "== tail =="
tail -15 "$LOG"
echo "== console mentions =="
grep -c 'console' "$LOG" || true
grep 'runall' "$LOG" | head -5
