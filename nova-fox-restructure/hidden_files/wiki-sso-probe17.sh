#!/bin/bash
# index_page + GATE slots + integration test server spawn.
set -u
F=~/phext-lattice-reader/src/bin/phext_edit.rs
echo "===== lines 1880-1925 (index_page) ====="
sed -n '1880,1925p' "$F"
echo
echo "===== GATE_OPEN / GATE_SHUT defs ====="
grep -n "GATE_OPEN\|GATE_SHUT" "$F" | head -6
echo
echo "===== test server spawn (Command) ====="
grep -n "Command::new\|fn spawn\|current_exe\|env(" "$F" | sed -n '1,25p'
