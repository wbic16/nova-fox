#!/bin/bash
echo "== by exact Lite size 1688448 =="
find ~/nf-env ~/nf-repo ~ -maxdepth 6 -type f -size 1688448c 2>/dev/null | head -10
echo "== demo34 dirs =="
find ~/nf-env ~/nf-repo -maxdepth 5 -type d -name '*demo34*' 2>/dev/null | head -10
