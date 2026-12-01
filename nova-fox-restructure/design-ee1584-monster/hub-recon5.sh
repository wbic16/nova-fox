#!/bin/bash
set +e
cd ~/nf-repo || exit 9
python3 - <<'PY'
def show(fname,a,b,label=""):
    lines=open(fname).read().splitlines()
    print(f"---{fname} {label} L{a}-{b}---")
    for i in range(a-1,min(b,len(lines))): print(f"{i+1}: {lines[i]}")
W="builds/demo114/world.js"; G="builds/demo114/game3.js"
show(W,2240,2260,"_realmSurfaceCount")
show(W,2355,2560,"spawnMonster..fightTick")
show(W,3428,3520,"rises")
show(W,1340,1400,"riseKind chain")
# baseBlockAt logos / sandstone / mesa
lines=open(W).read().splitlines()
for i,l in enumerate(lines,1):
    if "mesa" in l.lower() or "sandstone" in l.lower() or ("logos" in l.lower() and i<1200):
        print(f"W {i}: {l[:240]}")
PY
