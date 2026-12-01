#!/bin/bash
set -u
echo "=== #16 console: console probe section ==="
grep -n 'console:' /tmp/demo35-ee1048-console.log | head -60
echo "=== #16 slope stance lines ==="
grep -n 'slope stance\|terrain' /tmp/demo35-ee1048-console.log | head -20
echo "=== #15 console probe lines ==="
grep -n 'console:' /tmp/demo35-ee1041c-console.log | head -60
grep -n 'slope stance' /tmp/demo35-ee1041c-console.log | head
echo "=== showRiftEnd / armed ==="
cd /home/wbic16/nf-repo/builds/demo35
awk '/^function showRiftEnd/,/^}/' game3.js
grep -n 'armed' game3.js | head -20
echo "=== teleportTo ==="
grep -n 'teleportTo' game3.js | head
awk '/teleportTo:/,/},/' game3.js | head -30
echo "=== surfaceY handle ==="
grep -n 'surfaceY' game3.js | head
