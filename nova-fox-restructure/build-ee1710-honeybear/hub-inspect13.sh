#!/bin/bash
set -u
D=~/nf-build-ee1710/builds/demo163
grep -n "stalker at full pace closes two cells\|recoil displaces the body measurably\|stacked pursuit moves exactly the cap\|over the following ticks the body gives" "$D/test3.mjs"
