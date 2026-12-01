#!/usr/bin/env python3
D = "/home/wbic16/nf-tune2/builds/demo73/"
def load(n):
    with open(D+n, encoding="utf-8") as f: return f.read()
def save(n, s):
    with open(D+n, "w", encoding="utf-8") as f: f.write(s)
def rep(s, old, new, n, cnt=1):
    c = s.count(old)
    assert c == cnt, f"{n}: expected {cnt}, found {c}"
    return s.replace(old, new)
w = load("world.js")
w = rep(w, "        for (let step = 0; step < steps; step++) this._monsterStep(m, aim.x, aim.y);",
"""        // The steps run along the heading but stop ON the fox's
        // cell: the aim cell sets the direction, never a licence
        // to overshoot the fox the way the old intercept did.
        for (let step = 0; step < steps; step++) { this._monsterStep(m, aim.x, aim.y); if (m.gx === tx && m.gy === ty) break; }""", "hunt-stop")
w = rep(w, "      for (let s = 0; s < steps; s++) this._monsterStep(m, aim.x, aim.y);",
"""      for (let s = 0; s < steps; s++) { this._monsterStep(m, aim.x, aim.y); if (m.gx === pcx && m.gy === pcy) break; }""", "stalk-stop")
save("world.js", w)
print("fix1 OK")
