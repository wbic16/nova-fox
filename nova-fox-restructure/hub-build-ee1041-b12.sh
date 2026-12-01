#!/bin/bash
set -u
LOG=/var/lib/jenkins/jobs/nova-fox-e2e-demo27/builds/12/log
ls -la "$LOG" 2>&1 | head -2
echo "=== FAIL LINES ==="
grep -n "FAIL" "$LOG" || true
echo "=== IDEA DETAIL ==="
grep -n -i "idea" "$LOG" || true
echo "=== FOXVISION DETAIL ==="
grep -n "fox-vision\|fox vision" "$LOG" || true
echo "=== SUMMARY ==="
grep -n "passed" "$LOG" | tail -3
