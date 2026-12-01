#!/bin/bash
set +e
echo "=== CONSUMER EE1651 RECON2 ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
for i in 1 2 3; do
  git fetch origin 2>&1; echo "fetch_try$i exit=$?"
  LR=$(git ls-remote origin exo 2>/dev/null); echo "lsremote_try$i=$LR"
  [ -n "$LR" ] && break
  sleep 5
done
echo "origin_exo_after=$(git rev-parse origin/exo)"
echo "--- demo tree occupancy across BOTH repos ---"
for repo in ~/nf-repo ~/nf-greeter-repo; do
  echo "repo=$repo"
  for n in 149 150 151 152; do
    OWN=""
    for wt in $(git -C "$repo" worktree list --porcelain 2>/dev/null | awk '/^worktree /{print $2}'); do [ -d "$wt/builds/demo$n" ] && OWN="$OWN $wt"; done
    echo "demo$n:${OWN:- FREE}"
  done
  echo "builds_at_exo_$(basename $repo):"; git -C "$repo" ls-tree --name-only origin/exo builds/ 2>/dev/null | tail -5
  echo "remote_branches_demo149-152:"; git -C "$repo" ls-remote origin 2>/dev/null | grep -E "demo1(49|50|51|52)" || echo NONE
done
echo "--- nf-sand-wt demo149 inspection ---"
ls ~/nf-sand-wt/builds/demo149/ 2>/dev/null | head; git -C ~/nf-sand-wt status --porcelain -- builds/demo149 2>/dev/null | head -5; echo "sand_status_lines=$(git -C ~/nf-sand-wt status --porcelain -- builds/demo149 2>/dev/null | wc -l)"
echo "--- nf-atmo / variants demo150 inspection ---"
ls ~/nf-atmo/builds/demo150/ 2>/dev/null | head -3; ls ~/nf-variants-wt/builds/demo150/ 2>/dev/null | head -3
echo "--- greeter repo dance tree ---"
git -C ~/nf-greeter-repo ls-tree --name-only ee1637-dance-emote builds/
echo "dance_parent=$(git -C ~/nf-greeter-repo rev-parse ee1637-dance-emote^)"
echo "dance_full=$(git -C ~/nf-greeter-repo rev-parse ee1637-dance-emote)"
echo "a55d61d_obj=$(git -C ~/nf-greeter-repo cat-file -t a55d61ded7c84684d0b7b9b61b50f88fdd43c9b4 2>/dev/null || echo MISSING)"
echo "f105_grep_game3=$(git -C ~/nf-greeter-repo show ee1637-dance-emote:builds/demo144/game3.js | grep -c 'dance\|DANCE' )"
echo "f105_grep_test3=$(git -C ~/nf-greeter-repo show ee1637-dance-emote:builds/demo144/test3.mjs | grep -c 'F-GAME-105\|f105')"
echo "--- jenkins ---"
RAW=$(sudo -n cat /root/ldap-credentials.txt 2>/dev/null || cat /root/ldap-credentials.txt 2>/dev/null || true)
TOKEN=$(printf '%s\n' "$RAW" | sed -n 's/^builders_api_token:[[:space:]]*//p' | head -1 | tr -d '\r')
echo "TOKEN_LEN:${#TOKEN}"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('lastBuild',d.get('lastBuild')); print('nextBuildNumber',d.get('nextBuildNumber'))" 2>&1
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/lastBuild/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('lastBuild_number',d.get('number'),'result',d.get('result'),'building',d.get('building'))" 2>&1
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/queue/api/json" | python3 -c "import sys,json; print('queue_items',len(json.load(sys.stdin).get('items',[])))" 2>&1
echo "--- ports 9596-9615 ---"
for p in $(seq 9596 9615); do if ss -ltn | grep -q ":$p "; then echo "port $p BUSY"; else echo "port $p FREE"; fi; done
echo "--- stress harness ---"
ls ~/nova-fox-mcp/ 2>/dev/null
echo "--- stress README ---"; cat ~/nova-fox-mcp/stress-README.md 2>/dev/null
echo "--- awsbox staging + webroot BEFORE ---"
timeout 60 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'sha256sum ~/fox-phext-launch/site/index.html ~/fox-phext-launch/site/nova-fox-full.html ~/fox-phext-launch/site/assets/cover.jpg ~/fox-phext-launch/site/assets/1648/nova-fox.phext ~/fox-phext-launch/site/assets/1648/nova-fox.phext.gz ~/fox-phext-launch/site/assets/1648/manifest.json; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c; ls ~/fox-phext-launch/site/assets/; sha256sum ~/fox-phext-launch/install.sh; echo WEBROOT:; sha256sum /sites/web/fox.phext.io/index.html /sites/web/fox.phext.io/nova-fox-full.html 2>/dev/null; ls /sites/web/fox.phext.io/assets/ 2>/dev/null' 2>&1 | grep -v cargo; echo "aws_pipeline_done"
echo "=== RECON2 DONE ==="
