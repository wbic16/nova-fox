#!/bin/bash
set -u
echo "=== cores ==="
nproc
echo "=== who listens on 9463 ==="
PID=$(ss -ltnp 2>/dev/null | grep 127.0.0.1:9463 | grep -o 'pid=[0-9]*' | head -1 | cut -d= -f2)
echo "listener pid: ${PID:-none}"
if [ -n "${PID:-}" ]; then
  ps -o pid,ppid,lstart,etime,user,args -p "$PID" | head -5
  echo "--- process tree parents ---"
  pstree -sp "$PID" 2>/dev/null | head -3
fi
echo "=== chrome processes (age + user-data-dir) ==="
ps -eo pid,lstart,etime,args | grep -E 'chrome|chromium' | grep -v grep | sed 's/ --/\n    --/g' | grep -E '^[0-9]|remote-debugging-port|user-data-dir' | head -40
echo "=== Jenkins reachability ==="
TOKEN=$(sudo -n grep -E '^builders_api_token:' /root/ldap-credentials.txt 2>/dev/null | sed 's/^builders_api_token:[[:space:]]*//' | tr -d '\r\n')
BASE="http://100.88.154.1:8080"
curl -s -w "\nhttp=%{http_code} bytes=%{size_download}\n" -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e-demo27/api/json" -o /tmp/jenkins-job.json
head -c 800 /tmp/jenkins-job.json; echo
python3 - <<'PY'
import json
try:
    j=json.load(open('/tmp/jenkins-job.json'))
    lb=j.get('lastBuild') or {}
    print("lastBuild:", lb.get('number'), lb.get('result'), "building:", lb.get('building'))
    print("nextBuildNumber:", j.get('nextBuildNumber'), "inQueue:", j.get('inQueue'))
    builds=j.get('builds',[])[:5]
    print("recent builds:", [(b.get('number')) for b in builds])
except Exception as e:
    print("parse err:", e)
PY
echo "=== executors busy? ==="
curl -s -u "builders:$TOKEN" "$BASE/computer/api/json?tree=computer[displayName,executors[currentExecutable[url]]]" | head -c 800; echo
