#!/bin/bash
# monsterWorldPos as built — where does a wisp actually stand?
G=/home/wbic16/nf-env/areas/demo35/engine/integration/game3.js
W=/home/wbic16/nf-env/areas/demo35/engine/integration/world.js
awk '/function monsterWorldPos/,/^}/' "$G"
grep -n "monsterWorldPos" "$W" | head -5
awk '/monsterWorldPos\(m\) \{/,/^\}/' "$W" | head -30
grep -n "wisp" "$W" | grep -i "pos\|drift\|float\|bob" | head
