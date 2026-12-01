#!/bin/bash
set +e
cd ~/nf-repo/builds/demo98 || exit 9
grep -n "flicker: one Star Lance\|flicker: it rises with 2 hp\|wisp.*Lance\|hp, always" test3.mjs | head
sed -n '/== THE FLICKER ==/,/fight-clock/p' test3.mjs | head -n 90
