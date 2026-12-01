#!/usr/bin/env python3
"""Find defined-but-never-referenced functions in the module sources."""
import re, pathlib, sys
A = pathlib.Path.home() / "nf-env/areas/demo33/engine/integration"
files = ["game3.js", "world.js", "economy.js", "forms.js"]
src = {f: (A / f).read_text() for f in files if (A / f).exists()}
allsrc = "\n".join(src.values())
defs = {}
for f, s in src.items():
    for m in re.finditer(r"(?:function\s+([A-Za-z_$][\w$]*)|const\s+([A-Za-z_$][\w$]*)\s*=\s*(?:\(|function))", s):
        name = m.group(1) or m.group(2)
        defs.setdefault(name, (f, m.start()))
dead = []
for name, (f, pos) in defs.items():
    n = len(re.findall(r"\b" + re.escape(name) + r"\b", allsrc))
    if n <= 1:
        dead.append((name, f))
print(f"{len(defs)} defs, {len(dead)} with <=1 reference:")
for name, f in sorted(dead):
    print(f"  {name} ({f})")
# comment share
for f, s in src.items():
    comments = sum(len(m.group(0)) for m in re.finditer(r"//[^\n]*|/\*.*?\*/", s, re.S))
    print(f"{f}: {len(s)} B, comments ~{comments} B")
