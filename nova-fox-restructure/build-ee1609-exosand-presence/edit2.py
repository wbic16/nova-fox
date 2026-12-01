#!/usr/bin/env python3
import pathlib, sys
root = pathlib.Path(sys.argv[1])
def rep(path, old, new, n=1):
    p = root/path; t = p.read_text()
    assert t.count(old) == n, (path, t.count(old), old[:80])
    p.write_text(t.replace(old, new)); print("ok", path, old[:50].replace("\n"," "))

rep("game3.js", '    damagePopup("the sand warms — but this ground will not flow", "#8d99b0");',
    '    damagePopup("the sand warms \\u2014 but this ground will not flow \\u2014 it takes sand under your paws to melt", "#8d99b0");')
print("EDIT2 OK")
