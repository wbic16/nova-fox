#!/usr/bin/env python3
# Runs ON the hub: merge the EE 1537 content build into the LIVE awsbox books.
# wiki.phext: builder's 12 content scrolls + live book's 4 media scrolls.
# feedback.phext: builder's new home scroll + live runtime entry preserved.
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
        assert tuple(state) == target, (state, target)
        bad = [b for b in text.encode() if b in BYTE_TO_DIM]
        assert not bad, f"delimiter bytes in scroll {fmt(target)}"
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

# ---------- wiki.phext ----------
live = open("/home/wbic16/wiki-live-ee1537.phext","rb").read()
print("live wiki.phext:", len(live), sha(live))
assert sha(live) == "96fbc827122e2fdd1b6ddde74b47c4cdb391b0d4e6c69cb8a516ca796b91970c", "live book hash drift"
live_s = explode(live)
assert implode(live_s) == live, "live book not canonical"
print("live scrolls:", len(live_s), sorted(live_s))

built = open("/home/wbic16/nova-fox-wiki-build-ee1537/wiki.phext","rb").read()
print("built wiki.phext:", len(built), sha(built))
assert sha(built) == "8c5e8d594d43d243bd27470c57ad13ce37c62efe0454537e72b630170008d7ef", "built book hash drift"
built_s = explode(built)
print("built scrolls:", len(built_s), sorted(built_s))

MEDIA = ["9.9.9/9.9.9/1.1.1", "9.9.9/9.9.9/1.1.2", "9.9.9/9.9.9/1.2.1", "9.9.9/9.9.9/1.2.2"]
for m in MEDIA: assert m in live_s, f"media scroll missing from live: {m}"
STUBS = [f"1.1.1/1.1.{n}/1.1.1" for n in (5,6,7,8,9,10)]
for s in STUBS:
    assert s in live_s, f"stub not in live: {s}"
    assert s not in built_s, f"stub still in built: {s}"

merged = dict(built_s)
for m in MEDIA: merged[m] = live_s[m]
assert len(merged) == 16, len(merged)
book = implode(merged)
back = explode(book)
assert back == merged
for m in MEDIA: assert back[m] == live_s[m], f"media changed: {m}"
for s in STUBS: assert s not in back, f"stub survived: {s}"
open("/home/wbic16/wiki-merged-ee1537.phext","wb").write(book)
print("MERGED wiki.phext:", len(book), sha(book))

# ---------- feedback.phext ----------
flive = open("/home/wbic16/feedback-live-ee1537.phext","rb").read()
print("live feedback.phext:", len(flive), sha(flive))
flive_s = explode(flive)
assert implode(flive_s) == flive, "live feedback book not canonical"
print("live feedback scrolls:", {k: len(v) for k, v in flive_s.items()})
fbuilt = open("/home/wbic16/nova-fox-wiki-build-ee1537/feedback.phext","rb").read()
assert sha(fbuilt) == "398ef687458e983b4b4471b30c2b318a557efb35cc1de821c2cb27350777f1c9", "built feedback hash drift"
fbuilt_s = explode(fbuilt)
HOME = "1.1.1/1.1.1/1.1.1"
assert list(fbuilt_s) == [HOME], fbuilt_s.keys()
fmerged = dict(flive_s)
assert HOME in fmerged
fmerged[HOME] = fbuilt_s[HOME]
fbook = implode(fmerged)
fback = explode(fbook)
assert fback == fmerged
for k, v in flive_s.items():
    if k != HOME: assert fback[k] == v, f"feedback runtime scroll changed: {k}"
open("/home/wbic16/feedback-merged-ee1537.phext","wb").write(fbook)
print("MERGED feedback.phext:", len(fbook), sha(fbook))
print("ALL MERGE CHECKS PASS")
