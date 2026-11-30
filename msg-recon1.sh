#!/bin/bash
cd ~/nf-repo || exit 1
git fetch origin 2>&1 | tail -2
echo "== HEAD =="
git log --oneline -3 origin/exo
git rev-parse origin/exo
echo "== builds dirs =="
ls builds/ | sort
echo "== nf-env =="
ls ~/nf-env/
echo "== registry =="
sed -n '1,80p' docs/SCROLL-REGISTRY.md
