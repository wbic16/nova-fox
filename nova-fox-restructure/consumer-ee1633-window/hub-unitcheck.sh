#!/bin/bash
set +e
echo "=== unit-ee1633-pre.log diagnostics ==="
wc -l /tmp/unit-ee1633-pre.log
tail -40 /tmp/unit-ee1633-pre.log
echo "--- grep summary-ish ---"
grep -nE "passed|failed|Error|error|throw|Cannot|SUMMARY|==" /tmp/unit-ee1633-pre.log | tail -30
echo "--- last ok line number context ---"
grep -n "^  ok" /tmp/unit-ee1633-pre.log | tail -3
grep -n "^FAIL\|^  FAIL\|not ok" /tmp/unit-ee1633-pre.log | head -10; echo "failgrep_done"
echo "=== compare: run unit on F52 producer tree demo142 (expect 2296/0) ==="
cd ~/nf-producer-ee1631-f52/builds/demo142 || exit 1
node test3.mjs > /tmp/unit-f52-tree.log 2>&1; echo "f52_unit_exit=$?"
tail -5 /tmp/unit-f52-tree.log
echo "=== UNITCHECK DONE ==="
