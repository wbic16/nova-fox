#!/usr/bin/env python3
"""Fix a port omission found by the builder's probe: demo21's
backendFlush tail calls renderIdeas() after renderBoard() so the
panel re-renders when read-back lands; demo20's tail lacks it.
Without it, ideaState().rows update but #ideas never re-renders."""
import pathlib
p = pathlib.Path("/home/wbic16/nf-repo/builds/demo23/game3.js")
g = p.read_text(encoding="utf-8")
old = "  updateSyncLabel();\n  renderBoard();\n}\n"
assert g.count(old) == 1, f"anchor count {g.count(old)}"
g = g.replace(old, "  updateSyncLabel();\n  renderBoard();\n  renderIdeas();\n}\n")
p.write_text(g, encoding="utf-8")
print("renderIdeas() added at backendFlush tail; game3.js now", len(g), "bytes")
