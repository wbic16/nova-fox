#!/bin/bash
set +e
cd ~/nf-repo || exit 9
git fetch origin exo 2>&1 | tail -2
echo "HEAD=$(git rev-parse HEAD)"
echo "ORIGIN_EXO=$(git rev-parse origin/exo)"
echo "LSREMOTE=$(git ls-remote origin exo | awk '{print $1}')"
echo "branch=$(git rev-parse --abbrev-ref HEAD)"
echo "dirty=$(git status --porcelain --untracked-files=no | wc -l)"
git log --oneline -3
echo "demo85_exists:"; ls -d builds/demo85 2>&1
echo "builds:"; ls builds/ | grep -E '^demo[0-9]+$' | sort -V | tail -6
echo "REBASE-NEEDED top-level md:"
for f in *.md; do echo "$f: $(grep -c 'REBASE-NEEDED' "$f" 2>/dev/null)"; done
echo "total: $(grep -h 'REBASE-NEEDED' *.md 2>/dev/null | wc -l)"
echo "demo82 index:"; ls -l builds/demo82/index.html builds/demo82/lite.html 2>/dev/null; sha256sum builds/demo82/index.html; grep -o 'NF_SHIP_EE:[0-9]*' builds/demo82/index.html | sort | uniq -c
echo "demo82 narration check:"; grep -c -i 'narration' builds/demo82/index.html | head -1
ls builds/demo82/ | head -40
