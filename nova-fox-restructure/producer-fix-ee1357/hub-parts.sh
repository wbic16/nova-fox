#!/bin/bash
set +e
cd ~/nf-repo/builds/demo73 || exit 1
echo "--- lines 335-375 numbered ---"
awk 'NR>=335 && NR<=375 {printf "%d: %s\n", NR, $0}' build3.py
echo "--- lines 418-435 numbered ---"
awk 'NR>=418 && NR<=435 {printf "%d: %s\n", NR, $0}' build3.py
echo "--- python parse parts count ---"
python3 - <<'PY'
import ast
src=open("build3.py").read()
# crude: count PART_NAMES
import re
m=re.search(r"PART_NAMES = \[(.*?)\]", src, re.S)
print("PART_NAMES raw:", m.group(0) if m else None)
names=re.findall(r'"([^"]+)"', m.group(1)) if m else []
print("PART_NAMES count:", len(names), names)
PY
