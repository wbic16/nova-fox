#!/usr/bin/env python3
# Runs ON the hub: drop the EE 1543 verification-note scrolls from the
# live feedback book copy; every other scroll byte-identical.
import hashlib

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
        assert tuple(state) == target, (state, target)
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

data = open("/home/wbic16/feedback-cleanup-ee1543.phext","rb").read()
print("before:", len(data), sha(data))
scrolls = explode(data)
assert implode(scrolls) == data, "book not canonical"
print("scrolls:", {k: len(v) for k, v in scrolls.items()})
drop = [k for k, v in scrolls.items() if "EE1543 verification note" in v]
print("dropping:", drop)
assert len(drop) == 3, drop
for k in drop: del scrolls[k]
book = implode(scrolls)
back = explode(book)
assert back == scrolls
assert not any("EE1543 verification note" in v for v in back.values())
assert "PENDING" in back["1.1.1/1.1.1/1.1.1"], "home scroll keeps its pending-lane text"
open("/home/wbic16/feedback-cleaned-ee1543.phext","wb").write(book)
print("after:", len(book), sha(book))
print("CLEANUP CHECKS PASS")
