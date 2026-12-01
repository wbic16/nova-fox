#!/bin/bash
# Item #5 TEST (rerouted): poll the build recorded in /tmp/item5-buildnum.txt to completion; save + summarize console.
set -u
BASE="http://100.88.154.1:8080"
JOB="nova-fox-e2e-demo27"
BN=$(cat /tmp/item5-buildnum.txt)
TOKEN=$(sudo -n grep -E '^builders_api_token:' /root/ldap-credentials.txt 2>/dev/null | sed 's/^builders_api_token:[[:space:]]*//' | tr -d '\r\n')
echo "polling build $BN  EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
for i in $(seq 1 150); do
  J=$(curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/$BN/api/json?tree=building,result,duration")
  echo "poll $i: $J"
  echo "$J" | grep -q '"building":false' && break
  sleep 30
done
echo "=== FINAL ==="
curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/$BN/api/json?tree=building,result,duration,timestamp"; echo
curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/$BN/consoleText" > /tmp/item5-e2e-32.log
echo "console bytes: $(wc -c < /tmp/item5-e2e-32.log)"
grep -E 'passed, [0-9]+ failed|Finished:' /tmp/item5-e2e-32.log | tail -4
echo "--- FAIL lines ---"
grep -E '^FAIL' /tmp/item5-e2e-32.log
echo "--- section tallies ---"
python3 - <<'PY'
import re
t=open("/tmp/item5-e2e-32.log",errors="replace").read()
lines=[l for l in t.splitlines() if re.match(r'\s*(ok|FAIL)\s', l)]
for label, pat in [("form","form:"),("idea door","idea door:"),("roadmap","roadmap:"),("menu","menu:"),("speedrun","speedrun:"),("console","console:")]:
    sel=[l for l in lines if pat in l]
    ok=sum(1 for l in sel if l.strip().startswith("ok"))
    print(label, f"{ok}/{len(sel)}")
PY
