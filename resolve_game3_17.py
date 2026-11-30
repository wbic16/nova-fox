#!/usr/bin/env python3
# game3.js demo17 resolution: keep demo24's script (BEAT_LINES) toasts,
# add demo17's banter calls/state, drop demo17's pre-script toast wording.
import re
from pathlib import Path
p = Path("/home/wbic16/nf-repo/builds/demo24/game3.js")
text = p.read_text()
pat = re.compile(r"^<<<<<<< [^\n]*\n(.*?)^=======\n(.*?)^>>>>>>> [^\n]*\n", re.S | re.M)
n = [0]
def L(s): return s.splitlines(keepends=True)
def sub(m):
    i = n[0]; n[0] += 1
    ours, theirs = m.group(1), m.group(2)
    if i == 0: return "".join(L(theirs)[:2]) + ours            # border flip: banter lines, then script toast logic
    if i == 1: return ours + "".join(L(theirs)[3:])             # cross: script toast + banter (drop 3-line old toast)
    if i == 2: return ours + "".join(L(theirs)[1:])             # pocket
    if i == 3: return ours + "".join(L(theirs)[1:])             # flip
    if i == 4: return ours + theirs                             # per-frame: both updates
    if i == 5: return ours + "".join(L(theirs)[1:])             # barrow / hall enter
    return ours + theirs
out = pat.sub(sub, text)
assert "<<<<<<<" not in out and ">>>>>>>" not in out
p.write_text(out)
print(f"game3.js: {n[0]} conflicts resolved (narration toasts + banter calls)")
