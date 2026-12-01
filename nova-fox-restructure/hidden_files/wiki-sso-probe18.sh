#!/bin/bash
# Reader integration test setup: how the in-process server + gate are built.
set -u
F=~/phext-lattice-reader/src/bin/phext_edit.rs
echo "===== lines 14330-14425 (reader test setup) ====="
sed -n '14330,14425p' "$F"
