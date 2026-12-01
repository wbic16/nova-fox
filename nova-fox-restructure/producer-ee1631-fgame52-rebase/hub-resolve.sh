#!/bin/bash
set +e
echo "=== PRODUCER EE1631 F-GAME-52 RESOLVE ==="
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

segs = split_conflicts('/tmp/ee1631/merged-test3.mjs')
idx=[i for i,s in enumerate(segs) if s[0]=='conflict']
assert len(idx)==1, f"test3 conflicts={len(idx)}"
c=segs[idx[0]][1]
tail = segs[idx[0]+1][1]
print("tail first 3:", tail[:3])
assert tail[0].strip()=='}', tail[0]
assert any('F-GAME-93 (EE 1610)' in l for l in c['cur'])
assert any('F-GAME-94: HP bars' in l for l in c['cur'])
assert any('F-GAME-97: threat presentation' in l for l in c['cur'])
assert any('F-GAME-52 slice 1 (EE 1617)' in l for l in c['oth'])
assert sum('check("portal-arrival' in l for l in c['oth'])==17, sum('check("portal-arrival' in l for l in c['oth'])
assert not any('portal-arrival' in l for l in c['cur'])
assert not any('F-GAME-93' in l or 'F-GAME-94' in l or 'F-GAME-97' in l for l in c['oth'])
stack_side = c['cur'] + [tail[0]]    # F93+F94+F97 blocks + their shared closing brace
portal_side = c['oth'] + [tail[0]]   # portal block + its own closing brace
out=[]
for i,s in enumerate(segs):
    if i==idx[0]:
        out.extend(stack_side); out.extend(portal_side)
    elif i==idx[0]+1:
        out.extend(s[1][1:])  # tail minus shared closing brace (already emitted twice)
    elif s[0]=='common':
        out.extend(s[1])
open('/tmp/ee1631/resolved-test3.mjs','w').write('\n'.join(out))
print("test3 resolved: stack blocks (F93+F94+F97) verbatim + closing brace, then F-GAME-52 portal block verbatim + closing brace")
PYEOF
echo "py_exit=$?"
cp /tmp/ee1631/merged-world.js /tmp/ee1631/resolved-world.js
cp /tmp/ee1631/merged-game3.js /tmp/ee1631/resolved-game3.js
echo "--- resolved counts ---"
echo "markers test3=$(grep -c '^<<<<<<<\|^>>>>>>>' /tmp/ee1631/resolved-test3.mjs)"
echo "test3 total checks resolved=$(grep -c 'check(' /tmp/ee1631/resolved-test3.mjs) current=$(grep -c 'check(' /tmp/ee1631/current-test3.mjs) other=$(grep -c 'check(' /tmp/ee1631/other-test3.mjs) base=$(grep -c 'check(' /tmp/ee1631/base-test3.mjs)"
echo "portal checks resolved=$(grep -c 'check(\"portal-arrival' /tmp/ee1631/resolved-test3.mjs) other=$(grep -c 'check(\"portal-arrival' /tmp/ee1631/other-test3.mjs)"
echo "test3 headers: PRESENCE=$(grep -c 'PRESENCE FIX' /tmp/ee1631/resolved-test3.mjs) F93=$(grep -c 'F-GAME-93 (EE 1610)' /tmp/ee1631/resolved-test3.mjs) F94=$(grep -c 'F-GAME-94: HP bars' /tmp/ee1631/resolved-test3.mjs) F97=$(grep -c 'F-GAME-97: threat presentation' /tmp/ee1631/resolved-test3.mjs) F52=$(grep -c 'F-GAME-52 slice 1 (EE 1617)' /tmp/ee1631/resolved-test3.mjs) F98=$(grep -c 'F-GAME-98' /tmp/ee1631/resolved-test3.mjs)"
echo "test3 EOF order:"; grep -n "PRESENCE FIX\|F-GAME-93 (EE 1610)\|F-GAME-94: HP bars\|F-GAME-97: threat presentation\|F-GAME-52 slice 1" /tmp/ee1631/resolved-test3.mjs
echo "world diff cur->resolved changed=$(diff /tmp/ee1631/current-world.js /tmp/ee1631/resolved-world.js | grep -c '^[<>]') base->other changed=$(diff /tmp/ee1631/base-world.js /tmp/ee1631/other-world.js | grep -c '^[<>]')"
echo "game3 diff cur->resolved changed=$(diff /tmp/ee1631/current-game3.js /tmp/ee1631/resolved-game3.js | grep -c '^[<>]') base->other changed=$(diff /tmp/ee1631/base-game3.js /tmp/ee1631/other-game3.js | grep -c '^[<>]')"
echo "--- node --check ---"
cp /tmp/ee1631/resolved-world.js /tmp/ee1631/world-check.mjs; node --check /tmp/ee1631/world-check.mjs; echo "world_check=$?"
node --check /tmp/ee1631/resolved-game3.js; echo "game3_check=$?"
node --check /tmp/ee1631/resolved-test3.mjs; echo "test3_check=$?"
echo "=== RESOLVE DONE ==="
