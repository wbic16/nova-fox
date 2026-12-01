#!/usr/bin/env python3
"""Splice demo39 ideas.js + game3.js into _built_module3.mjs and
index.html exactly as build3.py inlines them, without a rebuild.
Also splices the page3.html board-roadmap section into index.html.
Verifies NF_SHIP_EE:974 stays exactly once."""
import re, pathlib, hashlib
repo = pathlib.Path("/home/wbic16/nf-repo/builds")
d38, d39 = repo / "demo38", repo / "demo39"

def inline(p):
    return re.sub(r"^export ", "", p.read_text(encoding="utf-8"), flags=re.M)

pairs = []
for name in ("ideas.js", "game3.js"):
    old, new = inline(d38 / name), inline(d39 / name)
    assert old != new, name
    pairs.append((name, old, new))

old_page_anchor = '  <div id="board-note"></div>\n'
new_page_anchor = old_page_anchor + '  <h3>The road ahead</h3>\n  <div id="board-roadmap"></div>\n'
assert (d39 / "page3.html").read_text(encoding="utf-8").count(new_page_anchor) == 1

for name in ("_built_module3.mjs", "index.html"):
    target = d39 / name
    data = target.read_bytes().decode("utf-8")
    for src_name, old, new in pairs:
        n = data.count(old)
        assert n == 1, f"{name}: old {src_name} span count {n}"
        data = data.replace(old, new, 1)
    if name == "index.html":
        n = data.count(old_page_anchor)
        assert n == 1, f"index.html: board-note anchor count {n}"
        data = data.replace(old_page_anchor, new_page_anchor, 1)
    target.write_bytes(data.encode("utf-8"))
    print(name, "spliced")

i39 = (d39 / "index.html").read_bytes()
print("index39_bytes", len(i39), "sha256", hashlib.sha256(i39).hexdigest())
print("NF_SHIP_EE974_count", i39.decode("utf-8").count("NF_SHIP_EE:974"))
print("NF_total", len(re.findall(rb"NF_SHIP_EE:\d+", i39)))
print("roadmapSplit_in_index", "roadmapSplit" in i39.decode("utf-8"))
print("board-roadmap_in_index", 'id="board-roadmap"' in i39.decode("utf-8"))
m39 = (d39 / "_built_module3.mjs").read_bytes()
print("module39_bytes", len(m39), "sha256", hashlib.sha256(m39).hexdigest())
print("SPLICE_OK")
