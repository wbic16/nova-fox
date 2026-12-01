#!/bin/bash
set +e
echo "=== CONSUMER EE1369 RECON START ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "branch=$(git branch --show-current)"
git fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "head=$(git rev-parse HEAD)"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "lsremote=$(git ls-remote origin exo)"
echo "tracked_dirty=$(git status --porcelain | grep -v '^??' | wc -l)"
git status --porcelain | head -20
echo "--- builds list ---"
ls builds/ | sort | tail -15
echo "--- worktrees ---"
git worktree list
echo "--- MR1 tune commit ---"
git log --oneline -3 b6550d4b5654bd8238f2515023a47e3f33a00c7d 2>&1
git show --stat b6550d4b5654bd8238f2515023a47e3f33a00c7d 2>&1 | head -30
echo "tune_parent=$(git rev-parse b6550d4b5654bd8238f2515023a47e3f33a00c7d^ 2>/dev/null)"
echo "--- MR2 flicker commit ---"
git log --oneline -3 c109c03dbdff26d90578442aca2c60af2599e726 2>&1
git show --stat c109c03dbdff26d90578442aca2c60af2599e726 2>&1 | head -30
echo "flicker_parent=$(git rev-parse c109c03dbdff26d90578442aca2c60af2599e726^ 2>/dev/null)"
echo "--- nf-tune2 / nf-flicker state ---"
git -C ~/nf-tune2 rev-parse HEAD 2>&1; git -C ~/nf-tune2 status --porcelain | head -5; echo "tune2_dirty=$(git -C ~/nf-tune2 status --porcelain 2>/dev/null | wc -l)"
git -C ~/nf-flicker rev-parse HEAD 2>&1; git -C ~/nf-flicker status --porcelain | head -5; echo "flicker_dirty=$(git -C ~/nf-flicker status --porcelain 2>/dev/null | wc -l)"
echo "--- logical file comparisons (world.js game3.js test3.mjs) ---"
for f in world.js game3.js test3.mjs; do
  echo "FILE $f"
  echo " head_demo73_vs_tune2_demo73:"; git diff --stat ebd9b62 b6550d4 -- builds/demo73/$f 2>/dev/null | tail -1
  diff -q ~/nf-repo/builds/demo73/$f ~/nf-flicker/builds/demo74/$f >/dev/null 2>&1 && echo " head73_vs_flicker74: SAME" || echo " head73_vs_flicker74: DIFF"
  diff -q ~/nf-tune2/builds/demo73/$f ~/nf-flicker/builds/demo74/$f >/dev/null 2>&1 && echo " tune2-73_vs_flicker74: SAME" || echo " tune2-73_vs_flicker74: DIFF"
  diffstat=$(diff ~/nf-tune2/builds/demo73/$f ~/nf-flicker/builds/demo74/$f 2>/dev/null | grep -c '^[<>]'); echo " tune2_vs_flicker_changed_lines=$diffstat"
done
echo "--- flicker delta vs tuned (numstat, working trees) ---"
for f in world.js game3.js test3.mjs _built_module3.mjs index.html build3.py page3.html lite.html; do
  if [ -f ~/nf-flicker/builds/demo74/$f ] && [ -f ~/nf-tune2/builds/demo73/$f ]; then
    a=$(diff ~/nf-tune2/builds/demo73/$f ~/nf-flicker/builds/demo74/$f 2>/dev/null | grep -c '^>'); d=$(diff ~/nf-tune2/builds/demo73/$f ~/nf-flicker/builds/demo74/$f 2>/dev/null | grep -c '^<'); echo "$f +$a/-$d (tune2->flicker74)"
  else echo "$f MISSING one side"; fi
done
echo "--- tuning delta files (commit numstat) ---"
git show --numstat --format="" b6550d4b5654bd8238f2515023a47e3f33a00c7d 2>&1
echo "--- jenkins job config (how TREE is consumed) ---"
TOKEN=$(grep -E "^builders_api_token:" /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/^builders_api_token:[[:space:]]*//')
if [ -z "${TOKEN:-}" ]; then TOKEN=$(sudo grep -E "^builders_api_token:" /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/^builders_api_token:[[:space:]]*//'); fi
echo "TOKEN_LEN:${#TOKEN}"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/config.xml" | head -120
echo "--- jenkins state ---"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('nextBuildNumber',d.get('nextBuildNumber')); b=d.get('builds',[])[:3]; print([(x.get('number')) for x in b])" 2>&1
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/lastBuild/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('lastBuild',d.get('number'),'building',d.get('building'),'result',d.get('result'))" 2>&1
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/computer/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('busyExecutors',d.get('busyExecutors'),'totalExecutors',d.get('totalExecutors'))" 2>&1
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/queue/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('queue_items',len(d.get('items',[])))" 2>&1
echo "--- ports in use (95xx) ---"
ss -tlnp 2>/dev/null | grep -E ":95[0-9][0-9]" | head; echo "port_grep_done"
echo "--- awsbox slot + webroot current ---"
timeout 60 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'ls ~/fox-phext-launch/ | head -20; echo ---; sha256sum ~/fox-phext-launch/site/index.html ~/fox-phext-launch/site/nova-fox-full.html; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c; grep -o "\"fullUrl\": \"[^\"]*\"" ~/fox-phext-launch/site/index.html | head -2; ls ~/fox-phext-launch/site/assets/; sha256sum ~/fox-phext-launch/install.sh' 2>&1; echo "aws_slot_exit=$?"
timeout 30 curl -s https://fox.phext.io/ -o /tmp/webroot-index.html -w "webroot_http=%{http_code}\n" 2>&1; grep -o "NF_SHIP_EE:[0-9]*" /tmp/webroot-index.html 2>/dev/null | sort | uniq -c; sha256sum /tmp/webroot-index.html 2>/dev/null
echo "=== RECON DONE ==="
