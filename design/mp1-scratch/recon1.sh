#!/bin/bash
# MP-1 recon: environment, areas, gateway source, W-3 workspace
echo "=== whoami/home ==="; whoami; echo $HOME
echo "=== nf-env ==="; ls /home/wbic16/nf-env/
echo "=== areas ==="; ls /home/wbic16/nf-env/areas/
echo "=== nf-env scripts ==="; ls /home/wbic16/nf-env/*.sh 2>/dev/null
echo "=== home dirs of interest ==="; ls -d /home/wbic16/*/ 2>/dev/null | head -60
echo "=== w3 dirs ==="; ls -d /home/wbic16/*w3* /home/wbic16/*gw* /home/wbic16/*gateway* 2>/dev/null
echo "=== nf-repo status ==="; cd /home/wbic16/nf-repo 2>/dev/null && git log --oneline -3 && git status --short | head -5
echo "=== exo head ==="; cd /home/wbic16/nf-repo 2>/dev/null && git ls-remote origin exo 2>/dev/null | head -2
