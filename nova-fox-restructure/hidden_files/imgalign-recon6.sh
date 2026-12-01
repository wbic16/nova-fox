#!/bin/bash
# Runs ON the hub: find the wikibox checkout + grep for the promise passage.
set -u
ls -d /home/wbic16/*wikibox* /home/wbic16/*phext-lattice* 2>/dev/null
for d in /home/wbic16/wikibox /home/wbic16/phext-lattice-wikibox; do
  [ -d "$d" ] && echo "found: $d"
done
find /home/wbic16 -maxdepth 2 -name "build-wiki.py" 2>/dev/null
grep -rn "heart is a promise" /home/wbic16 --include="*.py" --include="*.md" -l 2>/dev/null | head -5
