#!/usr/bin/env python3
import pathlib
p = pathlib.Path.home() / "nf-env/areas/demo35/engine/integration/world.js"
t = p.read_text(encoding="utf-8")

def sub(old, new, n=1):
    global t
    assert t.count(old) == n, f"count {t.count(old)} != {n} for: {old[:70]!r}"
    t = t.replace(old, new)

sub(
"""    } else if (b.state === "exposed") {
      if (b.t >= (phase === 3 ? 2 : 3)) {
        if (phase >= 2) { b.state = "wind"; b.t = 0; }
        else { b.state = "stalk"; b.t = 0; }
      }
    } else if (b.state === "wind") {""",
"""    } else if (b.state === "exposed") {
      if (b.t >= (phase === 3 ? 2 : 3)) {
        // The wheel alternates its spends: a slam's exposure is
        // followed (phase 2+) by the rush; a rush's exposure is
        // followed by the stalk, so the slam always comes round
        // again — neither attack is the whole fight.
        if (phase >= 2 && !b.afterRush) { b.state = "wind"; b.t = 0; }
        else { b.state = "stalk"; b.t = 0; b.afterRush = false; }
      }
    } else if (b.state === "wind") {""")

sub(
"""      this.log("boss", `${realmById(m.realmId).name} ${m.gx * 2 + 1},${m.gy * 2 + 1}`,
        "the Shadow rushes — and spends itself");
      b.state = "exposed"; b.t = 0;""",
"""      this.log("boss", `${realmById(m.realmId).name} ${m.gx * 2 + 1},${m.gy * 2 + 1}`,
        "the Shadow rushes — and spends itself");
      b.state = "exposed"; b.t = 0; b.afterRush = true;""")

p.write_text(t, encoding="utf-8")
print("world.js wheel-alternation applied")
