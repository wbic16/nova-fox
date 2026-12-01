#!/bin/bash
set +e
echo "=== CONSUMER EE1618 RECON START (F92 F93 F94 F95 F96 F97) ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "branch=$(git branch --show-current)"
git fetch origin 2>&1; echo "fetch_exit=$?"
echo "head=$(git rev-parse HEAD)"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "lsremote_exo=$(git ls-remote origin exo)"
echo "EXPECTED_HEAD=e63b21e324195fe35b9f1d90caf21d25129c533e"
echo "tracked_dirty=$(git status --porcelain | grep -v '^??' | wc -l)"
git status --porcelain | head -20
git log --oneline -4
echo "--- producer branches ls-remote ---"
for b in ee1617-hum-bound-rebase ee1610-f1-diagnostic ee1610-hp-bars ee1610-strike-anim ee1613-recoil-aggression ee1616-threat-presentation; do echo "$b=$(git ls-remote origin $b)"; done
echo "EXPECTED F92=bef2770a5241b0f848627909b716ab8d47e9516c F93=af5036848044f4e1de2eb90784b7689cd59397eb F94=7950bdad62e8f11b6ce0291c5b4a42d645f54f30 F95=3cd960f61bb157bdeb0c4a7a854b6207e9d5f6d4 F96=b3de164924ffb2a2ffdb7d52ae04f4f491a8bb38 F97=09064dc7f2956cd953472d1856a60c7773873c50"
echo "--- demo131 stamp (head tree) ---"
grep -o "NF_SHIP_EE:[0-9]*" builds/demo131/index.html 2>/dev/null | sort | uniq -c
ls builds/ | tail -20
echo "--- worktree list ---"
git worktree list
echo "--- demo numbers 132-150 across ALL worktrees ---"
for n in $(seq 132 150); do
  OWN=""
  for wt in $(git worktree list --porcelain | awk '/^worktree /{print $2}'); do [ -d "$wt/builds/demo$n" ] && OWN="$OWN $wt"; done
  echo "demo$n:${OWN:- FREE}"
done
echo "--- remote branch demo dirs >=132 ---"
for b in $(git ls-remote --heads origin | awk '{print $2}' | sed 's#refs/heads/##'); do
  git ls-tree --name-only "origin/$b" builds/ 2>/dev/null | grep -E 'demo1(3[2-9]|4[0-9]|50)' | while read d; do echo "$b: $d"; done
done
echo "remote_scan_done"
echo "--- jenkins ---"
RAW=$(sudo -n cat /root/ldap-credentials.txt 2>/dev/null || cat /root/ldap-credentials.txt 2>/dev/null || true)
TOKEN=$(printf '%s' "$RAW" | grep -o 'builders_api_token:[^[:space:]]*' | head -1 | cut -d: -f2- | tr -d '[:space:]')
[ -z "$TOKEN" ] && TOKEN=$(printf '%s' "$RAW" | awk -F: '/builders_api_token/{gsub(/[[:space:]]/,"",$2); print $2}' | head -1)
echo "TOKEN_LEN:${#TOKEN}"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/api/json" > /tmp/job-ee1618.json 2>&1
python3 -c "import json; d=json.load(open('/tmp/job-ee1618.json')); print('lastBuild',d.get('lastBuild')); print('nextBuildNumber',d.get('nextBuildNumber'))" 2>&1
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/queue/api/json" | python3 -c "import sys,json; print('queue_items',len(json.load(sys.stdin).get('items',[])))" 2>&1
ls ~/ | grep -i japi; find ~ -maxdepth 3 -name 'hub-japi.sh' 2>/dev/null | head
echo "--- ports 9596-9615 ---"
for p in $(seq 9596 9615); do if ss -ltn | grep -q ":$p "; then echo "port $p BUSY"; else echo "port $p FREE"; fi; done
echo "--- awsbox staging + webroot BEFORE ---"
timeout 60 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'sha256sum ~/fox-phext-launch/site/index.html ~/fox-phext-launch/site/nova-fox-full.html ~/fox-phext-launch/site/assets/cover.jpg ~/fox-phext-launch/site/assets/1616/nova-fox.phext ~/fox-phext-launch/site/assets/1616/nova-fox.phext.gz ~/fox-phext-launch/site/assets/1616/manifest.json; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c; ls ~/fox-phext-launch/site/assets/; sha256sum ~/fox-phext-launch/install.sh; echo WEBROOT:; sha256sum /sites/web/fox.phext.io/index.html /sites/web/fox.phext.io/nova-fox-full.html 2>/dev/null; ls /sites/web/fox.phext.io/assets/ 2>/dev/null' 2>&1 | grep -v cargo; echo "aws_pipeline_done"
echo "=== RECON DONE ==="
