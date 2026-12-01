#!/bin/bash
set +e
cd ~/nf-repo || exit 1
echo "=== riftStep L7263-7345 ==="
awk 'NR>=7263 && NR<=7345 {printf "%d: %s\n", NR, $0}' builds/demo82/game3.js
echo "=== NF_TRIGGER2 comment L11550-11570 ==="
awk 'NR>=11550 && NR<=11570 {printf "%d: %s\n", NR, $0}' builds/demo82/game3.js
echo "=== crossThroughRift L7016-7060 ==="
awk 'NR>=7016 && NR<=7060 {printf "%d: %s\n", NR, $0}' builds/demo82/game3.js
echo "DIAG7_DONE"
