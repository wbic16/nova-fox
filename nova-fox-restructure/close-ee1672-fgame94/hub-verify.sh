#!/bin/bash
set +e
echo "=== HOST / DATE ==="
hostname; date -u; date; date +%s
echo "EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
pwd
STAMP=a55d61ded7c84684d0b7b9b61b50f88fdd43c9b4
LAND=305a03746832548448a74232aa25ab5dd927b4a9
EXPECTED_HEAD=e28448347aebe8a37f5e6b790ada04bc7ffe8dc4
echo "=== 1. GIT (nf-repo) ==="
git fetch origin 2>&1; echo "fetch_exit:$?"
echo "branch: $(git rev-parse --abbrev-ref HEAD)"
echo "HEAD: $(git rev-parse HEAD)"
echo "origin/exo: $(git rev-parse origin/exo)"
echo "expected_head: $EXPECTED_HEAD"
echo "origin_exo_equals_expected: $(test "$(git rev-parse origin/exo)" = "$EXPECTED_HEAD" && echo YES || echo NO)"
echo "ls-remote exo:"; git ls-remote origin refs/heads/exo
echo "origin/exo log -12:"; git log --oneline -12 origin/exo
echo "stamp_type: $(git cat-file -t $STAMP 2>&1)"
echo "land_type: $(git cat-file -t $LAND 2>&1)"
echo "stamp_subject: $(git log -1 --format=%s $STAMP 2>&1)"
echo "land_subject: $(git log -1 --format=%s $LAND 2>&1)"
echo "stamp_parent: $(git rev-parse ${STAMP}^ 2>&1)"
echo "is_stamp_ancestor: $(git merge-base --is-ancestor $STAMP origin/exo 2>/dev/null; echo $?)"
echo "is_land_ancestor: $(git merge-base --is-ancestor $LAND origin/exo 2>/dev/null; echo $?)"
echo "tracked_dirty_count: $(git status --porcelain | grep -v '^??' | wc -l)"
echo "status_porcelain:"; git status --porcelain | head -50
echo "=== 1b. nf-ship-ee1630 HEAD ==="
if [ -d ~/nf-ship-ee1630/.git ] || [ -f ~/nf-ship-ee1630/.git ]; then
  echo "nf-ship-ee1630 HEAD: $(git -C ~/nf-ship-ee1630 rev-parse HEAD 2>&1)"
  echo "nf-ship-ee1630 HEAD_equals_stamp: $(test "$(git -C ~/nf-ship-ee1630 rev-parse HEAD 2>/dev/null)" = "$STAMP" && echo YES || echo NO)"
else
  echo "nf-ship-ee1630: not a git dir / missing"; ls -ld ~/nf-ship-ee1630 2>&1
  # worktree check
  git worktree list 2>&1 | grep -i ship || true
fi
git worktree list 2>&1 | head -20
echo "=== 2. demo141 AT STAMP ==="
if git cat-file -t $STAMP >/dev/null 2>&1; then
  echo "STAMP_REACHABLE:YES"
  for p in index.html lite.html game3.js page3.html test3.mjs world.js; do
    safe=$(echo "$p" | tr '.' '_')
    git show ${STAMP}:builds/demo141/$p > /tmp/close1672_$safe 2>/tmp/close1672_err; echo "$p git_show_exit:$? bytes:$(wc -c < /tmp/close1672_$safe) err:$(cat /tmp/close1672_err)"
    sha256sum /tmp/close1672_$safe
    echo "$p NF_SHIP_EE:1630 count: $(grep -o 'NF_SHIP_EE:1630' /tmp/close1672_$safe 2>/dev/null | wc -l)"
    echo "$p NF any:"; grep -o 'NF_SHIP_EE:[0-9]*' /tmp/close1672_$safe 2>/dev/null | sort | uniq -c
    echo "$p F-GAME-94 count: $(grep -o 'F-GAME-94' /tmp/close1672_$safe 2>/dev/null | wc -l)"
  done
  echo "--- demo141 F94 markers ---"
  for f in game3_js page3_html test3_mjs world_js index_html; do
    echo "== $f =="
    grep -n 'F-GAME-94' /tmp/close1672_$f 2>/dev/null | head -120
    echo "$f HP-bar marker counts:"
    for pat in "syncHpBarSprite" "hpBarSprites" "bossbar" "monsterMaxHp" "spawnHp" "hpBar" "HpBar" "HP"; do echo "  '$pat': $(grep -o -F "$pat" /tmp/close1672_$f 2>/dev/null | wc -l)"; done
  done
  echo "--- HP marker lines (game3/world) ---"
  grep -n -E 'syncHpBarSprite|hpBarSprites|bossbar|monsterMaxHp|spawnHp' /tmp/close1672_game3_js /tmp/close1672_world_js /tmp/close1672_page3_html /tmp/close1672_test3_mjs 2>/dev/null | head -200
  python3 - <<'PY'
import re
text=open("/tmp/close1672_test3_mjs", errors="replace").read()
names=re.findall(r'check\(\s*["\']([^"\']+)', text)
f94=[n for n in names if "F-GAME-94" in n]
print("test3 F-GAME-94 check names count:", len(f94))
for n in f94: print("CHECKNAME:", n)
print("test3 total check( count:", text.count("check("))
print("arithmetic: 2205+13+18+17+26+0 =", 2205+13+18+17+26+0)
PY
else
  echo "STAMP_REACHABLE:NO"
fi
echo "=== 2b. CURRENT HEAD demo156 F94 PERSISTENCE ==="
for p in game3.js page3.html test3.mjs world.js index.html lite.html; do
  safe=$(echo "$p" | tr '.' '_')
  git show origin/exo:builds/demo156/$p > /tmp/close1672_cur_$safe 2>/tmp/close1672_cur_err; echo "$p exit:$? bytes:$(wc -c < /tmp/close1672_cur_$safe) err:$(cat /tmp/close1672_cur_err)"
  echo "$p F-GAME-94 count: $(grep -o 'F-GAME-94' /tmp/close1672_cur_$safe 2>/dev/null | wc -l)"
  echo "$p NF any:"; grep -o 'NF_SHIP_EE:[0-9]*' /tmp/close1672_cur_$safe 2>/dev/null | sort | uniq -c | head
  echo "$p HP markers: syncHpBarSprite=$(grep -o -F 'syncHpBarSprite' /tmp/close1672_cur_$safe 2>/dev/null | wc -l) hpBarSprites=$(grep -o -F 'hpBarSprites' /tmp/close1672_cur_$safe 2>/dev/null | wc -l) bossbar=$(grep -o -F 'bossbar' /tmp/close1672_cur_$safe 2>/dev/null | wc -l) monsterMaxHp=$(grep -o -F 'monsterMaxHp' /tmp/close1672_cur_$safe 2>/dev/null | wc -l) spawnHp=$(grep -o -F 'spawnHp' /tmp/close1672_cur_$safe 2>/dev/null | wc -l)"
done
for f in game3_js page3_html test3_mjs world_js index_html; do
  echo "== current $f F94 lines =="
  grep -n 'F-GAME-94' /tmp/close1672_cur_$f 2>/dev/null | head -120
done
python3 - <<'PY'
import re, os
path="/tmp/close1672_cur_test3_mjs"
if os.path.exists(path):
    text=open(path, errors="replace").read()
    names=re.findall(r'check\(\s*["\']([^"\']+)', text)
    f94=[n for n in names if "F-GAME-94" in n]
    print("cur F-GAME-94 check names count:", len(f94))
    for n in f94: print("CHECKNAME:", n)
    print("cur total check( count:", text.count("check("))
PY
echo "=== 3. REBASE-NEEDED ==="
total=0
for f in *.md; do c=$(grep -c 'REBASE-NEEDED' "$f" 2>/dev/null); echo "$f:$c"; total=$((total+c)); done
echo "REBASE_TOTAL:$total"
echo "=== 4a. JENKINS read-only ==="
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
    for label,path in [("job","job/nova-fox-e2e/api/json"),("lastBuild","job/nova-fox-e2e/lastBuild/api/json"),("queue","queue/api/json")]:
        try:
            d=get(path)
            if label=="job":
                print("job lastBuild:", d.get('lastBuild')); print("job lastCompletedBuild:", d.get('lastCompletedBuild')); print("job lastSuccessfulBuild:", d.get('lastSuccessfulBuild')); print("job nextBuildNumber:", d.get('nextBuildNumber')); print("job inQueue:", d.get('inQueue'))
            elif label=="queue":
                items=d.get('items',[]); print("queue items count:", len(items))
                for it in items: print("queue item:", it.get('task',{}).get('name'), it.get('why'))
            else:
                print(f"{label} number:", d.get('number')); print(f"{label} result:", d.get('result')); print(f"{label} building:", d.get('building'))
        except Exception as e:
            print(label, "ERROR", e)
PY
echo "=== 4b. AWSBOX via hub route (read-only) ==="
timeout 90 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'bash -s' <<'AWS'
set +e
hostname; date -u
echo "--- STAGING ---"
cd ~/fox-phext-launch/site || exit 1
sha256sum index.html nova-fox-full.html 2>&1
echo "staging index NF:"; grep -o 'NF_SHIP_EE:[0-9]*' index.html | sort | uniq -c
echo "staging full NF:"; grep -o 'NF_SHIP_EE:[0-9]*' nova-fox-full.html | sort | uniq -c
echo "assets/1665 count: $(find assets/1665 -type f 2>/dev/null | wc -l)"
sha256sum ~/fox-phext-launch/install.sh 2>&1
echo "--- WEBROOT ---"
cd /sites/web/fox.phext.io 2>/dev/null; echo "pwd: $(pwd)"
sha256sum index.html nova-fox-full.html 2>&1
echo "webroot index NF:"; grep -o 'NF_SHIP_EE:[0-9]*' index.html | sort | uniq -c
echo "webroot full NF:"; grep -o 'NF_SHIP_EE:[0-9]*' nova-fox-full.html 2>/dev/null | sort | uniq -c
echo "webroot variants exists:"; ls -d variants 2>&1
echo "webroot assets dirs tail:"; ls assets/ 2>&1 | tail -20
AWS
echo "awsbox_ssh_exit:$?"
