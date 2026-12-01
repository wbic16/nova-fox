#!/bin/bash
set +e
D=~/nf-build-ee1690/builds/demo159
echo "=== test3.mjs guardian/boss tests ==="
grep -n "guardian\|boss" $D/test3.mjs | head -40
echo "=== how tests drive subspace ticks (player stub) ==="
grep -n "sub.tick\|\.tick(" $D/test3.mjs | head -10
echo "=== DIAG16 DONE ==="
