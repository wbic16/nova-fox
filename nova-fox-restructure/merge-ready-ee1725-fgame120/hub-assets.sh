#!/bin/bash
set +e
echo "===ASSETS SUPPLEMENT EE==="
date -Is; echo "unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
echo "--- ship demo164 assets/1717 vs build demo165 assets/1717 ---"
ls -d ~/nf-ship-ee1717/builds/demo164/assets/1717 ~/nf-build-ee1721/builds/demo165/assets/1717 2>&1
diff -rq ~/nf-ship-ee1717/builds/demo164/assets/1717 ~/nf-build-ee1721/builds/demo165/assets/1717 2>&1 | head -100
echo "diff_count=$(diff -rq ~/nf-ship-ee1717/builds/demo164/assets/1717 ~/nf-build-ee1721/builds/demo165/assets/1717 2>&1 | wc -l)"
echo "--- same-worktree demo164 assets ---"
ls ~/nf-build-ee1721/builds/demo164/assets 2>&1 | head -20
ls ~/nf-build-ee1721/builds/demo165/assets 2>&1 | head -20
echo "===DONE==="
