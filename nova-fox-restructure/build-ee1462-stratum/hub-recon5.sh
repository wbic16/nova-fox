#!/bin/bash
set +e
cd ~/nf-repo/builds/demo91 || exit 9
for n in 1733 1746 1779 1870 1930 1961 2249; do echo "--- $n ---"; sed -n "$((n-3)),$((n+6))p" world.js; done
echo "=== game3 undercut ==="; grep -n "undercut\|bracehold" game3.js | head -80
echo "=== test imports ==="; sed -n '1,60p' test3.mjs
