#!/bin/bash
set +e
echo "=== Workshop tree-vs-tree delta (nf-workshop) ==="
cd ~/nf-workshop || exit 0
echo "HEAD=$(git rev-parse HEAD) branch=$(git branch --show-current)"
echo "--- diff -rq builds/demo77 builds/demo78 (workshop) ---"
diff -rq builds/demo77 builds/demo78 2>&1
echo "--- hashes workshop ---"
sha256sum builds/demo77/cdp_test3.mjs builds/demo78/cdp_test3.mjs builds/demo77/world.js builds/demo78/world.js 2>&1
echo "--- in nf-repo: #24 demo78/demo79 cdp hashes for comparison ---"
cd ~/nf-repo; sha256sum builds/demo77/cdp_test3.mjs builds/demo78/cdp_test3.mjs builds/demo79/cdp_test3.mjs
echo "--- workshop demo78 cdp vs nf-repo demo77 cdp identical? ---"
cmp ~/nf-workshop/builds/demo78/cdp_test3.mjs ~/nf-repo/builds/demo77/cdp_test3.mjs && echo "WORKSHOP_DEMO78_CDP_EQUALS_SHIPPED_DEMO77_CDP YES" || echo "NO"
cmp ~/nf-workshop/builds/demo77/cdp_test3.mjs ~/nf-repo/builds/demo77/cdp_test3.mjs && echo "WORKSHOP_DEMO77_EQUALS_NFREPO_DEMO77 YES" || echo "NO"
echo "--- workshop delta files basename set ---"
diff -rq ~/nf-workshop/builds/demo77 ~/nf-workshop/builds/demo78 2>&1 | sed 's/.*builds\/demo78\///;s/.*builds\/demo77\///' | sort -u
echo "--- scratch: apply workshop TREE delta (6 files) onto HEAD demo79 tree copy ---"
S=$(mktemp -d /tmp/nf-stack2-XXXXXX); echo "SCRATCH=$S"
mkdir -p "$S/tree"; cp -a ~/nf-repo/builds/demo79/. "$S/tree/" 2>&1 | head
BEFORE=$(sha256sum "$S/tree/cdp_test3.mjs" | awk '{print $1}'); echo "SCRATCH_CDP_BEFORE=$BEFORE"
# The consumer builds a NEW tree from merged head; workshop game delta lives in its own demo78 files.
# Simulate stacking by copying workshop demo78's 6 delta files into a copy of workshop demo78 and verifying #24 demo79 cdp untouched in repo:
for f in world.js game3.js page3.html test3.mjs index.html _built_module3.mjs; do cmp -s ~/nf-workshop/builds/demo77/$f ~/nf-workshop/builds/demo78/$f && echo "$f SAME77_78" || echo "$f DIFFERS77_78"; done
AFTER=$(sha256sum ~/nf-repo/builds/demo79/cdp_test3.mjs | awk '{print $1}'); echo "NFREPO_DEMO79_CDP_AFTER=$AFTER"
rm -rf "$S"; echo "SCRATCH_REMOVED"
echo "=== DONE2 ==="
