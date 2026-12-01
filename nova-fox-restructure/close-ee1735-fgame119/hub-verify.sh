#!/bin/bash
set +e
echo "=== EE ==="
NOW=$(date +%s); echo "now_unix=$NOW"
EE=$(( (NOW - 1795327200) / 420 + 1 )); echo "EE=$EE"
echo "date=$(date -Is)"
STAMP=5c3baaac84bbd869dff27b20bd44b2e0b9c69062
LAND=79595d3eeedff12a4a49084f72737f9bff3ab9cc
echo "=== GIT / EXO ==="
cd ~/nf-repo || exit 1
git fetch origin 2>&1 | tail -3
echo "origin_exo=$(git rev-parse origin/exo)"
echo "lsremote_exo=$(git ls-remote origin exo | awk '{print $1}')"
echo "stamp_parent=$(git rev-parse $STAMP^ 2>&1)"
echo "land_parent=$(git rev-parse $LAND^ 2>&1)"
git merge-base --is-ancestor $LAND origin/exo; echo "land_is_ancestor=$?"
git merge-base --is-ancestor $STAMP origin/exo; echo "stamp_is_ancestor=$?"
echo "tracked_dirty_count=$(git status --porcelain --untracked-files=no | wc -l)"
git status --porcelain --untracked-files=no
echo "=== DEMO168 AT STAMP ==="
for f in index.html lite.html game3.js test3.mjs; do printf "%s " "$f"; git show $STAMP:builds/demo168/$f 2>&1 | sha256sum; done
echo "--- NF_SHIP_EE ---"
for f in index.html lite.html game3.js; do echo "-- $f --"; git show $STAMP:builds/demo168/$f 2>/dev/null | grep -o "NF_SHIP_EE:[0-9]*" | sort | uniq -c; echo "count_1734=$(git show $STAMP:builds/demo168/$f 2>/dev/null | grep -o 'NF_SHIP_EE:1734' | wc -l)"; echo "distinct:"; git show $STAMP:builds/demo168/$f 2>/dev/null | grep -o "NF_SHIP_EE:[0-9]*" | sort -u; done
echo "fgame119_colon_count_test3=$(git show $STAMP:builds/demo168/test3.mjs | grep -o 'F-GAME-119:' | wc -l)"
echo "fgame119_any_count_test3=$(git show $STAMP:builds/demo168/test3.mjs | grep -o 'F-GAME-119' | wc -l)"
git show $STAMP:builds/demo168/test3.mjs | grep -n "F-GAME-119" | head -40
echo "verify_grid_present:"; git ls-tree --name-only $STAMP builds/demo168/ | grep -E "verify-grid-119|test3" ; git cat-file -e $STAMP:builds/demo168/verify-grid-119.mjs 2>&1; echo "verify_grid_exists_exit=$?"
printf "verify_grid_sha "; git show $STAMP:builds/demo168/verify-grid-119.mjs 2>/dev/null | sha256sum
echo "=== REBASE-NEEDED ==="
cd ~/nf-repo; ls *.md 2>/dev/null; grep -c "REBASE-NEEDED" *.md 2>/dev/null; echo "total_occurrences=$(grep -o "REBASE-NEEDED" *.md 2>/dev/null | wc -l)"
echo "=== JENKINS READ-ONLY ==="
RAW=$(sudo -n cat /root/ldap-credentials.txt 2>/dev/null || cat /root/ldap-credentials.txt 2>/dev/null || true)
TOKEN=$(printf '%s' "$RAW" | grep -oP 'builders_api_token:\s*\K\S+' | head -1)
[ -z "$TOKEN" ] && TOKEN=$(printf '%s' "$RAW" | sed -n 's/.*builders_api_token:[[:space:]]*//p' | head -1 | tr -d ' \r')
echo "token_len=${#TOKEN}"
BASE="http://100.88.154.1:8080"
[ -f ~/hub-japi.sh ] && grep -m1 -o "http[s]*://[^ \"']*" ~/hub-japi.sh | head -1
curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/lastBuild/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('lastBuild',d.get('number'),d.get('result'),d.get('building'))"
curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/147/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('build147',d.get('number'),d.get('result'),d.get('building'))"
curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('nextBuildNumber',d.get('nextBuildNumber'))"
curl -s -u "builders:$TOKEN" "$BASE/queue/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('queue_items',len(d.get('items',[])))"
echo "=== AWSBOX VIA HUB READ-ONLY ==="
timeout 90 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'bash -s' <<'AWS'
set +e
cd ~/fox-phext-launch/site || exit 1
sha256sum nova-fox-full.html index.html
sha256sum assets/1734/nova-fox.phext assets/1734/nova-fox.phext.gz assets/1734/manifest.json assets/cover.jpg 2>&1
echo "assets_1734_files=$(find assets/1734 -type f | wc -l)"
sha256sum ~/fox-phext-launch/install.sh
grep -o "NF_SHIP_EE:[0-9]*" index.html | sort | uniq -c
grep -o "NF_SHIP_EE:[0-9]*" nova-fox-full.html | sort | uniq -c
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
echo "=== DONE ==="
