#!/bin/bash
set -u
WT=~/nf-build-ee1690; A=~/nf-ship-ee1685/builds/demo158; B=$WT/builds/demo159
echo "== exo still =="; git -C ~/nf-repo ls-remote origin exo; git -C "$WT" rev-parse HEAD; git -C "$WT" branch --show-current
echo "== git status =="; git -C "$WT" status --porcelain
echo "== diff -rq demo158 vs demo159 (excluding assets/1685 snapshot) =="
diff -rq "$A" "$B" 2>/dev/null | grep -v "assets/1685" | head -40
echo "== identical checks =="
for f in build3.py page3.html; do cmp "$A/$f" "$B/$f" && echo "$f byte-identical"; done
sha256sum "$B"/world.js "$B"/game3.js "$B"/test3.mjs "$B"/index.html "$B"/lite.html "$B"/_built_module3.mjs
echo "== NF tokens =="; grep -o "NF_SHIP_EE:[0-9]*" "$B"/index.html | sort | uniq -c; grep -o "NF_SHIP_EE:[0-9]*" "$B"/lite.html | sort | uniq -c; grep -o "NF_SHIP_EE:[0-9]*" "$B"/game3.js | sort | uniq -c
echo "== captain counts in built module =="; grep -c "captainNoteHz\|syncCaptain\|CAPTAIN_HEAD" "$B"/_built_module3.mjs || true
