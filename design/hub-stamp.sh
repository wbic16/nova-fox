#!/bin/bash
cd /home/wbic16/nf-repo/builds/demo24 || exit 1
EE=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))
echo "stamping EE $EE"
python3 - "$EE" <<'EOF'
import sys
from pathlib import Path
ee = sys.argv[1]
p = Path("game3.js"); s = p.read_text()
assert s.count("NF_SHIP_EE:974") == 1
p.write_text(s.replace("NF_SHIP_EE:974", f"NF_SHIP_EE:{ee}", 1))
print(f"game3.js: NF_SHIP_EE:974 -> NF_SHIP_EE:{ee}")
EOF
# probe header accuracy (was written with an estimated epoch)
sed -i "s/everything-ship feature probe (EE ~991)/everything-ship feature probe (EE $EE)/" probe-features.mjs
python3 build3.py
echo "token NF_SHIP_EE:$EE occurrences in index: $(grep -o "NF_SHIP_EE:$EE" index.html | wc -l)"
echo "old token occurrences: $(grep -o 'NF_SHIP_EE:974' index.html | wc -l)"
sha256sum index.html
node test3.mjs 2>&1 | tail -1
