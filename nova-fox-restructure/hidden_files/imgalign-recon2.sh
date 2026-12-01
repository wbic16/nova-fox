#!/bin/bash
# Runs ON the hub: compare hub art/ covers with the VM originals; inspect book structure via awsbox.
set -u
echo "=== HUB nf-repo art/ hashes ==="
sha256sum /home/wbic16/nf-repo/art/cover.png /home/wbic16/nf-repo/art/cover.jpg /home/wbic16/nf-repo/art/cover-original.webp /home/wbic16/nf-repo/art/thumbnail.jpg 2>/dev/null
stat -c"%n %s" /home/wbic16/nf-repo/art/cover.png /home/wbic16/nf-repo/art/cover.jpg /home/wbic16/nf-repo/art/cover-original.webp
echo "(VM originals: png 9b69102e35fd... 3160399B; jpg 4509036b850d... 622811B; webp 8ef947bdf814... 624710B)"
echo "=== AWSBOX: heart source + book scroll map ==="
ssh -o BatchMode=yes wbic16@100.78.221.38 '
sha256sum ~/nova-fox-wiki/src/nova-fox-heart.jpg; stat -c%s ~/nova-fox-wiki/src/nova-fox-heart.jpg
python3 - <<PYEOF
import re
data = open("/home/wbic16/nova-fox-wiki/data/wiki.phext","rb").read()
print("book bytes:", len(data))
# phext delimiters: \x01 library .. \x08 scroll (ascending breaks); split keeping structure
# Walk bytes, track coordinate by counting breaks; simpler: split on \x08 (scroll break) is wrong order.
# Use libphext-style parse: delimiters \x01-\x08 increment dims from last to first.
dims = [1,1,1,1,1,1,1,1,1]  # L,S,B,Se,Sc,Vo... we track via breaks
# coordinate order in phext text form: library.shelf.book / series.scroll.section? Use raw: breaks reset lower dims.
coord = [1,1,1, 1,1,1, 1,1,1]
scrolls = []
cur = bytearray()
def emit():
    scrolls.append((tuple(coord), bytes(cur)))
DELIMS = {0x01:0,0x02:1,0x03:2,0x04:3,0x05:4,0x06:5,0x07:6,0x08:7,0x09:8}
# phext: \x01 is the HIGHEST (library) per libphext? Print empirically: just record segments between any delim run.
segs = []
cur = bytearray(); curd = None
for b in data:
    if 1 <= b <= 9:
        segs.append((curd, bytes(cur))); cur = bytearray(); curd = b
    else:
        cur.append(b)
segs.append((curd, bytes(cur)))
print("segments:", len(segs))
for i,(d,s) in enumerate(segs):
    head = s[:60].replace(b"\n", b" ")
    print(i, "delim_before=", d, "len=", len(s), "head=", head[:60])
PYEOF
'
