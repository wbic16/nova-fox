#!/bin/bash
set +e
echo "=== HOST / DATE ==="
hostname; date -u; date; date +%s
echo "EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
pwd
STAMP=23ff4babad9d328b436ce1285331a20bd5a185da
LAND=60b1f6009eeece1ee4ff7decd652a23c5d4a56bf
echo "=== 1. GIT (nf-repo) ==="
git fetch origin 2>&1; echo "fetch_exit:$?"
echo "branch: $(git rev-parse --abbrev-ref HEAD)"
echo "HEAD: $(git rev-parse HEAD)"
echo "origin/exo: $(git rev-parse origin/exo)"
echo "ls-remote exo:"; git ls-remote origin refs/heads/exo
echo "HEAD log -8:"; git log --oneline -8 origin/exo
echo "origin/exo subject: $(git log -1 --format=%s origin/exo)"
echo "stamp_exists: $(git cat-file -t $STAMP 2>&1)"
echo "stamp_parent: $(git rev-parse ${STAMP}^ 2>&1)"
echo "stamp_subject: $(git log -1 --format=%s $STAMP 2>&1)"
echo "land_subject: $(git log -1 --format=%s $LAND 2>&1)"
echo "is_stamp_ancestor_of_origin_exo: $(git merge-base --is-ancestor $STAMP origin/exo 2>/dev/null; echo $?)"
echo "commits_origin_exo_after_stamp: $(git rev-list --count ${STAMP}..origin/exo 2>&1)"
echo "commits_after_stamp_list:"; git log --oneline ${STAMP}..origin/exo 2>&1 | head -20
echo "tracked_dirty_count: $(git status --porcelain | grep -v '^??' | wc -l)"
echo "=== 2. REBASE-NEEDED top-level *.md in ~/nf-repo ==="
total=0
for f in *.md; do c=$(grep -c 'REBASE-NEEDED' "$f" 2>/dev/null); echo "$f:$c"; total=$((total+c)); done
echo "REBASE_TOTAL:$total"
echo "=== 3. demo153 AT STAMP COMMIT (via git show) ==="
for p in index.html lite.html game3.js; do
  echo "--- $p at stamp ---"
  git show ${STAMP}:builds/demo153/$p 2>/dev/null | sha256sum
  echo "$p bytes via git show: $(git show ${STAMP}:builds/demo153/$p 2>/dev/null | wc -c)"
  echo "$p NF_SHIP_EE:1654 count: $(git show ${STAMP}:builds/demo153/$p 2>/dev/null | grep -o 'NF_SHIP_EE:1654' | wc -l)"
  echo "$p NF any:"; git show ${STAMP}:builds/demo153/$p 2>/dev/null | grep -o 'NF_SHIP_EE:[0-9]*' | sort | uniq -c
done
echo "=== 3b. demo153 ON DISK ==="
for d in ~/nf-ship-ee1654/builds/demo153 ~/nf-consumer-ee1651/builds/demo153 ~/nf-repo/builds/demo153; do
  echo "--- dir $d exists: $(test -d $d && echo YES || echo NO) ---"
  if [ -d "$d" ]; then
    sha256sum "$d/index.html" "$d/lite.html" 2>&1
    echo "index NF1654: $(grep -o 'NF_SHIP_EE:1654' "$d/index.html" 2>/dev/null | wc -l)"
    echo "game3 NF1654: $(grep -o 'NF_SHIP_EE:1654' "$d/game3.js" 2>/dev/null | wc -l)"
  fi
done
echo "worktrees:"; git worktree list 2>&1 | head -40
echo "=== 4. DANCE MARKERS AT STAMP COMMIT ==="
rm -rf /tmp/close1655; mkdir -p /tmp/close1655
for f in index.html lite.html game3.js test3.mjs page3.html; do
  git show ${STAMP}:builds/demo153/$f > /tmp/close1655/$f 2>/dev/null; echo "$f bytes: $(wc -c < /tmp/close1655/$f)"
done
for f in index.html game3.js test3.mjs; do
  for pat in DANCE_MS tryDance mpDance Numpad0; do
    echo "$f $pat: $(grep -o -F "$pat" /tmp/close1655/$f 2>/dev/null | wc -l)"
  done
  echo "$f BIND.dance: $(grep -o -F 'BIND.dance' /tmp/close1655/$f 2>/dev/null | wc -l)"
  echo "$f dance_lower: $(grep -o -i 'dance' /tmp/close1655/$f 2>/dev/null | wc -l)"
done
echo "game3 DANCE_MS lines:"; grep -n 'DANCE_MS' /tmp/close1655/game3.js | head
echo "game3 tryDance lines:"; grep -n 'tryDance' /tmp/close1655/game3.js | head -20
echo "game3 BIND.dance lines:"; grep -n 'BIND.dance' /tmp/close1655/game3.js | head
echo "game3 Numpad0 lines:"; grep -n 'Numpad0' /tmp/close1655/game3.js | head
echo "game3 mpDance lines:"; grep -n 'mpDance' /tmp/close1655/game3.js | head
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
    try:
        job=get("job/nova-fox-e2e/api/json")
        print("job lastBuild:", job.get('lastBuild'))
        print("job lastCompletedBuild:", job.get('lastCompletedBuild'))
        print("job lastSuccessfulBuild:", job.get('lastSuccessfulBuild'))
        print("job nextBuildNumber:", job.get('nextBuildNumber'))
        print("job inQueue:", job.get('inQueue'))
    except Exception as e:
        print("job api ERROR", e)
    try:
        lb=get("job/nova-fox-e2e/lastBuild/api/json")
        print("lastBuild number:", lb.get('number'))
        print("lastBuild result:", lb.get('result'))
        print("lastBuild building:", lb.get('building'))
        print("lastBuild timestamp:", lb.get('timestamp'))
    except Exception as e:
        print("lastBuild ERROR", e)
    try:
        b=get("job/nova-fox-e2e/132/api/json")
        print("build132 number:", b.get('number'))
        print("build132 result:", b.get('result'))
        print("build132 building:", b.get('building'))
    except Exception as e:
        print("build132 ERROR", e)
    try:
        q=get("queue/api/json")
        items=q.get('items',[])
        print("queue items count:", len(items))
        for it in items:
            print("queue item:", it.get('task',{}).get('name'), it.get('why'))
    except Exception as e:
        print("queue ERROR", e)
PY
echo "=== 6. AWSBOX via hub route ==="
timeout 90 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'bash -s' <<'AWS'
set +e
hostname; date -u; whoami; pwd
echo "--- STAGING ~/fox-phext-launch/site/ ---"
cd ~/fox-phext-launch/site || exit 1
ls -l index.html nova-fox-full.html 2>&1
sha256sum index.html nova-fox-full.html 2>&1
echo "staging index NF any:"; grep -o 'NF_SHIP_EE:[0-9]*' index.html | sort | uniq -c
echo "staging full NF any:"; grep -o 'NF_SHIP_EE:[0-9]*' nova-fox-full.html | sort | uniq -c
echo "staging assets/1654 exists:"; ls -d assets/1654 2>&1
echo "staging assets/1654 file count: $(find assets/1654 -type f 2>/dev/null | wc -l)"
echo "staging assets/1648 exists:"; ls -d assets/1648 2>&1
echo "staging assets top:"; ls assets/ 2>&1 | tail -20
sha256sum assets/1654/nova-fox.phext assets/1654/nova-fox.phext.gz assets/1654/manifest.json cover.jpg 2>&1
echo "staging index fullUrl:"; grep -o '"fullUrl": "[^"]*"' index.html | head
echo "--- WEBROOT ---"
cd /sites/web/fox.phext.io 2>/dev/null; echo "webroot pwd: $(pwd)"
if [ -f index.html ]; then
  ls -l index.html nova-fox-full.html 2>&1
  sha256sum index.html nova-fox-full.html 2>&1
  echo "webroot index NF any:"; grep -o 'NF_SHIP_EE:[0-9]*' index.html | sort | uniq -c
  echo "webroot full NF any:"; grep -o 'NF_SHIP_EE:[0-9]*' nova-fox-full.html 2>/dev/null | sort | uniq -c
  echo "webroot assets dirs:"; ls assets/ 2>&1 | tail -20
  echo "webroot assets/1654 exists:"; ls -d assets/1654 2>&1
  echo "webroot assets/1648 exists:"; ls -d assets/1648 2>&1
fi
echo "install.sh sha:"; sha256sum ~/fox-phext-launch/install.sh 2>&1
AWS
echo "awsbox_ssh_exit:$?"
