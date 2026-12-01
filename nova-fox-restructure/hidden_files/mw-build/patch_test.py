#!/usr/bin/env python3
from pathlib import Path
D = Path.home() / "nf-repo" / "builds" / "demo73"
block = Path("/tmp/test-block.mjs").read_text(encoding="utf-8")
p = D / "test3.mjs"
t = p.read_text(encoding="utf-8")
anchor = 'console.log(`\\n${pass} passed, ${fail} failed`);'
assert t.count(anchor) == 1, t.count(anchor)
assert "MW-1/MW-2 (Music Wiring" not in t
t = t.replace(anchor, block + "\n" + anchor)
p.write_text(t, encoding="utf-8")
print("patched test3.mjs: MW block inserted")
