#!/bin/bash
set +e
cd ~/nf-repo || exit 1
git show 2bbf88d1423f593cc36a27bcb2af17cf9e0e43e2:builds/demo154/test3.mjs > /tmp/close1668_test3.mjs
echo "=== ExoSand MICRO-OPT block section ==="
awk 'NR>=14011 && NR<14250' /tmp/close1668_test3.mjs | head -240
echo "=== counts in block from line 14011 to next top-level block header ==="
python3 - <<'PY'
lines=open('/tmp/close1668_test3.mjs').read().splitlines()
start=None
for i,l in enumerate(lines):
    if 'ExoSand MICRO-OPT + GRAINS' in l:
        start=i; break
print("block_start_line_1based:", start+1 if start is not None else None)
end=len(lines)
for j in range(start+1, len(lines)):
    if lines[j].startswith('// ----------') and 'MICRO-OPT' not in lines[j]:
        end=j; break
print("block_end_line_1based_exclusive:", end+1)
block="\n".join(lines[start:end])
print("block_lines:", end-start)
import re
for pat in ['check(', 'assert', 'pin', 'ExoSand', 'sandGrain']:
    print(f"block '{pat}':", block.count(pat))
# list check/assert lines
for k in range(start,end):
    if 'check(' in lines[k] or 'assert' in lines[k]:
        print(k+1, lines[k].strip()[:200])
PY
