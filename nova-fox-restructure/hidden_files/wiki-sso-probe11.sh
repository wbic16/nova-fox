#!/bin/bash
# Static sign-in surfaces in the shell HTML: banner + splash contexts.
set -u
F=~/phext-lattice-reader/src/bin/phext_edit.rs
echo "===== lines 10390-10460 (banner links) ====="
sed -n '10390,10460p' "$F"
echo
echo "===== lines 10500-10570 (splash dialog) ====="
sed -n '10500,10570p' "$F"
