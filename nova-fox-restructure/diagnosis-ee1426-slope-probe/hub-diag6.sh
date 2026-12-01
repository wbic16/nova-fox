#!/bin/bash
set +e
cd ~/nf-repo || exit 1
echo "=== NF_TRIGGER2 refs ==="
grep -n "NF_TRIGGER2\|TRIGGER2" builds/demo82/game3.js | head -30
echo "=== riftStep refs ==="
grep -n "riftStep\|function.*[Cc]ross\|crosses" builds/demo82/game3.js | head -60
echo "DIAG6_DONE"
