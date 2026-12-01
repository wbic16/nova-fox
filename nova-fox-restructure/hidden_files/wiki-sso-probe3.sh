#!/bin/bash
# Pull the SSO consumer flow code sections.
set -u
F=~/phext-lattice-reader/src/bin/phext_edit.rs
echo "===== lines 2370-2520 (request routing, SSO consumer start) ====="
sed -n '2370,2520p' "$F"
echo
echo "===== sso_consumer_endpoint definition ====="
grep -n "sso_consumer_endpoint\|fn sso\|sso_url\|SSO" "$F" | head -40
