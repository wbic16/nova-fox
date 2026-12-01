#!/bin/bash
set +e
cd ~/nf-ship73-stamp/builds/demo73 || exit 1
echo "=== NOVA_FOX3 assign ==="
grep -n "NOVA_FOX3 =" game3.js
grep -n "window.NOVA_FOX3\|NOVA_FOX3:" game3.js | head
awk '/NOVA_FOX3 *= *\{/,/^  \};/' game3.js | head -200
echo "=== hooks search ==="
grep -n "musicState:\|combatState:\|portalState:\|narrationState\|sfxState\|battleOn\|openRift\|closeRift\|teleportTo\|setRealm\|enterRealm\|goRealm" game3.js | head -200
echo "=== narration object ==="
grep -n "narration *=\|const narration\|speakingId\|queue" game3.js | head -120
echo "=== REALMS ==="
grep -n "REALMS\|realmIds\|id: \"trust\"\|'trust'" game3.js world.js | head -120
