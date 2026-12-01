#!/bin/bash
set +e
echo "=== UNIT74 LOG INSPECT ==="
wc -l /tmp/nf1373/unit74.log
tail -30 /tmp/nf1373/unit74.log
echo "--- fail-ish lines ---"
grep -n -i -E "fail|not ok|error|assert" /tmp/nf1373/unit74.log | grep -v "  ok  " | head -40
echo "--- counts of ok lines ---"
grep -c "  ok  " /tmp/nf1373/unit74.log
