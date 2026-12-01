#!/bin/bash
set +e
cd ~/nf-repo || exit 1
echo "=== crossHome in 71 log ==="
grep -a -n "crossHomeToNova\|touch crossing" /var/lib/jenkins/jobs/nova-fox-e2e/builds/71/log
echo "=== crossHome counts all builds 57-72 ==="
for n in 57 59 60 61 62 63 64 65 66 67 68 69 70 71 72; do f=/var/lib/jenkins/jobs/nova-fox-e2e/builds/$n/log; [ -f "$f" ] || f=/tmp/e2e72-console.txt; c=$(grep -a -c "crossHomeToNova attempt" "$f" 2>/dev/null); echo "#$n crossHomeFailedAttempts=$c"; done
echo "=== cdp crossHomeToNova def ==="
grep -n "crossHomeToNova\|function crossHome\|hall entry\|keeper lit" builds/demo80/cdp_test3.mjs
sed -n '130,230p' builds/demo80/cdp_test3.mjs
echo "=== cdp fox vision section 1680-1780 ==="
sed -n '1680,1780p' builds/demo80/cdp_test3.mjs
echo "=== cdp console probe section ==="
grep -n "veer probe\|slope probe\|runall\|probe" builds/demo80/cdp_test3.mjs | head -n 60
sed -n '1780,1980p' builds/demo80/cdp_test3.mjs
echo "=== DUNGEON diff check ==="
diff -u builds/demo79/world.js builds/demo80/world.js | grep -n "DUNGEON\|inDungeon\|inTheHall\|heightAt" | head -n 40
echo "=== REALMS full both ==="
sed -n '86,112p' builds/demo79/world.js; echo ---80---; sed -n '86,115p' builds/demo80/world.js
echo "=== book enumeration 3920s demo79 vs equivalent demo80 ==="
grep -n "Realm i (in REALMS order)" builds/demo79/world.js builds/demo80/world.js
sed -n '3920,3975p' builds/demo79/world.js; echo ---80---; sed -n '3960,4015p' builds/demo80/world.js
echo "=== palette table count ==="
grep -n "REALM_PALETTES" builds/demo79/world.js builds/demo80/world.js | head
