#!/usr/bin/env python3
import pathlib, sys
p = pathlib.Path.home() / "nf-build-ee1783/builds/demo177/test3.mjs"
src = p.read_text()
block = pathlib.Path("/tmp/bouncer-test-block.js").read_text()
anchor = "// A2-MOVE (Build 42 Attempt 2"
i = src.find(anchor)
assert i > 0, "anchor missing"
# backtrack to the separator line start (the // ==== line above the anchor)
j = src.rfind("// ===", 0, i)
assert j > 0, "separator missing"
assert "bouncer:" not in src, "block already inserted"
src = src[:j] + block + "\n\n" + src[j:]
p.write_text(src)
print("inserted bouncer test block at", j)
