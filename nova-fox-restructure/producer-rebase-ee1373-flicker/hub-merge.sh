#!/bin/bash
set +e
echo "=== PRODUCER REBASE EE1373 FLICKER MERGE START ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-flicker || exit 1
HEAD_NOW=$(git rev-parse HEAD)
echo "flicker_head=$HEAD_NOW"
if [ "$HEAD_NOW" != "c109c03dbdff26d90578442aca2c60af2599e726" ]; then echo "ABORT: unexpected flicker HEAD"; exit 3; fi
if [ -n "$(git status --porcelain)" ]; then echo "ABORT: flicker worktree dirty"; git status --porcelain | head; exit 3; fi
W=/tmp/nf1373
mkdir -p $W/base $W/tuned $W/flick $W/merged
# base = untuned demo73 at ebd9b62; tuned = demo73 at b6550d4 (working tree in this worktree); flick = current demo74
for f in world.js game3.js test3.mjs; do
  git show ebd9b62870ca8fa9e9beb96afdc8ff7fee677707:builds/demo73/$f > $W/base/$f; echo "base_$f=$?"
  cp builds/demo73/$f $W/tuned/$f
  cp builds/demo74/$f $W/flick/$f
done
for f in world.js game3.js test3.mjs; do
  cp $W/tuned/$f $W/merged/$f
  git merge-file -L tuned -L base -L flicker $W/merged/$f $W/base/$f $W/flick/$f
  echo "mergefile_$f exit=$? conflicts=$(grep -c '^<<<<<<<' $W/merged/$f)"
done
echo "--- resolve world.js conflicts (programmatic, from the two sides) ---"
python3 - <<'PYEOF'
import sys
p = '/tmp/nf1373/merged/world.js'
lines = open(p, encoding='utf-8').read().split('\n')
out = []
i = 0
nconf = 0
while i < len(lines):
    if lines[i].startswith('<<<<<<<'):
        nconf += 1
        ours = []
        i += 1
        while not lines[i].startswith('======='):
            ours.append(lines[i]); i += 1
        i += 1
        theirs = []
        while not lines[i].startswith('>>>>>>>'):
            theirs.append(lines[i]); i += 1
        i += 1
        joined_o = '\n'.join(ours); joined_t = '\n'.join(theirs)
        if nconf == 1:
            # rise-kind: flicker ternary (theirs) + tuning placeOk guard (ours)
            assert 'flickerRises' in joined_t, 'hunk1: flicker side missing flickerRises'
            assert 'if (placeOk) this.spawnMonster' in joined_o, 'hunk1: tuned side missing placeOk guard'
            res = []
            for ln in theirs:
                if 'this.spawnMonster(realmId, gx, gy, riseKind);' in ln and 'placeOk' not in ln:
                    ln = ln.replace('this.spawnMonster(', 'if (placeOk) this.spawnMonster(')
                res.append(ln)
            assert any('if (placeOk) this.spawnMonster' in ln for ln in res)
            out.extend(res)
            print('HUNK1 resolved: flicker rise ternary kept; spawn guarded by placeOk')
        elif nconf == 2:
            # engage: tuned comment + !heldOff && !guardOn (ours) + flicker kind (theirs)
            assert '!heldOff && !guardOn' in joined_o, 'hunk2: tuned side missing heldOff/guardOn'
            assert 'm.kind === "flicker"' in joined_t, 'hunk2: flicker side missing flicker kind'
            res = []
            for ln in ours:
                if 'm.kind === "husk")' in ln:
                    ln = ln.replace('m.kind === "husk")', 'm.kind === "husk" || m.kind === "flicker")')
                res.append(ln)
            assert any('m.kind === "flicker"' in ln and '!heldOff && !guardOn' in ln for ln in res)
            out.extend(res)
            print('HUNK2 resolved: tuned F-GAME-33 comment/condition kept; flicker added to engage kind list')
        elif nconf == 3:
            # pursuit steps: flicker transit block (theirs) then tuning cap (ours)
            assert 'flickerTransit' in joined_t, 'hunk3: flicker side missing transit block'
            assert 'PURSUIT_CAP_CELLS' in joined_o, 'hunk3: tuned side missing cap'
            out.extend(theirs)
            out.extend(ours)
            print('HUNK3 resolved: flicker transit block kept; PURSUIT_CAP_CELLS cap applied after it')
        else:
            print('UNEXPECTED extra conflict', nconf); sys.exit(4)
    else:
        out.append(lines[i]); i += 1
print('total_conflicts_resolved', nconf)
if nconf != 3:
    print('ABORT: expected exactly 3 conflicts'); sys.exit(4)
open(p, 'w', encoding='utf-8').write('\n'.join(out))
print('world.js written, conflict markers left:', sum(1 for ln in out if ln.startswith('<<<<<<<') or ln.startswith('>>>>>>>')))
PYEOF
echo "resolver_exit=$?"
echo "--- replace demo74 with tuned demo73 copy + merged sources ---"
rm -rf builds/demo74; echo "rm_exit=$?"
cp -a builds/demo73 builds/demo74; echo "cp_exit=$?"
for f in world.js game3.js test3.mjs; do cp $W/merged/$f builds/demo74/$f; done
echo "markers_in_demo74=$(grep -rl '^<<<<<<<' builds/demo74/ | wc -l)"
echo "world markers: FAMILIAR=$(grep -o 'FAMILIAR_RANGE_CELLS = [0-9]*' builds/demo74/world.js | head -1) CAP=$(grep -c 'PURSUIT_CAP_CELLS' builds/demo74/world.js) FLICKERRISES=$(grep -c 'flickerRises' builds/demo74/world.js)"
node --check builds/demo74/world.js && echo "world_syntax_OK"
node --check builds/demo74/game3.js && echo "game3_syntax_OK"
echo "--- logical footprint vs tuned demo73 (working trees) ---"
for f in world.js game3.js test3.mjs; do
  a=$(diff builds/demo73/$f builds/demo74/$f | grep -c '^>'); d=$(diff builds/demo73/$f builds/demo74/$f | grep -c '^<'); echo "$f +$a/-$d (tuned73->rebased74)"
done
echo "--- build3.py regen (plain, tree convention) ---"
cd builds/demo74 || exit 1
python3 build3.py > /tmp/nf1373/build74.log 2>&1; echo "build_exit=$?"
tail -5 /tmp/nf1373/build74.log
ls -la index.html _built_module3.mjs
echo "index_bytes=$(stat -c%s index.html)"
echo "narration_mentions=$(grep -c -i narration index.html)"
echo "ship_tokens=$(grep -c 'NF_SHIP_EE:1361' index.html) ship_other=$(grep -o 'NF_SHIP_EE:[0-9]*' index.html | sort -u | tr '\n' ' ')"
echo "markers_index=$(grep -c '^<<<<<<<' index.html)"
echo "--- UNIT rebased demo74 ---"
node test3.mjs > /tmp/nf1373/unit74.log 2>&1; echo "unit_exit=$?"
grep -E "passed|failed" /tmp/nf1373/unit74.log | tail -3
grep -E "^not ok|FAIL" /tmp/nf1373/unit74.log | head -20
echo "=== MERGE DONE ==="
