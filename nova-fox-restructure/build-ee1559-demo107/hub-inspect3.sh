#!/bin/bash
set +e
cd ~/nf-repo || exit 1
sed -n '85,165p' builds/demo105/game3.js
echo "=== INSPECT3 DONE ==="
