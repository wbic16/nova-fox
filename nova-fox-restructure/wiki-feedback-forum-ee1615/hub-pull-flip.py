#!/usr/bin/env python3
# Runs ON the hub: flip ONE scroll's first line in a feedback book copy.
# Usage: hub-pull-flip.py <in> <out> <coord> <from> <to>
import hashlib, sys

LEVEL_BYTES = [0x01, 0x1F, 0x1E, 0x1D, 0x1C, 0x1A, 0x19, 0x18, 0x17]
BYTE_TO_DIM = {b: i for i, b in enumerate(LEVEL_BYTES)}
def parse_coord(s):
    parts = s.replace("/", ".").split(".")
    assert len(parts) == 9, s
    return tuple(int(p) for p in parts)
def fmt(c): return f"{c[0]}.{c[1]}.{c[2]}/{c[3]}.{c[4]}.{c[5]}/{c[6]}.{c[7]}.{c[8]}"
def implode(scrolls):
    items = sorted(((parse_coord(k), v) for k, v in scrolls.items()))
    out = bytearray(); state = [1]*9
    for target, text in items:
        for lvl in range(9):
            while state[lvl] < target[lvl]:
                out.append(LEVEL_BYTES[lvl]); state[lvl] += 1
                for j in range(lvl+1, 9): state[j] = 1
        assert tuple(state) == target
        out += text.encode()
    return bytes(out)
def explode(data):
    scrolls, state, buf = {}, [1]*9, bytearray()
    for b in data:
        dim = BYTE_TO_DIM.get(b)
        if dim is None: buf.append(b)
        else:
            if buf: scrolls[fmt(tuple(state))] = buf.decode("utf-8"); buf = bytearray()
            state[dim] += 1
            for j in range(dim+1, 9): state[j] = 1
    if buf: scrolls[fmt(tuple(state))] = buf.decode("utf-8")
    return scrolls
def sha(b): return hashlib.sha256(b).hexdigest()

src_path, out_path, coord, frm, to = sys.argv[1:6]
data = open(src_path, "rb").read()
print("before:", len(data), sha(data))
scrolls = explode(data)
assert implode(scrolls) == data, "book not canonical"
assert coord in scrolls, f"no scroll at {coord}"
old = scrolls[coord]
assert old.split("\n", 1)[0] == frm, f"first line is {old.split(chr(10),1)[0]!r}, want {frm!r}"
scrolls[coord] = to + old[len(frm):]
book = implode(scrolls)
back = explode(book)
assert back == scrolls
for k, v in explode(data).items():
    if k != coord: assert back[k] == v, f"untouched scroll changed: {k}"
open(out_path, "wb").write(book)
print(f"flipped {coord}: {frm} -> {to}; after:", len(book), sha(book))
