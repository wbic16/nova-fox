#!/bin/bash
# Runs ON the hub: book surgery — swap media slot 1 (heart -> replacement webp) + front-page embed line.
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

orig = open("/home/wbic16/wiki-work-ee1535.phext","rb").read()
assert hashlib.sha256(orig).hexdigest() == "022b0937630c2429d6385e8f8ad6121559d3a95cf083daf339895f9aa16b1225", "deployed book hash drift"
old = explode(orig)
assert len(old) == 16, len(old)
print("canonical implode == deployed bytes:", implode(old) == orig)
assert implode(old) == orig

webp = open("/home/wbic16/nova-fox-front-replacement.webp","rb").read()
assert len(webp) == 570524
assert hashlib.sha256(webp).hexdigest() == "0dcf440d4684554b9bc87c0bef2e383d39e02e41e351d76c19023cf853f08cbb", "replacement hash drift"

HEART = "![The Nova Fox heart — braided light, from exo-dreams](![image.jpg](/api/media/9.9.9/9.9.9/1.1.1))"
NEWIMG = "![A fox beneath the fractured Nova Heart — braided golden light in a deep-blue starfield](![nova-fox-front.webp](/api/media/9.9.9/9.9.9/1.1.1))"
front = old["1.1.1/1.1.1/1.1.1"]
assert front.count(HEART) == 1, "heart embed count"
assert "A world is broken. You are the fox.\n\n" + HEART in front, "heart not in the slot under the line"
front2 = front.replace(HEART, NEWIMG)
# text invariant: apart from the embed line, Will's text is byte-identical
assert front2.replace(NEWIMG, "") == front.replace(HEART, ""), "front text changed beyond the embed line"
print("front surgery OK; text invariant holds; line stays")

# slot-1 identity before: payload decodes to the heart jpg of record
dec_old = base64.b64decode(old["9.9.9/9.9.9/1.1.1"].split("\n",1)[1])
assert hashlib.sha256(dec_old).hexdigest() == "c9afbd5ffb4478ffdaf93db1dc9aa96afd5d486c04894cec130a5c459231bdbb", "slot1 is not the heart"
assert old["9.9.9/9.9.9/1.2.1"] == json.dumps({"bytes":22252,"content_type":"image/jpeg","name":"image.jpg"}, sort_keys=True, separators=(",",":"))
print("slot 1 before: image.jpg 22252 B image/jpeg sha256 c9afbd5f... (the exo-dreams heart)")

new = dict(old)
new["1.1.1/1.1.1/1.1.1"] = front2
new["9.9.9/9.9.9/1.1.1"] = "phext-binary:1:base64\n" + base64.b64encode(webp).decode()
new["9.9.9/9.9.9/1.2.1"] = json.dumps({"bytes": len(webp), "content_type": "image/webp", "name": "nova-fox-front.webp"}, sort_keys=True, separators=(",", ":"))
print("slot 1 after metadata:", new["9.9.9/9.9.9/1.2.1"])

book = implode(new)
back = explode(book)
assert len(back) == 16, len(back)
changed = {"1.1.1/1.1.1/1.1.1", "9.9.9/9.9.9/1.1.1", "9.9.9/9.9.9/1.2.1"}
for k, v in old.items():
    if k in changed: continue
    assert back[k] == v, f"scroll changed unexpectedly: {k}"
dec_new = base64.b64decode(back["9.9.9/9.9.9/1.1.1"].split("\n",1)[1])
assert hashlib.sha256(dec_new).hexdigest() == "0dcf440d4684554b9bc87c0bef2e383d39e02e41e351d76c19023cf853f08cbb"
assert base64.b64encode(dec_old).decode() not in book.decode("utf-8"), "old heart payload still in book"
print("slot 2 (cover) untouched:", back["9.9.9/9.9.9/1.2.2"] == old["9.9.9/9.9.9/1.2.2"])
open("/home/wbic16/wiki-new-ee1535.phext","wb").write(book)
print("new book bytes:", len(book), "sha256:", hashlib.sha256(book).hexdigest())
print("ALL CHECKS PASS")
PYEOF
