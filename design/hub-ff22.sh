#!/bin/bash
cd /home/wbic16/nf-repo || exit 1
echo '=== untracked demo22 index hash (expect e74bdbae...) ==='
sha256sum builds/demo22/index.html audio/narration-audio-joy/MANIFEST.md 2>/dev/null
echo '=== committed demo22 index hash at origin/exo ==='
git show origin/exo:builds/demo22/index.html | sha256sum
git show origin/exo:audio/narration-audio-joy/MANIFEST.md | sha256sum
echo '=== file-list equality: untracked demo22 vs committed ==='
git ls-tree -r --name-only origin/exo -- builds/demo22 | sed 's|builds/demo22/||' | sort > /tmp/committed22.txt
(cd builds/demo22 && find . -type f | sed 's|^\./||' | sort) > /tmp/local22.txt
diff /tmp/committed22.txt /tmp/local22.txt && echo 'FILE LISTS IDENTICAL'
