#!/bin/bash
cd ~/nf-build-ee1761/builds/demo173 || exit 9
grep -n 'from ' game3.js | head -10
grep -n 'LONGEARS_TICK_HZ' game3.js | head -3
awk 'NR>=200 && NR<=320 && /LONGEARS|HONEYBEAR/' game3.js | head
grep -n 'world.js' game3.js | head
sed -n "$(grep -n 'LONGEARS_EAR_H' game3.js | head -1 | cut -d: -f1),+2p" game3.js
# find import block end
grep -n '^} from' game3.js | head
grep -n 'tone(.*pan\|pan:' game3.js | head -20
sed -n "$(grep -n '  tone(' game3.js | head -1 | cut -d: -f1),+25p" game3.js
