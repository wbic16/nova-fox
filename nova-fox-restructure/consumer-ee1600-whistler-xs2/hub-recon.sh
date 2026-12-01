#!/bin/bash
set +e
echo "=== CONSUMER EE1600 RECON START (WHISTLER + XS-2) ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "branch=$(git branch --show-current)"
git fetch origin 2>&1; echo "fetch_exit=$?"
echo "head=$(git rev-parse HEAD)"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "lsremote_exo=$(git ls-remote origin exo)"
echo "EXPECTED_HEAD=6e2711819975ee156f268f74ce577e1043761aa2"
echo "--- REBASE-NEEDED grep top-level *.md ---"
TOTAL=0
for f in *.md; do c=$(grep -c 'REBASE-NEEDED' "$f" 2>/dev/null); TOTAL=$((TOTAL+c)); done
echo "REBASE_NEEDED_TOTAL=$TOTAL"
echo "tracked_dirty=$(git status --porcelain | grep -v '^??' | wc -l)"
git status --porcelain | head -20
git log --oneline -4
echo "--- producer branches ---"
echo "lsremote_whistler=$(git ls-remote origin ee1589-whistler)"
echo "EXPECTED_WHISTLER=2a6f19172965bbfacf941ce6ec51af8713ab25c2"
echo "lsremote_xs2=$(git ls-remote origin ee1590-exosand-xs2)"
echo "EXPECTED_XS2=284c78051b6a4da3ebe055f21ae558ab3486a086"
echo "--- demo124 stamp ---"
grep -o "NF_SHIP_EE:[0-9]*" builds/demo124/index.html | sort | uniq -c
sha256sum builds/demo124/index.html
echo "--- whistler trees: demo116@e80a801 vs demo119@2a6f191 ---"
for f in world.js game3.js test3.mjs build3.py page3.html; do
  A=$(git show e80a801fff42f893792ab9974c368d66479e51d4:builds/demo116/$f 2>/dev/null | sha256sum | cut -d' ' -f1)
  B=$(git show 2a6f19172965bbfacf941ce6ec51af8713ab25c2:builds/demo119/$f 2>/dev/null | sha256sum | cut -d' ' -f1)
  echo "whistler $f base=$A prod=$B same=$([ "$A" = "$B" ] && echo YES || echo NO)"
done
echo "--- xs2 trees: demo117 sources vs demo118@284c780 ---"
echo "xs1prod_commit=d5d22ce2e6e32fe626054283107d2d9cb40f716b"
for f in world.js economy.js game3.js test3.mjs build3.py page3.html; do
  A=$(git show d5d22ce2e6e32fe626054283107d2d9cb40f716b:builds/demo117/$f 2>/dev/null | sha256sum | cut -d' ' -f1)
  A2=$(git show 284c78051b6a4da3ebe055f21ae558ab3486a086:builds/demo117/$f 2>/dev/null | sha256sum | cut -d' ' -f1)
  B=$(git show 284c78051b6a4da3ebe055f21ae558ab3486a086:builds/demo118/$f 2>/dev/null | sha256sum | cut -d' ' -f1)
  echo "xs2 $f base_xs1prod=$A base_in_xs2commit=$A2 prod=$B base_match=$([ "$A" = "$A2" ] && echo YES || echo NO) same_as_base=$([ "$A" = "$B" ] && echo YES || echo NO)"
done
echo "--- xs2 built artifacts vs demo117 ---"
for f in _built_module3.mjs index.html lite.html; do
  A=$(git show d5d22ce2e6e32fe626054283107d2d9cb40f716b:builds/demo117/$f 2>/dev/null | sha256sum | cut -d' ' -f1)
  B=$(git show 284c78051b6a4da3ebe055f21ae558ab3486a086:builds/demo118/$f 2>/dev/null | sha256sum | cut -d' ' -f1)
  echo "xs2built $f same=$([ "$A" = "$B" ] && echo YES || echo NO)"
done
echo "--- demo numbers 124-130 ---"
for n in $(seq 124 130); do
  OWN=""
  for wt in $(git worktree list --porcelain | awk '/^worktree /{print $2}'); do [ -d "$wt/builds/demo$n" ] && OWN="$OWN $wt"; done
  echo "demo$n:${OWN:- FREE}"
done
echo "--- remote branch demo dirs >=124 ---"
for b in $(git ls-remote --heads origin | awk '{print $2}' | sed 's#refs/heads/##'); do
  git ls-tree --name-only "origin/$b" builds/ 2>/dev/null | grep -E 'demo12[4-9]|demo130' | while read d; do echo "$b: $d"; done
done
echo "--- jenkins ---"
RAW=$(sudo -n cat /root/ldap-credentials.txt 2>/dev/null || cat /root/ldap-credentials.txt 2>/dev/null || true)
TOKEN=$(echo "$RAW" | grep -o 'builders_api_token:[^ ]*' | head -1 | cut -d: -f2- | tr -d ' \r')
echo "TOKEN_LEN:${#TOKEN}"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/api/json" > /tmp/job-ee1600.json 2>&1
python3 -c "import json; d=json.load(open('/tmp/job-ee1600.json')); print('lastBuild',d.get('lastBuild')); print('nextBuildNumber',d.get('nextBuildNumber'))" 2>&1
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/computer/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('busyExecutors',d.get('busyExecutors'))" 2>&1
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/queue/api/json" | python3 -c "import sys,json; print('queue_items',len(json.load(sys.stdin).get('items',[])))" 2>&1
echo "--- ports 9596-9615 ---"
for p in $(seq 9596 9615); do if ss -ltn | grep -q ":$p "; then echo "port $p BUSY"; else echo "port $p FREE"; fi; done
echo "--- awsbox staging + webroot BEFORE ---"
timeout 60 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'sha256sum ~/fox-phext-launch/site/index.html ~/fox-phext-launch/site/nova-fox-full.html ~/fox-phext-launch/site/assets/cover.jpg ~/fox-phext-launch/site/assets/1598/nova-fox.phext ~/fox-phext-launch/site/assets/1598/nova-fox.phext.gz ~/fox-phext-launch/site/assets/1598/manifest.json; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c; ls ~/fox-phext-launch/site/assets/; echo WEBROOT:; sha256sum /sites/web/fox.phext.io/index.html /sites/web/fox.phext.io/nova-fox-full.html 2>/dev/null; ls /sites/web/fox.phext.io/assets/ 2>/dev/null' 2>&1 | grep -v cargo; echo "aws_pipeline_done"
echo "=== RECON DONE ==="
