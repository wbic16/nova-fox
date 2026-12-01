#!/bin/bash
set +e
D=~/nf-build-ee1690/builds/demo159
echo "=== test3.mjs 745-850 (guardian wheel test + stubs) ==="
sed -n '745,850p' $D/test3.mjs
echo "=== DIAG17 DONE ==="
