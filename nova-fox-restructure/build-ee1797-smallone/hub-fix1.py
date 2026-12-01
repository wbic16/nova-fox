#!/usr/bin/env python3
import pathlib
p = pathlib.Path.home() / "nf-build-ee1797/builds/demo179/game3.js"
s = p.read_text()

def rep(old, new, count=1):
    global s
    n = s.count(old)
    assert n == count, f"count {n} != {count} for: {old[:80]!r}"
    s = s.replace(old, new)

# The EE 1797 scale-ternary edit appended a // comment after the "*"
# mid-expression, commenting out the rest of the line. Remove it and
# carry the note on its own line above the statement instead.
rep(' : m.kind === "smallone" ? SMALLONE_BODY_SCALE : 1) * // THE SMALL ONE stands at 0.6 — very small, in the live view as in the mesh',
    ' : m.kind === "smallone" ? SMALLONE_BODY_SCALE : 1) *')
rep('      const s = (m.kind === "guardian" ? 1.7',
    '      // THE SMALL ONE stands at SMALLONE_BODY_SCALE (0.6) in this ternary — very small in the live view, as in the mesh.\n      const s = (m.kind === "guardian" ? 1.7')
p.write_text(s)
print("game3.js fix OK")
