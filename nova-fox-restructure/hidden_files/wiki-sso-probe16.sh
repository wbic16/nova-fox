#!/bin/bash
# Root shell serve site + reader integration tests + harness.
set -u
F=~/phext-lattice-reader/src/bin/phext_edit.rs
echo "===== INDEX_HTML uses ====="
grep -n "INDEX_HTML" "$F" | head -20
echo
echo "===== lines 2500-2545 (after phext_link route) ====="
sed -n '2500,2545p' "$F"
echo
echo "===== reader tests 14420-14500 ====="
sed -n '14420,14500p' "$F"
