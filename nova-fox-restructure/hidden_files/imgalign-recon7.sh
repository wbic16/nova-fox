#!/bin/bash
# Runs ON the hub: targeted greps on awsbox wiki files only.
set -u
ssh -o BatchMode=yes wbic16@100.78.221.38 '
for f in ~/nova-fox-wiki/data/wiki.phext.bak-ee1193 ~/nova-fox-wiki/data/wiki.phext.bak-ee1224 ~/nova-fox-wiki/src/build-wiki.py; do
  echo "== $f"
  grep -c "promise" "$f" 2>/dev/null || echo "no match / no file"
done
ls ~/nova-fox-wiki/src/
ls ~/nova-fox-wiki-launch/ 2>/dev/null | head
'
