#!/bin/bash
set +e
echo "===MATERIALIZE untracked copy ~/nf-repo/builds/demo127==="
date -Is; echo "unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
if [ -e ~/nf-repo/builds/demo127 ]; then echo "ABORT_demo127_already_exists_in_nfrepo"; exit 4; fi
cp -a ~/nf-moss-ee1608/builds/demo127 ~/nf-repo/builds/demo127; echo "cp_exit=$?"
echo "copy_index_sha=$(sha256sum ~/nf-repo/builds/demo127/index.html | cut -d' ' -f1)"
echo "copy_index_size=$(stat -c %s ~/nf-repo/builds/demo127/index.html)"
echo "expected_index_sha=69ffeeb7e6e27aec1cc11a5f554853d1eaa355f29a7eb83e56bf55dcd9aa57cc"
echo "expected_index_size=6488951"
echo "copy_stamp_count_NF_SHIP_EE1603=$(grep -o 'NF_SHIP_EE:1603' ~/nf-repo/builds/demo127/index.html | wc -l)"
echo "copy_stamp_all:"; grep -o "NF_SHIP_EE:[0-9]*" ~/nf-repo/builds/demo127/index.html | head -5
echo "copy_stamp_total_valued=$(grep -o 'NF_SHIP_EE:[0-9][0-9]*' ~/nf-repo/builds/demo127/index.html | wc -l)"
cd ~/nf-repo || exit 9
echo "nfrepo_head=$(git rev-parse HEAD)"
echo "nfrepo_tracked_dirty=$(git status --porcelain --untracked-files=no | wc -l)"
echo "demo127_untracked_status:"; git status --porcelain -- builds/demo127/ | head -5
