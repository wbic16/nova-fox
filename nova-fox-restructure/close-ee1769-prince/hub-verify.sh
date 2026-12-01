#!/bin/bash
set +e
echo "=== EE ==="
NOW=$(date +%s); echo "now_unix=$NOW"
EE=$(( (NOW - 1795327200) / 420 + 1 )); echo "EE=$EE"
echo "date=$(date -Is)"
STAMP=07369836a7a2ccac2c01de9a1aa102662d1c3018
LAND=2cc74b24031573781d71e8138f74143c1bacf02a
PREV=bba1e5648515553d92170dc7d25e570f029c284a
echo "expected_stamp=$STAMP"
echo "expected_land=$LAND"
echo "expected_prev=$PREV"
echo "=== GIT / EXO ==="
cd ~/nf-repo || exit 1
git fetch origin 2>&1 | tail -3
ORIGIN_EXO=$(git rev-parse origin/exo); echo "origin_exo=$ORIGIN_EXO"
LSR=$(git ls-remote origin exo | awk '{print $1}'); echo "lsremote_exo=$LSR"
if [ "$ORIGIN_EXO" = "$STAMP" ]; then echo "exo_equals_stamp=YES"; else echo "exo_equals_stamp=NO moved_past_stamp_check"; git log --oneline $STAMP..origin/exo 2>&1 | head -20; fi
echo "stamp_parent=$(git rev-parse $STAMP^ 2>&1)"
echo "land_parent=$(git rev-parse $LAND^ 2>&1)"
git merge-base --is-ancestor $LAND origin/exo; echo "land_is_ancestor=$?"
git merge-base --is-ancestor $STAMP origin/exo; echo "stamp_is_ancestor=$?"
git merge-base --is-ancestor $PREV origin/exo; echo "prev_is_ancestor=$?"
echo "tracked_dirty_count=$(git status --porcelain --untracked-files=no | wc -l)"
git status --porcelain --untracked-files=no
echo "demo174_in_nfrepo=$([ -d ~/nf-repo/builds/demo174 ] && echo PRESENT || echo absent)"
echo "=== DEMO174 AT STAMP ==="
for f in index.html lite.html game3.js test3.mjs; do printf "%s " "$f"; git show $STAMP:builds/demo174/$f 2>&1 | sha256sum; done
echo "--- NF_SHIP_EE ---"
for f in index.html lite.html game3.js; do echo "-- $f --"; git show $STAMP:builds/demo174/$f 2>/dev/null | grep -o "NF_SHIP_EE:[0-9]*" | sort | uniq -c; echo "count_1768=$(git show $STAMP:builds/demo174/$f 2>/dev/null | grep -o 'NF_SHIP_EE:1768' | wc -l)"; echo "distinct:"; git show $STAMP:builds/demo174/$f 2>/dev/null | grep -o "NF_SHIP_EE:[0-9]*" | sort -u; done
echo "prince_colon_count_test3=$(git show $STAMP:builds/demo174/test3.mjs | grep -o 'prince:' | wc -l)"
echo "prince_any_count_test3=$(git show $STAMP:builds/demo174/test3.mjs | grep -oi 'prince' | wc -l)"
git show $STAMP:builds/demo174/test3.mjs | grep -n "prince:" | head -80
echo "=== REBASE-NEEDED ==="
cd ~/nf-repo; ls *.md 2>/dev/null; grep -c "REBASE-NEEDED" *.md 2>/dev/null; echo "total_occurrences=$(grep -o "REBASE-NEEDED" *.md 2>/dev/null | wc -l)"
echo "=== JENKINS READ-ONLY ==="
TOKEN=$(python3 -c "
import re,subprocess,sys
raw=''
for cmd in [['sudo','-n','cat','/root/ldap-credentials.txt'],['cat','/root/ldap-credentials.txt']]:
    try:
        r=subprocess.run(cmd,capture_output=True,text=True,timeout=10)
        if r.stdout: raw=r.stdout; break
    except Exception: pass
m=re.search(r'builders_api_token:\s*(\S+)',raw)
print(m.group(1) if m else '')
")
echo "token_len=${#TOKEN}"
BASE="http://100.88.154.1:8080"
curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/lastBuild/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('lastBuild',d.get('number'),d.get('result'),d.get('building'))"
curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/153/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('build153',d.get('number'),d.get('result'),d.get('building'))"
curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('nextBuildNumber',d.get('nextBuildNumber'))"
curl -s -u "builders:$TOKEN" "$BASE/queue/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('queue_items',len(d.get('items',[])))"
echo "=== AWSBOX VIA HUB READ-ONLY ==="
timeout 90 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'bash -s' <<'AWS'
set +e
cd ~/fox-phext-launch/site || exit 1
echo "-- staging --"
sha256sum nova-fox-full.html index.html
sha256sum assets/1768/nova-fox.phext assets/1768/nova-fox.phext.gz assets/1768/manifest.json assets/cover.jpg 2>&1
echo "assets_1768_files=$(find assets/1768 -type f | wc -l)"
sha256sum ~/fox-phext-launch/install.sh
grep -o "NF_SHIP_EE:[0-9]*" index.html | sort | uniq -c
grep -o "NF_SHIP_EE:[0-9]*" nova-fox-full.html | sort | uniq -c
grep -m1 "<title>" index.html; grep -m1 "<title>" nova-fox-full.html
ls variants/
echo "variants_list=$(ls variants/ | tr '\n' ' ')"
echo "variants_1405_files=$(find variants/1405 -type f 2>/dev/null | wc -l)"
echo "variants_1659_files=$(find variants/1659 -type f 2>/dev/null | wc -l)"
sha256sum variants/1405/index.html variants/1659/index.html variants/1405/nova-fox-full.html variants/1659/nova-fox-full.html 2>&1
echo "-- webroot --"
sha256sum /sites/web/fox.phext.io/index.html /sites/web/fox.phext.io/nova-fox-full.html 2>&1
grep -o "NF_SHIP_EE:[0-9]*" /sites/web/fox.phext.io/index.html 2>/dev/null | sort | uniq -c
grep -o "NF_SHIP_EE:[0-9]*" /sites/web/fox.phext.io/nova-fox-full.html 2>/dev/null | sort | uniq -c
AWS
echo "awsbox_ssh_exit=$?"
echo "=== DONE ==="
