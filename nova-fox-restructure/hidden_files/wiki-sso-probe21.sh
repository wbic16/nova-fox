#!/bin/bash
# Locate all test_consumer definitions in oauth.rs.
set -u
F=~/phext-lattice-reader/src/oauth.rs
grep -n "fn test_consumer" "$F"
for ln in $(grep -n "fn test_consumer" "$F" | cut -d: -f1); do
  echo "--- around line $ln"
  sed -n "$((ln-6)),$((ln+30))p" "$F"
done
