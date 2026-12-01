#!/bin/bash
set +e
cd ~/nf-repo || exit 9
echo "===TIME EE==="
date -Is; echo "unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
git fetch origin exo; echo "fetch_exit=$?"
echo "branch=$(git rev-parse --abbrev-ref HEAD)"
echo "head=$(git rev-parse HEAD)"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "lsremote=$(git ls-remote origin exo)"
git log --oneline -5
echo "tracked_dirty=$(git status --porcelain --untracked-files=no | wc -l)"
git status --porcelain | head -20
echo "demo93_present:"; ls -d builds/demo93 2>&1
echo "index_sha=$(sha256sum builds/demo93/index.html | cut -d' ' -f1)"
echo "expected_index_sha=4c72a82de74d3efe4dfa55b335048089698e0242dde4363cbe8c427d68b8c4fa"
echo "stamp_count_NF_SHIP_EE1467=$(grep -o 'NF_SHIP_EE:1467' builds/demo93/index.html | wc -l)"
echo "stamp_all:"; grep -o "NF_SHIP_EE:[0-9]*" builds/demo93/index.html | head -5
echo "cdp_sha=$(sha256sum builds/demo93/cdp_test3.mjs | cut -d' ' -f1)"
echo "expected_cdp_sha=dda24d3ef12d0c3ad768fbe95be52126a6cc6b412e808d562aece6793968aa4a"
echo "expected_head=039e1b995a7ad11b436679f67ffdaca5c56eaaf1"
echo "===PORT CHECK 9587-9592==="
for p in 9587 9588 9589 9590 9591 9592; do if ss -ltn 2>/dev/null | grep -q ":$p "; then echo "port $p BUSY"; else echo "port $p FREE"; fi; done
echo "===UNIT==="
cd builds/demo93 || exit 9
node test3.mjs > /tmp/nf1475-unit.txt 2>&1; echo "unit_exit=$?"
tail -20 /tmp/nf1475-unit.txt
grep -E "passed|failed" /tmp/nf1475-unit.txt | tail -10
