#!/usr/bin/env python3
import re, pathlib
A = pathlib.Path.home() / "nf-env/areas/demo33/engine/integration"
g = (A / "game3.js").read_text()
# top-level function-ish defs with sizes (to next def at same indent guess)
defs = [(m.start(), m.group(1) or m.group(2)) for m in re.finditer(
    r"(?:^|\n)(?:function\s+([A-Za-z_$][\w$]*)|const\s+([A-Za-z_$][\w$]*)\s*=)", g)]
defs.sort()
sizes = []
for i, (pos, name) in enumerate(defs):
    end = defs[i + 1][0] if i + 1 < len(defs) else len(g)
    sizes.append((end - pos, name))
for size, name in sorted(sizes, reverse=True)[:25]:
    refs = len(re.findall(r"\b" + re.escape(name) + r"\b", g))
    print(f"{size:7d}  refs={refs:3d}  {name}")
