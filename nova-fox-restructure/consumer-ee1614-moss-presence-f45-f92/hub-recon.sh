#!/bin/bash
set +e
echo "=== CONSUMER EE1614 RECON START (MOSS + PRESENCE + F45 + HUM) ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "branch=$(git branch --show-current)"
git fetch origin 2>&1; echo "fetch_exit=$?"
echo "head=$(git rev-parse HEAD)"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "lsremote_exo=$(git ls-remote origin exo)"
echo "EXPECTED_HEAD=e0d4a6702e30dc715cc02b3fa868ee9129982868"
echo "--- REBASE-NEEDED grep top-level *.md ---"
TOTAL=0
for f in *.md; do c=$(grep -c 'REBASE-NEEDED' "$f" 2>/dev/null); TOTAL=$((TOTAL+c)); done
echo "REBASE_NEEDED_TOTAL=$TOTAL"
echo "tracked_dirty=$(git status --porcelain | grep -v '^??' | wc -l)"
git status --porcelain | head -20
git log --oneline -4
echo "--- producer branches ---"
echo "lsremote_moss=$(git ls-remote origin ee1608-moss)"
echo "EXPECTED_MOSS=58215d2bea0c8df92a6dcf014c529081948ba3db"
echo "lsremote_presence=$(git ls-remote origin ee1609-exosand-presence)"
echo "EXPECTED_PRESENCE=9db96123f9be3415cac45878e612af1f7be773e8"
echo "lsremote_f45=$(git ls-remote origin ee1611-fgame45-account)"
echo "EXPECTED_F45=9240f06b1d44d39492d31b7b2accdd43a6be2148"
echo "lsremote_hum=$(git ls-remote origin ee1611-hum-bound)"
echo "EXPECTED_HUM=55480d04ba067d5fe6228c5c4108ce4c15ac4175"
echo "--- demo126 stamp (head tree) ---"
grep -o "NF_SHIP_EE:[0-9]*" builds/demo126/index.html | sort | uniq -c
sha256sum builds/demo126/index.html
echo "--- delta base proofs (sha256) ---"
HEAD=e0d4a6702e30dc715cc02b3fa868ee9129982868
MOSS=58215d2bea0c8df92a6dcf014c529081948ba3db
PRES=9db96123f9be3415cac45878e612af1f7be773e8
F45=9240f06b1d44d39492d31b7b2accdd43a6be2148
HUM=55480d04ba067d5fe6228c5c4108ce4c15ac4175
cmp2() { # label commitA pathA commitB pathB
  A=$(git show $2:$3 2>/dev/null | sha256sum | cut -d' ' -f1)
  B=$(git show $4:$5 2>/dev/null | sha256sum | cut -d' ' -f1)
  echo "$1 A=$A B=$B same=$([ "$A" = "$B" ] && echo YES || echo NO)"
}
for f in world.js game3.js test3.mjs build3.py page3.html identity.js; do
  cmp2 "moss $f" $HEAD builds/demo126/$f $MOSS builds/demo127/$f
done
for f in world.js game3.js test3.mjs build3.py page3.html; do
  cmp2 "presence $f" $HEAD builds/demo126/$f $PRES builds/demo127/$f
done
for f in identity.js game3.js test3.mjs build3.py page3.html world.js; do
  cmp2 "f45 $f" $HEAD builds/demo126/$f $F45 builds/demo129/$f
done
for f in world.js game3.js test3.mjs build3.py page3.html; do
  cmp2 "hum-vs-mossbase $f" $MOSS builds/demo127/$f $HUM builds/demo128/$f
done
echo "--- worktree list ---"
git worktree list
echo "--- demo numbers 127-145 across ALL worktrees + nf-repo/builds ---"
for n in $(seq 127 145); do
  OWN=""
  for wt in $(git worktree list --porcelain | awk '/^worktree /{print $2}'); do [ -d "$wt/builds/demo$n" ] && OWN="$OWN $wt"; done
  echo "demo$n:${OWN:- FREE}"
done
echo "--- remote branch demo dirs >=127 ---"
for b in $(git ls-remote --heads origin | awk '{print $2}' | sed 's#refs/heads/##'); do
  git ls-tree --name-only "origin/$b" builds/ 2>/dev/null | grep -E 'demo1(2[7-9]|3[0-9]|4[0-9])' | while read d; do echo "$b: $d"; done
done
echo "remote_scan_done"
echo "--- jenkins ---"
RAW=$(sudo -n cat /root/ldap-credentials.txt 2>/dev/null || cat /root/ldap-credentials.txt 2>/dev/null || true)
TOKEN=$(printf '%s\n' "$RAW" | sed -n 's/^builders_api_token:[[:space:]]*//p' | head -1 | tr -d '[:space:]')
[ -z "$TOKEN" ] && TOKEN=$(printf '%s' "$RAW" | awk -F: '/builders_api_token/{gsub(/[[:space:]]/,"",$2); print $2}' | head -1)
echo "TOKEN_LEN:${#TOKEN}"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/api/json" > /tmp/job-ee1614.json 2>&1
python3 -c "import json; d=json.load(open('/tmp/job-ee1614.json')); print('lastBuild',d.get('lastBuild')); print('nextBuildNumber',d.get('nextBuildNumber'))" 2>&1
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/queue/api/json" | python3 -c "import sys,json; print('queue_items',len(json.load(sys.stdin).get('items',[])))" 2>&1
echo "--- ports 9596-9615 ---"
for p in $(seq 9596 9615); do if ss -ltn | grep -q ":$p "; then echo "port $p BUSY"; else echo "port $p FREE"; fi; done
echo "--- awsbox staging + webroot BEFORE ---"
timeout 60 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'sha256sum ~/fox-phext-launch/site/index.html ~/fox-phext-launch/site/nova-fox-full.html ~/fox-phext-launch/site/assets/cover.jpg ~/fox-phext-launch/site/assets/1603/nova-fox.phext ~/fox-phext-launch/site/assets/1603/nova-fox.phext.gz ~/fox-phext-launch/site/assets/1603/manifest.json; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c; ls ~/fox-phext-launch/site/assets/; ls -la ~/fox-phext-launch/install.sh; sha256sum ~/fox-phext-launch/install.sh; echo WEBROOT:; sha256sum /sites/web/fox.phext.io/index.html /sites/web/fox.phext.io/nova-fox-full.html 2>/dev/null; ls /sites/web/fox.phext.io/assets/ 2>/dev/null' 2>&1 | grep -v cargo; echo "aws_pipeline_done"
echo "=== RECON DONE ==="
