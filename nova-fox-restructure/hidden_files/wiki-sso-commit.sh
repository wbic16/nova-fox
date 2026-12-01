#!/bin/bash
# Check the oauth.rs diff is empty, run SSO-focused lib tests, commit + push.
set -u
cd ~/phext-lattice-reader
echo "== diff stat =="
git diff --stat
echo "== oauth.rs diff (should be empty) =="
git diff src/oauth.rs | head -20
source ~/.cargo/env 2>/dev/null || export PATH="$HOME/.cargo/bin:$PATH"
echo "== SSO-focused lib tests =="
cargo test --lib sso 2>&1 | grep -E "^test .*sso|test result" | head -30
