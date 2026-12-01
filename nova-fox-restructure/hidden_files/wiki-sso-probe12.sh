#!/bin/bash
# Agent mint shape + provider DNS from the hub.
set -u
F=~/phext-lattice-reader/src/oauth.rs
echo "===== oauth.rs lines 2023-2110 (agent mint) ====="
sed -n '2023,2110p' "$F"
echo
echo "===== phext_edit.rs lines 5540-5575 (agent mint handler) ====="
sed -n '5540,5575p' ~/phext-lattice-reader/src/bin/phext_edit.rs
echo
echo "===== DNS from hub ====="
for h in phext.tech edit.phext.io fox.phext.io; do printf "%s -> " "$h"; dig +short "$h" A | tr '\n' ' '; echo; done
echo "== hub hostname =="
hostname
