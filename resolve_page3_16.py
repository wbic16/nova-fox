#!/usr/bin/env python3
# page3.html demo16 resolution: per-conflict custom strategies.
import re
from pathlib import Path
p = Path("/home/wbic16/nf-repo/builds/demo24/page3.html")
text = p.read_text()
pat = re.compile(r"^<<<<<<< [^\n]*\n(.*?)^=======\n(.*?)^>>>>>>> [^\n]*\n", re.S | re.M)
n = [0]
def lines(s): return s.splitlines(keepends=True)
def sub(m):
    i = n[0]; n[0] += 1
    ours, theirs = m.group(1), m.group(2)
    if i == 0:  # warp CSS kept; board selector gains #speedrun
        return "".join(lines(ours)[:-1]) + theirs
    if i == 1:  # menu CSS kept; input selector gains #speedrun
        return "".join(lines(ours)[:-1]) + theirs
    if i == 2:  # objective says Joy (narration); add runtimer div
        return ours + "".join(lines(theirs)[1:])
    return ours + theirs  # buttons row; overlay panels
out = pat.sub(sub, text)
assert "<<<<<<<" not in out and ">>>>>>>" not in out
p.write_text(out)
print(f"page3.html: {n[0]} conflicts resolved (custom)")
