#!/bin/bash
# Runs ON the hub: wikibox repo edits (builder FRONT + RUNBOOK standard), builder-sync proof, commit+push.
set -eu
cd /home/wbic16/wikibox-repo
git fetch origin
echo "HEAD before: $(git rev-parse HEAD)  origin/exo: $(git rev-parse origin/exo)"
[ "$(git rev-parse HEAD)" = "$(git rev-parse origin/exo)" ] || { echo "DRIFT: local != origin/exo"; exit 1; }
[ -z "$(git status --porcelain)" ] || { echo "DIRTY TREE"; exit 1; }

python3 - <<'PYEOF'
HEART = "![The Nova Fox heart — braided light, from exo-dreams](![image.jpg](/api/media/9.9.9/9.9.9/1.1.1))"
COVER = "![Nova Fox cover art — the fox beneath the golden nova](![nova-fox-cover.jpg](/api/media/9.9.9/9.9.9/1.1.2))"
p = "/home/wbic16/wikibox-repo/nova-fox/build-wiki.py"
src = open(p, encoding="utf-8").read()
a = "    ╲╱\n\n" + HEART + "\n\nWelcome"
assert src.count(a) == 1, "heart anchor"
src = src.replace(a, "    ╲╱\n\nWelcome")
b = "# Nova Fox Wiki\n\n    ╱◉╲"
assert src.count(b) == 1, "cover anchor"
src = src.replace(b, "# Nova Fox Wiki\n\n" + COVER + "\n\n    ╱◉╲")
c = "A world is broken. You are the fox.\n\nNova Fox is the story of a rescue:"
assert src.count(c) == 1, "rescue anchor"
src = src.replace(c, "A world is broken. You are the fox.\n\n" + HEART + "\n\nNova Fox is the story of a rescue:")
open(p, "w", encoding="utf-8").write(src)
print("build-wiki.py FRONT updated")

rp = "/home/wbic16/wikibox-repo/nova-fox/launch/RUNBOOK.md"
rb = open(rp, encoding="utf-8").read()
anchor = '- No-tech standard (Will, 2026-11-27): a game wiki talks about the game, not the tech.'
assert rb.count(anchor) == 1
line_end = rb.index("\n", rb.index(anchor))
std = '\n- Imagery standard (Will, 2026-11-27): Nova Fox imagery matches the Gumroad listing — the same key art leads (the cover that heads the product page heads the wiki front page), and every image keeps the listing\'s all-ages adventure register: midnight blue, cyan, and orange-gold, polished fantasy art. An image that would not sit comfortably on the product page does not go on the wiki.'
rb = rb[:line_end] + std + rb[line_end:]
open(rp, "w", encoding="utf-8").write(rb)
print("RUNBOOK fourth standard added")
PYEOF

echo "=== builder run + sync proof against the new deployed book ==="
rm -rf /tmp/wiki-out-1243 && python3 nova-fox/build-wiki.py 1243 /tmp/wiki-out-1243
python3 - <<'PYEOF'
import hashlib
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
built = explode(open("/tmp/wiki-out-1243/wiki.phext","rb").read())
deployed = explode(open("/home/wbic16/wiki-new.phext","rb").read())
assert len(built) == 12, len(built)
for k, v in built.items():
    assert deployed[k] == v, f"builder/deployed mismatch at {k}"
print("builder reproduces all 12 text scrolls of the new book byte-for-byte: PASS")
fb = open("/tmp/wiki-out-1243/feedback.phext","rb").read()
print("builder feedback.phext sha256:", hashlib.sha256(fb).hexdigest(), "(deployed: f84c323b62fec2ee54c42b6202d14b37536612c24a194a89aa8eb4cce4f50020)")
PYEOF

git add nova-fox/build-wiki.py nova-fox/launch/RUNBOOK.md
git commit -m "Wiki imagery (EE 1243): Gumroad cover leads the front page, heart moves to the rescue passage; imagery standard recorded"
git push origin exo
echo "pushed HEAD: $(git rev-parse HEAD)"
git ls-remote origin exo
