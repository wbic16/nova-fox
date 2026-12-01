#!/bin/bash
set +e
cd ~/nf-repo || exit 9
python3 - <<'PY'
def show(fname,a,b,label=""):
    lines=open(fname).read().splitlines()
    print(f"---{fname} {label} L{a}-{b}---")
    for i in range(a-1,min(b,len(lines))): print(f"{i+1}: {lines[i]}")
G="builds/demo114/game3.js"; W="builds/demo114/world.js"; T="builds/demo114/test3.mjs"
# find anchors
import re
for fname in [G,W,T]:
    lines=open(fname).read().splitlines()
    for i,l in enumerate(lines,1):
        if any(k in l for k in ["monsterHurt","monsterMorph","MONSTER_INTROS","introKindKey","PORTAL_ORDER =","pillar:","\"pillar\"","'pillar'"]):
            print(f"{fname} {i}: {l[:240]}")
PY
