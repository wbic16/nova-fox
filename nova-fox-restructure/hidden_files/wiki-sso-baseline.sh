#!/bin/bash
# Baseline test run on pristine 0210aaa in the reader worktree.
set -u
cd ~/phext-lattice-reader
git rev-parse --short HEAD
git status --short | head -3
source ~/.cargo/env 2>/dev/null || export PATH="$HOME/.cargo/bin:$PATH"
cargo test 2>&1 | grep -E "^test result|running [0-9]+ test|error" | head -20
