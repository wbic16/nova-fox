#!/bin/bash
set +e
echo "=== locate consoles ==="
ls -l /tmp/e2e72-console.txt /tmp/e2e71-console.txt 2>&1
ls -l /var/lib/jenkins/jobs/nova-fox-e2e/builds/72/log /var/lib/jenkins/jobs/nova-fox-e2e/builds/71/log 2>&1
C72=/tmp/e2e72-console.txt
[ -f "$C72" ] || C72=/var/lib/jenkins/jobs/nova-fox-e2e/builds/72/log
C71=/var/lib/jenkins/jobs/nova-fox-e2e/builds/71/log
echo "C72=$C72 C71=$C71"
wc -l "$C72" "$C71"
echo "=== 72 full console numbered ==="
cat -n "$C72"
echo "=== 71 summary ==="
grep -a "E2E-SUMMARY\|FAIL" "$C71" | head -n 40
echo "=== name lists diff 71 vs 72 ==="
grep -a -o "ok  .*\|FAIL  .*" "$C71" | sed 's/  */ /g' | sort > /tmp/d1403-names71.txt; wc -l /tmp/d1403-names71.txt
grep -a -o "ok  .*\|FAIL  .*" "$C72" | sed 's/  */ /g' | sort > /tmp/d1403-names72.txt; wc -l /tmp/d1403-names72.txt
# extract check names only (strip ok/FAIL prefix, strip trailing extra after two spaces approx - keep full)
grep -a "ok \|FAIL " "$C71" | sed -E 's/.*(ok|FAIL)  //' | sed 's/ .*//' > /dev/null
# Better: use python to parse check names
python3 - <<'PY'
import re
def names(p):
    out=[]
    for line in open(p,errors='ignore'):
        m=re.search(r'\b(ok|FAIL)\s{2}(.+?)(?:\s{2,}|\s*$)',line)
        if m: out.append((m.group(1),m.group(2).strip()))
    return out
for label,p in [("71","/var/lib/jenkins/jobs/nova-fox-e2e/builds/71/log"),("72","/tmp/e2e72-console.txt")]:
    try:
        n=names(p); print(label, len(n))
        for i,(s,name) in enumerate(n): print(f"{label} {i+1:3} {s} {name}")
    except Exception as e: print(label,e)
PY
echo "=== missing in 72 vs 71 (python set diff by name) ==="
python3 - <<'PY'
import re
def names(p):
    out=[]
    for line in open(p,errors='ignore'):
        m=re.search(r'\b(ok|FAIL)\s{2}(.+?)(?:\s{2,}|\s*$)',line)
        if m: out.append(m.group(2).strip())
    return out
try:
    a=names("/var/lib/jenkins/jobs/nova-fox-e2e/builds/71/log")
    b=names("/tmp/e2e72-console.txt")
    print("71 count",len(a),"72 count",len(b))
    print("MISSING in 72:")
    for x in a:
        if x not in b: print(" -",x)
    print("EXTRA/FAIL-changed in 72 not in 71:")
    for x in b:
        if x not in a: print(" -",x)
except Exception as e: print(e)
PY
echo "=== build.xml 71/72 ==="
grep -a -o "<duration>[0-9]*</duration>\|<result>[A-Z]*</result>" /var/lib/jenkins/jobs/nova-fox-e2e/builds/72/build.xml /var/lib/jenkins/jobs/nova-fox-e2e/builds/71/build.xml
