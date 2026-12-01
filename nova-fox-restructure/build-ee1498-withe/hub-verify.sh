#!/bin/bash
cd ~/nf-repo || exit 9
diff -rq builds/demo95 builds/demo96 2>/dev/null | grep -v "^Only in builds/demo96: assets" | head -20
echo "--- commit files outside demo96:"
git show --name-only --format= 2534bfef98af0fa06649786043af8390b479f1fe | grep -vc '^builds/demo96/'
git log --oneline -2
