#!/bin/bash
set +e
echo "=== EE / TIME ==="
NOW=$(date +%s); echo "now_unix=$NOW"
EE=$(( (NOW - 1795327200) / 420 + 1 )); echo "EE=$EE"
echo "date_cst=$(TZ=America/Chicago date -Is)"
echo "date_local=$(date -Is)"
STAMP=e3e9c39227dff607d647d8ead59eddb3ef031f08
LAND=46bb6f6a6407481b70801bd783d0fd24a5797ab9
PREV=4d88d85d16e22a22ae87b9dd7cbbe72f46ff7f6c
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
echo "demo178_in_nfrepo=$([ -d ~/nf-repo/builds/demo178 ] && echo PRESENT || echo absent)"
echo "=== REBASE-NEEDED ==="
cd ~/nf-repo; ls *.md 2>/dev/null
grep -c "REBASE-NEEDED" *.md 2>/dev/null
echo "total_rebase_needed_occurrences=$(grep -o "REBASE-NEEDED" *.md 2>/dev/null | wc -l)"
echo "=== DEMO178 AT STAMP (git show) ==="
for f in index.html lite.html game3.js test3.mjs world.js; do printf "%s " "$f"; git show $STAMP:builds/demo178/$f 2>&1 | sha256sum; done
echo "--- NF_SHIP_EE in demo178 at stamp ---"
for f in index.html lite.html game3.js; do echo "-- $f --"; git show $STAMP:builds/demo178/$f 2>/dev/null | grep -o "NF_SHIP_EE:[0-9]*" | sort | uniq -c; echo "count_1792=$(git show $STAMP:builds/demo178/$f 2>/dev/null | grep -o 'NF_SHIP_EE:1792' | wc -l)"; echo "distinct:"; git show $STAMP:builds/demo178/$f 2>/dev/null | grep -o "NF_SHIP_EE:[0-9]*" | sort -u; done
echo "--- bouncer pins in test3.mjs at stamp ---"
echo "method: git show STAMP:builds/demo178/test3.mjs | grep -o 'bouncer:' | wc -l"
echo "bouncer_colon_total=$(git show $STAMP:builds/demo178/test3.mjs | grep -o 'bouncer:' | wc -l)"
echo "bouncer_literal_total=$(git show $STAMP:builds/demo178/test3.mjs | grep -oi 'bouncer' | wc -l)"
git show $STAMP:builds/demo178/test3.mjs | grep -n "bouncer:"
echo "--- BOUNCER constants in world.js at stamp ---"
echo "BOUNCER_total=$(git show $STAMP:builds/demo178/world.js 2>/dev/null | grep -o 'BOUNCER' | wc -l)"
git show $STAMP:builds/demo178/world.js 2>/dev/null | grep -n "BOUNCER" | head -60
echo "bouncer_lower_world=$(git show $STAMP:builds/demo178/world.js 2>/dev/null | grep -o 'bouncer' | wc -l)"
git show $STAMP:builds/demo178/world.js 2>/dev/null | grep -n "bouncer" | head -60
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
curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/157/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('build157',d.get('number'),d.get('result'),d.get('building'))" 2>&1
curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('nextBuildNumber',d.get('nextBuildNumber'))" 2>&1
curl -s -u "builders:$TOKEN" "$BASE/queue/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('queue_items',len(d.get('items',[])))" 2>&1
echo "=== AWSBOX VIA HUB READ-ONLY ==="
timeout 90 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'bash -s' <<'AWS'
set +e
cd ~/fox-phext-launch/site || exit 1
echo "-- staging --"
sha256sum nova-fox-full.html index.html
sha256sum assets/1792/nova-fox.phext assets/1792/nova-fox.phext.gz assets/1792/manifest.json assets/cover.jpg 2>&1
echo "assets_1792_files=$(find assets/1792 -type f | wc -l)"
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
