#!/usr/bin/env python3
import pathlib
p = pathlib.Path.home() / "nf-build-ee1797/builds/demo179/test3.mjs"
src = p.read_text()
block = pathlib.Path("/tmp/smallone-test-block.js").read_text()
anchor = "// A2-MOVE (Build 42 Attempt 2"
i = src.find(anchor)
assert i > 0, "anchor missing"
j = src.rfind("// ===", 0, i)
assert j > 0, "separator missing"
assert "smallone:" not in src, "block already inserted"
src = src[:j] + block + "\n\n" + src[j:]
p.write_text(src)
print("inserted smallone test block at", j)
