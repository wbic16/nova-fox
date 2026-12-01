#!/bin/bash
cd /home/wbic16/nf-repo || exit 1
echo '=== build3.py head (demo20) ==='
head -60 builds/demo20/build3.py
echo '=== test3.mjs head (demo20) ==='
head -40 builds/demo20/test3.mjs
echo '=== how index is assembled: grep build3 for sibling paths ==='
grep -n 'narration-audio\|\.\./\|VIDEO\|AUDIO_DIR\|video' builds/demo20/build3.py | head -20
echo '=== demo22 build3 paths ==='
grep -n 'AUDIO_DIR\|VIDEO_DIR' builds/demo22/build3.py | head
echo '=== per-feature file deltas vs demo5 (names only) ==='
for d in demo13 demo16 demo17 demo19; do echo "--- $d vs demo5 ---"; diff -rq builds/demo5 builds/$d 2>/dev/null | grep -v '^Only in' ; diff -rq builds/demo5 builds/$d 2>/dev/null | grep '^Only in' | grep -v index.html; done
echo '=== demo17 vs integration check (is base demo5?) ==='
diff -q builds/demo17/game3.js builds/demo5/game3.js >/dev/null && echo 'demo17 game3 == demo5 (no, has changes expected)' || echo 'demo17 game3 differs from demo5'
echo '=== demo23 delta vs demo20 (names) ==='
diff -rq builds/demo20 builds/demo23 | grep -v 'index.html\|_built_module'
echo '=== demo22 delta vs demo20 (names) ==='
diff -rq builds/demo20 builds/demo22 | grep -v 'index.html\|_built_module'
