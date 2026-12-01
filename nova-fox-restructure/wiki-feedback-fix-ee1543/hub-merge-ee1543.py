#!/usr/bin/env python3
# Runs ON the hub: merge the EE 1543 content build into the LIVE awsbox books.
# wiki.phext: ONLY the front page and the Feedback page scrolls are replaced
# (the two scrolls whose sign-in copy changed); every other scroll — media
# included — stays byte-identical to live.
# feedback.phext: ONLY the home scroll is replaced (its instructions now
# describe the pending lane); runtime note scrolls are preserved exactly.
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
live = open("/home/wbic16/wiki-live-ee1543.phext","rb").read()
print("live wiki.phext:", len(live), sha(live))
live_s = explode(live)
assert implode(live_s) == live, "live book not canonical"
built = open("/home/wbic16/nova-fox-wiki-build-ee1543/wiki.phext","rb").read()
print("built wiki.phext:", len(built), sha(built))
built_s = explode(built)
print("live scrolls:", len(live_s), " built scrolls:", len(built_s))

REPLACE = ["1.1.1/1.1.1/1.1.1", "1.1.1/1.1.3/1.1.1"]
for c in REPLACE:
    assert c in live_s and c in built_s, f"scroll missing: {c}"
    assert live_s[c] != built_s[c], f"scroll unexpectedly unchanged: {c}"
merged = dict(live_s)
for c in REPLACE: merged[c] = built_s[c]
book = implode(merged)
back = explode(book)
assert back == merged
for c, v in live_s.items():
    if c not in REPLACE: assert back[c] == v, f"untouched scroll changed: {c}"
assert "sign in first" not in back["1.1.1/1.1.3/1.1.1"]
assert "no sign-in needed" in back["1.1.1/1.1.3/1.1.1"]
assert "Sign in only to leave feedback" not in back["1.1.1/1.1.1/1.1.1"]
open("/home/wbic16/wiki-merged-ee1543.phext","wb").write(book)
print("MERGED wiki.phext:", len(book), sha(book))

# ---------- feedback.phext ----------
flive = open("/home/wbic16/feedback-live-ee1543.phext","rb").read()
print("live feedback.phext:", len(flive), sha(flive))
flive_s = explode(flive)
assert implode(flive_s) == flive, "live feedback book not canonical"
print("live feedback scrolls:", {k: len(v) for k, v in flive_s.items()})
fbuilt = open("/home/wbic16/nova-fox-wiki-build-ee1543/feedback.phext","rb").read()
fbuilt_s = explode(fbuilt)
HOME = "1.1.1/1.1.1/1.1.1"
assert list(fbuilt_s) == [HOME], fbuilt_s.keys()
assert flive_s[HOME] != fbuilt_s[HOME], "feedback home unexpectedly unchanged"
fmerged = dict(flive_s)
fmerged[HOME] = fbuilt_s[HOME]
fbook = implode(fmerged)
fback = explode(fbook)
assert fback == fmerged
for k, v in flive_s.items():
    if k != HOME: assert fback[k] == v, f"feedback runtime scroll changed: {k}"
assert "PENDING" in fback[HOME]
open("/home/wbic16/feedback-merged-ee1543.phext","wb").write(fbook)
print("MERGED feedback.phext:", len(fbook), sha(fbook))
print("ALL MERGE CHECKS PASS")
