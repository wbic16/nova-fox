#!/bin/bash
echo "=== origin/exo recent ==="; cd /home/wbic16/nf-repo && git fetch origin exo --quiet 2>&1 | head -2; git log --oneline origin/exo -12
echo "=== builds at head ==="; git ls-tree --name-only origin/exo builds/ | tail -8
echo "=== w3-gw ==="; ls -la /home/wbic16/w3-gw/; find /home/wbic16/w3-gw -maxdepth 2 -type d | head -20
echo "=== w3keys area ==="; ls /home/wbic16/nf-env/areas/w3keys/ 2>/dev/null; ls /home/wbic16/nf-env/areas/w3keys/builds 2>/dev/null
echo "=== nf-env bin ==="; ls /home/wbic16/nf-env/bin/
echo "=== ENVIRONMENT.md ==="; head -80 /home/wbic16/nf-env/ENVIRONMENT.md
