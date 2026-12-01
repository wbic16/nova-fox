#!/bin/bash
rm -f ~/nf-env/areas/p5realms/engine/integration/diag-boot.mjs
echo "--- files in p5realms integration not in demo46:"
comm -23 <(ls ~/nf-env/areas/p5realms/engine/integration | sort) <(ls ~/nf-repo/builds/demo46 | sort)
echo "--- files in demo46 not in p5realms integration:"
comm -13 <(ls ~/nf-env/areas/p5realms/engine/integration | sort) <(ls ~/nf-repo/builds/demo46 | sort)
cd ~/nf-repo && git fetch origin exo 2>&1 | tail -1
git log --oneline origin/exo -3
ls builds | grep -E "^demo[0-9]+$" | sort -t o -k2 -n | tail -4
git ls-remote origin exo
