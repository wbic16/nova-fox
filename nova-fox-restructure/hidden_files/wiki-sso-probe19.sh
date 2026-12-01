#!/bin/bash
# locked_gate def, index_page test gate, exact span bytes.
set -u
F=~/phext-lattice-reader/src/bin/phext_edit.rs
echo "===== locked_gate definition ====="
grep -n "fn locked_gate" "$F"
sed -n "$(grep -n 'fn locked_gate' "$F" | head -1 | cut -d: -f1),+12p" "$F"
echo
echo "===== lines 14190-14240 (index_page tests) ====="
sed -n '14190,14240p' "$F"
echo
echo "===== exact span bytes (sed -n with line numbers) ====="
sed -n '10424,10444p' "$F" | cat -n
sed -n '10534,10540p' "$F" | cat -n
