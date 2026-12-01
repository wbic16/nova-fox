#!/bin/bash
set +e
date -Is; echo "unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
A=~/nf-ship-ee1734/builds/demo168/assets/1734; B=~/nf-build-ee1736/builds/demo169/assets/1734
ls -d "$A" "$B" 2>&1
diff -rq "$A" "$B" 2>&1; echo "diff_count=$(diff -rq "$A" "$B" 2>&1 | wc -l)"
