#!/bin/bash
set +e
echo "=== PRODUCER EE1627 F-GAME-97 RESOLVE ==="
python3 - <<'PYEOF'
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

# ---- game3.js: current = F95 tilt assignment line; other = F97 stance block. Resolution: assignment FIRST, then stance block (so -= adds). ----
segs = split_conflicts('/tmp/ee1627/merged-game3.js')
confs=[s for s in segs if s[0]=='conflict']
assert len(confs)==1, f"game3 conflicts={len(confs)}"
c=confs[0][1]
print("game3 cur side:", c['cur'])
print("game3 oth side first/last:", c['oth'][0], "|", c['oth'][-1])
assert len(c['cur'])==1 and 'mesh.rotation.z = sfPose.tilt' in c['cur'][0], c['cur']
assert any('mesh.rotation.z -= stance97.leanRad' in l for l in c['oth'])
assert any('monsterThreatStance(m)' in l for l in c['oth'])
assert not any('mesh.rotation.z =' in l and 'sfPose' in l for l in c['oth'])
out=[]
for kind,s in segs:
    if kind=='common': out.extend(s)
    else: out.extend(c['cur']); out.extend(c['oth'])
open('/tmp/ee1627/resolved-game3.js','w').write('\n'.join(out))
print("game3 resolved: F95 assignment line, then F97 stance block verbatim (lean -= lands AFTER flinch =)")

# ---- test3.mjs: single EOF conflict; common tail[0] is the shared closing brace ----
segs = split_conflicts('/tmp/ee1627/merged-test3.mjs')
idx=[i for i,s in enumerate(segs) if s[0]=='conflict']
assert len(idx)==1, f"test3 conflicts={len(idx)}"
c=segs[idx[0]][1]
tail = segs[idx[0]+1][1]
print("test3 tail first 3:", tail[:3])
assert tail[0].strip()=='}', tail[0]
assert any('F-GAME-93 (EE 1610)' in l for l in c['cur'])
assert any('F-GAME-94' in l for l in c['cur'])
assert any('F-GAME-97' in l for l in c['oth'])
assert not any('F-GAME-97' in l for l in c['cur'])
assert not any('F-GAME-93' in l or 'F-GAME-94' in l for l in c['oth'])
stack_side = c['cur'] + [tail[0]]   # F93+F94 blocks + their closing brace
f97_side = c['oth'] + [tail[0]]     # F97 block + its closing brace
out=[]
for i,s in enumerate(segs):
    if i==idx[0]:
        out.extend(stack_side); out.extend(f97_side)
    elif i==idx[0]+1:
        out.extend(s[1][1:])  # tail minus shared closing brace (already emitted twice)
    elif s[0]=='common':
        out.extend(s[1])
open('/tmp/ee1627/resolved-test3.mjs','w').write('\n'.join(out))
print("test3 resolved: stack blocks (F93+F94) verbatim + closing brace, then F97 block verbatim + closing brace")
PYEOF
echo "py_exit=$?"
cp /tmp/ee1627/merged-world.js /tmp/ee1627/resolved-world.js
echo "--- resolved counts ---"
echo "markers game3=$(grep -c '^<<<<<<<\|^>>>>>>>' /tmp/ee1627/resolved-game3.js) test3=$(grep -c '^<<<<<<<\|^>>>>>>>' /tmp/ee1627/resolved-test3.mjs) world=$(grep -c '^<<<<<<<\|^>>>>>>>' /tmp/ee1627/resolved-world.js)"
echo "game3 tilt_assign=$(grep -c 'mesh.rotation.z = sfPose.tilt' /tmp/ee1627/resolved-game3.js) lean=$(grep -c 'mesh.rotation.z -= stance97.leanRad' /tmp/ee1627/resolved-game3.js)"
echo "game3 order: tilt_line=$(grep -n 'mesh.rotation.z = sfPose.tilt' /tmp/ee1627/resolved-game3.js | cut -d: -f1) lean_line=$(grep -n 'mesh.rotation.z -= stance97.leanRad' /tmp/ee1627/resolved-game3.js | cut -d: -f1) cute_line=$(grep -n 'cuteMotion(m, mesh' /tmp/ee1627/resolved-game3.js | tail -1 | cut -d: -f1)"
echo "game3 diff cur->resolved changed=$(diff /tmp/ee1627/current-game3.js /tmp/ee1627/resolved-game3.js | grep -c '^[<>]') base->other changed=$(diff /tmp/ee1627/base-game3.js /tmp/ee1627/other-game3.js | grep -c '^[<>]')"
echo "world diff cur->resolved changed=$(diff /tmp/ee1627/current-world.js /tmp/ee1627/resolved-world.js | grep -c '^[<>]') spawnHp=$(grep -c 'spawnHp' /tmp/ee1627/resolved-world.js) strikeFlinchTicks=$(grep -c 'strikeFlinchTicks' /tmp/ee1627/resolved-world.js) hitsTaken=$(grep -c 'hitsTaken' /tmp/ee1627/resolved-world.js) monsterThreatStance=$(grep -c 'monsterThreatStance' /tmp/ee1627/resolved-world.js)"
echo "test3 total checks resolved=$(grep -c 'check(' /tmp/ee1627/resolved-test3.mjs) current=$(grep -c 'check(' /tmp/ee1627/current-test3.mjs) other=$(grep -c 'check(' /tmp/ee1627/other-test3.mjs) base=$(grep -c 'check(' /tmp/ee1627/base-test3.mjs)"
echo "test3 f97 checks resolved=$(grep -c 'check(\"f97' /tmp/ee1627/resolved-test3.mjs) other=$(grep -c 'check(\"f97' /tmp/ee1627/other-test3.mjs)"
echo "test3 headers: F93=$(grep -c 'F-GAME-93 (EE 1610)' /tmp/ee1627/resolved-test3.mjs) F94=$(grep -c 'F-GAME-94: HP bars' /tmp/ee1627/resolved-test3.mjs) F95=$(grep -c 'F-GAME-95 (EE 1610)' /tmp/ee1627/resolved-test3.mjs) F96=$(grep -c 'F-GAME-96 (EE 1613)' /tmp/ee1627/resolved-test3.mjs) F97=$(grep -c 'F-GAME-97: threat presentation' /tmp/ee1627/resolved-test3.mjs) PRESENCE=$(grep -c 'PRESENCE FIX' /tmp/ee1627/resolved-test3.mjs)"
echo "test3 EOF order:"; grep -n "PRESENCE FIX\|F-GAME-93 (EE 1610)\|F-GAME-94: HP bars\|F-GAME-97: threat presentation" /tmp/ee1627/resolved-test3.mjs
echo "test3 repins resolved=$(grep -c 'F-GAME-97 re-pin' /tmp/ee1627/resolved-test3.mjs) other=$(grep -c 'F-GAME-97 re-pin' /tmp/ee1627/other-test3.mjs) current=$(grep -c 'F-GAME-97 re-pin' /tmp/ee1627/current-test3.mjs)"
echo "test3 diff cur->resolved removed_lines:"; diff /tmp/ee1627/current-test3.mjs /tmp/ee1627/resolved-test3.mjs | grep '^<' | head -10; echo "(end removed)"
echo "--- node --check ---"
cp /tmp/ee1627/resolved-world.js /tmp/ee1627/world-check.mjs; node --check /tmp/ee1627/world-check.mjs; echo "world_check=$?"
node --check /tmp/ee1627/resolved-game3.js; echo "game3_check=$?"
node --check /tmp/ee1627/resolved-test3.mjs; echo "test3_check=$?"
echo "=== RESOLVE DONE ==="
