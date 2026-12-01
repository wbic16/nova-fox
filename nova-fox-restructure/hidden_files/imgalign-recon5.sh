#!/bin/bash
# Runs ON the hub: print the front scroll (scroll 1) verbatim + scroll sizes.
set -u
python3 - <<'PYEOF'
data = open("/home/wbic16/wiki-work.phext","rb").read()
parts = data.split(b"\x1a")
print("total segments:", len(parts))
for i,p in enumerate(parts):
    print("seg", i, "len", len(p), "first line:", p[:70].replace(b"\n",b" ")[:70])
print("="*70)
print(parts[0].decode("utf-8", "replace"))
PYEOF
