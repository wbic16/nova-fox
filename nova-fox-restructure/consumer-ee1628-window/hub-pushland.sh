#!/bin/bash
set +e
echo "=== CONSUMER EE1628 LAND PUSH (gates green) ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-consumer-ee1628 || exit 1
echo "head=$(git rev-parse HEAD) branch=$(git branch --show-current) status=$(git status --porcelain | wc -l)"
git fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "origin_exo_before_push=$(git rev-parse origin/exo)"
git push origin HEAD:exo 2>&1; echo "push_exit=$?"
echo "lsremote_after=$(git ls-remote origin exo)"
echo "=== LAND PUSH DONE ==="
