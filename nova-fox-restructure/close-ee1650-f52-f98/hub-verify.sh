#!/bin/bash
set +e
echo "=== HOST / DATE ==="
hostname; date -u; date; date +%s
echo "EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
pwd
echo "=== 1. GIT (nf-repo) ==="
git fetch origin 2>&1; echo "fetch_exit:$?"
echo "branch: $(git rev-parse --abbrev-ref HEAD)"
echo "HEAD: $(git rev-parse HEAD)"
echo "origin/exo: $(git rev-parse origin/exo)"
echo "ls-remote exo:"; git ls-remote origin refs/heads/exo
echo "HEAD log -8:"; git log --oneline -8
echo "HEAD subject: $(git log -1 --format=%s)"
echo "origin/exo subject: $(git log -1 --format=%s origin/exo)"
echo "origin/exo HEAD~1 equivalent check:"
echo "stamp_commit_exists: $(git cat-file -t 50a198764a5ce7dd7d912435d7532966b8c742ec 2>&1)"
echo "stamp_parent: $(git rev-parse 50a198764a5ce7dd7d912435d7532966b8c742ec^ 2>&1)"
echo "stamp_subject: $(git log -1 --format=%s 50a198764a5ce7dd7d912435d7532966b8c742ec 2>&1)"
echo "land_subject: $(git log -1 --format=%s faadba3b082fc412a86d0933e02c489469676654 2>&1)"
echo "is_stamp_ancestor_of_origin_exo: $(git merge-base --is-ancestor 50a198764a5ce7dd7d912435d7532966b8c742ec origin/exo 2>/dev/null; echo $?)"
echo "commits_origin_exo_after_stamp: $(git rev-list --count 50a198764a5ce7dd7d912435d7532966b8c742ec..origin/exo 2>&1)"
echo "porcelain_head40:"; git status --porcelain | head -40
echo "tracked_dirty_count: $(git status --porcelain | grep -v '^??' | wc -l)"
echo "=== 2. REBASE-NEEDED top-level *.md in ~/nf-repo ==="
total=0
for f in *.md; do c=$(grep -c 'REBASE-NEEDED' "$f" 2>/dev/null); echo "$f:$c"; total=$((total+c)); done
echo "REBASE_TOTAL:$total"
echo "=== 3. demo148 AT STAMP COMMIT 50a1987 (via git show, HEAD-independent) ==="
for p in index.html lite.html; do
  echo "--- $p at stamp ---"
  git show 50a198764a5ce7dd7d912435d7532966b8c742ec:builds/demo148/$p 2>/dev/null | sha256sum
  echo "$p NF_SHIP_EE:1648 count at stamp: $(git show 50a198764a5ce7dd7d912435d7532966b8c742ec:builds/demo148/$p 2>/dev/null | grep -o 'NF_SHIP_EE:1648' | wc -l)"
  echo "$p NF any at stamp:"; git show 50a198764a5ce7dd7d912435d7532966b8c742ec:builds/demo148/$p 2>/dev/null | grep -o 'NF_SHIP_EE:[0-9]*' | sort | uniq -c
done
echo "=== 3b. demo148 ON DISK (ship worktree if present, nf-repo if present) ==="
for d in ~/nf-ship-ee1648/builds/demo148 ~/nf-consumer-ee1645/builds/demo148 ~/nf-repo/builds/demo148; do
  echo "--- dir $d exists: $(test -d $d && echo YES || echo NO) ---"
  if [ -d "$d" ]; then
    sha256sum "$d/index.html" "$d/lite.html" 2>&1
    echo "index NF1648: $(grep -o 'NF_SHIP_EE:1648' "$d/index.html" 2>/dev/null | wc -l)"
    echo "lite NF1648: $(grep -o 'NF_SHIP_EE:1648' "$d/lite.html" 2>/dev/null | wc -l)"
  fi
done
echo "worktrees:"; git worktree list 2>&1 | head -40
echo "=== 4. FEATURE MARKERS AT STAMP COMMIT ==="
# Extract stamp tree files to temp for grepping (read-only, /tmp)
rm -rf /tmp/close1650; mkdir -p /tmp/close1650
for f in index.html game3.js world.js test3.mjs cdp_test3.mjs page3.html; do
  git show 50a198764a5ce7dd7d912435d7532966b8c742ec:builds/demo148/$f > /tmp/close1650/$f 2>/dev/null; echo "$f bytes: $(wc -c < /tmp/close1650/$f)"
done
for f in index.html game3.js world.js test3.mjs page3.html; do
  for pat in portal-arrival yawFacing F-GAME-52 licenseKey authprompt F-GAME-98; do
    echo "$f $pat: $(grep -o -F "$pat" /tmp/close1650/$f 2>/dev/null | wc -l)"
  done
done
echo "cdp_test3.mjs doorSnap: $(grep -o -F doorSnap /tmp/close1650/cdp_test3.mjs | wc -l)"
echo "cdp_test3.mjs doorSnap lines:"; grep -n doorSnap /tmp/close1650/cdp_test3.mjs | head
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
        b=get("job/nova-fox-e2e/131/api/json")
        print("build131 number:", b.get('number'))
        print("build131 result:", b.get('result'))
        print("build131 building:", b.get('building'))
    except Exception as e:
        print("build131 ERROR", e)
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
echo "staging assets/1648 exists:"; ls -d assets/1648 2>&1
echo "staging assets/1648 file count: $(find assets/1648 -type f 2>/dev/null | wc -l)"
echo "staging assets top:"; ls assets/ 2>&1 | tail -20
sha256sum assets/1648/nova-fox.phext assets/1648/nova-fox.phext.gz assets/1648/manifest.json cover.jpg assets/cover.jpg 2>&1
ls -l cover.jpg 2>&1; find . -maxdepth 2 -name 'cover*' 2>/dev/null
echo "--- WEBROOT ---"
for wr in /sites/web/fox.phext.io ~/fox-phext-launch/webroot; do echo "try $wr: $(ls -d $wr 2>&1)"; done
cd /sites/web/fox.phext.io 2>/dev/null || cd ~/fox-phext-launch/site/..
if [ -f index.html ]; then
  pwd; ls -l index.html nova-fox-full.html 2>&1
  sha256sum index.html nova-fox-full.html 2>&1
  echo "webroot index NF any:"; grep -o 'NF_SHIP_EE:[0-9]*' index.html | sort | uniq -c
  echo "webroot full NF any:"; grep -o 'NF_SHIP_EE:[0-9]*' nova-fox-full.html 2>/dev/null | sort | uniq -c
  echo "webroot assets dirs:"; ls assets/ 2>&1 | tail -20
  echo "webroot assets/1648 exists:"; ls -d assets/1648 2>&1
  echo "webroot assets/1630 exists:"; ls -d assets/1630 2>&1
fi
AWS
echo "awsbox_ssh_exit:$?"
