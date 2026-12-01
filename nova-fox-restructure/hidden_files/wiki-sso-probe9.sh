#!/bin/bash
# Sign-in surfaces in phext_edit.rs: reader link, shell auth JS, static splash.
set -u
F=~/phext-lattice-reader/src/bin/phext_edit.rs
echo "===== reader_page signature + Sign in link ====="
grep -n "fn reader_page\|Sign in\|?edit" "$F" | head -30
echo
echo "===== lines 11550-11630 (shell auth JS) ====="
sed -n '11550,11630p' "$F"
