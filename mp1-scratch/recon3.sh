#!/bin/bash
echo "=== nf-env/jenkins ==="; ls /home/wbic16/nf-env/jenkins/ 2>/dev/null | head
echo "=== nf-area.sh ==="; cat /home/wbic16/nf-env/bin/nf-area.sh
echo "=== ports registry ==="; cat /home/wbic16/nf-env/registry/ports.tsv 2>/dev/null | tail -15
echo "=== w3keys probe files ==="; ls /home/wbic16/nf-env/areas/w3keys/builds/demo58/ 2>/dev/null | head -30; ls /home/wbic16/nf-env/areas/w3keys/*.mjs /home/wbic16/nf-env/areas/w3keys/*.py 2>/dev/null | head
echo "=== w3 area top ==="; ls /home/wbic16/nf-env/areas/w3keys/ | head -20
echo "=== demo58 files (in w5 area) ==="; ls /home/wbic16/nf-env/areas/w5-shiplog/builds/demo58/ | head -40
echo "=== sq binary ==="; which sq; sq version 2>/dev/null | head -2
echo "=== node ==="; node --version; python3 --version
