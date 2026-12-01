#!/bin/bash
# Wiki repair recon 3 (EE 1536) — read-only, hub. Find the phext-edit wiki shell source.
set -u
for d in ~/work/phext-lattice ~/scrollspace-work/phext-lattice ~/scrollspace-build/phext-lattice; do
  echo "== $d =="
  [ -d "$d/.git" ] || { echo "no .git"; continue; }
  ( cd "$d" && echo "HEAD: $(git rev-parse HEAD)" && git log --oneline -3 )
done
echo "== grep for wiki shell markers in ~/work/phext-lattice =="
cd ~/work/phext-lattice 2>/dev/null || exit 0
grep -rln "api/wiki\|wiki shell\|WikiShell\|catalog" --include='*.rs' . 2>/dev/null | head -20
echo "== crates / bins =="
ls
find . -maxdepth 3 -name 'Cargo.toml' | head -20
