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
echo "stamp_parent_equals_land: $(test "$(git rev-parse ${STAMP}^ 2>/dev/null)" = "$LAND" && echo YES || echo NO)"
echo "is_stamp_ancestor_exit: $(git merge-base --is-ancestor $STAMP origin/exo 2>/dev/null; echo $?)"
echo "is_land_ancestor_exit: $(git merge-base --is-ancestor $LAND origin/exo 2>/dev/null; echo $?)"
echo "tracked_dirty_count: $(git status --porcelain | grep -v '^??' | wc -l)"
echo "status_porcelain:"; git status --porcelain | head -50
echo "=== 1b. nf-ship-ee1630 HEAD ==="
if [ -d ~/nf-ship-ee1630/.git ] || [ -f ~/nf-ship-ee1630/.git ]; then
  echo "nf-ship-ee1630 HEAD: $(git -C ~/nf-ship-ee1630 rev-parse HEAD 2>&1)"
  echo "nf-ship-ee1630 HEAD_equals_stamp: $(test "$(git -C ~/nf-ship-ee1630 rev-parse HEAD 2>/dev/null)" = "$STAMP" && echo YES || echo NO)"
else
  echo "nf-ship-ee1630: not a git dir / missing"; ls -ld ~/nf-ship-ee1630 2>&1
fi
git worktree list 2>&1 | head -20
echo "=== 2. REBASE-NEEDED ==="
total=0
for f in *.md; do c=$(grep -c 'REBASE-NEEDED' "$f" 2>/dev/null); echo "$f:$c"; total=$((total+c)); done
echo "REBASE_TOTAL:$total"
echo "=== 4. demo141 AT STAMP: hashes + NF tokens ==="
if git cat-file -t $STAMP >/dev/null 2>&1; then
  echo "STAMP_REACHABLE:YES"
  for p in index.html lite.html game3.js music.js build3.py test3.mjs _built_module3.mjs; do
    safe=$(echo "$p" | tr '.' '_')
    git show ${STAMP}:builds/demo141/$p > /tmp/close1675_$safe 2>/tmp/close1675_err; echo "$p git_show_exit:$? bytes:$(wc -c < /tmp/close1675_$safe) err:$(cat /tmp/close1675_err)"
    sha256sum /tmp/close1675_$safe
  done
  for p in index.html lite.html game3.js; do
    safe=$(echo "$p" | tr '.' '_')
    echo "$p NF_SHIP_EE:1630 count: $(grep -o 'NF_SHIP_EE:1630' /tmp/close1675_$safe 2>/dev/null | wc -l)"
    echo "$p NF any:"; grep -o 'NF_SHIP_EE:[0-9]*' /tmp/close1675_$safe 2>/dev/null | sort | uniq -c
  done
  echo "=== 5. MODULARIZATION STEP 1 MARKERS (demo141 at stamp) ==="
  python3 - <<'PY'
import re
SYMS=["MUSIC_BUS_GAIN","MUSIC_DUCK_DB","MUSIC_DUCK_ATTACK_S","MUSIC_DUCK_RELEASE_S","MUSIC_XFADE_S","MUSIC_TRANSIT_XFADE_S","MUSIC_SUSTAIN_DB","MUSIC_TRACK_BY_REALM","MUSIC_FIGHT_FILE","MUSIC_TRANSIT_FILE","musicTrackForRealm","musicResolveState","musicDuckDbFor","musicBusGainFor","musicDbToGain","musicBarPhase","musicStem"]
def load(p):
    try: return open(p, errors="replace").read()
    except Exception as e: print("LOAD FAIL", p, e); return ""
music=load("/tmp/close1675_music_js")
print("music.js line count:", len(music.splitlines()))
exp_lines=[l for l in music.splitlines() if l.startswith("export ")]
print("music.js export-prefixed line count:", len(exp_lines))
names=re.findall(r'^export\s+(?:const|let|var|function)\s+([A-Za-z_][A-Za-z0-9_]*)', music, re.M)
print("music.js exported names count:", len(names))
print("music.js exported names:", names)
print("music.js exported names == expected 17 set:", sorted(names)==sorted(SYMS))
for s in SYMS: print("  export decl", s, ":", len(re.findall(r'^export\s+(?:const|let|var|function)\s+'+re.escape(s)+r'\b', music, re.M)))
print("music.js MUSIC-CORE-BEGIN count:", music.count("MUSIC-CORE-BEGIN"))
print("music.js MUSIC-CORE-END count:", music.count("MUSIC-CORE-END"))
game=load("/tmp/close1675_game3_js")
total_decl=0
for s in SYMS:
    c=len(re.findall(r'^(?:export\s+)?(?:const|let|var|function)\s+'+re.escape(s)+r'\b', game, re.M))
    total_decl+=c
    print("  game3.js decl", s, ":", c)
print("game3.js total moved-symbol declarations:", total_decl)
print("game3.js const MUSIC_ count:", len(re.findall(r'const\s+MUSIC_', game)))
print("game3.js function music count:", len(re.findall(r'function\s+music', game)))
seam="The pure music core lives in music.js (Modularization Step 1"
print("game3.js seam comment count:", game.count(seam))
print("game3.js MUSIC-CORE-BEGIN count:", game.count("MUSIC-CORE-BEGIN"))
print("game3.js MUSIC-CORE-END count:", game.count("MUSIC-CORE-END"))
b3=load("/tmp/close1675_build3_py")
print("--- build3.py music lines ---")
for i,l in enumerate(b3.splitlines(),1):
    if "music" in l: print(f"B3 {i}: {l}")
print("build3.py has musiccore var:", "musiccore" in b3)
print("build3.py musiccore export-strip read present:", bool(re.search(r'musiccore\s*=\s*re\.sub\(r"\^export\s*"', b3)) or ('re.sub' in b3 and 'music.js' in b3 and 'export ' in b3))
parts_seq=re.findall(r'\(\s*"(mp|music|game)"', b3)
print("build3.py parts tuple sequence (mp/music/game hits):", parts_seq)
ok=False
for i in range(len(parts_seq)-2):
    if parts_seq[i:i+3]==["mp","music","game"]: ok=True
print("build3.py parts ordering mp->music->game consecutive:", ok)
print("build3.py Lite PART_NAMES sequence present:", '"shiplog", "mp", "music", "game"' in b3)
t3=load("/tmp/close1675_test3_mjs")
print("--- test3.mjs music lines ---")
for i,l in enumerate(t3.splitlines(),1):
    if "music.js" in l or '"shiplog", "mp", "music", "game"' in l: print(f"T3 {i}: {l.strip()[:300]}")
print("test3.mjs imports from ./music.js:", './music.js' in t3 and 'import' in t3)
imp=re.search(r'import\s*\{([^}]*)\}\s*from\s*"\./music\.js"', t3, re.S)
if imp:
    imported=[x.strip() for x in imp.group(1).split(",") if x.strip()]
    print("test3.mjs music.js imported names count:", len(imported))
    print("test3.mjs music.js imported names == expected 17 set:", sorted(imported)==sorted(SYMS))
    print("test3.mjs music.js imported names:", imported)
else:
    print("test3.mjs music.js import block: NOT FOUND")
print("test3.mjs adjacency pin present:", '"shiplog", "mp", "music", "game"' in t3)
bm=load("/tmp/close1675__built_module3_mjs")
if bm:
    print("--- _built_module3.mjs present, bytes:", len(bm.encode()))
    allok=True
    for s in SYMS:
        c=len(re.findall(r'^(?:export\s+)?(?:const|let|var|function)\s+'+re.escape(s)+r'\b', bm, re.M))
        if c!=1: allok=False
        print("  built decl", s, ":", c)
    print("_built_module3.mjs each symbol exactly once:", allok)
else:
    print("_built_module3.mjs ABSENT at stamp")
print("arithmetic: 2205+13+18+17+26+0 =", 2205+13+18+17+26+0)
PY
else
  echo "STAMP_REACHABLE:NO"
fi
echo "=== 6. CURRENT HEAD demo156 MODULARIZATION PERSISTENCE ==="
for p in index.html lite.html game3.js music.js build3.py test3.mjs; do
  safe=$(echo "$p" | tr '.' '_')
  git show origin/exo:builds/demo156/$p > /tmp/close1675_cur_$safe 2>/tmp/close1675_cur_err; echo "$p exit:$? bytes:$(wc -c < /tmp/close1675_cur_$safe) err:$(cat /tmp/close1675_cur_err)"
done
for p in index.html lite.html game3.js; do
  safe=$(echo "$p" | tr '.' '_')
  echo "demo156 $p NF_SHIP_EE:1665 count: $(grep -o 'NF_SHIP_EE:1665' /tmp/close1675_cur_$safe 2>/dev/null | wc -l)"
  echo "demo156 $p NF any:"; grep -o 'NF_SHIP_EE:[0-9]*' /tmp/close1675_cur_$safe 2>/dev/null | sort | uniq -c | head
done
python3 - <<'PY'
import re
SYMS=["MUSIC_BUS_GAIN","MUSIC_DUCK_DB","MUSIC_DUCK_ATTACK_S","MUSIC_DUCK_RELEASE_S","MUSIC_XFADE_S","MUSIC_TRANSIT_XFADE_S","MUSIC_SUSTAIN_DB","MUSIC_TRACK_BY_REALM","MUSIC_FIGHT_FILE","MUSIC_TRANSIT_FILE","musicTrackForRealm","musicResolveState","musicDuckDbFor","musicBusGainFor","musicDbToGain","musicBarPhase","musicStem"]
def load(p):
    try: return open(p, errors="replace").read()
    except Exception as e: print("LOAD FAIL", p, e); return ""
music=load("/tmp/close1675_cur_music_js")
print("demo156 music.js line count:", len(music.splitlines()))
names=re.findall(r'^export\s+(?:const|let|var|function)\s+([A-Za-z_][A-Za-z0-9_]*)', music, re.M)
print("demo156 music.js exported names count:", len(names))
print("demo156 music.js exported names == expected 17 set:", sorted(names)==sorted(SYMS))
print("demo156 music.js MUSIC-CORE-BEGIN count:", music.count("MUSIC-CORE-BEGIN"))
print("demo156 music.js MUSIC-CORE-END count:", music.count("MUSIC-CORE-END"))
game=load("/tmp/close1675_cur_game3_js")
total_decl=sum(len(re.findall(r'^(?:export\s+)?(?:const|let|var|function)\s+'+re.escape(s)+r'\b', game, re.M)) for s in SYMS)
print("demo156 game3.js total moved-symbol declarations:", total_decl)
seam="The pure music core lives in music.js (Modularization Step 1"
print("demo156 game3.js seam comment count:", game.count(seam))
print("demo156 game3.js MUSIC-CORE-BEGIN count:", game.count("MUSIC-CORE-BEGIN"))
print("demo156 game3.js MUSIC-CORE-END count:", game.count("MUSIC-CORE-END"))
b3=load("/tmp/close1675_cur_build3_py")
parts_seq=re.findall(r'\(\s*"(mp|music|game)"', b3)
print("demo156 build3.py parts tuple sequence:", parts_seq)
ok=any(parts_seq[i:i+3]==["mp","music","game"] for i in range(len(parts_seq)-2))
print("demo156 build3.py parts ordering mp->music->game consecutive:", ok)
print("demo156 build3.py Lite PART_NAMES sequence present:", '"shiplog", "mp", "music", "game"' in b3)
print("demo156 build3.py has musiccore var:", "musiccore" in b3)
t3=load("/tmp/close1675_cur_test3_mjs")
imp=re.search(r'import\s*\{([^}]*)\}\s*from\s*"\./music\.js"', t3, re.S)
if imp:
    imported=[x.strip() for x in imp.group(1).split(",") if x.strip()]
    print("demo156 test3.mjs music.js imported names count:", len(imported))
    print("demo156 test3.mjs music.js imported names == expected 17 set:", sorted(imported)==sorted(SYMS))
else:
    print("demo156 test3.mjs music.js import block: NOT FOUND")
print("demo156 test3.mjs adjacency pin present:", '"shiplog", "mp", "music", "game"' in t3)
PY
echo "=== 8. JENKINS read-only ==="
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
echo "=== 7. AWSBOX via hub route (read-only) ==="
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
