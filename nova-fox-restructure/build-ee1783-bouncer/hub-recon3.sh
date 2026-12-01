#!/bin/bash
set -u
cd /tmp/nf176w || exit 1
sec(){ echo; echo "##### $1 #####"; }
sec "sfx monsterHurt 330,410"; sed -n '330,410p' game3.js
sec "sfx voices 410,540"; sed -n '410,540p' game3.js
sec "buildMonsterMesh head 5131,5200"; sed -n '5131,5200p' game3.js
sec "mesa mesh branch 5944,6030"; sed -n '5944,6030p' game3.js
sec "moss mesh branch + end of buildMonsterMesh 6027,6075"; sed -n '6027,6075p' game3.js
sec "intro cards grep"; grep -n "THE PRINCE\|THE MESA\|introCard\|INTRO\|showIntro\|monsterIntro" game3.js | head -30
