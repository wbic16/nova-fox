#!/bin/bash
set +e
cd ~/nf-repo || exit 9
python3 - <<'PY'
def show(fname,a,b,label=""):
    lines=open(fname).read().splitlines()
    print(f"---{fname} {label} L{a}-{b}---")
    for i in range(a-1,min(b,len(lines))): print(f"{i+1}: {lines[i]}")
W="builds/demo114/world.js"; G="builds/demo114/game3.js"; T="builds/demo114/test3.mjs"
show(W,2560,2650,"_fightTick tail spit")
show(W,1770,1850,"kind lists hunt")
show(W,1975,2025,"kind lists2")
show(W,2295,2315,"kind list3")
show(G,335,410,"hurt/morph")
show(G,4811,4900,"buildMonsterMesh head+eye")
show(G,5030,5140,"pillar mesh + intros + introKindKey")
show(G,7570,7595,"rift list1")
show(G,7845,7870,"rift list2")
show(G,10550,10570,"PORTAL_ORDER")
show(W,3890,3940,"baseBlockAt logos")
show(W,3060,3080,"TUNNEL_BLOCKS")
show(T,7950,7975,"pillar test start")
# snare
lines=open(W).read().splitlines()
for i,l in enumerate(lines,1):
    if "SNARE" in l or "snare" in l.lower() and "function" in l.lower():
        print(f"W snare {i}: {l[:200]}")
PY
