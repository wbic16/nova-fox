#!/bin/bash
# s2b-failnames.sh — extract the full suite's failure names.
set -u
LOG=/tmp/nova-fox-e2e-s2bgate.log
echo "== FAIL lines =="
grep -n '^FAIL\|FAIL ' "$LOG" | head -30
echo "== console section results =="
grep -n 'console:' "$LOG" | head -40
echo "== totals lines =="
grep -n 'passed' "$LOG" | tail -5
