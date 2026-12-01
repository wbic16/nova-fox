#!/bin/bash
# Runs ON the hub: byte-level structure of the book text region.
set -u
python3 - <<'PYEOF'
data = open("/home/wbic16/wiki-work.phext","rb").read()
for kw in [b"promise", b"Promise", b"Recent updates", b"Feedback", b"heart is"]:
    idx = 0; hits = []
    while True:
        j = data.find(kw, idx)
        if j < 0: break
        hits.append(j); idx = j + 1
    print(kw, hits[:8])
j = data.find(b"Recent updates")
print("bytes before 'Recent updates':", data[j-40:j].hex(" "), repr(data[j-40:j]))
j = data.find(b"promise")
if j >= 0:
    print("promise context:", repr(data[j-160:j+80]))
# histogram of control bytes in first 11465 bytes
from collections import Counter
c = Counter(b for b in data[:11465] if b < 0x20 and b not in (0x0a,))
print("control byte histogram (text region):", sorted(c.items()))
PYEOF
