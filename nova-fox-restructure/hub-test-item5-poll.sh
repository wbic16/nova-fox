#!/bin/bash
set -u
BASE="http://100.88.154.1:8080"
JOB="nova-fox-e2e-demo27"
BN=$(cat /tmp/demo43-test-buildnum.txt)
TOKEN=$(sudo grep -E '^builders_api_token:' /root/ldap-credentials.txt | head -1 | sed 's/^builders_api_token:[[:space:]]*//')
echo "polling build $BN EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
for i in $(seq 1 120); do
  J=$(curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/$BN/api/json?tree=building,result,duration,estimatedDuration")
  echo "poll $i: $J"
  echo "$J" | grep -q '"building":false' && break
  sleep 30
done
echo "=== FINAL ==="
curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/$BN/api/json?tree=building,result,duration,timestamp"
echo
curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/$BN/consoleText" > /tmp/demo43-test-e2e.log
echo "console bytes: $(wc -c < /tmp/demo43-test-e2e.log) lines: $(wc -l < /tmp/demo43-test-e2e.log)"
grep -E 'passed, [0-9]+ failed|passed /|BUILD|Finished:' /tmp/demo43-test-e2e.log | tail -10
echo "--- FAIL lines ---"
grep -E 'FAIL' /tmp/demo43-test-e2e.log | head -60
echo "--- section tallies ---"
python3 - <<'PY'
import re
t=open("/tmp/demo43-test-e2e.log",errors="replace").read()
lines=[l for l in t.splitlines() if re.match(r'\s*(ok|FAIL)\s', l)]
from collections import Counter
c=Counter(); fails=[]
for l in lines:
    ok=l.strip().startswith("ok")
    name=re.sub(r'^\s*(ok|FAIL)\s+','',l.strip())
    pref=name.split(":")[0] if ":" in name else name.split(" ")[0]
    c[(pref,ok)]+=1
    if not ok: fails.append(name)
for k in sorted(c): print(k, c[k])
print("TOTAL ok/fail lines:", sum(v for (p,o),v in c.items() if o), sum(v for (p,o),v in c.items() if not o))
print("FAILURES_FULL:")
for f in fails: print(" -", f[:300])
for label, pat in [("form","form:"),("idea door","idea door:"),("roadmap","roadmap:"),("menu","menu:"),("speedrun","speedrun:"),("console","console:")]:
    sel=[l for l in lines if pat in l]
    ok=sum(1 for l in sel if l.strip().startswith("ok"))
    print(label, f"{ok}/{len(sel)}")
PY
echo "=== DONE EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 )) ==="
