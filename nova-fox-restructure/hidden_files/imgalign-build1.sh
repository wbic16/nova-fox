#!/bin/bash
# Runs ON the hub: build the new wiki book (cover slot 2 + front-page surgery), verify scroll-level.
set -eu
python3 - <<'PYEOF'
import hashlib, base64, json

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

orig = open("/home/wbic16/wiki-work.phext","rb").read()
assert hashlib.sha256(orig).hexdigest() == "bda6ef1728d799429682aab64dfc627997664fbc3a83744fa2295447b7a8418e", "orig hash drift"
old = explode(orig)
assert len(old) == 14, len(old)
# canonical check: does implode(explode(orig)) reproduce the deployed bytes?
print("canonical implode == deployed bytes:", implode(old) == orig)

cover = open("/home/wbic16/nf-repo/art/cover.jpg","rb").read()
assert hashlib.sha256(cover).hexdigest() == "4509036b850d4d94970b4838e9b61b0a8cef2417e2bc83426f5c6584ce82faeb", "cover hash drift"
assert len(cover) == 622811

HEART = "![The Nova Fox heart — braided light, from exo-dreams](![image.jpg](/api/media/9.9.9/9.9.9/1.1.1))"
COVER = "![Nova Fox cover art — the fox beneath the golden nova](![nova-fox-cover.jpg](/api/media/9.9.9/9.9.9/1.1.2))"
front = old["1.1.1/1.1.1/1.1.1"]

# 1) remove heart from the top (after the banner block)
a = "    ╲╱\n\n" + HEART + "\n\nWelcome"
assert front.count(a) == 1
front = front.replace(a, "    ╲╱\n\nWelcome")
# 2) cover becomes the lead image, directly under the H1
b = "# Nova Fox Wiki\n\n    ╱◉╲"
assert front.count(b) == 1
front = front.replace(b, "# Nova Fox Wiki\n\n" + COVER + "\n\n    ╱◉╲")
# 3) heart moves down to illustrate the rescue passage
c = "A world is broken. You are the fox.\n\nNova Fox is the story of a rescue:"
assert front.count(c) == 1
front = front.replace(c, "A world is broken. You are the fox.\n\n" + HEART + "\n\nNova Fox is the story of a rescue:")

# text invariant: stripping both embed lines from new FRONT == old FRONT minus its heart line
strip = lambda t: t.replace(COVER + "\n\n", "").replace(HEART + "\n\n", "")
assert strip(front) == strip(old["1.1.1/1.1.1/1.1.1"]), "Will's text changed!"
print("front surgery OK; Will's text invariant holds")

new = dict(old)
new["1.1.1/1.1.1/1.1.1"] = front
new["9.9.9/9.9.9/1.1.2"] = "phext-binary:1:base64\n" + base64.b64encode(cover).decode()
meta = json.dumps({"bytes": len(cover), "content_type": "image/jpeg", "name": "nova-fox-cover.jpg"}, sort_keys=True, separators=(",", ":"))
new["9.9.9/9.9.9/1.2.2"] = meta
print("slot2 metadata:", meta)
# sanity: slot-1 metadata reproduces under the same recipe
m1 = json.dumps({"bytes": 22252, "content_type": "image/jpeg", "name": "image.jpg"}, sort_keys=True, separators=(",", ":"))
assert m1 == old["9.9.9/9.9.9/1.2.1"], "metadata recipe mismatch"

book = implode(new)
back = explode(book)
assert len(back) == 16, len(back)
for k, v in old.items():
    if k == "1.1.1/1.1.1/1.1.1": continue
    assert back[k] == v, f"scroll changed: {k}"
assert back["1.1.1/1.1.1/1.1.1"] == front
dec = base64.b64decode(back["9.9.9/9.9.9/1.1.2"].split("\n",1)[1])
assert hashlib.sha256(dec).hexdigest() == "4509036b850d4d94970b4838e9b61b0a8cef2417e2bc83426f5c6584ce82faeb"
dech = base64.b64decode(back["9.9.9/9.9.9/1.1.1"].split("\n",1)[1])
assert hashlib.sha256(dech).hexdigest() == "c9afbd5ffb4478ffdaf93db1dc9aa96afd5d486c04894cec130a5c459231bdbb"
open("/home/wbic16/wiki-new.phext","wb").write(book)
print("new book bytes:", len(book), "sha256:", hashlib.sha256(book).hexdigest())
print("ALL CHECKS PASS")
PYEOF
