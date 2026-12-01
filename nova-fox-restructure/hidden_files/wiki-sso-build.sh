#!/bin/bash
# Build the release phext-edit binary on the hub.
set -eu
cd ~/phext-lattice-reader
source ~/.cargo/env 2>/dev/null || export PATH="$HOME/.cargo/bin:$PATH"
cargo build --release --bin phext-edit 2>&1 | tail -2
ls -la target/release/phext-edit
sha256sum target/release/phext-edit
