#!/bin/bash
set +e
echo "=== EE / TIME ==="
NOW=$(date +%s); echo "now_unix=$NOW"
EE=$(( (NOW - 1795327200) / 420 + 1 )); echo "EE=$EE"
echo "date_cst=$(TZ=America/Chicago date -Is)"
echo "date_local=$(date -Is)"
STAMP=24dca1131a9d5bd3e2c20f4f1baca209def8ec7a
LAND=482861d2995d2115c9d1b1755922049b24b0e065
PREV=e3e9c39227dff607d647d8ead59eddb3ef031f08
echo "expected_stamp=$STAMP"
echo "expected_land=$LAND"
echo "expected_prev=$PREV"
echo "=== GIT / EXO ==="
cd ~/nf-repo || exit 1
git fetch origin 2>&1 | tail -3
ORIGIN_EXO=$(git rev-parse origin/exo); echo "origin_exo=$ORIGIN_EXO"
LSR=$(git ls-remote origin exo | awk '{print $1}'); echo "lsremote_exo=$LSR"
echo "stamp_parent=$(git rev-parse $STAMP^ 2>&1)"
echo "land_parent=$(git rev-parse $LAND^ 2>&1)"
git merge-base --is-ancestor $LAND origin/exo; echo "land_is_ancestor_exit=$?"
git merge-base --is-ancestor $STAMP origin/exo; echo "stamp_is_ancestor_exit=$?"
git merge-base --is-ancestor $PREV origin/exo; echo "prev_is_ancestor_exit=$?"
echo "tracked_dirty_count=$(git status --porcelain --untracked-files=no | wc -l)"
git status --porcelain --untracked-files=no
echo "demo180_in_nfrepo=$([ -d ~/nf-repo/builds/demo180 ] && echo PRESENT || echo absent)"
echo "=== REBASE-NEEDED ==="
cd ~/nf-repo; ls *.md 2>/dev/null
grep -c "REBASE-NEEDED" *.md 2>/dev/null
echo "total_rebase_needed_occurrences=$(grep -o "REBASE-NEEDED" *.md 2>/dev/null | wc -l)"
echo "=== DEMO180 AT STAMP (git show) ==="
for f in index.html lite.html game3.js test3.mjs world.js; do printf "%s " "$f"; git show $STAMP:builds/demo180/$f 2>&1 | sha256sum; done
echo "--- NF_SHIP_EE in demo180 at stamp ---"
for f in index.html lite.html game3.js; do echo "-- $f --"; git show $STAMP:builds/demo180/$f 2>/dev/null | grep -o "NF_SHIP_EE:[0-9]*" | sort | uniq -c; echo "count_1809=$(git show $STAMP:builds/demo180/$f 2>/dev/null | grep -o 'NF_SHIP_EE:1809' | wc -l)"; echo "distinct:"; git show $STAMP:builds/demo180/$f 2>/dev/null | grep -o "NF_SHIP_EE:[0-9]*" | sort -u; done
echo "--- smallone pins in test3.mjs at stamp ---"
echo "method: git show STAMP:builds/demo180/test3.mjs | grep -o 'smallone:' | wc -l"
echo "smallone_colon_total=$(git show $STAMP:builds/demo180/test3.mjs | grep -o 'smallone:' | wc -l)"
echo "smallone_literal_total=$(git show $STAMP:builds/demo180/test3.mjs | grep -oi 'smallone' | wc -l)"
git show $STAMP:builds/demo180/test3.mjs | grep -n "smallone:"
echo "--- SMALLONE constants in world.js at stamp ---"
echo "SMALLONE_total=$(git show $STAMP:builds/demo180/world.js 2>/dev/null | grep -o 'SMALLONE' | wc -l)"
git show $STAMP:builds/demo180/world.js 2>/dev/null | grep -n "SMALLONE" | head -60
echo "smallone_lower_world=$(git show $STAMP:builds/demo180/world.js 2>/dev/null | grep -o 'smallone' | wc -l)"
git show $STAMP:builds/demo180/world.js 2>/dev/null | grep -n "smallone" | head -60
echo "=== JENKINS READ-ONLY ==="
TOKEN=$(python3 -c "
import re,subprocess
raw=''
for cmd in [['sudo','-n','cat','/root/ldap-credentials.txt'],['cat','/root/ldap-credentials.txt']]:
    try:
        r=subprocess.run(cmd,capture_output=True,text=True,timeout=10)
        if r.stdout: raw=r.stdout; break
    except Exception: pass
m=re.search(r'builders_api_token:\s*(\S+)', raw)
print(m.group(1) if m else '')
")
echo "token_len=${#TOKEN}"
BASE="http://100.88.154.1:8080"
curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/lastBuild/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('lastBuild',d.get('number'),d.get('result'),d.get('building'))" 2>&1
curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/160/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('build160',d.get('number'),d.get('result'),d.get('building'))" 2>&1
curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('nextBuildNumber',d.get('nextBuildNumber'))" 2>&1
curl -s -u "builders:$TOKEN" "$BASE/queue/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('queue_items',len(d.get('items',[]))); [print('queue_item',i.get('id'),(i.get('task') or {}).get('name')) for i in d.get('items',[])]" 2>&1
echo "=== AWSBOX VIA HUB READ-ONLY ==="
timeout 90 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'bash -s' <<'AWS'
set +e
cd ~/fox-phext-launch/site || exit 1
echo "-- staging --"
sha256sum nova-fox-full.html index.html
sha256sum assets/1809/nova-fox.phext assets/1809/nova-fox.phext.gz assets/1809/manifest.json assets/cover.jpg 2>&1
echo "assets_1809_files=$(find assets/1809 -type f | wc -l)"
sha256sum ~/fox-phext-launch/install.sh
echo "slot_index_NF:"; grep -o "NF_SHIP_EE:[0-9]*" index.html | sort | uniq -c
echo "slot_full_NF:"; grep -o "NF_SHIP_EE:[0-9]*" nova-fox-full.html | sort | uniq -c
grep -m1 "<title>" index.html; grep -m1 "<title>" nova-fox-full.html
echo "variants_list=$(ls variants/ | tr '\n' ' ')"
echo "variants_1405_files=$(find variants/1405 -type f 2>/dev/null | wc -l)"
echo "variants_1659_files=$(find variants/1659 -type f 2>/dev/null | wc -l)"
sha256sum variants/1405/index.html variants/1659/index.html variants/1405/nova-fox-full.html variants/1659/nova-fox-full.html 2>&1
echo "-- webroot --"
sha256sum /sites/web/fox.phext.io/index.html /sites/web/fox.phext.io/nova-fox-full.html 2>&1
echo "webroot_index_NF:"; grep -o "NF_SHIP_EE:[0-9]*" /sites/web/fox.phext.io/index.html 2>/dev/null | sort | uniq -c
echo "webroot_full_NF:"; grep -o "NF_SHIP_EE:[0-9]*" /sites/web/fox.phext.io/nova-fox-full.html 2>/dev/null | sort | uniq -c
grep -m1 "<title>" /sites/web/fox.phext.io/index.html 2>/dev/null; grep -m1 "<title>" /sites/web/fox.phext.io/nova-fox-full.html 2>/dev/null
AWS
echo "awsbox_ssh_exit=$?"
echo "=== DONE ==="
