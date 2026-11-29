#!/bin/bash
ls ~/nf-env/
cd ~/nf-repo || exit 1
git fetch origin exo -q
git log --oneline -8 origin/exo
echo ---BUILDS---
ls builds/
echo ---HEAD---
git rev-parse origin/exo
