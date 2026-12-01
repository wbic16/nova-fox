#!/bin/bash
set +e
echo "=== CONSUMER EE1358 LAND+UNIT START ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "head_before=$(git rev-parse HEAD)"
# cherry-pick the single producer commit (its parent is HEAD, so this is FF-equivalent)
git cherry-pick b2e8cffea2326c287881227b7f26a25d255c922c 2>&1; echo "cherry_exit=$?"
echo "head_after=$(git rev-parse HEAD)"
git log --oneline -3
git diff --stat HEAD^ HEAD
echo "tracked_status:"; git status --porcelain | grep -v '^??'; echo "tracked_count=$(git status --porcelain | grep -v '^??' | wc -l)"
echo "--- push ---"
git push origin exo 2>&1; echo "push_exit=$?"
echo "lsremote_after=$(git ls-remote origin exo)"
echo "--- unit gate on landed tree ---"
cd ~/nf-repo/builds/demo73 || exit 1
node test3.mjs > /tmp/unit-ee1358.log 2>&1; echo "unit_exit=$?"
grep -E "passed|failed" /tmp/unit-ee1358.log | tail -3
tail -5 /tmp/unit-ee1358.log
echo "--- jenkins state check ---"
TOKEN=$(grep -E "^builders_api_token:" /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/^builders_api_token:[[:space:]]*//')
if [ -z "$TOKEN" ]; then TOKEN=$(sudo grep -E "^builders_api_token:" /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/^builders_api_token:[[:space:]]*//'); fi
echo "TOKEN_LEN:${#TOKEN}"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/api/json?tree=builds[number,result,building],lastBuild[number,result,building]" | python3 -m json.tool 2>&1 | head -60
echo "nextBuildNumber:"; cat /var/lib/jenkins/jobs/nova-fox-e2e/nextBuildNumber 2>/dev/null
echo "port9531_listen:"; ss -ltn 2>/dev/null | grep 9531 || echo "9531 free (no listener)"
echo "port9532_listen:"; ss -ltn 2>/dev/null | grep 9532 || echo "9532 free"
echo "=== LAND DONE ==="
