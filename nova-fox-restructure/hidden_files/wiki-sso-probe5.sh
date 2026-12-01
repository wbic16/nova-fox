#!/bin/bash
# Read the SSO machinery in src/oauth.rs.
set -u
F=~/phext-lattice-reader/src/oauth.rs
echo "== file size =="
wc -l "$F"
echo
echo "===== lines 160-420 (SSO config struct + assertion) ====="
sed -n '160,420p' "$F"
