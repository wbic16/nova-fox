#!/bin/bash
set +e
echo "=== history: which nova-fox-e2e builds failed this check? ==="
for d in /var/lib/jenkins/jobs/nova-fox-e2e/builds/*/; do
  n=$(basename $d)
  case "$n" in *[!0-9]*) continue;; esac
  if [ -f "$d/log" ]; then
    res=$(grep -o "<result>[A-Z]*</result>" $d/build.xml 2>/dev/null | head -1)
    fail=$(grep -c "FAIL  strike hint: re-entering" $d/log 2>/dev/null)
    anyfail=$(grep -c "^.*FAIL " $d/log 2>/dev/null)
    echo "build $n $res reenter_FAIL=$fail anyFAILlines=$anyfail"
  fi
done | sort -t' ' -k2 -n | tail -40
echo "=== #138 log: death/respawn/hp mentions ==="
grep -in "dead\|respawn\|hp\b" /var/lib/jenkins/jobs/nova-fox-e2e/builds/138/log | head -15
echo "=== w159 line 2985-3000 (engaged=false context) ==="
sed -n '2985,3000p' /tmp/w159.js
echo "=== DIAG13 DONE ==="
