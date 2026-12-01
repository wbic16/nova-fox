#!/bin/bash
set +e
cd ~/nf-repo/builds/demo102 || exit 1
echo "=== game3.js around sub.tick caller 12030-12070 ==="
sed -n '12030,12070p' game3.js | awk -v s=12030 '{printf "%d: %s\n", s+NR-1, $0}'
echo "=== what function contains it / rAF loop ==="
grep -n "requestAnimationFrame" game3.js | head
echo "=== world.js tick() signature + tickCount ==="
grep -n "  tick(\|tickCount++\|this.tickCount" world.js | head -20
L=$(grep -n "^  tick(" world.js | head -1 | cut -d: -f1); echo "tick_line=$L"; sed -n "${L},$((L+25))p" world.js | awk -v s=$L '{printf "%d: %s\n", s+NR-1, $0}'
echo "=== guardianPhase ==="
grep -n "guardianPhase" world.js game3.js | head
echo "=== _fightTick head ==="
L=$(grep -n "_fightTick(m" world.js | head -1 | cut -d: -f1); echo "fight_line=$L"; sed -n "${L},$((L+15))p" world.js | awk -v s=$L '{printf "%d: %s\n", s+NR-1, $0}'
echo "=== NOVA_FOX3 familiarSeen wrapper game3.js 13230-13245 ==="
sed -n '13230,13245p' game3.js | awk -v s=13230 '{printf "%d: %s\n", s+NR-1, $0}'
echo "=== DONE ==="
