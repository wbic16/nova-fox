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
for p in index.html lite.html game3.js page3.html test3.mjs variants-registry.json; do
  safe=$(echo "$p" | tr '.' '_')
  echo "--- $p at stamp ---"
  git show ${STAMP}:builds/demo154/$p > /tmp/close1670_$safe 2>/tmp/close1670_err; echo "git_show_exit:$? bytes:$(wc -c < /tmp/close1670_$safe) err:$(cat /tmp/close1670_err)"
  sha256sum /tmp/close1670_$safe 2>&1
  echo "$p NF_SHIP_EE:1659 count: $(grep -o 'NF_SHIP_EE:1659' /tmp/close1670_$safe 2>/dev/null | wc -l)"
  echo "$p NF any:"; grep -o 'NF_SHIP_EE:[0-9]*' /tmp/close1670_$safe 2>/dev/null | sort | uniq -c
done
echo "=== 3. HISTORIC VARIANTS MARKERS AT STAMP ==="
echo "--- variants-registry.json parse ---"
python3 - <<'PY'
import json
path="/tmp/close1670_variants-registry_json"
raw=open(path, errors="replace").read()
print("registry_raw_prefix:", raw[:500])
try:
    d=json.loads(raw)
    print("registry_parses: YES type:", type(d).__name__)
    print("registry_top:", json.dumps(d)[:2000] if not isinstance(d,list) else f"list len {len(d)}")
    # normalize to list of entries
    entries=None
    if isinstance(d,list): entries=d
    elif isinstance(d,dict):
        for k in ("pins","variants","entries","registry"):
            if isinstance(d.get(k),list): entries=d[k]; print("entries_key:",k); break
        if entries is None: entries=[d]
    print("entries_count:", len(entries) if entries else None)
    for e in entries or []:
        print("ENTRY:", json.dumps(e))
    expected=[(1405,"demo80"),(1458,"demo91"),(1562,"demo107"),(1578,"demo111"),(1581,"demo114"),(1598,"demo124"),(1603,"demo126"),(1616,"demo131"),(1621,"demo135"),(1630,"demo141")]
    found=[]
    for e in entries or []:
        if isinstance(e,dict):
            ee=e.get("ee", e.get("EE", e.get("shipEE", e.get("ship_ee"))))
            tree=e.get("tree", e.get("demo", e.get("build", e.get("dir"))))
            found.append((ee,tree))
        else:
            found.append((None,str(e)))
    print("found_pairs:", found)
    print("expected_pairs:", expected)
    print("pairs_match_exact_order:", found==expected)
    print("pairs_match_as_set:", set(map(str,found))==set(map(str,expected)))
except Exception as ex:
    print("registry_parses: NO error:", ex)
PY
echo "--- page3.html drop-down markers ---"
for pat in "Earlier Nova Foxes" "variants-registry" "variants" "historic" "Historic" "<select" "demo80" "demo141" "1405" "1630"; do
  echo "page3 '$pat' count: $(grep -o -F "$pat" /tmp/close1670_page3_html 2>/dev/null | wc -l)"
done
echo "page3 relevant lines:"
grep -n -i 'Earlier Nova Foxes\|variants\|historic\|<select\|demo80\|demo141' /tmp/close1670_page3_html 2>/dev/null | head -120
echo "--- game3.js carve-out markers ---"
for pat in "nfhost" "NFHOST" "variant" "Variant" "VARIANT" "variants-registry" "Earlier Nova Foxes" "historic" "demo80" "demo141"; do
  echo "game3 '$pat' count: $(grep -o -F "$pat" /tmp/close1670_game3_js 2>/dev/null | wc -l)"
done
echo "game3 relevant lines (nfhost/variant/historic):"
grep -n -i 'nfhost\|variant\|historic\|Earlier Nova Foxes' /tmp/close1670_game3_js 2>/dev/null | head -160
echo "--- test3.mjs F-GAME-113 / historic pin block ---"
echo "test3 total check( count: $(grep -o 'check(' /tmp/close1670_test3_mjs 2>/dev/null | wc -l)"
for pat in "F-GAME-113" "historic" "Historic" "variant" "Earlier Nova Foxes" "variants-registry"; do
  echo "test3 '$pat' count: $(grep -o -F "$pat" /tmp/close1670_test3_mjs 2>/dev/null | wc -l)"
done
echo "test3 relevant lines:"
grep -n -i 'F-GAME-113\|historic\|variant\|Earlier Nova Foxes' /tmp/close1670_test3_mjs 2>/dev/null | head -200
python3 - <<'PY'
path="/tmp/close1670_test3_mjs"
text=open(path, errors="replace").read()
lines=text.splitlines()
import re
# count check( names mentioning hist/variant/113
names=re.findall(r'check\(\s*["\']([^"\']+)', text)
hist=[n for n in names if re.search(r'(?i)hist|variant|113', n)]
print("check_names_hist_variant_113_count:", len(hist))
for n in hist: print("CHECKNAME:", n)
# block segment: from first line mentioning F-GAME-113 as a header to next top-level block header after it, print segment check count candidates
hdr=[i for i,l in enumerate(lines) if "F-GAME-113" in l]
print("F-GAME-113 line numbers (1-based):", [i+1 for i in hdr])
if hdr:
    start=hdr[0]
    seg="\n".join(lines[start:])
    print("check_count_from_first_113_line_to_EOF:", seg.count("check("))
    # also segment to next line that looks like a new fixture header after start+1
    end=len(lines)
    for j in range(start+1, len(lines)):
        if re.search(r'F-GAME-1(0[0-9]|1[0-24])\b', lines[j]) and "F-GAME-113" not in lines[j]:
            end=j; break
    seg2="\n".join(lines[start:end])
    print("check_count_113_block_segment:", seg2.count("check("), "segment_lines:", start+1, "to", end)
print("arithmetic_check: 2319+11+6+9+7+11 =", 2319+11+6+9+7+11)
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
