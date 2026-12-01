#!/bin/bash
cd ~/nf-repo/builds/demo96 || exit 9
grep -n "thicket: the intro card\|thicket: its mesh" test3.mjs
sed -n '7020,7045p' test3.mjs
