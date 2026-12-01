#!/bin/bash
set -u
cd /tmp/nf176w || exit 1
sec(){ echo; echo "##### $1 #####"; }
sec "huskRises+flickerRises 4325,4360"; sed -n '4325,4360p' world.js
sec "bracehold..moss Rises 4860,4950"; sed -n '4860,4950p' world.js
sec "Prince block start 4729,4790"; sed -n '4729,4790p' world.js
sec "world lines 4790,4870 (prince block end / what follows)"; sed -n '4790,4870p' world.js
sec "grep mesa occurrences world.js"; grep -n '"mesa"\|mesa:' world.js | head -60
sec "grep spitRange / range per kind"; grep -n "SPIT\|spitRange\|RANGE_CELLS =" world.js | head -30
sec "pack aggro list around 3380,3395"; sed -n '3370,3395p' world.js
sec "grep kind lists in world (surface.*husk etc)"; grep -n 'kind === "surface" ||' world.js | head
sec "F-GAME-97 stance grep"; grep -n "F-GAME-97" world.js | head
sec "exports tail: last measure block end markers"; grep -n "^// THE \|^// F-GAME-90\|MEASURES\|measures" world.js | sed -n '1,60p'
