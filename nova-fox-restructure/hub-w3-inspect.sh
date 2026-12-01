#!/bin/bash
set -u
TOKEN=$(grep -oP 'builders_api_token:\s*\K\S+' /root/ldap-credentials.txt 2>/dev/null || sudo grep -oP 'builders_api_token:\s*\K\S+' /root/ldap-credentials.txt 2>/dev/null)
echo "token_present=$([ -n "${TOKEN:-}" ] && echo yes || echo no)"
BASE="http://100.88.154.1:8080"
JOB="nova-fox-e2e-w3keys"
echo "=== JOB api/json ==="
curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/api/json?tree=name,buildable,property[parameterDefinitions[name,type,defaultParameterValue[value],description]],builds[number,result]" | python3 -m json.tool 2>&1 | head -200
echo "=== JOB config.xml (grep relevant) ==="
curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/config.xml" -o /tmp/w3-config.xml; echo "config_bytes=$(stat -c %s /tmp/w3-config.xml 2>/dev/null)"
grep -E "demo|TREE|PORT|tree|command|w3|probe" /tmp/w3-config.xml | head -120
echo "=== BUILD 1 api/json ==="
curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/1/api/json" | python3 -c 'import sys,json; d=json.load(sys.stdin); print("number",d.get("number"),"result",d.get("result"),"building",d.get("building"),"duration_ms",d.get("duration"),"url",d.get("url")); [print("param",p.get("name"),p.get("value")) for a in d.get("actions") or [] for p in (a.get("parameters") or [])]; print("causes:", [(c.get("shortDescription")) for a in d.get("actions") or [] for c in (a.get("causes") or [])])' 2>&1
echo "=== BUILD 1 console tail ==="
curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/1/consoleText" -o /tmp/w3-b1-console.txt; echo "bytes=$(stat -c %s /tmp/w3-b1-console.txt)"; grep -E "demo64|demo[0-9]+|TREE|W3_RC|Lite|Full|passed|failed|FAIL" /tmp/w3-b1-console.txt | head -80
echo "=== prep script ==="
ls -l ~/w3-job-prep.sh 2>&1; ls -l /home/wbic16/w3-job-prep.sh 2>&1
echo "--- prep head ---"; head -100 ~/w3-job-prep.sh 2>&1
echo "=== hub repo demo64 ==="
cd ~/nf-repo 2>/dev/null && { git log --oneline -1 2>&1; git rev-parse HEAD 2>&1; ls builds/demo64/index.html 2>&1; sha256sum builds/demo64/index.html 2>&1; grep -c "URL is not" builds/demo64/probe-w3.mjs 2>&1; grep -n "const.*PAGE_URL\|const URL\|PAGE_URL" builds/demo64/probe-w3.mjs 2>&1 | head -20; }
echo "=== queue ==="
curl -s -u "builders:$TOKEN" "$BASE/queue/api/json" | python3 -c 'import sys,json; d=json.load(sys.stdin); print("items", len(d.get("items") or []))' 2>&1
