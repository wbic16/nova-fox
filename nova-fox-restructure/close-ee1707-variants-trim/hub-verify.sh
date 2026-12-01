#!/bin/bash
set +e
echo "=== EE ==="
NOW=$(date +%s); echo "now_unix=$NOW"
EE=$(( (NOW - 1795327200) / 420 + 1 )); echo "EE=$EE"
echo "date=$(date -Is)"
LAND=bb565bcfd74e44b56abc8a5209ae3beca3f9be65
STAMP=9df44ecd720a8c34889b5d2a40f099b89de9aa13
EXPECTED_LAND_PARENT=db9dbb07873d583ca00f0e2902de683d29b43ae6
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
# ancestry relative to current origin/exo
git merge-base --is-ancestor $LAND origin/exo; echo "land_is_ancestor_of_origin_exo=$?"
git merge-base --is-ancestor $STAMP origin/exo; echo "stamp_is_ancestor_of_origin_exo=$?"
git merge-base --is-ancestor $STAMP $LAND; echo "stamp_is_ancestor_of_land_rc=$? (1 expected, stamp is descendant)"
echo "=== DEMO162 AT STAMP HASHES ==="
for f in index.html lite.html game3.js; do
  printf "%s " "$f"; git show $STAMP:builds/demo162/$f 2>&1 | sha256sum
done
echo "--- NF_SHIP_EE counts at stamp ---"
for f in index.html lite.html game3.js page3.html; do
  echo "-- $f --"
  git show $STAMP:builds/demo162/$f 2>/dev/null | grep -o "NF_SHIP_EE:[0-9]*" | sort | uniq -c
  echo "all_values:"; git show $STAMP:builds/demo162/$f 2>/dev/null | grep -o "NF_SHIP_EE:[0-9]*" | sort -u
done
echo "--- any other NF_SHIP_EE in demo162 tree at stamp ---"
git grep -h -o "NF_SHIP_EE:[0-9]*" $STAMP -- builds/demo162 2>/dev/null | sort | uniq -c
echo "=== VARIANTS MARKERS AT STAMP ==="
echo "-- variants-registry.json --"
git show $STAMP:builds/demo162/variants-registry.json
echo "-- regen LISTED_EES --"
git show $STAMP:builds/demo162/regen-variants.py | grep -n "LISTED_EES"
echo "=== REGEN VERIFY-ONLY ON /tmp EXTRACT ==="
rm -rf /tmp/close-ee1707-extract; mkdir -p /tmp/close-ee1707-extract
git archive $STAMP builds/demo162 | tar -x -C /tmp/close-ee1707-extract
ls /tmp/close-ee1707-extract/builds/demo162/regen-variants.py
(cd /tmp/close-ee1707-extract/builds/demo162 && python3 regen-variants.py --verify-only) 2>&1; echo "regen_exit=$?"
echo "=== REBASE-NEEDED in ~/nf-repo top-level *.md ==="
cd ~/nf-repo
ls *.md 2>/dev/null
echo "per_file_counts:"
grep -c "REBASE-NEEDED" *.md 2>/dev/null
echo "total_occurrences=$(grep -o "REBASE-NEEDED" *.md 2>/dev/null | wc -l)"
echo "total_lines=$(grep -h "REBASE-NEEDED" *.md 2>/dev/null | wc -l)"
echo "=== JENKINS READ-ONLY ==="
RAW=$(sudo -n cat /root/ldap-credentials.txt 2>/dev/null || cat /root/ldap-credentials.txt 2>/dev/null || true)
TOKEN=$(printf '%s' "$RAW" | grep -oP 'builders_api_token:\s*\K\S+' | head -1)
[ -z "$TOKEN" ] && TOKEN=$(printf '%s' "$RAW" | sed -n 's/.*builders_api_token:[[:space:]]*//p' | head -1 | tr -d ' \r')
echo "token_len=${#TOKEN}"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/lastBuild/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('jenkins_lastBuild_number',d.get('number')); print('jenkins_lastBuild_result',d.get('result')); print('jenkins_lastBuild_building',d.get('building'))"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('jenkins_nextBuildNumber',d.get('nextBuildNumber')); print('jenkins_buildable',d.get('buildable'))"
echo "=== AWSBOX VIA HUB (READ-ONLY) ==="
timeout 90 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'bash -s' <<'AWS'
set +e
cd ~/fox-phext-launch/site || exit 1
echo "-- staging hashes --"
sha256sum nova-fox-full.html index.html
sha256sum assets/1705/nova-fox.phext assets/1705/nova-fox.phext.gz assets/1705/manifest.json assets/cover.jpg
echo "assets_1705_files=$(find assets/1705 -type f | wc -l)"
sha256sum ~/fox-phext-launch/install.sh
echo "-- staging NF_SHIP_EE --"
grep -o "NF_SHIP_EE:[0-9]*" index.html | sort | uniq -c
grep -o "NF_SHIP_EE:[0-9]*" nova-fox-full.html | sort | uniq -c
echo "-- slot variants --"
ls variants/
echo "variants_1405_files=$(find variants/1405 -type f 2>/dev/null | wc -l)"
echo "variants_1659_files=$(find variants/1659 -type f 2>/dev/null | wc -l)"
sha256sum variants/1405/index.html variants/1659/index.html 2>&1
echo "-- webroot --"
sha256sum /sites/web/fox.phext.io/index.html /sites/web/fox.phext.io/nova-fox-full.html 2>&1
grep -o "NF_SHIP_EE:[0-9]*" /sites/web/fox.phext.io/index.html 2>/dev/null | sort | uniq -c
AWS
echo "awsbox_ssh_exit=$?"
echo "=== VERIFY DONE ==="
