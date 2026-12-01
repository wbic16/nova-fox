#!/bin/bash
set +e
echo "=== HOST / DATE ==="
hostname; date -u; date
echo "EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
pwd
echo "=== 1. GIT ==="
git fetch origin 2>&1; echo "fetch_exit:$?"
echo "branch: $(git rev-parse --abbrev-ref HEAD)"
echo "HEAD: $(git rev-parse HEAD)"
echo "origin/exo: $(git rev-parse origin/exo)"
echo "ls-remote exo:"; git ls-remote origin refs/heads/exo
echo "HEAD log -6:"; git log --oneline -6
echo "HEAD subject: $(git log -1 --format=%s)"
echo "porcelain:"; git status --porcelain | head -40
echo "tracked_dirty_count: $(git status --porcelain | grep -v '^??' | wc -l)"
echo "porcelain_total: $(git status --porcelain | wc -l)"
echo "=== 6b. PENDING-MR PRODUCER BRANCHES ls-remote (read-only) ==="
git ls-remote origin refs/heads/ee1589-whistler refs/heads/ee1590-exosand-xs2
echo "=== 2. REBASE-NEEDED ==="
total=0
for f in *.md; do c=$(grep -c 'REBASE-NEEDED' "$f" 2>/dev/null); echo "$f:$c"; total=$((total+c)); done
echo "REBASE_TOTAL:$total"
ls *.md
echo "=== 3. builds/demo124 ==="
ls -l builds/demo124/index.html builds/demo124/lite.html
echo "index sha256:"; sha256sum builds/demo124/index.html
echo "index NF_SHIP_EE:1598 count:"; grep -o 'NF_SHIP_EE:1598' builds/demo124/index.html | wc -l
echo "index NF any:"; grep -o 'NF_SHIP_EE:[0-9]*' builds/demo124/index.html | sort | uniq -c
echo "lite sha256:"; sha256sum builds/demo124/lite.html
echo "lite NF any:"; grep -o 'NF_SHIP_EE:[0-9]*' builds/demo124/lite.html | sort | uniq -c
echo "--- FEATURE MARKERS in demo124/index.html (grep -o counts) ---"
for pat in mesaRises mesa scoreFloaterText scoreFloaterPrev scoreline questline isSandBearingAt thermalWarmthAt newThermalField warmTintFor thermalTick; do
  echo "index $pat: $(grep -o "$pat" builds/demo124/index.html | wc -l)"
done
echo "--- FEATURE MARKERS in demo124 sources (grep -o counts) ---"
for pat in mesaRises mesa; do echo "world.js $pat: $(grep -o "$pat" builds/demo124/world.js | wc -l)"; done
for pat in scoreFloaterText scoreFloaterPrev; do echo "game3.js $pat: $(grep -o "$pat" builds/demo124/game3.js | wc -l)"; done
for pat in isSandBearingAt thermalWarmthAt newThermalField warmTintFor; do echo "world.js $pat: $(grep -o "$pat" builds/demo124/world.js | wc -l)"; done
echo "page3.html scoreline opt-class check:"; grep -o 'id="scoreline"[^>]*' builds/demo124/page3.html | head -3; grep -o 'id="questline"[^>]*' builds/demo124/page3.html | head -3
echo "=== 5. JENKINS read-only ==="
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
        print("job name:", job.get('name'))
        print("job lastBuild:", job.get('lastBuild'))
        print("job lastCompletedBuild:", job.get('lastCompletedBuild'))
        print("job lastSuccessfulBuild:", job.get('lastSuccessfulBuild'))
        print("job nextBuildNumber:", job.get('nextBuildNumber'))
    except Exception as e:
        print("job api ERROR", e)
    try:
        lb=get("job/nova-fox-e2e/lastBuild/api/json")
        print("lastBuild number:", lb.get('number'))
        print("lastBuild result:", lb.get('result'))
        print("lastBuild building:", lb.get('building'))
        print("lastBuild timestamp:", lb.get('timestamp'))
        print("lastBuild url:", lb.get('url'))
    except Exception as e:
        print("lastBuild ERROR", e)
    try:
        b122=get("job/nova-fox-e2e/122/api/json")
        print("build122 number:", b122.get('number'))
        print("build122 result:", b122.get('result'))
        print("build122 building:", b122.get('building'))
    except Exception as e:
        print("build122 ERROR", e)
PY
echo "=== 4+5b. AWSBOX via hub route ==="
timeout 90 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'bash -s' <<'AWS'
set +e
hostname; date -u; whoami; pwd
echo "--- STAGING ~/fox-phext-launch/site/ ---"
cd ~/fox-phext-launch/site || exit 1
ls -l index.html nova-fox-full.html 2>&1
sha256sum index.html nova-fox-full.html 2>&1
echo "index NF any:"; grep -o 'NF_SHIP_EE:[0-9]*' index.html | sort | uniq -c
echo "full NF any:"; grep -o 'NF_SHIP_EE:[0-9]*' nova-fox-full.html | sort | uniq -c
echo "assets/1598 exists:"; ls -d assets/1598 2>&1
echo "assets/1598 file count: $(find assets/1598 -type f 2>/dev/null | wc -l)"
echo "assets top:"; ls assets/ | tail -20
sha256sum assets/1598/nova-fox.phext assets/1598/nova-fox.phext.gz assets/1598/manifest.json assets/cover.jpg 2>&1
echo "--- WEBROOT /sites/web/fox.phext.io ---"
cd /sites/web/fox.phext.io || exit 1
ls -l index.html nova-fox-full.html 2>&1
sha256sum index.html nova-fox-full.html 2>&1
echo "webroot index NF any:"; grep -o 'NF_SHIP_EE:[0-9]*' index.html | sort | uniq -c
echo "webroot full NF any:"; grep -o 'NF_SHIP_EE:[0-9]*' nova-fox-full.html | sort | uniq -c
echo "webroot assets/1598 exists:"; ls -d assets/1598 2>&1
echo "webroot assets/1598 file count: $(find assets/1598 -type f 2>/dev/null | wc -l)"
echo "webroot assets dirs:"; ls assets/
AWS
echo "awsbox_ssh_exit:$?"
