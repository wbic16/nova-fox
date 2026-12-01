#!/usr/bin/env python3
import pathlib
root = pathlib.Path.home() / "nf-ee1427" / "builds" / "demo88"
p = root / "test3.mjs"
s = p.read_text()
pin = pathlib.Path("/tmp/pin-fgame62.txt").read_text()
marker = '\nconsole.log(`\\n${pass} passed, ${fail} failed`);'
assert s.count(marker) == 1, s.count(marker)
assert "F-GAME-62" not in s
p.write_text(s.replace(marker, pin + marker))
print("pin inserted")
