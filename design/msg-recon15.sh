#!/bin/bash
cd ~/nf-env/areas/demo43/engine/integration || exit 1
wc -l probe-1034.mjs probe-1037.mjs
echo "== token/login in probes =="
grep -n "token\|np_token\|localStorage\|nova-phox" probe-1034.mjs | head -20
echo "== how probe-1034 crafts (real path) =="
grep -n "openRift\|KeyC\|chisel\|dispatchKey\|Input\." probe-1034.mjs | head -25
echo "== scroll read in probe =="
grep -n "api/v2/select\|fetch(" probe-1034.mjs | head -10
