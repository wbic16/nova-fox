#!/bin/bash
# Reader page rendering + shell static sign-in surfaces, in context.
set -u
F=~/phext-lattice-reader/src/bin/phext_edit.rs
echo "===== lines 1405-1480 (reader_pages) ====="
sed -n '1405,1480p' "$F"
echo
echo "===== lines 1540-1580 (reader_page signin link area) ====="
sed -n '1540,1580p' "$F"
