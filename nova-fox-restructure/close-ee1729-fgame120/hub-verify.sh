#!/bin/bash
set +e
echo "=== EE ==="
NOW=$(date +%s); echo "now_unix=$NOW"
EE=$(( (NOW - 1795327200) / 420 + 1 )); echo "EE=$EE"
echo "date=$(date -Is)"
STAMP=341ed59537f0b131556f312548b47e42ff12cdde
LAND=d9bdd6513933e164f72f8f88bbb24fd1665af592
EXPECTED_LAND_PARENT=a3457289e092ec2af9f1935e0d7ea0e0c58fe026
echo "=== GIT / EXO ==="
cd ~/nf-repo || exit 1
git fetch origin 2>&1 | tail -3
echo "origin_exo=$(git rev-parse origin/exo)"
echo "lsremote_exo=$(git ls-remote origin exo | awk '{print $1}')"
echo "head=$(git rev-parse HEAD)"
echo "land_exists=$(git cat-file -t $LAND 2>&1)"
echo "stamp_exists=$(git cat-file -t $STAMP 2>&1)"
echo "land_parent=$(git rev-parse $LAND^ 2>&1)"
echo "stamp_parent=$(git rev-parse $STAMP^ 2>&1)"
echo "expected_land_parent=$EXPECTED_LAND_PARENT"
git merge-base --is-ancestor $LAND origin/exo; echo "land_is_ancestor_of_origin_exo=$?"
git merge-base --is-ancestor $STAMP origin/exo; echo "stamp_is_ancestor_of_origin_exo=$?"
echo "tracked_dirty_count=$(git status --porcelain --untracked-files=no | wc -l)"
echo "status_porcelain_tracked:"; git status --porcelain --untracked-files=no
echo "=== DEMO166 AT STAMP HASHES ==="
for f in index.html lite.html game3.js world.js test3.mjs; do
  printf "%s " "$f"; git show $STAMP:builds/demo166/$f 2>&1 | sha256sum
done
echo "--- NF_SHIP_EE counts at stamp ---"
for f in index.html lite.html game3.js; do
  echo "-- $f --"
  git show $STAMP:builds/demo166/$f 2>/dev/null | grep -o "NF_SHIP_EE:[0-9]*" | sort | uniq -c
  echo "count_1728=$(git show $STAMP:builds/demo166/$f 2>/dev/null | grep -o 'NF_SHIP_EE:1728' | wc -l)"
  echo "all_values:"; git show $STAMP:builds/demo166/$f 2>/dev/null | grep -o "NF_SHIP_EE:[0-9]*" | sort -u
done
echo "=== F-GAME-120 MARKERS AT STAMP ==="
echo "fgame120_pin_count_test3=$(git show $STAMP:builds/demo166/test3.mjs | grep -o 'F-GAME-120:' | wc -l)"
echo "approachProgress_world=$(git show $STAMP:builds/demo166/world.js | grep -o 'approachProgress' | wc -l)"
echo "approachProgress_game3=$(git show $STAMP:builds/demo166/game3.js | grep -o 'approachProgress' | wc -l)"
echo "standFeetY_game3=$(git show $STAMP:builds/demo166/game3.js | grep -o 'standFeetY' | wc -l)"
echo "groundHeightAt_game3=$(git show $STAMP:builds/demo166/game3.js | grep -o 'groundHeightAt' | wc -l)"
echo "-- standFeetY lines in game3.js --"
git show $STAMP:builds/demo166/game3.js | grep -n "standFeetY" | head -20
echo "-- approachProgress lines world.js --"
git show $STAMP:builds/demo166/world.js | grep -n "approachProgress" | head -20
echo "-- approachProgress lines game3.js --"
git show $STAMP:builds/demo166/game3.js | grep -n "approachProgress" | head -20
echo "=== REBASE-NEEDED in ~/nf-repo top-level *.md ==="
cd ~/nf-repo
ls *.md 2>/dev/null
echo "per_file_counts:"; grep -c "REBASE-NEEDED" *.md 2>/dev/null
echo "total_occurrences=$(grep -o "REBASE-NEEDED" *.md 2>/dev/null | wc -l)"
echo "=== JENKINS READ-ONLY ==="
RAW=$(sudo -n cat /root/ldap-credentials.txt 2>/dev/null || cat /root/ldap-credentials.txt 2>/dev/null || true)
TOKEN=$(printf '%s' "$RAW" | grep -oP 'builders_api_token:\s*\K\S+' | head -1)
[ -z "$TOKEN" ] && TOKEN=$(printf '%s' "$RAW" | sed -n 's/.*builders_api_token:[[:space:]]*//p' | head -1 | tr -d ' \r')
echo "token_len=${#TOKEN}"
BASE="http://100.88.154.1:8080"
[ -f ~/hub-japi.sh ] && grep -m1 -o "http[s]*://[^ \"']*" ~/hub-japi.sh | head -1
curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/lastBuild/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('jenkins_lastBuild_number',d.get('number')); print('jenkins_lastBuild_result',d.get('result')); print('jenkins_lastBuild_building',d.get('building'))"
curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/146/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('jenkins_146_number',d.get('number')); print('jenkins_146_result',d.get('result')); print('jenkins_146_building',d.get('building'))"
curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('jenkins_nextBuildNumber',d.get('nextBuildNumber')); print('jenkins_buildable',d.get('buildable'))"
curl -s -u "builders:$TOKEN" "$BASE/queue/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('jenkins_queue_items',len(d.get('items',[]))); [print(' queue_item',i.get('task',{}).get('name'),i.get('why')) for i in d.get('items',[])]"
echo "=== AWSBOX VIA HUB (READ-ONLY) ==="
timeout 90 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'bash -s' <<'AWS'
set +e
cd ~/fox-phext-launch/site || exit 1
echo "-- staging hashes --"
sha256sum nova-fox-full.html index.html
sha256sum assets/1728/nova-fox.phext assets/1728/nova-fox.phext.gz assets/1728/manifest.json assets/cover.jpg
echo "assets_1728_files=$(find assets/1728 -type f | wc -l)"
sha256sum ~/fox-phext-launch/install.sh
echo "-- staging NF_SHIP_EE --"
grep -o "NF_SHIP_EE:[0-9]*" index.html | sort | uniq -c
grep -o "NF_SHIP_EE:[0-9]*" nova-fox-full.html | sort | uniq -c
echo "-- slot variants --"
ls variants/
echo "variants_1405_files=$(find variants/1405 -type f 2>/dev/null | wc -l)"
echo "variants_1659_files=$(find variants/1659 -type f 2>/dev/null | wc -l)"
sha256sum variants/1405/index.html variants/1659/index.html variants/1405/nova-fox-full.html variants/1659/nova-fox-full.html 2>&1
echo "-- webroot --"
sha256sum /sites/web/fox.phext.io/index.html /sites/web/fox.phext.io/nova-fox-full.html 2>&1
grep -o "NF_SHIP_EE:[0-9]*" /sites/web/fox.phext.io/index.html 2>/dev/null | sort | uniq -c
grep -o "NF_SHIP_EE:[0-9]*" /sites/web/fox.phext.io/nova-fox-full.html 2>/dev/null | sort | uniq -c
AWS
echo "awsbox_ssh_exit=$?"
echo "=== VERIFY DONE ==="
