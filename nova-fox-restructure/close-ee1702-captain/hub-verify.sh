#!/bin/bash
set +e
echo "=== HOST / DATE ==="
hostname; date -u; date; date +%s
echo "EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
pwd
STAMP=db9dbb07873d583ca00f0e2902de683d29b43ae6
BUILD=f2c3285284351088af06b7a8952410ea4abfa7bd
LAND=dfe186c
echo "=== 1. GIT (nf-repo) ==="
git fetch origin 2>&1; echo "fetch_exit:$?"
echo "branch: $(git rev-parse --abbrev-ref HEAD)"
echo "HEAD: $(git rev-parse HEAD)"
echo "origin/exo: $(git rev-parse origin/exo)"
echo "expected_stamp: $STAMP"
echo "origin_exo_equals_stamp: $(test "$(git rev-parse origin/exo)" = "$STAMP" && echo YES || echo NO)"
echo "ls-remote exo:"; git ls-remote origin refs/heads/exo
echo "origin/exo log -12:"; git log --oneline -12 origin/exo
for c in $STAMP $BUILD; do echo "commit $c type: $(git cat-file -t $c 2>&1) subject: $(git log -1 --format=%s $c 2>&1)"; done
echo "land_resolved: $(git rev-parse $LAND 2>&1)"
LAND_FULL=$(git rev-parse $LAND 2>/dev/null)
echo "stamp_parent: $(git rev-parse ${STAMP}^ 2>&1)"
echo "stamp_parent_equals_build: $(test "$(git rev-parse ${STAMP}^ 2>/dev/null)" = "$BUILD" && echo YES || echo NO)"
echo "build_parent: $(git rev-parse ${BUILD}^ 2>&1)"
echo "is_land_ancestor_of_stamp_exit: $(git merge-base --is-ancestor $LAND $STAMP 2>/dev/null; echo $?)"
echo "is_land_ancestor_of_build_exit: $(git merge-base --is-ancestor $LAND $BUILD 2>/dev/null; echo $?)"
echo "is_build_ancestor_of_stamp_exit: $(git merge-base --is-ancestor $BUILD $STAMP 2>/dev/null; echo $?)"
echo "commits_origin_exo_after_stamp: $(git rev-list --count ${STAMP}..origin/exo 2>&1)"
echo "commits_after_stamp_list:"; git log --oneline ${STAMP}..origin/exo 2>&1 | head -30
echo "exo_moved_past_stamp: $(test "$(git rev-list --count ${STAMP}..origin/exo 2>/dev/null)" = "0" && echo NO || echo YES)"
echo "variants_trim_branch:"; git ls-remote origin refs/heads/ee1697-variants-trim; git rev-parse origin/ee1697-variants-trim 2>&1 | head -1
echo "tracked_dirty_count: $(git status --porcelain | grep -v '^??' | wc -l)"
echo "=== 2. demo160 AT STAMP COMMIT (via git show) ==="
for p in index.html lite.html game3.js; do
  safe=$(echo "$p" | tr '.' '_')
  echo "--- $p at stamp ---"
  git show ${STAMP}:builds/demo160/$p > /tmp/close1702_$safe 2>/tmp/close1702_err; echo "git_show_exit:$? bytes:$(wc -c < /tmp/close1702_$safe) err:$(cat /tmp/close1702_err)"
  sha256sum /tmp/close1702_$safe 2>&1
  echo "$p NF_SHIP_EE:1702 count: $(grep -o 'NF_SHIP_EE:1702' /tmp/close1702_$safe 2>/dev/null | wc -l)"
  echo "$p NF any:"; grep -o 'NF_SHIP_EE:[0-9]*' /tmp/close1702_$safe 2>/dev/null | sort | uniq -c
done
echo "expected index sha: 9ffa25c304dd3dc2ce72d0f945dee846ba8259d0e56ee1d669a0e97a72be759a"
echo "expected lite sha: a2817f055d1196172fdffacda63ea5c62f95d67597dfcbe6c8d3c5633f04a45f"
echo "=== 3. CAPTAIN MARKERS in demo160 game3.js at stamp ==="
for m in CAPTAIN_LIMP_PEG_FACTOR captainNoteHz CAPTAIN_STILL_MS CAPTAIN_HEAD_LAG_MS Captain captain CAPTAIN; do echo "$m count: $(grep -o "$m" /tmp/close1702_game3_js 2>/dev/null | wc -l)"; done
echo "--- specific values ---"
grep -o 'CAPTAIN_LIMP_PEG_FACTOR[^,;]*' /tmp/close1702_game3_js | head -5
grep -o 'CAPTAIN_STILL_MS[^,;]*' /tmp/close1702_game3_js | head -5
grep -o 'CAPTAIN_HEAD_LAG_MS[^,;]*' /tmp/close1702_game3_js | head -5
grep -n 'captainNoteHz' /tmp/close1702_game3_js | head -5
grep -n 'CAPTAIN_LIMP_PEG_FACTOR' /tmp/close1702_game3_js | head -5
echo "=== 4. REBASE-NEEDED top-level *.md in ~/nf-repo ==="
total=0
for f in *.md; do c=$(grep -c 'REBASE-NEEDED' "$f" 2>/dev/null); echo "$f:$c"; total=$((total+c)); done
echo "REBASE_TOTAL:$total"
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
    for label,path in [("job","job/nova-fox-e2e/api/json"),("lastBuild","job/nova-fox-e2e/lastBuild/api/json"),("build141","job/nova-fox-e2e/141/api/json")]:
        try:
            d=get(path)
            if label=="job":
                print("job lastBuild:", d.get('lastBuild')); print("job lastCompletedBuild:", d.get('lastCompletedBuild')); print("job lastSuccessfulBuild:", d.get('lastSuccessfulBuild')); print("job nextBuildNumber:", d.get('nextBuildNumber')); print("job inQueue:", d.get('inQueue'))
            else:
                print(f"{label} number:", d.get('number')); print(f"{label} result:", d.get('result')); print(f"{label} building:", d.get('building')); print(f"{label} timestamp:", d.get('timestamp')); print(f"{label} duration:", d.get('duration'))
        except Exception as e:
            print(label, "ERROR", e)
PY
echo "=== 6. AWSBOX via hub route (read-only) ==="
timeout 90 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'bash -s' <<'AWS'
set +e
hostname; date -u; whoami; pwd
echo "--- STAGING ~/fox-phext-launch/site/ ---"
cd ~/fox-phext-launch/site || exit 1
ls -l index.html nova-fox-full.html cover.jpg 2>&1
sha256sum index.html nova-fox-full.html cover.jpg 2>&1
echo "staging index NF any:"; grep -o 'NF_SHIP_EE:[0-9]*' index.html | sort | uniq -c
echo "staging full NF any:"; grep -o 'NF_SHIP_EE:[0-9]*' nova-fox-full.html | sort | uniq -c
echo "staging assets top:"; ls assets/ 2>&1 | tail -20
echo "assets/1702 file count: $(find assets/1702 -type f 2>/dev/null | wc -l)"
sha256sum assets/1702/nova-fox.phext assets/1702/nova-fox.phext.gz assets/1702/manifest.json assets/1702/cover.jpg cover.jpg 2>&1
ls -l assets/1702/ 2>&1 | head -20
echo "staging variants exists:"; ls -d variants 2>&1; echo "variants pins count: $(ls -1 variants/ 2>/dev/null | wc -l)"; ls variants/ 2>&1
echo "install.sh sha:"; sha256sum ~/fox-phext-launch/install.sh 2>&1
echo "--- WEBROOT ---"
for d in /sites/web/fox.phext.io ~/fox-phext-launch/webroot; do if [ -d "$d" ]; then echo "candidate webroot: $d"; ls "$d" | head; fi; done
cd /sites/web/fox.phext.io 2>/dev/null; echo "webroot pwd: $(pwd)"
if [ -f index.html ]; then
  ls -l index.html nova-fox-full.html 2>&1
  sha256sum index.html nova-fox-full.html 2>&1
  echo "webroot index NF any:"; grep -o 'NF_SHIP_EE:[0-9]*' index.html | sort | uniq -c
  echo "webroot full NF any:"; grep -o 'NF_SHIP_EE:[0-9]*' nova-fox-full.html 2>/dev/null | sort | uniq -c
  echo "webroot assets dirs:"; ls assets/ 2>&1 | tail -20
fi
AWS
echo "awsbox_ssh_exit:$?"
