#!/bin/bash
# Runs ON the hub: wikibox repo source edits + builder-sync proof + commit/push.
set -eu
EE=$(python3 -c "import time; print(int((time.time()-1795327200)//420)+1)")
echo "EE=$EE"
export WIKI_EE=$EE
cd ~/wikibox-repo
[ "$(git rev-parse HEAD)" = "$(git rev-parse origin/exo)" ] || { echo "DRIFT"; exit 1; }
[ -z "$(git status --porcelain)" ] || { echo "DIRTY TREE"; exit 1; }

cp ~/nova-fox-front-replacement.webp nova-fox/nova-fox-front.webp
git rm -q nova-fox/nova-fox-heart.jpg

python3 - <<'PYEOF'
import os
EE = os.environ["WIKI_EE"]
HEART = "![The Nova Fox heart — braided light, from exo-dreams](![image.jpg](/api/media/9.9.9/9.9.9/1.1.1))"
NEWIMG = "![A fox beneath the fractured Nova Heart — braided golden light in a deep-blue starfield](![nova-fox-front.webp](/api/media/9.9.9/9.9.9/1.1.1))"

p = "nova-fox/build-wiki.py"
src = open(p, encoding="utf-8").read()
assert src.count(HEART) == 1, "build-wiki heart anchor"
src = src.replace(HEART, NEWIMG)
open(p, "w", encoding="utf-8").write(src)
print("build-wiki.py FRONT embed swapped")

p = "README.md"
src = open(p, encoding="utf-8").read()
old = """- `nova-fox-heart.jpg` — the front page's heart image (the
  exo-dreams declaration, downscaled); uploaded into the book
  through the editor's own image path at build time."""
assert src.count(old) == 1, "README anchor"
new = f"""- `nova-fox-front.webp` — the front page's image under "A world
  is broken. You are the fox." (a fox beneath the fractured Nova
  Heart); uploaded into the book through the editor's own image
  path at build time. (Placed at EE {EE} on Will's instruction,
  replacing the exo-dreams heart image, which was removed.)"""
src = src.replace(old, new)
open(p, "w", encoding="utf-8").write(src)
print("README updated")

p = "nova-fox/verify-hub.py"
src = open(p, encoding="utf-8").read()
a = 'img = open(f"{ROOT}/nova-fox-heart.jpg", "rb").read()'
assert src.count(a) == 1, "verify img anchor"
src = src.replace(a, 'img = open(f"{ROOT}/nova-fox-front.webp", "rb").read()')
b = 'req("POST", "/api/images", body=img, headers={**H, "Content-Type": "image/jpeg"})'
assert src.count(b) == 1, "verify ctype anchor"
src = src.replace(b, 'req("POST", "/api/images", body=img, headers={**H, "Content-Type": "image/webp"})')
c = '"\\n![The Nova Fox heart — braided light, from exo-dreams]({ref})\\n"'
assert src.count(c) == 1, "verify insert anchor"
src = src.replace(c, '"\\n![A fox beneath the fractured Nova Heart — braided golden light in a deep-blue starfield]({ref})\\n"')
d = 'check("local: front scroll updated with heart"'
assert src.count(d) == 1, "verify checkname anchor"
src = src.replace(d, 'check("local: front scroll updated with front image"')
open(p, "w", encoding="utf-8").write(src)
print("verify-hub.py repointed to the replacement")

p = "nova-fox/launch/RUNBOOK.md"
src = open(p, encoding="utf-8").read()
e = "`src/` (content builder + the heart image), `oauth.env` (0600)."
assert src.count(e) == 1, "runbook src anchor"
src = src.replace(e, "`src/` (content builder + the front image), `oauth.env` (0600).")
anchor = "- Imagery standard (Will, 2026-11-27):"
i = src.index(anchor)
line_end = src.index("\n", i)
note = (f"\n- Front image (EE {EE}, Will's instruction): the exo-dreams heart image that sat under "
        "\"A world is broken. You are the fox.\" was removed from the front page, and a PG-13 "
        "replacement — a lone fox beneath the fractured Nova Heart, braided golden light in a "
        "deep-blue starfield, no people — was placed in the same slot (media 9.9.9/9.9.9/1.1.1, "
        "nova-fox-front.webp).")
src = src[:line_end] + note + src[line_end:]
open(p, "w", encoding="utf-8").write(src)
print("RUNBOOK noted")
PYEOF

echo "=== builder run + sync proof against the new book ==="
rm -rf /tmp/wiki-out-ee1535 && python3 nova-fox/build-wiki.py "$EE" /tmp/wiki-out-ee1535
python3 - <<'PYEOF'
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
built = explode(open("/tmp/wiki-out-ee1535/wiki.phext","rb").read())
deployed = explode(open("/home/wbic16/wiki-new-ee1535.phext","rb").read())
assert len(built) == 12, len(built)
for k, v in built.items():
    assert deployed[k] == v, f"builder/deployed mismatch at {k}"
print("builder reproduces all 12 text scrolls of the new book byte-for-byte: PASS")
PYEOF

git add -A
git status --porcelain
git commit -q -m "Wiki front image (EE $EE): remove the exo-dreams heart per Will's instruction; fox-and-fractured-heart replacement in the same slot"
git push origin exo
echo "pushed HEAD: $(git rev-parse HEAD)"
git ls-remote origin exo
