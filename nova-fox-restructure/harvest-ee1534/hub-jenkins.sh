#!/bin/sh
set -u
unset http_proxy https_proxy HTTP_PROXY HTTPS_PROXY all_proxy ALL_PROXY
export no_proxy="100.88.154.1,localhost,127.0.0.1"
TOKEN=$(grep -E '^builders_api_token:' /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/^builders_api_token:[[:space:]]*//')
if [ -z "$TOKEN" ]; then TOKEN=$(sudo -n grep -E '^builders_api_token:' /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/^builders_api_token:[[:space:]]*//'); fi
echo "TOKEN_LEN=${#TOKEN}"
curl -g --noproxy '*' -m 20 -s -w '\nHTTP=%{http_code}\n' -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/api/json?tree=lastBuild[number,result,building,timestamp],lastCompletedBuild[number],lastSuccessfulBuild[number],lastFailedBuild[number],nextBuildNumber"
echo "CURL_EXIT=$?"
for n in 107 106; do
  echo "=== BUILD $n api ==="
  curl -g --noproxy '*' -m 20 -s -w '\nHTTP=%{http_code}\n' -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/$n/api/json?tree=number,result,building,timestamp,duration"
  echo "=== BUILD $n consoleText pattern ==="
  curl -g --noproxy '*' -m 30 -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/$n/consoleText" -o /tmp/jenkins-$n-console-ee1534.txt; echo "console curl exit=$? bytes=$(wc -c < /tmp/jenkins-$n-console-ee1534.txt 2>/dev/null)"
  if [ -f /tmp/jenkins-$n-console-ee1534.txt ]; then
    f=/tmp/jenkins-$n-console-ee1534.txt
    echo "lines=$(wc -l < $f)"
    echo "e2e_summary=$(grep -i 'E2E-SUMMARY' $f || true)"
    echo "passed_failed_line=$(grep -E '[0-9]+ passed, [0-9]+ failed' $f | tail -1 || true)"
    echo "fail_line_count=$(grep -c 'FAIL' $f || true)"
    echo "foxvision_count=$(grep -ci 'fox vision' $f || true)"
    echo "foxvision_fail_count=$(grep -ci 'FAIL.*fox vision\|fox vision.*FAIL' $f || true)"
    echo "foxvision_fail_lines:"; grep -i 'FAIL' $f | grep -i 'fox vision' || echo none
    echo "riftslope_count=$(grep -ci 'rift-slope' $f || true)"
    echo "slope_count=$(grep -ci 'slope' $f || true)"
    echo "riftslope_fail_lines:"; grep -i 'FAIL' $f | grep -i 'slope' || echo none
    echo "slope_all_lines:"; grep -i 'slope' $f || echo none
    echo "menu_new_game_count=$(grep -c 'menu: a new game asks first' $f || true)"
    echo "menu_keeping_count=$(grep -c 'menu: keeping playing disarms' $f || true)"
    echo "menu_fail_lines:"; grep -i 'FAIL' $f | grep -i 'menu' || echo none
    echo "menu_all_lines:"; grep -i 'menu:' $f || echo none
    echo "crossed_false=$(grep -c 'crossed=false' $f || true)"
    echo "crossHome_count=$(grep -c 'crossHome' $f || true)"
    echo "crossHome_lines:"; grep -i 'crossHome\|crossed=' $f || echo none
    echo "all_FAIL_lines:"; grep 'FAIL' $f || echo none
  fi
done
