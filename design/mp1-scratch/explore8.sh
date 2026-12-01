#!/bin/bash
D=/home/wbic16/nf-env/areas/mp1/builds/demo58
echo "=== health model ==="; grep -n "state.hp\|maxHp\|MAXHP\|hpMax\|hp:" $D/game3.js | head -20
echo "=== hp init ==="; grep -n "hp = \|hp:" $D/game3.js | head -8
echo "=== damagePopup def ==="; sed -n '4152,4175p' $D/game3.js
echo "=== strike apply 4455,4500 ==="; sed -n '4455,4500p' $D/game3.js
echo "=== BIND def ==="; grep -n "const BIND\|BIND = \|DEFAULT_BIND" $D/game3.js | head -5
echo "=== handle snapshot fns ==="; sed -n '9700,9795p' $D/game3.js | grep -n ":\s*(\|:\s*async" | head -30
echo "=== gateway repos ==="; ls -d /home/wbic16/*nova* /home/wbic16/*phox* 2>/dev/null; git -C /home/wbic16/w3-gw rev-parse 2>&1 | head -1; find /home/wbic16 -maxdepth 3 -name "gateway.py" 2>/dev/null | head
