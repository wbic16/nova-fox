#!/usr/bin/env python3
D = "/home/wbic16/nf-tune2/builds/demo73/"
def load(n):
    with open(D+n, encoding="utf-8") as f: return f.read()
def save(n, s):
    with open(D+n, "w", encoding="utf-8") as f: f.write(s)
def rep(s, old, new, n, cnt=1):
    c = s.count(old)
    assert c == cnt, f"{n}: expected {cnt}, found {c} for: {old[:80]!r}"
    return s.replace(old, new)

w = load("world.js")
w = rep(w, """      const gx = sx * LIFE_N + 6 + (kernels.hash(`${r.seed}|mx|${sx},${sy}`) % 20);
      const gy = sy * LIFE_N + 6 + (kernels.hash(`${r.seed}|my|${sx},${sy}`) % 20);""",
"""      let gx = sx * LIFE_N + 6 + (kernels.hash(`${r.seed}|mx|${sx},${sy}`) % 20);
      let gy = sy * LIFE_N + 6 + (kernels.hash(`${r.seed}|my|${sx},${sy}`) % 20);
      // F-GAME-43 (EE 1368): home-realm placement clearing \u2014 a
      // scroll-spawn monster in Nova may not be placed within the
      // engage radius (24 cells) of the Arrival cell: boot builds
      // a 3x3 neighbourhood, so an uncleared placement could sit
      // ~3 cells from the fox's first breath. Relocation follows
      // the placement hash idiom (fresh salts, same 6-25 in-scroll
      // band); if no tried cell clears the radius, the spawn is
      // suppressed \u2014 the scroll opens quiet. Other realms are
      // unchanged (their Arrivals are not the login threshold).
      let placeOk = true;
      if (realmId === "nova") {
        const acx = cellOfBlock(ARRIVAL.nova.x), acy = cellOfBlock(ARRIVAL.nova.z);
        const clears = (x, y) => (x - acx) * (x - acx) + (y - acy) * (y - acy) >=
          FAMILIAR_RANGE_CELLS * FAMILIAR_RANGE_CELLS;
        if (!clears(gx, gy)) {
          placeOk = false;
          for (let k = 0; k < 40 && !placeOk; k++) {
            const cx = sx * LIFE_N + 6 + (kernels.hash(`${r.seed}|mx2|${sx},${sy}|${k}`) % 20);
            const cy = sy * LIFE_N + 6 + (kernels.hash(`${r.seed}|my2|${sx},${sy}|${k}`) % 20);
            if (clears(cx, cy)) { gx = cx; gy = cy; placeOk = true; }
          }
        }
      }""", "placement")
w = rep(w, """      const riseKind = realmId === "ashfall" && huskRises(r.seed, sx, sy)
        ? "husk" : "surface";
      this.spawnMonster(realmId, gx, gy, riseKind);""",
"""      const riseKind = realmId === "ashfall" && huskRises(r.seed, sx, sy)
        ? "husk" : "surface";
      if (placeOk) this.spawnMonster(realmId, gx, gy, riseKind);""", "placement-spawn")
save("world.js", w)
print("world placement OK")

g = load("game3.js")
g = rep(g, """  state.pos.set(a.x + 0.5, surfaceStandY(state.realm, a.x, a.z), a.z + 0.5);
  state.vel.set(0, 0, 0);""",
"""  state.pos.set(a.x + 0.5, surfaceStandY(state.realm, a.x, a.z), a.z + 0.5);
  sub.armLoginGuard(cellOfBlock(a.x), cellOfBlock(a.z)); // F-GAME-43: the guard re-raises at respawn too \u2014 a respawn inside a pack must not re-latch instantly (shipped code cleared nothing here)
  state.vel.set(0, 0, 0);""", "respawn-guard")
save("game3.js", g)
print("game3 respawn OK")
