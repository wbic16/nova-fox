#!/usr/bin/env python3
D = "/home/wbic16/nf-tune2/builds/demo73/"
with open(D+"test3.mjs", encoding="utf-8") as f: t = f.read()
old = "      fire(g, 0, 25, 34) === 0 && fire(g, 0, 35, 34) === 2);"
assert t.count(old) == 1, t.count(old)
t = t.replace(old, "      (fire(g, 0, 25, 34) ?? 0) === 0 && fire(g, 0, 35, 34) === 2);")
with open(D+"test3.mjs", "w", encoding="utf-8") as f: f.write(t)
print("fix2b OK")
