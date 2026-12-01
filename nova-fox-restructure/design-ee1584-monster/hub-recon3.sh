#!/bin/bash
set +e
cd ~/nf-repo || exit 9
T=builds/demo114
python3 - <<'PY'
lines=open("builds/demo114/world.js").read().splitlines()
def show(a,b,label):
    print(f"---{label} L{a}-{b}---")
    for i in range(a-1,min(b,len(lines))):
        print(f"{i+1}: {lines[i]}")
# find anchors then show windows
import re
anchors={}
for i,l in enumerate(lines,1):
    for k in ["MONSTER_ACCEL","FIGHT_STAGE_TICKS","REALM_PALETTES","const REALMS","REALM_GEN =","REALM_GEN="]:
        if k in l and k not in anchors: anchors[k]=i
print(anchors)
for k,v in anchors.items():
    show(max(1,v-2), v+70, k)
PY
