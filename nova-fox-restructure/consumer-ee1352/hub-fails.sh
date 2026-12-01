#!/bin/bash
set -u
grep -nE "FAIL|✗|not ok" /tmp/nf1352-54-console.txt | head -40
echo "=== context around failures ==="
grep -n "failed" /tmp/nf1352-54-console.txt | head
