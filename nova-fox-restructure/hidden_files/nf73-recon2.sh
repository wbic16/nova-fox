#!/bin/bash
set +e
cd ~/nf-ship73-stamp/builds/demo73 || exit 1
echo "=== game3 music 520-1150 ==="
sed -n '520,1150p' game3.js
echo "=== END MUSIC ==="
