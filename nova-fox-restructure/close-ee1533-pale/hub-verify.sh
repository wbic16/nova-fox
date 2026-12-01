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
echo "HEAD log -5:"; git log --oneline -5
echo "porcelain:"; git status --porcelain | head -20
echo "tracked_dirty_count: $(git status --porcelain | grep -v '^??' | wc -l)"
echo "porcelain_total: $(git status --porcelain | wc -l)"
echo "=== 3. REBASE-NEEDED ==="
total=0
for f in *.md; do c=$(grep -c 'REBASE-NEEDED' "$f" 2>/dev/null || echo 0); echo "$f:$c"; total=$((total+c)); done
echo "REBASE-NEEDED total top-level md: $total"
ls *.md
echo "=== 2. demo99 ==="
ls -l builds/demo99/index.html builds/demo99/lite.html
echo "index sha256:"; sha256sum builds/demo99/index.html
echo "index bytes:"; stat -c%s builds/demo99/index.html
echo "NF_SHIP_EE:1532 count index:"; grep -o 'NF_SHIP_EE:1532' builds/demo99/index.html | wc -l
echo "NF_SHIP_EE any index:"; grep -o 'NF_SHIP_EE:[0-9]*' builds/demo99/index.html | sort | uniq -c
echo "valued NF count index:"; grep -o 'NF_SHIP_EE:[0-9]*' builds/demo99/index.html | wc -l
echo "lite sha256:"; sha256sum builds/demo99/lite.html
echo "lite bytes:"; stat -c%s builds/demo99/lite.html
echo "NF_SHIP_EE:1532 count lite:"; grep -o 'NF_SHIP_EE:1532' builds/demo99/lite.html | wc -l
echo "NF_SHIP_EE any lite:"; grep -o 'NF_SHIP_EE:[0-9]*' builds/demo99/lite.html | sort | uniq -c
echo "=== 6. JENKINS ==="
TOKEN=$(sudo -n cat /root/ldap-credentials.txt 2>/dev/null | grep -o 'builders_api_token:[^ ]*' | cut -d: -f2- | tr -d ' \r')
if [ -z "$TOKEN" ]; then TOKEN=$(grep -o 'builders_api_token:.*' ~/hub-japi.sh 2>/dev/null | head -1); echo "fallback token source hub-japi"; fi
# hub-japi.sh contains TOKEN= line pattern used previously - try extracting via sudo python without printing
python3 - <<'PY'
import subprocess, json, urllib.request, base64, re
tok=None
try:
    out=subprocess.check_output(['sudo','-n','cat','/root/ldap-credentials.txt'], text=True)
    m=re.search(r'builders_api_token:\s*(\S+)', out)
    if m: tok=m.group(1).strip()
except Exception as e:
    print("token_read_error:", e)
print("token_loaded:", bool(tok))
if tok:
    import urllib.request
    auth=base64.b64encode(f"builders:{tok}".encode()).decode()
    for path in ["job/nova-fox-e2e/api/json", "job/nova-fox-e2e/lastBuild/api/json"]:
        req=urllib.request.Request(f"http://100.88.154.1:8080/{path}", headers={"Authorization": f"Basic {auth}"})
        try:
            data=json.load(urllib.request.urlopen(req, timeout=20))
            if 'lastBuild' in path and 'api/json'==path.split('/')[-1] and 'lastBuild/api' not in path:
                print("job lastBuild:", data.get('lastBuild'))
                print("job lastCompletedBuild:", data.get('lastCompletedBuild'))
                print("job nextBuildNumber:", data.get('nextBuildNumber'))
            else:
                print(path, "number:", data.get('number'), "result:", data.get('result'), "building:", data.get('building'), "timestamp:", data.get('timestamp'))
        except Exception as e:
            print(path, "ERROR", e)
PY
echo "=== AWSBOX via hub route ==="
timeout 90 ssh -o BatchMode=yes -o ConnectTimeout=15 -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'bash -s' <<'AWS'
set +e
hostname; date -u; pwd; whoami
echo "--- STAGING ~/fox-phext-launch/site/ ---"
cd ~/fox-phext-launch/site || exit 1
ls -l index.html nova-fox-full.html
sha256sum index.html nova-fox-full.html
echo "index bytes: $(stat -c%s index.html) full bytes: $(stat -c%s nova-fox-full.html)"
echo "index NF1532: $(grep -o NF_SHIP_EE:1532 index.html | wc -l) any:"; grep -o 'NF_SHIP_EE:[0-9]*' index.html | sort | uniq -c
echo "full NF1532: $(grep -o NF_SHIP_EE:1532 nova-fox-full.html | wc -l) any:"; grep -o 'NF_SHIP_EE:[0-9]*' nova-fox-full.html | sort | uniq -c
echo "assets/1532 exists:"; ls -d assets/1532 2>&1
echo "assets/1532 top count: $(ls assets/1532 2>/dev/null | wc -l) file count: $(find assets/1532 -type f 2>/dev/null | wc -l)"
sha256sum assets/1532/nova-fox.phext assets/1532/nova-fox.phext.gz assets/1532/manifest.json assets/cover.jpg 2>&1
ls assets/ | tail -10
echo "--- WEBROOT /sites/web/fox.phext.io ---"
cd /sites/web/fox.phext.io || exit 1
ls -l index.html nova-fox-full.html
sha256sum index.html nova-fox-full.html
echo "index bytes: $(stat -c%s index.html) full bytes: $(stat -c%s nova-fox-full.html)"
echo "index NF any:"; grep -o 'NF_SHIP_EE:[0-9]*' index.html | sort | uniq -c
echo "full NF any:"; grep -o 'NF_SHIP_EE:[0-9]*' nova-fox-full.html | sort | uniq -c
echo "assets/1532 in webroot:"; ls -d assets/1532 2>&1
echo "assets dirs:"; ls assets/
AWS
echo "awsbox_ssh_exit:$?"
