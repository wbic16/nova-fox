#!/bin/bash
set +e
echo "console_lines=$(wc -l < /tmp/nf1471-console.txt)"
echo "--- lines 1-120 ---"
sed -n '1,120p' /tmp/nf1471-console.txt
echo "--- FAIL/not ok in-situ (excluding summary block) ---"
grep -n "FAIL\|not ok" /tmp/nf1471-console.txt | head -60
