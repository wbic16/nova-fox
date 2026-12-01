#!/bin/bash
set +e
echo "===TIME EE==="
date -Is; echo "unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
if [ -s /tmp/nf1483-unit.txt ]; then echo "EXISTING_UNIT_FILE lines=$(wc -l < /tmp/nf1483-unit.txt)"; tail -30 /tmp/nf1483-unit.txt; grep -E "passed|failed" /tmp/nf1483-unit.txt | tail -10; else echo "NO_EXISTING_UNIT"; fi
# If no summary, rerun
if ! grep -q "passed" /tmp/nf1483-unit.txt 2>/dev/null; then
  echo "===RERUN UNIT==="
  cd ~/nf-repo/builds/demo94 || exit 9
  node test3.mjs > /tmp/nf1483-unit.txt 2>&1; echo "unit_exit=$?"
  tail -30 /tmp/nf1483-unit.txt
  grep -E "passed|failed" /tmp/nf1483-unit.txt | tail -10
else
  echo "unit_exit_was_in_verify=see_verify_out (broken pipe after unit start; summary recovered from hub file)"
fi
