#!/bin/bash
cd ~/nf-build-ee1761/builds/demo173 || exit 9
sed -n '5900,6000p' game3.js
echo "===syncMonster head==="
grep -n 'syncCaptain\|syncHoneybear\|syncLongEars\|syncMonsterMeshes\|function cuteMotion\|shadow\|specular\|sun' game3.js | head -100
echo "===world honeybear/longears blocks==="
sed -n '4340,4820p' world.js
