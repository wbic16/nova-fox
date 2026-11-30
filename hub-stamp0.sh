#!/bin/bash
cd /home/wbic16/nf-repo/builds/demo24 || exit 1
echo "EE now: $(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))  ($(date '+%H:%M:%S %Z'))"
grep -rn 'NF_SHIP_EE' --include='*.js' --include='*.html' --include='*.py' . | grep -v index.html | head -5
grep -c 'NF_SHIP_EE' index.html
ls /home/wbic16/nf-repo/docs/ | head; ls /home/wbic16/nf-repo/SHIP-REPORT.md 2>/dev/null; ls /home/wbic16/nf-repo/docs/SHIP-REPORT.md 2>/dev/null
git -C /home/wbic16/nf-repo status --porcelain | head -8
