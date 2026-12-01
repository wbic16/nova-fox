#!/bin/bash
set +e
echo "=== CONSUMER EE1555 RECON START ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "branch=$(git branch --show-current)"
git fetch origin exo 2>&1; echo "fetch_exit=$?"
git fetch origin ee1551-audio-cues ee1551-attack-anim 2>&1; echo "fetch_branches_exit=$?"
echo "head=$(git rev-parse HEAD)"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "lsremote=$(git ls-remote origin exo)"
git log --oneline -8
echo "tracked_dirty=$(git status --porcelain | grep -v '^??' | wc -l)"
git status --porcelain | head -20
echo "--- PILLAR chain containment in HEAD ---"
for c in 0cc9027 615cbf1 f3aaf6d 2bb1abd5dc7d884f5f117f6d5cc306b073bcd68b; do
  if git merge-base --is-ancestor $c HEAD 2>/dev/null; then echo "CONTAINED $c"; else echo "NOT_CONTAINED $c"; fi
done
echo "HEAD_IS_2bb1abd: $([ "$(git rev-parse HEAD)" = "2bb1abd5dc7d884f5f117f6d5cc306b073bcd68b" ] && echo YES || echo NO)"
echo "--- feature branches ---"
git rev-parse origin/ee1551-audio-cues 2>&1
git rev-parse origin/ee1551-attack-anim 2>&1
git log --oneline -2 origin/ee1551-audio-cues 2>&1
git log --oneline -2 origin/ee1551-attack-anim 2>&1
echo "audio_parent=$(git rev-parse origin/ee1551-audio-cues^ 2>/dev/null)"
echo "attack_parent=$(git rev-parse origin/ee1551-attack-anim^ 2>/dev/null)"
echo "--- REBASE-NEEDED grep top-level *.md in ~/nf-repo ---"
TOTAL=0
for f in *.md; do c=$(grep -c 'REBASE-NEEDED' "$f" 2>/dev/null); echo "$f: $c"; TOTAL=$((TOTAL+c)); done
echo "REBASE_NEEDED_TOTAL=$TOTAL"
echo "--- demo103 ---"
echo "demo103_index_sha=$(sha256sum builds/demo103/index.html 2>/dev/null)"
grep -o "NF_SHIP_EE:[0-9]*" builds/demo103/index.html | sort | uniq -c
grep -o "Nova Fox (EE[0-9]*)" builds/demo103/page3.html | head -3
ls builds/demo103/audio/narration-audio-joy/ 2>/dev/null | head
echo "--- tree numbers: exo builds ---"
ls builds/ | grep -E '^demo' | sort -V | tail -8
echo "--- tree numbers on feature branches ---"
echo "audio branch trees:"; git ls-tree --name-only origin/ee1551-audio-cues builds/ | tail -5
echo "attack branch trees:"; git ls-tree --name-only origin/ee1551-attack-anim builds/ | tail -5
echo "--- worktrees ---"
git worktree list 2>&1 | head -40
for d in ~/nf-repo ~/nf-*; do [ -d "$d/builds" ] || continue; echo "wt $d demos: $(ls $d/builds | grep -E '^demo1(0[3-9]|1[0-9])' | tr '\n' ' ')"; done
for n in 105 106 107 108; do
  e1=$(git cat-file -e origin/exo:builds/demo$n/index.html 2>/dev/null && echo exoYES || echo exoNO)
  e2=$(git cat-file -e origin/ee1551-audio-cues:builds/demo$n/index.html 2>/dev/null && echo audioYES || echo audioNO)
  e3=$(git cat-file -e origin/ee1551-attack-anim:builds/demo$n/index.html 2>/dev/null && echo attackYES || echo attackNO)
  e4="absent"; for d in ~/nf-repo ~/nf-*; do [ -e "$d/builds/demo$n" ] && e4="PRESENT:$d"; done
  echo "demo$n: $e1 $e2 $e3 worktree:$e4"
done
echo "--- audio delta file list (2bb1abd..audio) ---"
git diff --stat 2bb1abd5dc7d884f5f117f6d5cc306b073bcd68b origin/ee1551-audio-cues -- builds/demo104 | tail -20
git diff --name-only 2bb1abd5dc7d884f5f117f6d5cc306b073bcd68b origin/ee1551-audio-cues -- builds/demo104 | grep -v -E 'index.html|_built_module|assets/' | head -30
echo "--- attack delta file list ---"
git diff --name-only 2bb1abd5dc7d884f5f117f6d5cc306b073bcd68b origin/ee1551-attack-anim -- builds/demo104 | grep -v -E 'index.html|_built_module|assets/' | head -30
echo "--- jenkins ---"
TOKEN=$(sed -n 's/^builders_api_token: //p' /root/ldap-credentials.txt 2>/dev/null | tr -d '\r\n ')
if [ -z "$TOKEN" ]; then TOKEN=$(sudo -n sed -n 's/^builders_api_token: //p' /root/ldap-credentials.txt 2>/dev/null | tr -d '\r\n '); fi
echo "TOKEN_LEN:${#TOKEN}"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/api/json" > /tmp/job-ee1555.json 2>&1
python3 -c "import json; d=json.load(open('/tmp/job-ee1555.json')); print('lastBuild',d.get('lastBuild')); print('nextBuildNumber',d.get('nextBuildNumber'))" 2>&1
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/112/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('build112 result',d.get('result'),'duration_ms',d.get('duration'))" 2>&1
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/computer/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('busyExecutors',d.get('busyExecutors'))" 2>&1
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/queue/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('queue_items',len(d.get('items',[])))" 2>&1
echo "--- ports 960x ---"
CHOSEN=""
for p in 9605 9606 9607 9608 9609 9610; do if ss -ltn | grep -q ":$p "; then echo "port $p BUSY"; else echo "port $p FREE"; [ -z "$CHOSEN" ] && CHOSEN=$p; fi; done
echo "CHOSEN_PORT=$CHOSEN"; echo "$CHOSEN" > /tmp/nf-ee1555-port.txt
echo "--- awsbox staging + webroot BEFORE ---"
timeout 60 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'sha256sum ~/fox-phext-launch/site/index.html ~/fox-phext-launch/site/nova-fox-full.html ~/fox-phext-launch/site/assets/cover.jpg; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c; ls ~/fox-phext-launch/site/assets/; echo WEBROOT:; sha256sum /sites/web/fox.phext.io/index.html /sites/web/fox.phext.io/nova-fox-full.html 2>/dev/null; ls /sites/web/fox.phext.io/assets/ 2>/dev/null' 2>&1; echo "aws_exit=$?"
echo "=== RECON DONE ==="
