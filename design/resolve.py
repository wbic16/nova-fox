#!/usr/bin/env python3
# Resolve git merge-file conflicts in demo24 with per-file strategies.
# usage: resolve.py <file> <strategy...>  strategy in {ours, theirs, both}
import re, sys
from pathlib import Path

path = Path(sys.argv[1]); strategies = sys.argv[2:]
text = path.read_text()
pat = re.compile(r"^<<<<<<< [^\n]*\n(.*?)^=======\n(.*?)^>>>>>>> [^\n]*\n", re.S | re.M)
n = [0]
def sub(m):
    i = n[0]; n[0] += 1
    strat = strategies[i] if i < len(strategies) else "both"
    ours, theirs = m.group(1), m.group(2)
    if strat == "ours": return ours
    if strat == "theirs": return theirs
    return ours + theirs
out = pat.sub(sub, text)
assert "<<<<<<<" not in out and ">>>>>>>" not in out, "markers remain"
path.write_text(out)
print(f"{path.name}: resolved {n[0]} conflict(s) with {strategies}")
