#!/bin/bash
set +e
echo "=== PRODUCER EE1625 F-GAME-96 RESOLVE ==="
WT=~/nf-producer-ee1625-f96
cd "$WT" || exit 1
python3 - <<'PYEOF'
import re, sys
def split_conflicts(path):
    lines = open(path).read().split('\n')
    segs=[]; cur=[]; state='common'; c=None
    for ln in lines:
        if ln.startswith('<<<<<<< '):
            segs.append(('common',cur)); cur=[]; state='cur'; c={'cur':[],'oth':[]}; continue
        if state=='cur' and ln=='=======':
            state='oth'; continue
        if state=='oth' and ln.startswith('>>>>>>> '):
            segs.append(('conflict',c)); c=None; cur=[]; state='common'; continue
        if state=='cur': c['cur'].append(ln)
        elif state=='oth': c['oth'].append(ln)
        else: cur.append(ln)
    segs.append(('common',cur))
    return segs

# ---- world.js: single conflict, combine the field line ----
segs = split_conflicts('/tmp/ee1625/merged-world.js')
confs=[s for s in segs if s[0]=='conflict']
assert len(confs)==1, f"world conflicts={len(confs)}"
c=confs[0][1]
assert len(c['cur'])==1 and len(c['oth'])==1, (c['cur'],c['oth'])
assert 'strikeFlinchTicks: 0' in c['cur'][0] and 'hitsTaken: 0' in c['oth'][0]
combined = "      guardTicks: 0, recoilTicks: 0, hurtSeq: 0, strikeFlinchTicks: 0, hitsTaken: 0, // F-GAME-95: strikeFlinchTicks is the strike-applied reaction timer (visual only; see STRIKE_FLINCH_TICKS); F-GAME-96: hitsTaken counts landed strikes taken in the current fight (the aggression count)"
out=[]
for kind,s in segs:
    if kind=='common': out.extend(s)
    else: out.append(combined)
open('/tmp/ee1625/resolved-world.js','w').write('\n'.join(out))
print("world resolved: combined field line written")

# ---- test3.mjs: two conflicts, shared setup lines + shared closing brace ----
segs = split_conflicts('/tmp/ee1625/merged-test3.mjs')
idx=[i for i,s in enumerate(segs) if s[0]=='conflict']
assert len(idx)==2, f"test3 conflicts={len(idx)}"
c1=segs[idx[0]][1]; c2=segs[idx[1]][1]
common_mid = segs[idx[0]+1][1]  # between conflict1 and conflict2
# common_mid should be exactly the shared setup lines (may include surrounding common lines? verify content)
print("COMMON_MID lines:", len(common_mid))
for l in common_mid: print("  MID|",l)
assert any('const s = new Subspace();' in l for l in common_mid)
assert any('spawnMonster("nova", 12, 12, "surface")' in l for l in common_mid)
common_tail = segs[idx[1]+1][1]
print("COMMON_TAIL first 3:", common_tail[:3])
assert common_tail[0].strip()=='}', common_tail[0]
# F95 side: c1.cur + common_mid + c2.cur + closing brace (tail[0])
f95 = c1['cur'] + common_mid + c2['cur'] + [common_tail[0]]
# F96 side: c1.oth + common_mid + c2.oth + closing brace
f96 = c1['oth'] + common_mid + c2['oth'] + [common_tail[0]]
out=[]
for i,s in enumerate(segs):
    if i==idx[0]:
        out.extend(f95); out.extend(f96)
    elif i==idx[1]:
        continue
    elif i==idx[0]+1:
        continue  # shared setup lines already incorporated into both f95 and f96
    elif i==idx[1]+1:
        out.extend(s[1][1:])  # tail minus its first (closing brace) line, already emitted twice above
    elif s[0]=='common':
        out.extend(s[1])
    # conflict segs handled
open('/tmp/ee1625/resolved-test3.mjs','w').write('\n'.join(out))
print("test3 resolved: F95 blocks verbatim, then F96 block verbatim, setup lines duplicated per block, closing brace per block")
PYEOF
echo "py_exit=$?"
echo "--- resolved counts ---"
echo "world hitsTaken resolved=$(grep -c 'hitsTaken' /tmp/ee1625/resolved-world.js) other=$(grep -c 'hitsTaken' /tmp/ee1625/other-world.js) current=$(grep -c 'hitsTaken' /tmp/ee1625/current-world.js)"
echo "world strikeFlinchTicks resolved=$(grep -c 'strikeFlinchTicks' /tmp/ee1625/resolved-world.js) current=$(grep -c 'strikeFlinchTicks' /tmp/ee1625/current-world.js)"
echo "world spawnHp resolved=$(grep -c 'spawnHp' /tmp/ee1625/resolved-world.js) current=$(grep -c 'spawnHp' /tmp/ee1625/current-world.js)"
echo "world markers resolved=$(grep -c '^<<<<<<<\|^>>>>>>>' /tmp/ee1625/resolved-world.js)"
echo "test3 markers resolved=$(grep -c '^<<<<<<<\|^>>>>>>>' /tmp/ee1625/resolved-test3.mjs)"
echo "test3 F95 checks resolved=$(grep -c 'check(\"F-GAME-95' /tmp/ee1625/resolved-test3.mjs) current=$(grep -c 'check(\"F-GAME-95' /tmp/ee1625/current-test3.mjs)"
echo "test3 f96 checks resolved=$(grep -c 'check(\"f96' /tmp/ee1625/resolved-test3.mjs) other=$(grep -c 'check(\"f96' /tmp/ee1625/other-test3.mjs)"
echo "test3 total checks resolved=$(grep -c 'check(' /tmp/ee1625/resolved-test3.mjs) current=$(grep -c 'check(' /tmp/ee1625/current-test3.mjs) other=$(grep -c 'check(' /tmp/ee1625/other-test3.mjs) base=$(grep -c 'check(' /tmp/ee1625/base-test3.mjs)"
echo "test3 F96 header=$(grep -c 'F-GAME-96 (EE 1613)' /tmp/ee1625/resolved-test3.mjs) F95 header=$(grep -c 'F-GAME-95 (EE 1610)' /tmp/ee1625/resolved-test3.mjs) F93 header=$(grep -c 'F-GAME-93 (EE 1610)' /tmp/ee1625/resolved-test3.mjs) F94 header=$(grep -c 'F-GAME-94: HP bars' /tmp/ee1625/resolved-test3.mjs) PRESENCE=$(grep -c 'PRESENCE FIX' /tmp/ee1625/resolved-test3.mjs)"
echo "test3 EOF order:"; grep -n "PRESENCE FIX\|F-GAME-93 (EE 1610)\|F-GAME-94: HP bars\|F-GAME-95 (EE 1610)\|F-GAME-96 (EE 1613)" /tmp/ee1625/resolved-test3.mjs
echo "--- node --check ---"
cp /tmp/ee1625/resolved-world.js /tmp/ee1625/world-check.mjs
node --check /tmp/ee1625/world-check.mjs; echo "world_check=$?"
node --check /tmp/ee1625/resolved-test3.mjs; echo "test3_check=$?"
node --check builds/demo139/game3.js; echo "game3_check=$?"
if [ $? -eq 0 ]; then echo "CHECKS_DONE"; fi
