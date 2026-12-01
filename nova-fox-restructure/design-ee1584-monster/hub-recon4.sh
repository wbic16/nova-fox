#!/bin/bash
set +e
cd ~/nf-repo || exit 9
python3 - <<'PY'
for fname in ["builds/demo114/world.js","builds/demo114/game3.js","builds/demo114/test3.mjs"]:
    lines=open(fname).read().splitlines()
    print(f"##### {fname}")
    # dump segments containing kind names / rises etc with context via search terms
    terms=["pillar","mesa","logos","LOGOS"]
    for i,l in enumerate(lines,1):
        if "pillarRises" in l or "paleRises" in l or "Rises =" in l or "Rises=" in l or "function spawnMonster" in l or "monsterVisible" in l or "_realmSurfaceCount" in l or "function strikeMonster" in l or "_fightTick" in l:
            for j in range(max(0,i-3), min(len(lines), i+4)):
                print(f"{j+1}: {lines[j][:240]}")
            print("...")
PY
