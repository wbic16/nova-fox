#!/bin/bash
# Runs ON the hub: pull a working copy of the book; inspect media format + front scroll.
set -u
scp -q -o BatchMode=yes wbic16@100.78.221.38:/home/wbic16/nova-fox-wiki/data/wiki.phext /home/wbic16/wiki-work.phext
sha256sum /home/wbic16/wiki-work.phext
echo "=== tooling ==="
which sq phext_cli 2>/dev/null; python3 -c "import phext; print('py-phext OK', phext.__file__)" 2>&1 | head -1
echo "=== media scroll header (tail segment) ==="
python3 - <<'PYEOF'
data = open("/home/wbic16/wiki-work.phext","rb").read()
i = data.find(b"phext-binary")
print("phext-binary at byte", i)
print(repr(data[i-120:i+200]))
# front scroll: first scroll of the book = text up to first scroll-break sequence.
# Find heart references in the text region
t = data[:11465]
for kw in [b"heart", b"![", b"9.9.9", b"promise"]:
    idx = 0
    while True:
        j = t.find(kw, idx)
        if j < 0: break
        print(kw, "at", j, ":", repr(t[max(0,j-40):j+90]))
        idx = j + 1
PYEOF
