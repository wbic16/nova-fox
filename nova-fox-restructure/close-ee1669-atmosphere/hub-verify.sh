#!/bin/bash
set +e
echo "=== HOST / DATE ==="
hostname; date -u; date; date +%s
echo "EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
pwd
STAMP=2bbf88d1423f593cc36a27bcb2af17cf9e0e43e2
LAND=c21f7aa7f3257a055a3c1736b8fd016126af8990
EXPECTED_HEAD=e28448347aebe8a37f5e6b790ada04bc7ffe8dc4
echo "=== 1. GIT (nf-repo) ==="
git fetch origin 2>&1; echo "fetch_exit:$?"
echo "branch: $(git rev-parse --abbrev-ref HEAD)"
echo "HEAD: $(git rev-parse HEAD)"
echo "origin/exo: $(git rev-parse origin/exo)"
echo "expected_head_e284483: $EXPECTED_HEAD"
echo "origin_exo_equals_expected_head: $(test "$(git rev-parse origin/exo)" = "$EXPECTED_HEAD" && echo YES || echo NO)"
echo "ls-remote exo:"; git ls-remote origin refs/heads/exo
echo "origin/exo log -10:"; git log --oneline -10 origin/exo
echo "stamp_exists: $(git cat-file -t $STAMP 2>&1)"
echo "stamp_parent: $(git rev-parse ${STAMP}^ 2>&1)"
echo "expected_land: $LAND"
echo "stamp_parent_equals_land: $(test "$(git rev-parse ${STAMP}^ 2>/dev/null)" = "$LAND" && echo YES || echo NO)"
echo "stamp_subject: $(git log -1 --format=%s $STAMP 2>&1)"
echo "land_subject: $(git log -1 --format=%s $LAND 2>&1)"
echo "is_stamp_ancestor_of_origin_exo: $(git merge-base --is-ancestor $STAMP origin/exo 2>/dev/null; echo $?)"
echo "commits_origin_exo_after_stamp: $(git rev-list --count ${STAMP}..origin/exo 2>&1)"
echo "commits_after_stamp_list:"; git log --oneline ${STAMP}..origin/exo 2>&1 | head -30
echo "tracked_dirty_count: $(git status --porcelain | grep -v '^??' | wc -l)"
echo "=== 2. demo154 AT STAMP COMMIT (via git show) ==="
for p in index.html lite.html game3.js world.js test3.mjs; do
  safe=$(echo "$p" | tr '.' '_')
  echo "--- $p at stamp ---"
  git show ${STAMP}:builds/demo154/$p > /tmp/close1669_$safe 2>/tmp/close1669_err; echo "git_show_exit:$? bytes:$(wc -c < /tmp/close1669_$safe) err:$(cat /tmp/close1669_err)"
  sha256sum /tmp/close1669_$safe 2>&1
  echo "$p NF_SHIP_EE:1659 count: $(grep -o 'NF_SHIP_EE:1659' /tmp/close1669_$safe 2>/dev/null | wc -l)"
  echo "$p NF any:"; grep -o 'NF_SHIP_EE:[0-9]*' /tmp/close1669_$safe 2>/dev/null | sort | uniq -c
done
echo "=== 3. ATMOSPHERE MARKERS AT STAMP ==="
echo "--- world.js markers (counts + line numbers) ---"
for pat in sunDirFor sunGradeFor waterSurfaceY waterCellsForChunk windFor; do
  echo "world.js '$pat' count: $(grep -o -F "$pat" /tmp/close1669_world_js 2>/dev/null | wc -l)"
  echo "world.js '$pat' lines:"; grep -n -F "$pat" /tmp/close1669_world_js 2>/dev/null
done
echo "--- game3.js markers ---"
for pat in atmoState windState MOTE_COUNT; do
  echo "game3.js '$pat' count: $(grep -o -F "$pat" /tmp/close1669_game3_js 2>/dev/null | wc -l)"
  echo "game3.js '$pat' lines:"; grep -n -F "$pat" /tmp/close1669_game3_js 2>/dev/null | head -40
done
echo "--- test3.mjs atmosphere pin blocks ---"
echo "test3 total check( count: $(grep -o 'check(' /tmp/close1669_test3_mjs 2>/dev/null | wc -l)"
echo "test3 atmo-related lines (grep -n -i atmo|lighting|water|wind|sunDir|sunGrade|waterSurface|waterCells|MOTE):"
grep -n -i 'atmo\|lighting\|water\|wind\|sunDir\|sunGrade\|waterSurface\|waterCells\|MOTE' /tmp/close1669_test3_mjs 2>/dev/null | head -200
echo "--- test3 block headers search ---"
for pat in "LIGHTING" "WATER" "WIND" "Atmosphere" "ATMO"; do
  echo "header pattern '$pat' count: $(grep -c -F "$pat" /tmp/close1669_test3_mjs 2>/dev/null)"
  grep -n -F "$pat" /tmp/close1669_test3_mjs 2>/dev/null | head -40
done
echo "--- test3 pin block check( counts via python segment analysis ---"
python3 - <<'PY'
import re
path="/tmp/close1669_test3_mjs"
lines=open(path, errors="replace").read().splitlines()
# Find candidate block headers: lines mentioning lighting/water/wind/atmo and looking like a block header (comment or check header)
for i,l in enumerate(lines,1):
    low=l.lower()
    if any(k in low for k in ("lighting","water","wind","atmosphere","atmo")):
        print(f"HEADER_CANDIDATE {i}: {l[:200]}")
print("--- segment counts ---")
# Heuristic used by prior CLOSE verifiers: blocks are delimited by header comment lines;
# print check( counts between successive atmo header candidates will be refined from output above.
# Also try: locate lines that are block titles (contain EE 1649 or ATMO in a comment)
headers=[]
for i,l in enumerate(lines,1):
    if re.search(r'(?i)(atmosphere|atmo).*(lighting|water|wind)|(lighting|water|wind).*(pin|ee\s*1649|atmo)', l):
        headers.append((i,l.strip()))
print("strict_headers:", headers)
for idx,(ln,txt) in enumerate(headers):
    end = headers[idx+1][0]-1 if idx+1 < len(headers) else len(lines)
    # If next non-atmo block header comes earlier, it will show in candidates; segment to next strict header is an upper bound
    seg="\n".join(lines[ln-1:end])
    print(f"BLOCK header_line={ln} end_line={end} check_count={seg.count('check(')} header={txt[:200]}")
PY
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
echo "staging assets exists:"; ls -d assets 2>&1
echo "staging assets top:"; ls assets/ 2>&1 | tail -20
echo "staging assets/1665 exists:"; ls -d assets/1665 2>&1; echo "assets/1665 file count: $(find assets/1665 -type f 2>/dev/null | wc -l)"
sha256sum assets/1665/nova-fox.phext assets/1665/nova-fox.phext.gz assets/1665/manifest.json 2>&1
echo "staging variants exists:"; ls -d variants 2>&1; echo "variants pins count: $(ls -1 variants/ 2>/dev/null | wc -l)"; echo "variants dirs:"; ls variants/ 2>&1
echo "install.sh sha:"; sha256sum ~/fox-phext-launch/install.sh 2>&1
echo "--- WEBROOT ---"
cd /sites/web/fox.phext.io 2>/dev/null; echo "webroot pwd: $(pwd)"
if [ -f index.html ]; then
  ls -l index.html nova-fox-full.html 2>&1
  sha256sum index.html nova-fox-full.html 2>&1
  echo "webroot index NF any:"; grep -o 'NF_SHIP_EE:[0-9]*' index.html | sort | uniq -c
  echo "webroot full NF any:"; grep -o 'NF_SHIP_EE:[0-9]*' nova-fox-full.html 2>/dev/null | sort | uniq -c
  echo "webroot assets dirs:"; ls assets/ 2>&1 | tail -20
  echo "webroot assets/1665 exists:"; ls -d assets/1665 2>&1
  echo "webroot assets/1654 exists:"; ls -d assets/1654 2>&1
  echo "webroot variants exists:"; ls -d variants 2>&1; echo "webroot variants count: $(ls -1 variants/ 2>/dev/null | wc -l)"; ls variants/ 2>&1 | head -20
fi
AWS
echo "awsbox_ssh_exit:$?"
