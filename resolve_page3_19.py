#!/usr/bin/env python3
# page3.html demo19 resolution: guide button stays Joy (narration),
# keys button takes demo19's "Controls:" dress (its glue rewrites it live).
import re
from pathlib import Path
p = Path("/home/wbic16/nf-repo/builds/demo24/page3.html")
text = p.read_text()
pat = re.compile(r"^<<<<<<< [^\n]*\n(.*?)^=======\n(.*?)^>>>>>>> [^\n]*\n", re.S | re.M)
n = [0]
def sub(m):
    n[0] += 1
    ours = m.group(1).splitlines(keepends=True)
    theirs = m.group(2).splitlines(keepends=True)
    return "".join(ours[:1]) + "".join(theirs[1:])
out = pat.sub(sub, text)
assert "<<<<<<<" not in out and ">>>>>>>" not in out
p.write_text(out)
print(f"page3.html: {n[0]} conflict(s) resolved (Joy + Controls dress)")
