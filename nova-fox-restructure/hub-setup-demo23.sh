#!/bin/bash
set -u
cd /home/wbic16/nf-repo || exit 99
echo "=== HEAD/status before ==="
git rev-parse HEAD; git status --porcelain
echo "=== build3.py asset paths (demo20) ==="
grep -n 'AUDIO_DIR\|FILM\|narration\|\.mp4\|\.mp3\|parent' builds/demo20/build3.py | head -n 30
echo "=== repo asset dirs ==="
ls builds/ | head -n 30
ls -d builds/narration-audio audio media 2>&1
ls builds/narration-audio 2>/dev/null | head -n 5
find . -maxdepth 3 -name '*.mp4' -not -path './builds/demo*' 2>/dev/null | head
echo "=== demo20 baseline invariants ==="
sha256sum builds/demo20/index.html
stat -c '%s' builds/demo20/index.html
grep -o 'NF_SHIP_EE:[0-9]*' builds/demo20/index.html | sort | uniq -c
echo "audio data URIs: $(grep -o 'data:audio' builds/demo20/index.html | wc -l)"
echo "video data URIs: $(grep -o 'data:video' builds/demo20/index.html | wc -l)"
grep -o 'intro film (embedded base64)' builds/demo20/index.html | head -n 1
echo "=== create demo23 ==="
if [ -e builds/demo23 ]; then echo "ERROR demo23 already exists"; exit 3; fi
cp -a builds/demo20 builds/demo23
cp -a builds/demo21/ideas.js builds/demo23/ideas.js
diff -rq builds/demo20 builds/demo23 | grep -v 'ideas.js' || echo "demo23 == demo20 (+ideas.js)"
sha256sum builds/demo23/index.html builds/demo23/ideas.js
echo "=== DONE ==="
