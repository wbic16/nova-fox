#!/bin/bash
set +e
cd ~/nf-repo/builds/demo73 || exit 1
echo "=== _playerCell assignments in tuned world.js ==="
grep -n "_playerCell" world.js
echo "=== _playerCell in tuning diff? ==="
grep -n "_playerCell" /tmp/nf1376/tuning.diff | head
echo "=== chord window: playNote / chord timing in game3 ==="
grep -n "CHORD\|chordWindow\|noteBuffer\|recentNotes\|playNote" game3.js | head -30
echo "=== tick rate / physics step in game3 ==="
grep -n "650\|tickCount\|setInterval\|requestAnimationFrame" world.js game3.js | head -20
