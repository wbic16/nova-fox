#!/bin/bash
set +e
echo "=== CONSUMER EE1618 LAND PUSH (gates green: unit 2205/0, Jenkins #126 SUCCESS 265/0) ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-consumer-ee1618 || exit 1
echo "head=$(git rev-parse HEAD) branch=$(git branch --show-current) status=$(git status --porcelain | wc -l)"
git fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "origin_exo_before_push=$(git rev-parse origin/exo)"
git push origin HEAD:exo 2>&1; echo "push_exit=$?"
echo "lsremote_after=$(git ls-remote origin exo)"
echo "=== LAND PUSH DONE ==="
