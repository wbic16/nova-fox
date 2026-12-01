#!/bin/bash
set +e
echo "=== CONSUMER EE1657 LAND2 (stack-order, EOF-anchor resolution by construction) ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-consumer-ee1657 || exit 1
echo "head=$(git rev-parse HEAD)"
echo "current diff files (exosand landed expected):"; git status --porcelain | head
CUR=builds/demo154
cat > /tmp/c1657/resolve.py <<'PY'
import sys
path=sys.argv[1]
lines=open(path).read().splitlines(keepends=True)
out=[]; i=0; hunks=0
while i < len(lines):
    if lines[i].startswith("<<<<<<<"):
        hunks+=1
        b=[n for n in range(i,len(lines)) if lines[n].startswith("|||||||")][0]
        e=[n for n in range(i,len(lines)) if lines[n].startswith("=======")][0]
        g=[n for n in range(i,len(lines)) if lines[n].startswith(">>>>>>>")][0]
        cur=lines[i+1:b]; base=lines[b+1:e]; oth=lines[e+1:g]
        if cur==base: res=oth; rule="cur==base->other"
        elif oth==base: res=cur; rule="other==base->cur"
        elif cur==oth: res=cur; rule="cur==other"
        elif len(base)==0: res=cur+oth; rule="base-empty->cur+other (EOF append, both byte-verbatim)"
        else:
            print(f"UNRESOLVABLE hunk cur={len(cur)} base={len(base)} other={len(oth)}"); sys.exit(2)
        print(f"hunk{hunks}: {rule} cur={len(cur)} base={len(base)} other={len(oth)}")
        out.extend(res); i=g+1
    else:
        out.append(lines[i]); i+=1
open(path,"w").write("".join(out))
print(f"resolved_hunks={hunks}")
PY
merge_feature2() {
  local NAME="$1" BC="$2" BT="$3" OC="$4" OT="$5"; shift 5
  local FAIL=0
  mkdir -p /tmp/c1657/backup2-$NAME
  for f in "$@"; do cp "$CUR/$f" /tmp/c1657/backup2-$NAME/$f 2>/dev/null || true; done
  for f in "$@"; do
    git show "$BC:builds/$BT/$f" > /tmp/c1657/$NAME-base-$f 2>/dev/null; local BRC=$?
    git show "$OC:builds/$OT/$f" > /tmp/c1657/$NAME-other-$f 2>/dev/null; local ORC=$?
    if [ $ORC -ne 0 ]; then echo "FEATURE[$NAME] $f OTHER_MISSING"; FAIL=1; continue; fi
    if [ $BRC -ne 0 ]; then
      if [ -f "$CUR/$f" ]; then echo "FEATURE[$NAME] $f BASE_MISSING_BUT_CURRENT_EXISTS"; FAIL=1; continue; fi
      cp /tmp/c1657/$NAME-other-$f "$CUR/$f"; echo "FEATURE[$NAME] $f NEW_FILE_COPIED"; continue
    fi
    if cmp -s /tmp/c1657/$NAME-base-$f /tmp/c1657/$NAME-other-$f; then echo "FEATURE[$NAME] $f base==other SKIP"; continue; fi
    if cmp -s "$CUR/$f" /tmp/c1657/$NAME-other-$f; then echo "FEATURE[$NAME] $f current==other SKIP"; continue; fi
    git merge-file -p --diff3 "$CUR/$f" /tmp/c1657/$NAME-base-$f /tmp/c1657/$NAME-other-$f > /tmp/c1657/$NAME-merged-$f 2>/dev/null
    local RC=$? MARK=$(grep -c '^<<<<<<<' /tmp/c1657/$NAME-merged-$f)
    echo "FEATURE[$NAME] $f merge_rc=$RC conflict_markers=$MARK"
    if [ "$MARK" != "0" ]; then
      cp /tmp/c1657/$NAME-merged-$f /tmp/c1657/$NAME-resolve-$f
      python3 /tmp/c1657/resolve.py /tmp/c1657/$NAME-resolve-$f; local RRC=$?
      local MARK2=$(grep -c '^<<<<<<<' /tmp/c1657/$NAME-resolve-$f)
      echo "FEATURE[$NAME] $f resolve_rc=$RRC markers_after=$MARK2"
      if [ $RRC -ne 0 ] || [ "$MARK2" != "0" ]; then FAIL=1; cp /tmp/c1657/$NAME-merged-$f /tmp/c1657/$NAME-conflict-$f; else cp /tmp/c1657/$NAME-resolve-$f "$CUR/$f"; echo "FEATURE[$NAME] $f RESOLVED_BY_CONSTRUCTION"; fi
    else
      cp /tmp/c1657/$NAME-merged-$f "$CUR/$f"
    fi
  done
  if [ $FAIL -eq 1 ]; then
    for f in "$@"; do if [ -f /tmp/c1657/backup2-$NAME/$f ]; then cp /tmp/c1657/backup2-$NAME/$f "$CUR/$f"; else rm -f "$CUR/$f"; fi; done
    echo "FEATURE[$NAME]=REBASE_NEEDED (rolled back whole)"
  else
    echo "FEATURE[$NAME]=CLEAN"
  fi
}
merge_feature2 ATMO_LIGHT 50a198764a5ce7dd7d912435d7532966b8c742ec demo148 cab135c8a9835452556f09b542c19f6fba844c06 demo150 world.js game3.js test3.mjs page3.html
merge_feature2 ATMO_WATER cab135c8a9835452556f09b542c19f6fba844c06 demo150 8b9b35e8efd599ec1163b1f678ec51a33144ad0e demo151 world.js game3.js test3.mjs page3.html
merge_feature2 ATMO_WIND 8b9b35e8efd599ec1163b1f678ec51a33144ad0e demo151 9b5bbc05aa605a68d322cc32d4964b94fc0f9750 demo152 world.js game3.js test3.mjs page3.html
merge_feature2 HISTORIC 50a198764a5ce7dd7d912435d7532966b8c742ec demo148 35a867701988724e667157d4725026ccf0229f68 demo150 page3.html game3.js test3.mjs variants-registry.json
echo "--- pins in landed tree ---"
echo "exosand_world=$(grep -c sandGrainHash builds/demo154/world.js) atmo_sun=$(grep -c sunDirFor builds/demo154/world.js) water=$(grep -c waterSurfaceY builds/demo154/world.js) wind=$(grep -c windFor builds/demo154/world.js) atmoState_game3=$(grep -c atmoState builds/demo154/game3.js) motes=$(grep -c MOTE_COUNT builds/demo154/game3.js)"
echo "historic_page=$(grep -c variant-pick builds/demo154/page3.html) historic_test=$(grep -c F-GAME-113 builds/demo154/test3.mjs) dance=$(grep -c DANCE_MS builds/demo154/game3.js)"
echo "test_block_headers:"; grep -c "ExoSand MICRO-OPT" builds/demo154/test3.mjs; grep -c "atmosphere slice 1" builds/demo154/test3.mjs; grep -c "atmosphere slice 2" builds/demo154/test3.mjs; grep -c "atmosphere slice 3" builds/demo154/test3.mjs; grep -c "F-GAME-113 — earlier" builds/demo154/test3.mjs
ls -la builds/demo154/variants-registry.json
python3 -c "import json; d=json.load(open('builds/demo154/variants-registry.json')); print('registry_keys', sorted(d.keys())); print('registry_pins', len(d.get('pins',[])))"
echo "--- syntax ---"
cp builds/demo154/game3.js /tmp/c1657/game3-check.mjs; node --check /tmp/c1657/game3-check.mjs; echo "game3_check=$?"
cp builds/demo154/world.js /tmp/c1657/world-check.mjs; node --check /tmp/c1657/world-check.mjs; echo "world_check=$?"
node --check builds/demo154/test3.mjs; echo "test3_check=$?"
echo "conflict_markers_total=$(grep -r '^<<<<<<<' builds/demo154/world.js builds/demo154/game3.js builds/demo154/test3.mjs builds/demo154/page3.html | wc -l)"
echo "=== LAND2 DONE ==="
