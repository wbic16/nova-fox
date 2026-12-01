#!/bin/bash
# Dump all sso-related code in phext_edit.rs with line numbers.
set -u
F=~/phext-lattice-reader/src/bin/phext_edit.rs
echo "== all lines matching sso (case-insensitive) =="
grep -n -i "sso" "$F"
echo
echo "== env vars read by the binary (env::var) =="
grep -n "env::var" "$F" | head -60
