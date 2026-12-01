#!/bin/bash
set -u
echo "=== job config params ==="
grep -A3 -E "<name>(TREE|PORT)</name>" /var/lib/jenkins/jobs/nova-fox-e2e/config.xml 2>/dev/null | head -40
grep -oE "PORT[^<]{0,80}" /var/lib/jenkins/jobs/nova-fox-e2e/config.xml | head
echo "=== build53 params/result ==="
grep -oE "<name>(TREE|PORT)</name>.{0,120}" /var/lib/jenkins/jobs/nova-fox-e2e/builds/53/build.xml | head
python3 - <<'PY'
import re
x=open('/var/lib/jenkins/jobs/nova-fox-e2e/builds/53/build.xml').read()
print("building:", re.findall(r'<building>([^<]*)',x))
print("result top:", re.findall(r'<result>([^<]*)',x)[:3])
print("params:", re.findall(r'<name>(TREE|PORT)</name>\s*<value>([^<]*)',x))
PY
tail -c 2000 /var/lib/jenkins/jobs/nova-fox-e2e/builds/53/log | grep -E "E2E-SUMMARY|FAIL|passed" | tail -20
echo "=== prior trigger script ==="; cat ~/nf-trigger-demo37.sh 2>/dev/null | head -40; ls ~/nf-ship73-gate/ 2>/dev/null; cat ~/nf-ship73-gate/*.sh 2>/dev/null | head -60
echo "=== port candidates ==="; for p in 9531 9533 9541 9551; do ss -tln | grep -q ":$p " && echo "$p USED" || echo "$p free"; done
