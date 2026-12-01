#!/bin/bash
set +e
cd ~/nf-repo || exit 9
T=builds/demo97
echo "===JENKINS read-only==="
ls ~/hub-japi.sh /root/hub-japi.sh ./hub-japi.sh 2>&1; ls ~/*.sh 2>&1 | head -30; which hub-japi.sh 2>&1; find ~ -maxdepth 2 -name "*japi*" -o -maxdepth 2 -name "*jenkins*" 2>/dev/null | head -20
# try hub-japi if present
if [ -f ~/hub-japi.sh ]; then bash ~/hub-japi.sh GET "job/nova-fox-e2e/lastBuild/api/json?tree=number,result,building" 2>&1 | head -c 2000; echo; fi
if [ -f /tmp/hub-japi.sh ]; then echo "tmp japi exists"; fi
# fallback: read token file presence only, curl jenkins base discovery from hub-japi content (redacted)
grep -l "jenkins\|JENKINS" ~/*.sh ~/nf-repo/*.sh 2>/dev/null | head
echo "===REALM_GEN full==="
awk '/REALM_GEN/,/^}/' "$T/world.js" | head -120
grep -n "halycon\|plain\|orchid" "$T/world.js" | head -80
grep -n "halycon\|plain\|orchid" "$T/game3.js" | head -80
echo "===monsterVisible full==="
awk '/function monsterVisible/,/^}/' "$T/world.js" | head -80
grep -n "monsterVisible" "$T/world.js"
echo "===hunt lists==="
grep -n "husk.*bracehold\|surface.*husk\|bloom" "$T/world.js" | head -100
sed -n '1740,2000p' "$T/world.js"
echo "===pack lists==="
grep -n "strike-share\|strikeShare\|PACK\|_noteSeen" "$T/world.js" | head -60
echo "===spawnMonster full==="
awk '/function spawnMonster/,/^}/' "$T/world.js" | head -120
echo "===all kind lists grep bloom==="
grep -n "bloom" "$T/world.js" "$T/game3.js" "$T/test3.mjs" | head -200
