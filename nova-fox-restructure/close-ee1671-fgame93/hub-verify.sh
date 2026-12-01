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
echo "=== 1b. OTHER nf CLONES / WORKTREES ==="
ls -d ~/nf-* ~/*/nf-repo 2>/dev/null; ls -la ~/ | grep -i nf
for d in ~/nf-import ~/nf-repo-old ~/nf-archive ~/nova-fox ~/nf-*; do
  [ -d "$d/.git" ] || [ -f "$d/.git" ] || continue
  echo "--- clone $d ---"
  echo "stamp_type_in_clone: $(git -C "$d" cat-file -t $STAMP 2>&1)"
  echo "land_type_in_clone: $(git -C "$d" cat-file -t $LAND 2>&1)"
  echo "head: $(git -C "$d" rev-parse HEAD 2>&1)"
done
git worktree list 2>&1
echo "=== 2. demo141 AT STAMP IF REACHABLE ==="
if git cat-file -t $STAMP >/dev/null 2>&1; then
  echo "STAMP_REACHABLE:YES"
  for p in index.html lite.html game3.js page3.html test3.mjs; do
    safe=$(echo "$p" | tr '.' '_')
    git show ${STAMP}:builds/demo141/$p > /tmp/close1671_$safe 2>/tmp/close1671_err; echo "$p git_show_exit:$? bytes:$(wc -c < /tmp/close1671_$safe) err:$(cat /tmp/close1671_err)"
    sha256sum /tmp/close1671_$safe
    echo "$p NF_SHIP_EE:1630 count: $(grep -o 'NF_SHIP_EE:1630' /tmp/close1671_$safe 2>/dev/null | wc -l)"
    echo "$p NF any:"; grep -o 'NF_SHIP_EE:[0-9]*' /tmp/close1671_$safe 2>/dev/null | sort | uniq -c
    echo "$p F-GAME-93 count: $(grep -o 'F-GAME-93' /tmp/close1671_$safe 2>/dev/null | wc -l)"
  done
  echo "--- demo141 F93 markers ---"
  for f in game3_js page3_html test3_mjs; do
    echo "== $f =="
    grep -n 'F-GAME-93' /tmp/close1671_$f 2>/dev/null | head -100
    echo "$f aggro counts:"
    for pat in "aggro" "Aggro" "F1" "diagnostic" "Diagnostic" "distance" "aggroRange" "aggro_range"; do echo "  '$pat': $(grep -o -F "$pat" /tmp/close1671_$f 2>/dev/null | wc -l)"; done
    grep -n -i 'aggro' /tmp/close1671_$f 2>/dev/null | head -120
  done
  python3 - <<'PY'
import re
text=open("/tmp/close1671_test3_mjs", errors="replace").read()
names=re.findall(r'check\(\s*["\']([^"\']+)', text)
f93=[n for n in names if "F-GAME-93" in n]
print("test3 F-GAME-93 check names count:", len(f93))
for n in f93: print("CHECKNAME:", n)
print("test3 total check( count:", text.count("check("))
print("arithmetic: 2205+13+18+17+26 =", 2205+13+18+17+26)
PY
else
  echo "STAMP_REACHABLE:NO"
fi
echo "=== 2b. CURRENT HEAD demo156 F93 PERSISTENCE ==="
for p in game3.js page3.html test3.mjs index.html lite.html; do
  safe=$(echo "$p" | tr '.' '_')
  git show origin/exo:builds/demo156/$p > /tmp/close1671_cur_$safe 2>/tmp/close1671_cur_err; echo "$p exit:$? bytes:$(wc -c < /tmp/close1671_cur_$safe) err:$(cat /tmp/close1671_cur_err)"
  echo "$p F-GAME-93 count: $(grep -o 'F-GAME-93' /tmp/close1671_cur_$safe 2>/dev/null | wc -l)"
  echo "$p NF any:"; grep -o 'NF_SHIP_EE:[0-9]*' /tmp/close1671_cur_$safe 2>/dev/null | sort | uniq -c | head
done
for f in game3_js page3_html test3_mjs; do
  echo "== current $f F93 lines =="
  grep -n 'F-GAME-93' /tmp/close1671_cur_$f 2>/dev/null | head -100
  grep -n -i 'aggro' /tmp/close1671_cur_$f 2>/dev/null | head -80
done
python3 - <<'PY'
import re, os
for label,path in [("cur","/tmp/close1671_cur_test3_mjs")]:
    if os.path.exists(path):
        text=open(path, errors="replace").read()
        names=re.findall(r'check\(\s*["\']([^"\']+)', text)
        f93=[n for n in names if "F-GAME-93" in n]
        print(label, "F-GAME-93 check names count:", len(f93))
        for n in f93: print("CHECKNAME:", n)
        print(label, "total check( count:", text.count("check("))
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
