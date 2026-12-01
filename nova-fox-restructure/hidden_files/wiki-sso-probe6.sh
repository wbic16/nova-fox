#!/bin/bash
# Consumer endpoint + SSO routes in oauth.rs.
set -u
F=~/phext-lattice-reader/src/oauth.rs
echo "===== lines 540-700 (consumer endpoint + validation) ====="
sed -n '540,700p' "$F"
echo
echo "===== route dispatch for /api/auth/sso ====="
grep -n "auth/sso" "$F"
