#!/bin/bash
set +e
echo "=== TIME CONVERSIONS ==="
python3 -c "
import datetime
for ms,label in [(1795849281466,'build36_startTime_ms'),(1795849281464,'build36_timestamp_ms')]:
    dt=datetime.datetime.fromtimestamp(ms/1000, tz=datetime.timezone.utc)
    print(label, dt.isoformat(), 'CST', dt.astimezone(datetime.timezone(datetime.timedelta(hours=-6))).isoformat())
print('duration_ms 321864 =', 321864/1000,'s')
print('end approx start+duration CST', datetime.datetime.fromtimestamp((1795849281466+321864)/1000, tz=datetime.timezone(datetime.timedelta(hours=-6))).isoformat())
"
echo "=== QUEUE VIA CORRECT BASE WITH TOKEN (token not printed) ==="
TOKEN=$(sudo -n grep 'builders_api_token:' /root/ldap-credentials.txt | awk '{print $2}')
if [ -n "$TOKEN" ]; then echo "token_nonempty=yes"; else echo "token_nonempty=no"; fi
curl -s -m 10 -u "builders:$TOKEN" -w '\nHTTP:%{http_code}\n' 'http://100.88.154.1:8080/queue/api/json?tree=items[id,task[name],why,stuck,blocked,buildable,inQueueSince]' 2>&1 | head -c 4000; echo
echo "--- nova-fox-e2e job api ---"
curl -s -m 10 -u "builders:$TOKEN" -w '\nHTTP:%{http_code}\n' 'http://100.88.154.1:8080/job/nova-fox-e2e/api/json?tree=builds[number,result,building,timestamp,duration],nextBuildNumber,lastBuild[number,result,building],inQueue,queueItem' 2>&1 | head -c 4000; echo
echo "--- build36 api ---"
curl -s -m 10 -u "builders:$TOKEN" -w '\nHTTP:%{http_code}\n' 'http://100.88.154.1:8080/job/nova-fox-e2e/36/api/json?tree=number,result,building,timestamp,duration,displayName' 2>&1 | head -c 2000; echo

echo "=== BUILD36 RUNNER LIVENESS ==="
echo "port 9513 listeners:"
ss -tlnp 2>/dev/null | grep 9513; echo "ss_exit=$?"
echo "processes mentioning nf-e2e-36 or 9513 or cdp_test3:"
ps aux | grep -E 'nf-e2e-36|9513|cdp_test3' | grep -v grep
echo "jenkins executor processes:"
ps aux | grep -i jenkins | grep -v grep | head -5

echo "=== R4 AND J FILES ==="
ls -l /tmp/r4-36.log /tmp/j33.txt /tmp/j34.txt /tmp/j35.txt /tmp/j36.txt 2>&1
echo "--- /tmp/r4-36.log head/tail ---"
head -50 /tmp/r4-36.log 2>&1
echo "...tail..."
tail -50 /tmp/r4-36.log 2>&1
for f in /tmp/j33.txt /tmp/j34.txt /tmp/j35.txt /tmp/j36.txt; do echo "--- $f ---"; head -c 1500 "$f" 2>&1; echo; done

echo "=== AWSBOX STAGING INDEX CONTENT TYPE ==="
timeout 15 ssh -o BatchMode=yes -o ConnectTimeout=10 wbic16@100.78.221.38 'head -c 600 ~/fox-phext-launch/site/index.html; echo; ls -lt ~/fox-phext-launch/site/ | head -20; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/nova-fox-full.html | sort | uniq -c; stat -c "%s %y %n" ~/fox-phext-launch/site/nova-fox-full.html' 2>&1 | grep -v cargo/env

echo "=== DONE B ==="
TZ='America/Chicago' date
