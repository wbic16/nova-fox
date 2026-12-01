#!/bin/bash
# Wiki repair recon 2 (EE 1536) — read-only, runs ON the hub.
set -u
echo "== candidate phext-lattice clones =="
for d in ~/phext-lattice ~/phext-lattice-repo ~/src/phext-lattice /source/phext-lattice; do
  [ -d "$d" ] && echo "FOUND $d"
done
ls ~ | head -60
echo "== find phext-edit sources =="
find ~ -maxdepth 4 -name "*.rs" -path "*phext-edit*" 2>/dev/null | head
find ~ -maxdepth 3 -type d -name "phext-lattice" 2>/dev/null
