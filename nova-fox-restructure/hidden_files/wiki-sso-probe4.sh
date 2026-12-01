#!/bin/bash
# Find the OAuth/SSO implementation across the whole crate.
set -u
cd ~/phext-lattice-reader
echo "== files under src =="
find src -name "*.rs" | head -30
echo
echo "== sso_consumer_endpoint across crate =="
grep -rn "sso_consumer_endpoint" src/ | head
echo
echo "== 'consumer' mentions across crate =="
grep -rln "consumer" src/ | head
echo
echo "== assertion mentions =="
grep -rn "assertion" src/ --include=*.rs -l
echo
echo "== SSO env/config names =="
grep -rn "PHEXT_SSO\|SSO_URL\|sso_audience\|audience" src/ --include=*.rs | grep -v "^src/bin/phext_edit.rs:7[0-9][0-9][0-9]" | head -40
