#!/usr/bin/env python3
import pathlib
p = pathlib.Path.home() / "nf-env/areas/demo35/engine/integration/game3.js"
t = p.read_text(encoding="utf-8")
old = """  monstersNear: () => sub.monsters"""
new = """  viewState: () => ({ fog: scene && scene.fog ? scene.fog.color.getHex() : null,
    hemi: hemi ? hemi.color.getHex() : null,
    inHall: state.realm === "nova" && inDungeon(state.pos.x, state.pos.z) }),
  monstersNear: () => sub.monsters"""
assert t.count(old) == 1
p.write_text(t.replace(old, new), encoding="utf-8")
print("viewState handle added")
