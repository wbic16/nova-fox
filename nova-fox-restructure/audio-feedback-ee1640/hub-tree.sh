#!/bin/bash
set -u
cd ~/nf-cadence-wt || exit 10
printf 'ROOT LIST\n'; find . -maxdepth 2 -type d | sort | sed -n '1,160p'
printf '\nAUDIO FILES\n'; find audio -maxdepth 3 -type f -printf '%p %s\n' 2>/dev/null | sort | sed -n '1,260p'
printf '\nDEMO142 FILES\n'; find builds/demo142 -maxdepth 2 -type f -printf '%p %s\n' | sort | sed -n '1,260p'
printf '\nGIT LS CHARACTER\n'; git ls-files | grep -Ei 'character|audio/' | sed -n '1,260p'
printf '\nCOPY TREE\n'; sed -n '1,240p' copy-tree.sh 2>/dev/null || true
printf '\nGATE RULES\n'; sed -n '1,220p' cadence/GATE-RULES.md 2>/dev/null || true
