#!/bin/bash
set +e
echo "=== HOST / DATE ==="
hostname; date -u; date; date +%s
echo "EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
pwd
STAMP=e28448347aebe8a37f5e6b790ada04bc7ffe8dc4
LAND=901b02958dda57432e23972d9733f49768bd71f1
echo "=== 1. GIT (nf-repo) ==="
git fetch origin 2>&1; echo "fetch_exit:$?"
echo "branch: $(git rev-parse --abbrev-ref HEAD)"
echo "HEAD: $(git rev-parse HEAD)"
echo "origin/exo: $(git rev-parse origin/exo)"
echo "ls-remote exo:"; git ls-remote origin refs/heads/exo
echo "origin/exo log -8:"; git log --oneline -8 origin/exo
echo "stamp_exists: $(git cat-file -t $STAMP 2>&1)"
echo "stamp_parent: $(git rev-parse ${STAMP}^ 2>&1)"
echo "stamp_subject: $(git log -1 --format=%s $STAMP 2>&1)"
echo "land_subject: $(git log -1 --format=%s $LAND 2>&1)"
echo "is_stamp_ancestor_of_origin_exo: $(git merge-base --is-ancestor $STAMP origin/exo 2>/dev/null; echo $?)"
echo "commits_origin_exo_after_stamp: $(git rev-list --count ${STAMP}..origin/exo 2>&1)"
echo "commits_after_stamp_list:"; git log --oneline ${STAMP}..origin/exo 2>&1 | head -20
echo "tracked_dirty_count: $(git status --porcelain | grep -v '^??' | wc -l)"
echo "worktrees:"; git worktree list 2>&1 | head -60
echo "=== 2. REBASE-NEEDED top-level *.md in ~/nf-repo ==="
total=0
for f in *.md; do c=$(grep -c 'REBASE-NEEDED' "$f" 2>/dev/null); echo "$f:$c"; total=$((total+c)); done
echo "REBASE_TOTAL:$total"
echo "=== 3. demo156 AT STAMP COMMIT (via git show) ==="
for p in index.html lite.html game3.js page3.html telemetry.js build3.py test3.mjs; do
  echo "--- $p at stamp ---"
  git show ${STAMP}:builds/demo156/$p > /tmp/close1667_$(basename $p) 2>/tmp/close1667_err; echo "git_show_exit:$? bytes:$(wc -c < /tmp/close1667_$(basename $p)) err:$(cat /tmp/close1667_err)"
  sha256sum /tmp/close1667_$(basename $p) 2>&1
  echo "$p NF_SHIP_EE:1665 count: $(grep -o 'NF_SHIP_EE:1665' /tmp/close1667_$(basename $p) 2>/dev/null | wc -l)"
  echo "$p NF any:"; grep -o 'NF_SHIP_EE:[0-9]*' /tmp/close1667_$(basename $p) 2>/dev/null | sort | uniq -c
done
echo "=== 3b. demo156 ON DISK (candidate dirs) ==="
for d in ~/nf-ship-ee1665/builds/demo156 ~/nf-consumer-ee1661/builds/demo156 ~/nf-repo/builds/demo156; do
  echo "--- dir $d exists: $(test -d $d && echo YES || echo NO) ---"
  if [ -d "$d" ]; then
    sha256sum "$d/index.html" "$d/lite.html" 2>&1
    echo "index NF1665: $(grep -o 'NF_SHIP_EE:1665' "$d/index.html" 2>/dev/null | wc -l)"
    echo "lite NF1665: $(grep -o 'NF_SHIP_EE:1665' "$d/lite.html" 2>/dev/null | wc -l)"
    ls -l "$d/telemetry.js" 2>&1
  fi
done
echo "=== 4. FEATURE MARKERS AT STAMP COMMIT ==="
# files already extracted to /tmp/close1667_*
echo "--- telemetry.js ---"
wc -l /tmp/close1667_telemetry.js; wc -c /tmp/close1667_telemetry.js; sha256sum /tmp/close1667_telemetry.js
for pat in telemetry NF_TELEM_CLASS NF_TELEM "/api/v2/telemetry" "telemetry" "session" "death" "perf"; do echo "telemetry.js '$pat': $(grep -o -F "$pat" /tmp/close1667_telemetry.js 2>/dev/null | wc -l)"; done
grep -n "telemetry" /tmp/close1667_telemetry.js | head -40
echo "--- telemetry in other files at stamp ---"
for f in index.html lite.html game3.js build3.py test3.mjs page3.html; do echo "$f telemetry_lower: $(grep -o -i 'telemetry' /tmp/close1667_$f 2>/dev/null | wc -l)  telemetry.js_ref: $(grep -o -F 'telemetry.js' /tmp/close1667_$f 2>/dev/null | wc -l)"; done
grep -n "telemetry" /tmp/close1667_build3.py | head -20
grep -n "telemetry" /tmp/close1667_test3.mjs | head -40
echo "--- F-GAME-119 page3.html markers ---"
for pat in "@media (max-width: 680px)" "pointer: coarse" "body.touch" "94vw" "88dvh" "86dvh" "position: sticky" "#topleft" "#topcenter" "#topright" "#realm-big" "44px" "96px" "284px" "12vh" "20vh"; do echo "page3 '$pat': $(grep -o -F "$pat" /tmp/close1667_page3.html 2>/dev/null | wc -l)"; done
grep -n "pointer: coarse\|body.touch\|94vw\|88dvh\|86dvh\|sticky" /tmp/close1667_page3.html | head -60
echo "--- game3.js identity check vs demo154 base 2bbf88d for F119 MR claim ---"
git show 2bbf88d1423f593cc36a27bcb2af17cf9e0e43e2:builds/demo154/game3.js > /tmp/close1667_game3_demo154 2>/dev/null; echo "demo154 game3 bytes:$(wc -c < /tmp/close1667_game3_demo154) sha:$(sha256sum /tmp/close1667_game3_demo154)"
# Note demo156 game3 at stamp vs demo154: telemetry MR said game3 byte-identical to demo148 base except stamp; F119 said identical to demo154. Stamp changes NF_SHIP_EE/title, so expect small diff.
diff /tmp/close1667_game3_demo154 /tmp/close1667_game3.js | head -40; echo "game3_diff_lines_vs_demo154: $(diff /tmp/close1667_game3_demo154 /tmp/close1667_game3.js | wc -l)"
echo "page3 diff vs demo154 stat:"; git show 2bbf88d1423f593cc36a27bcb2af17cf9e0e43e2:builds/demo154/page3.html > /tmp/close1667_page3_demo154 2>/dev/null; diff /tmp/close1667_page3_demo154 /tmp/close1667_page3.html | wc -l; diff /tmp/close1667_page3_demo154 /tmp/close1667_page3.html | head -80
echo "=== 5. JENKINS read-only GET ==="
python3 - <<'PY'
import subprocess, json, urllib.request, base64, re
tok=None
try:
    out=subprocess.check_output(['sudo','-n','cat','/root/ldap-credentials.txt'], text=True)
    m=re.search(r'builders_api_token:\s*(\S+)', out)
    if m: tok=m.group(1).strip()
except Exception as e:
    print("token_read_error:", e)
print("token_loaded:", bool(tok), "len:", len(tok) if tok else 0)
if tok:
    auth=base64.b64encode(f"builders:{tok}".encode()).decode()
    def get(path):
        req=urllib.request.Request(f"http://100.88.154.1:8080/{path}", headers={"Authorization": f"Basic {auth}"})
        return json.load(urllib.request.urlopen(req, timeout=20))
    for label,path in [("job","job/nova-fox-e2e/api/json"),("lastBuild","job/nova-fox-e2e/lastBuild/api/json"),("build134","job/nova-fox-e2e/134/api/json"),("queue","queue/api/json")]:
        try:
            d=get(path)
            if label=="job":
                print("job lastBuild:", d.get('lastBuild')); print("job lastCompletedBuild:", d.get('lastCompletedBuild')); print("job lastSuccessfulBuild:", d.get('lastSuccessfulBuild')); print("job nextBuildNumber:", d.get('nextBuildNumber')); print("job inQueue:", d.get('inQueue'))
            elif label=="queue":
                items=d.get('items',[]); print("queue items count:", len(items))
                for it in items: print("queue item:", it.get('task',{}).get('name'), it.get('why'))
            else:
                print(f"{label} number:", d.get('number')); print(f"{label} result:", d.get('result')); print(f"{label} building:", d.get('building')); print(f"{label} timestamp:", d.get('timestamp'))
        except Exception as e:
            print(label, "ERROR", e)
PY
echo "=== 6. AWSBOX via hub route (read-only) ==="
timeout 90 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'bash -s' <<'AWS'
set +e
hostname; date -u; whoami; pwd
echo "--- STAGING ~/fox-phext-launch/site/ ---"
cd ~/fox-phext-launch/site || exit 1
ls -l index.html nova-fox-full.html 2>&1
sha256sum index.html nova-fox-full.html 2>&1
echo "staging index NF any:"; grep -o 'NF_SHIP_EE:[0-9]*' index.html | sort | uniq -c
echo "staging full NF any:"; grep -o 'NF_SHIP_EE:[0-9]*' nova-fox-full.html | sort | uniq -c
echo "staging assets/1665 exists:"; ls -d assets/1665 2>&1
echo "staging assets/1665 file count: $(find assets/1665 -type f 2>/dev/null | wc -l)"
echo "staging assets top:"; ls assets/ 2>&1 | tail -20
sha256sum assets/1665/nova-fox.phext assets/1665/nova-fox.phext.gz assets/1665/manifest.json assets/cover.jpg cover.jpg 2>&1
ls -l assets/1665/nova-fox.phext assets/1665/nova-fox.phext.gz assets/1665/manifest.json 2>&1
echo "staging variants exists:"; ls -d variants 2>&1; echo "variants dirs:"; ls variants/ 2>&1
echo "staging index fullUrl:"; grep -o '"fullUrl": "[^"]*"' index.html | head
echo "install.sh sha:"; sha256sum ~/fox-phext-launch/install.sh 2>&1
echo "--- WEBROOT ---"
cd /sites/web/fox.phext.io 2>/dev/null; echo "webroot pwd: $(pwd)"
if [ -f index.html ]; then
  ls -l index.html nova-fox-full.html 2>&1
  sha256sum index.html nova-fox-full.html 2>&1
  echo "webroot index NF any:"; grep -o 'NF_SHIP_EE:[0-9]*' index.html | sort | uniq -c
  echo "webroot full NF any:"; grep -o 'NF_SHIP_EE:[0-9]*' nova-fox-full.html 2>/dev/null | sort | uniq -c
  echo "webroot assets dirs:"; ls assets/ 2>&1 | tail -20
  echo "webroot assets/1665 exists:"; ls -d assets/1665 2>&1; echo "webroot assets/1665 count: $(find assets/1665 -type f 2>/dev/null | wc -l)"
  echo "webroot assets/1654 exists:"; ls -d assets/1654 2>&1
  echo "webroot variants exists:"; ls -d variants 2>&1; echo "webroot variants dirs:"; ls variants/ 2>&1 | head -20
  sha256sum assets/1665/nova-fox.phext assets/1665/manifest.json 2>&1
fi
AWS
echo "awsbox_ssh_exit:$?"
