#!/bin/bash
set -u
cd /home/wbic16/nf-repo || exit 99
echo "=== demo40 game3 anchors ==="
grep -n 'function renderIdeas\|function ideaRowEl\|function ideaEmptyEl\|IDEA_STATE_LABELS\|function ideaStateText' builds/demo40/game3.js | head
echo "--- context just before renderIdeas in demo40 ---"
awk '/^function renderIdeas/{print NR": found"}' builds/demo40/game3.js
L=$(grep -n '^function renderIdeas' builds/demo40/game3.js | head -1 | cut -d: -f1); echo "renderIdeas_line=$L"; sed -n "$((L-12)),$((L+2))p" builds/demo40/game3.js
echo "--- demo39 same context ---"
L39=$(grep -n '^function renderIdeas' builds/demo39/game3.js | head -1 | cut -d: -f1); sed -n "$((L39-55)),$((L39))p" builds/demo39/game3.js | head -8
echo "=== demo40 test3 anchors ==="
grep -n 'parseIdeas, parseIdeaScroll\|from "./ideas.js"\|an empty chart reads back' builds/demo40/test3.mjs | head
sed -n '30,45p' builds/demo40/test3.mjs
grep -n 'idea: an empty chart' builds/demo40/test3.mjs
L=$(grep -n 'idea: an empty chart' builds/demo40/test3.mjs | head -1 | cut -d: -f1); sed -n "$((L-3)),$((L+6))p" builds/demo40/test3.mjs
echo "=== demo40 cdp anchors ==="
grep -n '__ideaScroll\|idea door: the panel closes\|no page console errors' builds/demo40/cdp_test3.mjs | head -20
L=$(grep -n 'idea door: the panel closes' builds/demo40/cdp_test3.mjs | head -1 | cut -d: -f1); sed -n "$((L-2)),$((L+8))p" builds/demo40/cdp_test3.mjs
echo "--- ports in use across repo ---"
grep -rho 'NF_PORT || [0-9]*' builds/*/cdp_test3.mjs | sort | uniq -c | sort -rn | head -30
grep -rl '9447' builds/ 2>/dev/null | head; echo "9447_search_done"
grep -rl '9445' builds/ 2>/dev/null | head; echo "9445_search_done"
echo "=== demo40 narration/film in artifacts ==="
grep -c 'NARRATION_AUDIO' builds/demo40/index.html builds/demo40/lite.html
python3 - <<'PY'
import re
for p in ["builds/demo40/index.html","builds/demo40/lite.html"]:
    t=open(p,encoding="utf-8",errors="replace").read()
    m=re.search(r'const NARRATION_MANIFEST = (\{.*?\});', t, re.S)
    print(p, "len", len(t), "intro_mp4_ref", "__INTRO_VIDEO" in t, "NF_LITE", "NF_LITE" in t)
PY
ls media/ audio/ 2>/dev/null | head -20
ls -l media/phext-intro.mp4 audio/narration-audio-joy/ 2>/dev/null | head -12
echo "=== demo40 commit file list (build outputs committed?) ==="
git show --stat --oneline 754fdf0 | head -50
echo "=== DONE RECON4 ==="
