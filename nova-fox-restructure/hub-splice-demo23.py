#!/usr/bin/env python3
"""Splice demo23's index.html + _built_module3.mjs from demo20's built files.

Hub build3.py cannot be trusted here (EE 969): the hub clone lacks
builds/narration-audio/ and builds/video/, so a rebuild degrades
(narration 0 beats, intro film NOT FOUND). Instead, following
build3.py's own assembly pattern exactly:
  module = demo20's built module, with ONLY
    (a) the ideas.js part inserted before the game part (the exact
        lines demo23's build3.py now adds), and
    (b) the game part replaced by demo23's ported game3.js.
  index.html = demo23's ported page3.html with /*__BUILT_MODULE__*/
  replaced by that module (build3.py's own final step).
Everything else — three.js, WASM core, narration audio, intro film,
world, economy, forms — stays byte-identical to the EE 974 build.
Faithfulness proof first: demo20's index must reconstruct exactly
from demo20's page3.html + _built_module3.mjs, or we abort.
"""
import hashlib, pathlib, re

ROOT = pathlib.Path("/home/wbic16/nf-repo/builds")
D20, D23 = ROOT / "demo20", ROOT / "demo23"

def read(p): return p.read_text(encoding="utf-8")
def sha(s): return hashlib.sha256(s.encode("utf-8")).hexdigest()

page20, mod20, idx20 = read(D20 / "page3.html"), read(D20 / "_built_module3.mjs"), read(D20 / "index.html")
assert page20.count("/*__BUILT_MODULE__*/") == 1
recon = page20.replace("/*__BUILT_MODULE__*/", mod20)
assert recon == idx20, "demo20 index does NOT reconstruct from page+module — splice method unfaithful, aborting"
print("faithfulness: demo20 index reconstructs byte-exactly, sha256", sha(idx20))

GAME_MARK = "// ===== game (source: game3.js) ====="
assert mod20.count(GAME_MARK) == 1
head, game20 = mod20.split(GAME_MARK + "\n", 1)
# sanity: the game part of demo20's built module IS demo20's game3.js
assert game20 == read(D20 / "game3.js"), "demo20 built game part != demo20 game3.js"

ideas_src = read(D23 / "ideas.js")
ideas_part = re.sub(r"^export ", "", ideas_src, flags=re.M)
ideas_block = ("// ===== player ideas: the telling door's chart lines (source: ideas.js) =====\n"
               + ideas_part + "\n")
mod23 = head + ideas_block + GAME_MARK + "\n" + read(D23 / "game3.js")
(D23 / "_built_module3.mjs").write_text(mod23, encoding="utf-8")

page23 = read(D23 / "page3.html")
assert page23.count("/*__BUILT_MODULE__*/") == 1
idx23 = page23.replace("/*__BUILT_MODULE__*/", mod23)
(D23 / "index.html").write_text(idx23, encoding="utf-8")

print("demo23 module:", len(mod23), "bytes (demo20:", len(mod20), ")")
print("demo23 index:", len(idx23), "bytes (demo20:", len(idx20), ")")
print("demo23 index sha256:", sha(idx23))
# invariants vs the EE 974 build
for label, txt in [("demo20", idx20), ("demo23", idx23)]:
    print(label, "NF_SHIP_EE tokens:", re.findall(r"NF_SHIP_EE:\d+", txt),
          "| audio URIs:", txt.count("data:audio"), "| video URIs:", txt.count("data:video"),
          "| intro-film marker:", "intro film (embedded base64)" in txt)
narr20 = mod20.split("// ===== narration audio (embedded base64, by beat ID) =====")[1].split("// ===== the intro film")[0]
narr23 = mod23.split("// ===== narration audio (embedded base64, by beat ID) =====")[1].split("// ===== the intro film")[0]
film20 = mod20.split("// ===== the intro film (embedded base64) =====")[1].split("// ===== subspace")[0]
film23 = mod23.split("// ===== the intro film (embedded base64) =====")[1].split("// ===== subspace")[0]
assert narr20 == narr23, "narration span changed!"
assert film20 == film23, "intro film span changed!"
print("narration span byte-identical; intro-film span byte-identical")
assert idx23.count("NF_SHIP_EE:974") == 1 and len(re.findall(r"NF_SHIP_EE:\d+", idx23)) == 1
assert 'ideaCoord: "1.1.1/1.1.7/1.1.1"' in idx23
assert 'formCoord: "1.1.1/1.1.6/1.1.1"' in idx23 and 'gravityCoord: "1.1.1/1.1.5/1.1.1"' in idx23
print("coords in built index: idea 1.1.7, form 1.1.6, gravity 1.1.5 — OK")
print("SPLICE OK")
