#!/bin/bash
set +e
cd ~/nf-repo || exit 9
echo "===RIFT OBJECT 7090-7200==="
awk 'NR>=7090 && NR<=7200 {printf "%d: %s\n", NR, $0}' builds/demo92/game3.js
echo "===NFCONSOLE TOGGLE 12035-12130==="
awk 'NR>=12035 && NR<=12130 {printf "%d: %s\n", NR, $0}' builds/demo92/game3.js
echo "===NFCONSOLE EXPORT 13200-13220==="
awk 'NR>=13200 && NR<=13220 {printf "%d: %s\n", NR, $0}' builds/demo92/game3.js
echo "===CDP CONSOLE SECTION 1785-1830 and 2060-2085==="
awk 'NR>=1785 && NR<=1830 {printf "%d: %s\n", NR, $0}' builds/demo92/cdp_test3.mjs
awk 'NR>=2060 && NR<=2085 {printf "%d: %s\n", NR, $0}' builds/demo92/cdp_test3.mjs
echo "===PORTS FREE CHECK==="
for p in 9587 9588 9589 9590 9591 9592; do if ss -ltn | grep -q ":$p "; then echo "PORT_${p}_BUSY"; else echo "PORT_${p}_FREE"; fi; done
echo "===JENKINS LAST==="
ls ~/nf-repo/*.sh 2>/dev/null | head
cat /tmp/nf1419-build.txt 2>/dev/null; echo "---hub japi search---"
find ~ -maxdepth 3 -name "*japi*" 2>/dev/null | head -20
