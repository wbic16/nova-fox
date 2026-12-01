#!/usr/bin/env python3
import re, pathlib
from collections import Counter
A = pathlib.Path.home() / "nf-env/areas/demo33/engine/integration"
for f in ["game3.js", "world.js", "economy.js"]:
    s = (A / f).read_text()
    names = [m.group(1) or m.group(2) for m in re.finditer(
        r"(?:function\s+([A-Za-z_$][\w$]*)|const\s+([A-Za-z_$][\w$]*)\s*=)", s)]
    dup = {n: c for n, c in Counter(names).items() if c > 1}
    print(f, "duplicate defs:", dup if dup else "none")
g = (A / "game3.js").read_text()
for pat in ["cylinder", "Cylinder", "mote", "Mote", "rib", "passage", "Passage", "aquarium", "kaleid"]:
    print(pat, len(re.findall(pat, g)))
