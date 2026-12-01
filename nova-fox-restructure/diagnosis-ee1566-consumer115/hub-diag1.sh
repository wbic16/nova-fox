#!/bin/bash
set +e
echo "=== DIAG1 RECON + JENKINS ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "branch=$(git branch --show-current)"
git fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "head=$(git rev-parse HEAD)"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "lsremote=$(git ls-remote origin exo)"
git log --oneline -6
echo "tracked_dirty=$(git status --porcelain | grep -v '^??' | wc -l)"
git status --porcelain | head -20
TOTAL=0
for f in *.md; do c=$(grep -c 'REBASE-NEEDED' "$f" 2>/dev/null); echo "$f: $c"; TOTAL=$((TOTAL+c)); done
echo "REBASE_NEEDED_TOTAL=$TOTAL"
echo "demo108_index_sha=$(sha256sum builds/demo108/index.html 2>/dev/null)"
echo "demo108_bytes=$(stat -c %s builds/demo108/index.html 2>/dev/null)"
grep -o "NF_SHIP_EE:[0-9]*" builds/demo108/index.html | sort | uniq -c
echo "demo107_index_sha=$(sha256sum builds/demo107/index.html 2>/dev/null)"
grep -o "NF_SHIP_EE:[0-9]*" builds/demo107/index.html | sort | uniq -c
echo "--- demo trees on exo head ---"
git ls-tree --name-only HEAD builds/ | sort -V
echo "--- worktrees ---"
git worktree list
ls -d ~/nf-* 2>/dev/null
for d in ~/nf-*; do echo "worktree $d:"; ls "$d/builds" 2>/dev/null | grep -E '^demo' | sort -V; done
echo "--- jenkins ---"
TOKEN=$(sed -n 's/^builders_api_token:[[:space:]]*//p' /root/ldap-credentials.txt 2>/dev/null | head -1 | tr -d '\r')
if [ -z "$TOKEN" ]; then TOKEN=$(sudo -n sed -n 's/^builders_api_token:[[:space:]]*//p' /root/ldap-credentials.txt 2>/dev/null | head -1 | tr -d '\r'); fi
echo "TOKEN_LEN:${#TOKEN}"
BASE="http://100.88.154.1:8080"
for n in 107 112 113 114 115; do
  curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/$n/api/json" -o /tmp/j$n.json
  python3 -c "import json,sys; d=json.load(open('/tmp/j$n.json')); print('build$n result',d.get('result'),'duration',d.get('duration'),'queueId',d.get('queueId')); acts=d.get('actions',[]); [print(' params',[(p.get('name'),p.get('value')) for p in a.get('parameters',[])]) for a in acts if a and a.get('parameters')]" 2>&1
  curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/$n/consoleText" -o /tmp/c$n.txt
  echo "console$n lines=$(wc -l < /tmp/c$n.txt) bytes=$(wc -c < /tmp/c$n.txt)"
  grep -n "E2E-SUMMARY" /tmp/c$n.txt
  echo "--- FAIL lines build $n ---"
  grep -n "FAIL" /tmp/c$n.txt
done
echo "=== #115 context narration ==="
grep -n -B2 -A8 "narration is embedded" /tmp/c115.txt
echo "=== #115 context slope ==="
grep -n -B8 -A12 "slope probe" /tmp/c115.txt
echo "=== #115 foxSnap grep ==="
grep -n "foxSnap\|slopeSnap\|wentDown\|went down" /tmp/c115.txt
echo "=== #114 context slope/narration ==="
grep -n "narration is embedded" /tmp/c114.txt; grep -n "slope probe" /tmp/c114.txt
echo "=== #113 context slope ==="
grep -n -B6 -A12 "slope probe" /tmp/c113.txt
grep -n "foxSnap" /tmp/c113.txt /tmp/c107.txt /tmp/c112.txt /tmp/c114.txt
echo "=== check-name sets ==="
for n in 107 112 113 114 115; do
  grep -E "ok |FAIL" /tmp/c$n.txt | sed -E 's/.*(ok|FAIL)[[:space:]]+//' | sed 's/[[:space:]]*$//' | sort > /tmp/names$n.txt
  echo "build$n names_count=$(wc -l < /tmp/names$n.txt) ok_lines=$(grep -c '  ok' /tmp/c$n.txt) fail_lines=$(grep -c 'FAIL' /tmp/c$n.txt)"
done
echo "diff names 114 vs 115:"; diff /tmp/names114.txt /tmp/names115.txt | head -60
echo "diff names 107 vs 115:"; diff /tmp/names107.txt /tmp/names115.txt | head -60
echo "diff names 112 vs 115:"; diff /tmp/names112.txt /tmp/names115.txt | head -60
echo "diff names 113 vs 115:"; diff /tmp/names113.txt /tmp/names115.txt | head -60
echo "=== DIAG1 DONE ==="
