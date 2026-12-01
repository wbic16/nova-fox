#!/bin/sh
set -u
unset http_proxy https_proxy HTTP_PROXY HTTPS_PROXY all_proxy ALL_PROXY
export no_proxy="100.88.154.1,localhost,127.0.0.1"
TOKEN=$(grep -E '^builders_api_token:' /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/^builders_api_token:[[:space:]]*//')
if [ -z "$TOKEN" ]; then TOKEN=$(sudo -n grep -E '^builders_api_token:' /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/^builders_api_token:[[:space:]]*//'); fi
echo "TOKEN_LEN=${#TOKEN}"
curl -g --noproxy '*' -m 20 -s -w '\nHTTP=%{http_code}\n' -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/api/json?tree=lastBuild[number,result,building,timestamp],lastCompletedBuild[number],lastSuccessfulBuild[number],lastFailedBuild[number],nextBuildNumber"
echo "CURL_EXIT=$?"
for n in 103 104; do
  echo "=== BUILD $n api ==="
  curl -g --noproxy '*' -m 20 -s -w '\nHTTP=%{http_code}\n' -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/$n/api/json?tree=number,result,building,timestamp,duration"
  echo "=== BUILD $n consoleText pattern ==="
  curl -g --noproxy '*' -m 30 -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/$n/consoleText" -o /tmp/jenkins-$n-console-ee1523.txt; echo "console curl exit=$? bytes=$(wc -c < /tmp/jenkins-$n-console-ee1523.txt 2>/dev/null)"
  if [ -f /tmp/jenkins-$n-console-ee1523.txt ]; then
    echo "lines=$(wc -l < /tmp/jenkins-$n-console-ee1523.txt)"
    echo "foxvision_count=$(grep -ci 'fox vision' /tmp/jenkins-$n-console-ee1523.txt || true)"
    echo "foxvision_fail=$(grep -ci 'FAIL.*fox vision\|fox vision.*FAIL' /tmp/jenkins-$n-console-ee1523.txt || true)"
    echo "riftslope_count=$(grep -ci 'rift-slope' /tmp/jenkins-$n-console-ee1523.txt || true)"
    echo "crossed_false=$(grep -c 'crossed=false' /tmp/jenkins-$n-console-ee1523.txt || true)"
    grep -i "FAIL\|E2E-SUMMARY\|passed" /tmp/jenkins-$n-console-ee1523.txt | head -20
  fi
done
