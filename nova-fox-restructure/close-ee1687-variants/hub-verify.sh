#!/bin/bash
set +e
echo "=== HOST / DATE ==="
hostname; date -u; date; date +%s
echo "EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
pwd
STAMP=7a64ec35f50cedcd3a82d8d19df133babc748cfa
LAND=31d359a78e34a50f335fe5fb54fbfa3b42904d11
BUILD=143fcdf1defe2452e7abdce1a3af076f5780a6e4
echo "=== 1. GIT (nf-repo) ==="
git fetch origin 2>&1; echo "fetch_exit:$?"
echo "branch: $(git rev-parse --abbrev-ref HEAD)"
echo "HEAD: $(git rev-parse HEAD)"
echo "origin/exo: $(git rev-parse origin/exo)"
echo "expected_stamp: $STAMP"
echo "origin_exo_equals_stamp: $(test "$(git rev-parse origin/exo)" = "$STAMP" && echo YES || echo NO)"
echo "ls-remote exo:"; git ls-remote origin refs/heads/exo
echo "origin/exo log -10:"; git log --oneline -10 origin/exo
for c in $STAMP $LAND $BUILD; do echo "commit $c type: $(git cat-file -t $c 2>&1) subject: $(git log -1 --format=%s $c 2>&1)"; done
echo "stamp_parent: $(git rev-parse ${STAMP}^ 2>&1)"
echo "stamp_parent_equals_build: $(test "$(git rev-parse ${STAMP}^ 2>/dev/null)" = "$BUILD" && echo YES || echo NO)"
echo "build_parent: $(git rev-parse ${BUILD}^ 2>&1)"
echo "build_parent_equals_land: $(test "$(git rev-parse ${BUILD}^ 2>/dev/null)" = "$LAND" && echo YES || echo NO)"
echo "land_parent: $(git rev-parse ${LAND}^ 2>&1)"
echo "is_stamp_ancestor_of_origin_exo_exit: $(git merge-base --is-ancestor $STAMP origin/exo 2>/dev/null; echo $?)"
echo "is_land_ancestor_of_stamp_exit: $(git merge-base --is-ancestor $LAND $STAMP 2>/dev/null; echo $?)"
echo "is_build_ancestor_of_stamp_exit: $(git merge-base --is-ancestor $BUILD $STAMP 2>/dev/null; echo $?)"
echo "commits_origin_exo_after_stamp: $(git rev-list --count ${STAMP}..origin/exo 2>&1)"
echo "commits_after_stamp_list:"; git log --oneline ${STAMP}..origin/exo 2>&1 | head -30
echo "tracked_dirty_count: $(git status --porcelain | grep -v '^??' | wc -l)"
echo "=== 2. demo158 AT STAMP COMMIT (via git show) ==="
for p in index.html lite.html game3.js; do
  safe=$(echo "$p" | tr '.' '_')
  echo "--- $p at stamp ---"
  git show ${STAMP}:builds/demo158/$p > /tmp/close1687_$safe 2>/tmp/close1687_err; echo "git_show_exit:$? bytes:$(wc -c < /tmp/close1687_$safe) err:$(cat /tmp/close1687_err)"
  sha256sum /tmp/close1687_$safe 2>&1
  echo "$p NF_SHIP_EE:1685 count: $(grep -o 'NF_SHIP_EE:1685' /tmp/close1687_$safe 2>/dev/null | wc -l)"
  echo "$p NF any:"; grep -o 'NF_SHIP_EE:[0-9]*' /tmp/close1687_$safe 2>/dev/null | sort | uniq -c
done
echo "expected index sha: 9868f4c223c55615a8541be4b98ac945ae83b693a97e3761f5612b632194f8a4"
echo "expected lite sha: 089329192761964842e02180e76e1914f5b7796d20125244f837a6044988a706"
echo "=== 3. VARIANTS REGISTRY IN demo158 AT STAMP ==="
git ls-tree -r --name-only $STAMP builds/demo158 | grep -i -E 'variant|regen' 
for p in variants-registry.json regen-variants.py; do
  echo "--- $p ---"
  git show ${STAMP}:builds/demo158/$p > /tmp/close1687_$(echo $p|tr '.-' '__') 2>/tmp/close1687_err2; echo "git_show_exit:$? bytes:$(wc -c < /tmp/close1687_$(echo $p|tr '.-' '__')) err:$(cat /tmp/close1687_err2)"
  sha256sum /tmp/close1687_$(echo $p|tr '.-' '__') 2>&1
done
python3 - <<'PY'
import json
try:
    data=json.load(open('/tmp/close1687_variants_registry_json'))
    print("registry_type:", type(data).__name__)
    if isinstance(data, dict):
        print("registry_keys:", list(data.keys())[:20])
        pins=data.get('pins') or data.get('variants') or data.get('entries') or []
    elif isinstance(data, list):
        pins=data
    else:
        pins=[]
    print("pins_count:", len(pins))
    print("pins_raw_first:", pins[0] if pins else None)
    print("pins_raw_last:", pins[-1] if pins else None)
    # extract ee/id fields
    def pid(x):
        if isinstance(x, dict):
            for k in ('ee','pin','id','shipEE','ship_ee','name'):
                if k in x: return x[k]
            return x
        return x
    print("pin_ids_in_order:", [pid(p) for p in pins])
except Exception as e:
    print("registry_parse_error:", e)
    print(open('/tmp/close1687_variants_registry_json').read()[:2000])
PY
echo "--- regen-variants.py head ---"
head -60 /tmp/close1687_regen_variants_py 2>&1
echo "--- regen verify-only attempt in /tmp extract (read-only wrt repo) ---"
mkdir -p /tmp/close1687_demo158
# extract only files regen may need: try full demo158 extract to /tmp (hub /tmp, not a game tree edit)
git archive $STAMP builds/demo158 | tar -x -C /tmp/close1687_demo158 --strip-components=1 2>&1; echo "archive_extract_exit:$?"
ls /tmp/close1687_demo158/builds/demo158/ 2>&1 | head -40
if [ -f /tmp/close1687_demo158/builds/demo158/regen-variants.py ]; then
  (cd /tmp/close1687_demo158/builds/demo158 && python3 regen-variants.py --verify-only 2>&1; echo "regen_verify_exit:$?")
else
  echo "regen-variants.py NOT PRESENT in demo158 extract"
fi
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
    for label,path in [("job","job/nova-fox-e2e/api/json"),("lastBuild","job/nova-fox-e2e/lastBuild/api/json"),("build136","job/nova-fox-e2e/136/api/json")]:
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
ls -l index.html nova-fox-full.html 2>&1
sha256sum index.html nova-fox-full.html 2>&1
echo "staging index NF any:"; grep -o 'NF_SHIP_EE:[0-9]*' index.html | sort | uniq -c
echo "staging full NF any:"; grep -o 'NF_SHIP_EE:[0-9]*' nova-fox-full.html | sort | uniq -c
echo "staging assets top:"; ls assets/ 2>&1 | tail -20
echo "assets/1685 file count: $(find assets/1685 -type f 2>/dev/null | wc -l)"
sha256sum assets/1685/nova-fox.phext assets/1685/nova-fox.phext.gz assets/1685/manifest.json 2>&1
echo "staging variants exists:"; ls -d variants 2>&1; echo "variants pins count: $(ls -1 variants/ 2>/dev/null | wc -l)"; echo "variants dirs:"; ls variants/ 2>&1
echo "variants/1659 index sha:"; sha256sum variants/1659/index.html 2>&1
echo "install.sh sha:"; sha256sum ~/fox-phext-launch/install.sh 2>&1
echo "--- WEBROOT ---"
cd /sites/web/fox.phext.io 2>/dev/null; echo "webroot pwd: $(pwd)"
if [ -f index.html ]; then
  ls -l index.html nova-fox-full.html 2>&1
  sha256sum index.html nova-fox-full.html 2>&1
  echo "webroot index NF any:"; grep -o 'NF_SHIP_EE:[0-9]*' index.html | sort | uniq -c
  echo "webroot full NF any:"; grep -o 'NF_SHIP_EE:[0-9]*' nova-fox-full.html 2>/dev/null | sort | uniq -c
  echo "webroot assets dirs:"; ls assets/ 2>&1 | tail -20
  echo "webroot variants exists:"; ls -d variants 2>&1; echo "webroot variants count: $(ls -1 variants/ 2>/dev/null | wc -l)"; ls variants/ 2>&1 | head -20
fi
AWS
echo "awsbox_ssh_exit:$?"
