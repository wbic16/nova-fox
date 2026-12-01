#!/bin/bash
set +e
cd ~/nf-repo || exit 1
echo "=== unit log ==="
cat /tmp/unit-ee1401.log 2>/dev/null | tail -n 20; ls -l /tmp/unit-ee1401.log 2>&1
grep -a "Hall\|Keeper\|carve\|veer\|slope\|fox vision\|workshop\|Workshop" /tmp/unit-ee1401.log 2>/dev/null | head -n 80
echo "=== unit pins in test3.mjs demo80 for those ==="
grep -n "Hall\|Keeper\|carve\|veer\|slope\|foxVision\|fox vision\|workshop" builds/demo80/test3.mjs | head -n 120
echo "=== history: fox vision / carve in Jenkins logs 57-71 ==="
for n in 57 58 59 60 61 62 63 64 65 66 67 68 69 70 71 72; do f=/var/lib/jenkins/jobs/nova-fox-e2e/builds/$n/log; [ -f "$f" ] || continue; echo "-- #$n --"; grep -a "fox vision\|veer probe\|slope probe\|E2E-SUMMARY\|CDP timeout" "$f" | head -n 20; done
echo "=== timeouts / distress markers in 72 before failures ==="
grep -a -n "timeout\|Timeout\|error\|Error\|FAIL" /tmp/e2e72-console.txt | head -n 60
echo "=== page3/index diff summary ==="
diff -u builds/demo79/page3.html builds/demo80/page3.html | head -n 100
diff builds/demo79/test3.mjs builds/demo80/test3.mjs | head -n 200
