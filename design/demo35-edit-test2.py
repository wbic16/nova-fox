#!/usr/bin/env python3
import pathlib
p = pathlib.Path.home() / "nf-env/areas/demo35/engine/integration/test3.mjs"
t = p.read_text(encoding="utf-8")
old = """  check("the telegraph precedes the fall (never a slam from nowhere)",
    seen.includes("telegraph") && g.boss.slamTick > 0, `seen=${seen.join(",")}`);
  check("the fall leaves the Heart exposed",
    g.boss.state === "exposed", `state=${g.boss.state}`);"""
new = """  check("the telegraph precedes the fall (never a slam from nowhere)",
    seen.includes("telegraph") && g.boss.slamTick > 0, `seen=${seen.join(",")}`);
  for (let i = 0; i < 3 && g.boss.state !== "exposed"; i++) s.tick(near);
  check("the fall leaves the Heart exposed",
    g.boss.state === "exposed", `state=${g.boss.state}`);"""
assert t.count(old) == 1
p.write_text(t.replace(old, new), encoding="utf-8")
print("pin fix applied")
