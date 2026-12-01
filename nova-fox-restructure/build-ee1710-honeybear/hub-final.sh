#!/bin/bash
set -u
WT=~/nf-build-ee1710; A=~/nf-ship-ee1705/builds/demo162; B=$WT/builds/demo163
echo "== exo still =="; git -C ~/nf-repo ls-remote origin exo; git -C "$WT" rev-parse HEAD; git -C "$WT" branch --show-current
echo "== git status =="; git -C "$WT" status --porcelain
echo "== narration beats in build logs =="; grep -h "narration:" /tmp/build1-1710.log /tmp/build2-1710.log
echo "== diff -rq demo162 vs demo163 (excluding assets/1705 snapshot) =="
diff -rq "$A" "$B" 2>/dev/null | grep -v "assets/1705" | head -40
echo "== identical checks =="
for f in build3.py page3.html; do cmp "$A/$f" "$B/$f" && echo "$f byte-identical"; done
sha256sum "$B"/world.js "$B"/game3.js "$B"/test3.mjs "$B"/index.html "$B"/lite.html "$B"/_built_module3.mjs
wc -c "$B"/index.html "$B"/lite.html
echo "== NF tokens =="; grep -o "NF_SHIP_EE:[0-9]*" "$B"/index.html | sort | uniq -c; grep -o "NF_SHIP_EE:[0-9]*" "$B"/lite.html | sort | uniq -c; grep -o "NF_SHIP_EE:[0-9]*" "$B"/game3.js | sort | uniq -c
echo "== honeybear counts in built module =="; grep -c "honeybearHumPhrase\|syncHoneybear\|HONEYBEAR_HEAD" "$B"/_built_module3.mjs || true
echo "== demo162 untouched =="; sha256sum "$A"/index.html "$A"/world.js "$A"/game3.js "$A"/test3.mjs
