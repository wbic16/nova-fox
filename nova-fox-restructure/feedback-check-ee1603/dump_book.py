#!/usr/bin/env python3
# Runs ON the hub: explode a phext book and dump every scroll, verbatim.
import hashlib, sys

LEVEL_BYTES = [0x01, 0x1F, 0x1E, 0x1D, 0x1C, 0x1A, 0x19, 0x18, 0x17]
BYTE_TO_DIM = {b: i for i, b in enumerate(LEVEL_BYTES)}
def fmt(c): return f"{c[0]}.{c[1]}.{c[2]}/{c[3]}.{c[4]}.{c[5]}/{c[6]}.{c[7]}.{c[8]}"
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

path = sys.argv[1]
data = open(path, "rb").read()
print(f"BOOK: {path} bytes={len(data)} sha256={hashlib.sha256(data).hexdigest()}")
scrolls = explode(data)
print(f"SCROLLS: {len(scrolls)}")
for coord in sorted(scrolls):
    print(f"===== {coord} =====")
    print(scrolls[coord])
    print(f"===== END {coord} =====")
