#!/bin/bash
set -u
T=~/nf-build-ee1747/builds/demo171/test3.mjs
grep -n "the rush runs its locked line" "$T"; grep -n "the rush travels <= 4 cells" "$T"; grep -n "the fight lasts at least 60" "$T"
