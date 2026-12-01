#!/bin/bash
set +e
cd ~/nf-repo || exit 9
T=builds/demo114
# print tables with line numbers - find ranges dynamically
python3 - <<'PY'
import re
for fname in ["builds/demo114/world.js","builds/demo114/game3.js"]:
    lines=open(fname).read().splitlines()
    print(f"##### {fname} {len(lines)} lines")
    for i,l in enumerate(lines,1):
        if any(k in l for k in ["FIGHT_STAGE_TICKS","FIGHT_STAGE_NAMES","MONSTER_ACTIONS","FIGHT_ACTION_BASE","MONSTER_ACCEL","REALM_GEN","REALM_PALETTES","PORTAL_ORDER","_realmSurfaceCount","spawnMonster","monsterVisible","strikeMonster","_fightTick","riseKind","Rises","MONSTER_INTROS","introKindKey","buildMonsterMesh"]):
            print(f"{i}: {l[:220]}")
PY
