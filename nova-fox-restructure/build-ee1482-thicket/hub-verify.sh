#!/bin/bash
set +e
cd ~/nf-repo || exit 9
git fetch origin exo 2>&1 | tail -3
echo "HEAD=$(git rev-parse HEAD)"
echo "ORIGIN_EXO=$(git rev-parse origin/exo)"
echo "LSREMOTE=$(git ls-remote origin exo | awk '{print $1}')"
echo "branch=$(git rev-parse --abbrev-ref HEAD)"
echo "dirty_tracked=$(git status --porcelain --untracked-files=no | wc -l)"
git status --porcelain | head -20
echo "demo94_exists:"; ls -d builds/demo94 2>&1
echo "demo93_stamp:"; grep -o 'NF_SHIP_EE:[0-9]*' builds/demo93/index.html | sort | uniq -c; sha256sum builds/demo93/index.html; ls -l builds/demo93/index.html
echo "REBASE_NEEDED_total:"; grep -l "REBASE-NEEDED" *.md 2>/dev/null; grep -c "REBASE-NEEDED" *.md 2>/dev/null
echo "builds_tail:"; ls builds/ | grep -E '^demo[0-9]+$' | sort -V | tail -5
