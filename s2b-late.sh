#!/bin/bash
# s2b-late.sh — what ran after the harness abort in the suite log.
set -u
B=/var/lib/jenkins/jobs/nova-fox-e2e-s2bgate/builds/1
echo "== lines 95-115 =="
sudo -n sed -n '95,115p' "$B/log"
echo "== any 'console' (any case) =="
sudo -n grep -ci 'console' "$B/log" || true
echo "== section-ish lines after line 100 =="
sudo -n sed -n '100,115p' "$B/log" | grep -i 'console\|runall\|veer\|slope\|straight' || echo "(none)"
