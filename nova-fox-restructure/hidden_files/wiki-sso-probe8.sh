#!/bin/bash
# session_view + consumer round-trip test in oauth.rs.
set -u
F=~/phext-lattice-reader/src/oauth.rs
echo "===== lines 1725-1805 (session_view) ====="
sed -n '1725,1805p' "$F"
echo
echo "===== lines 4030-4115 (novafoxwiki consumer test) ====="
sed -n '4030,4115p' "$F"
