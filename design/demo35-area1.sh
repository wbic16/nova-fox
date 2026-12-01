#!/bin/bash
set -e
~/nf-env/bin/nf-area.sh create demo35
echo "== tree assets layout (demo34 in repo) =="
ls ~/nf-repo/builds/demo34/assets/ | head
find ~/nf-repo/builds/demo34/assets -name '*.mp3' | head -8
find ~/nf-repo/builds/demo34/assets -type d | head
echo "== narration files in integration assets source =="
ls ~/nf-repo/engine/integration/assets/ 2>/dev/null | head
