#!/bin/sh
set -u
unset http_proxy https_proxy HTTP_PROXY HTTPS_PROXY all_proxy ALL_PROXY
export no_proxy="100.88.154.1,localhost,127.0.0.1"
TOKEN=$(grep -E '^builders_api_token:' /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/^builders_api_token:[[:space:]]*//')
if [ -z "$TOKEN" ]; then TOKEN=$(sudo -n grep -E '^builders_api_token:' /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/^builders_api_token:[[:space:]]*//'); fi
echo "TOKEN_LEN=${#TOKEN}"
echo "ENV_PROXY_PRESENT=$(env | grep -ci proxy || true)"
curl -g --noproxy '*' -m 20 -s -w '\nHTTP=%{http_code}\n' -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/api/json?tree=lastBuild[number,result,building,timestamp],lastCompletedBuild[number],lastSuccessfulBuild[number],lastFailedBuild[number],nextBuildNumber"
echo "CURL_EXIT=$?"
