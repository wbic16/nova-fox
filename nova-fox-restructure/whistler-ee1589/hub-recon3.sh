#!/bin/bash
D=/home/wbic16/nf-repo/builds/demo116
echo "=== audio 300-430"
sed -n '300,430p' $D/game3.js
echo "=== syncMonsterMeshes"
grep -n "syncMonsterMeshes\|function.*[Bb]link\|whistle\|Whistle" $D/game3.js $D/world.js | head -30
sed -n '5320,5420p' $D/game3.js
echo "=== tone def"
grep -n "tone(\|noise(\|class.*Audio\|sfx\|Sfx\|playTone" $D/game3.js | head -40
