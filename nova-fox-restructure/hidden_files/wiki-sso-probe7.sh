#!/bin/bash
# Route dispatch + provider sso() handler in oauth.rs.
set -u
F=~/phext-lattice-reader/src/oauth.rs
echo "===== lines 1620-1700 (route dispatch) ====="
sed -n '1620,1700p' "$F"
echo
echo "===== lines 1805-1930 (fn sso — provider mint) ====="
sed -n '1805,1930p' "$F"
