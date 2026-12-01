#!/bin/bash
set +e
cd ~/nf-repo/builds/demo73 || exit 1
echo "=== game3 openRift 6790-6960 ==="
sed -n '6790,6960p' game3.js
echo "=== beginTransit/walk 7140,7230 ==="
sed -n '7140,7230p' game3.js
