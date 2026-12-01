#!/bin/sh
set +e
cd "$HOME/nf-repo/builds/demo94" || exit 1
echo "counts: test3 classifyStroke=$(grep -c classifyStroke test3.mjs) cdp=$(grep -c classifyStroke cdp_test3.mjs) game3=$(grep -c classifyStroke game3.js)"
echo "test3 NOVA_FOX3.classify uses:"; grep -n "NOVA_FOX3.classify\|\.classifyStroke" test3.mjs cdp_test3.mjs *.mjs 2>/dev/null | head -n 40
echo "test3 gesture section names:"; grep -n "gesture" test3.mjs | head -n 40
echo "=== cdp 740-800 ==="; awk 'NR>=740 && NR<=800 {printf "%d: %s\n", NR, $0}' cdp_test3.mjs
echo "=== cdp 1430-1460 ==="; awk 'NR>=1430 && NR<=1460 {printf "%d: %s\n", NR, $0}' cdp_test3.mjs
echo "=== cdp 1620-1680 ==="; awk 'NR>=1620 && NR<=1680 {printf "%d: %s\n", NR, $0}' cdp_test3.mjs
echo "=== build3 fallback if AUDIO_DIR missing: search narration_js assignments ==="
grep -n "narration_js" build3.py
awk 'NR>=195 && NR<=215 {printf "%d: %s\n", NR, $0}' build3.py
echo "=== EE in build3 ==="; awk 'NR>=138 && NR<=150 {printf "%d: %s\n", NR, $0}' build3.py
echo "=== index sizes / NF ==="; ls -l index.html lite.html _built_module3.mjs; grep -o "NF_SHIP_EE:[0-9]*" index.html | sort | uniq -c; sha256sum index.html
echo "=== git log for audio/media addition ==="
cd "$HOME/nf-repo" || exit 1
git log --oneline --diff-filter=A -- audio/narration-audio-joy/MANIFEST.md | head -5
git log --oneline -3 -- audio/ media/ | head -10
git log --oneline -5 | head -10
