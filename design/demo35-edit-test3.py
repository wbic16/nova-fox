#!/usr/bin/env python3
import pathlib
p = pathlib.Path.home() / "nf-env/areas/demo35/engine/integration/test3.mjs"
t = p.read_text(encoding="utf-8")
old = """  check("the slam read the fox's cell as its mark","""
new = """  check("the slam marks the Shadow's own ground, beside the fox it read","""
assert t.count(old) == 1
p.write_text(t.replace(old, new), encoding="utf-8")
print("pin renamed to the true mechanism")
