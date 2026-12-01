#!/bin/bash
# Run the full test suite on the sso-signin branch.
set -u
cd ~/phext-lattice-reader
git branch --show-current
source ~/.cargo/env 2>/dev/null || export PATH="$HOME/.cargo/bin:$PATH"
cargo test 2>&1 | grep -E "^test result|running [0-9]+ test|^error|FAILED|panicked" | head -25
