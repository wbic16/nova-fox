#!/bin/sh
set +e
cd "$HOME/nf-repo" || exit 1
echo "HEAD=$(git rev-parse HEAD)"
echo "BRANCH=$(git rev-parse --abbrev-ref HEAD)"
echo "DIRTY=$(git status --porcelain --untracked-files=no | wc -l)"
cd builds/demo94 || exit 1
echo "=== FILES ==="
ls -la
echo "=== grep classifyStroke all files ==="
grep -rn "classifyStroke" . --include="*.js" --include="*.mjs" --include="*.html" --include="*.py" 2>/dev/null | head -n 100
echo "=== grep in index/lite/built (counts) ==="
for f in index.html lite.html _built_module3.mjs; do echo "$f: $(grep -c classifyStroke $f 2>/dev/null)"; done
echo "=== build3.py PART_NAMES / sources ==="
grep -n "PART_NAMES\|PARTS\|\.js" build3.py | head -n 120
echo "=== build3.py narration/film ==="
grep -n -i "narration\|intro\|film\|video\|voice\|SHIPLOG\|music" build3.py | head -n 200
