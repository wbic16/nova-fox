#!/bin/bash
set +e
grep -n -B3 -A6 "play resumes unbroken" /tmp/e2e117-console.txt | head -60
echo "--- slope probe lines ---"
grep -n "slope probe" /tmp/e2e117-console.txt | head -10
echo "--- summary ---"
grep -E "E2E-SUMMARY" /tmp/e2e117-console.txt
