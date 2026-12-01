#!/usr/bin/env python3
import pathlib
p = pathlib.Path.home() / "nf-env/areas/demo35/engine/integration/world.js"
t = p.read_text(encoding="utf-8")

def sub(old, new, n=1):
    global t
    assert t.count(old) == n, f"count {t.count(old)} != {n} for: {old[:70]!r}"
    t = t.replace(old, new)

# 1) Guardian HP 3 -> 6, with the reason on the line.
sub(
"""      hp: kind === "guardian" ? 3 : kind === "wisp" ? 2 : 2,""",
"""      // EE 1037 (item 3): the Shadow takes SIX true strikes now —
      // but see the gate below: most strikes are not true. The
      // number is not the difficulty; the shuttered Heart is.
      hp: kind === "guardian" ? 6 : kind === "wisp" ? 2 : 2,
      boss: null, // EE 1037 (item 3): the Shadow's fight state (guardians only)""")

# 2) The tick branch: the guardian leaves the generic hunt.
sub(
"""      const pcx = cellOfBlock(player.bx), pcy = cellOfBlock(player.bz);
      const ddx = pcx - m.gx, ddy = pcy - m.gy;""",
"""      const pcx = cellOfBlock(player.bx), pcy = cellOfBlock(player.bz);
      const ddx = pcx - m.gx, ddy = pcy - m.gy;
      // EE 1037 (item 3): the Shadow keeps its own counsel — while
      // the fox is in its realm its fight is the state machine
      // below, not the generic hunt. (When the tick presents no
      // player — a featured introduction — the loop has already
      // continued above, so the fight holds its breath like
      // everything else.)
      if (m.kind === "guardian") { this._guardianTick(m, pcx, pcy); continue; }""")

# 3) The boss state machine + gate, placed after _monsterStepBack's
#    closing (anchor on the gravity section header that follows it).
anchor = """  // --- gravity ---------------------------------------------------------------"""
boss = """  // --- the Shadow (EE 1037, item 3) ------------------------------------------
  // The Unexpected Hall's guardian becomes a real fight. In the
  // world's terms: the Shadow bears the Heart at its chest, and the
  // Heart is its weak point (canon — Joy's barrow line: "Find the
  // Shadow, strike at the Heart"). Most of the time the Heart is
  // SHUTTERED — guarded, dim, and strikes glance off it. The fight
  // is a wheel the fox learns to read:
  //   guard    — it keeps its post by the stone, asleep to the fox.
  //   stalk    — woken, it comes at the fox (intercept, like the
  //              hunters) until it stands in slam reach.
  //   telegraph — it REARS for 2 ticks (1 tick in phase 3): held
  //              still, eyes flaring. The tell is long on purpose:
  //              the lesson is *move*.
  //   slam     — one tick: it falls on its own cell and the cells
  //              beside it. game3 reads slamTick and applies the
  //              hurt (game3 owns all player hurt); a fox who
  //              moved a cell, jumped, or dashed is not there.
  //   exposed  — the slam spends it: 3 ticks (2 in phase 3) with
  //              the chest-Heart flared full. Strikes land true.
  //   wind/rush (phase 2+) — after an exposure it lowers, locks its
  //              line on the fox's cell, and rushes up to 4 cells
  //              along it; then it is exposed again, briefly.
  // Phases derive from hp (guardianPhase): the fight tightens as
  // the Shadow loses it. If the fox leaves the hall's reach the
  // wheel sleeps back to guard; the wounds persist.
  _guardianTick(m, pcx, pcy) {
    if (!m.boss) m.boss = { state: "guard", t: 0, slamTick: -1, slamCell: null, rushDir: null };
    const b = m.boss;
    const phase = guardianPhase(m);
    const distC = Math.max(Math.abs(pcx - m.gx), Math.abs(pcy - m.gy));
    if (b.state === "guard") {
      if (distC <= 6) {
        b.state = "stalk"; b.t = 0;
        m.engaged = true; m.phase = 0;
        this.log("boss", `${realmById(m.realmId).name} ${m.gx * 2 + 1},${m.gy * 2 + 1}`,
          "the Shadow wakes — the fight for the Heart begins");
      } else if (m.gx !== m.hx || m.gy !== m.hy) {
        this._monsterStep(m, m.hx, m.hy); // drift back to its post
      }
      return;
    }
    if (distC > 8 && b.state === "stalk") {
      b.state = "guard"; b.t = 0; // the fox is gone from the hall's reach
      return;
    }
    b.t++;
    if (b.state === "stalk") {
      const pv = this._playerVel || { x: 0, y: 0 };
      const steps = phase === 3 ? 2 : 1;
      for (let s = 0; s < steps; s++) this._monsterStep(m, pcx + pv.x, pcy + pv.y);
      const nd = Math.max(Math.abs(pcx - m.gx), Math.abs(pcy - m.gy));
      if (nd <= 1) {
        b.state = "telegraph"; b.t = 0;
        this.log("boss", `${realmById(m.realmId).name} ${m.gx * 2 + 1},${m.gy * 2 + 1}`,
          "the Shadow rears — its slam is coming");
      }
    } else if (b.state === "telegraph") {
      if (b.t >= (phase === 3 ? 1 : 2)) {
        b.state = "slam"; b.t = 0;
        b.slamTick = this.tickCount;
        b.slamCell = { gx: m.gx, gy: m.gy };
        this.log("boss", `${realmById(m.realmId).name} ${m.gx * 2 + 1},${m.gy * 2 + 1}`,
          "the Shadow falls — the slam lands");
      }
    } else if (b.state === "slam") {
      b.state = "exposed"; b.t = 0;
    } else if (b.state === "exposed") {
      if (b.t >= (phase === 3 ? 2 : 3)) {
        if (phase >= 2) { b.state = "wind"; b.t = 0; }
        else { b.state = "stalk"; b.t = 0; }
      }
    } else if (b.state === "wind") {
      b.rushDir = { x: Math.sign(pcx - m.gx), y: Math.sign(pcy - m.gy) };
      if (b.t >= 1) { b.state = "rush"; b.t = 0; }
    } else if (b.state === "rush") {
      const d = b.rushDir || { x: 0, y: 0 };
      for (let s = 0; s < 4; s++) {
        const nx = m.gx + d.x, ny = m.gy + d.y;
        if (!this._monsterPassable(m, nx, ny)) break;
        m.gx = nx; m.gy = ny;
      }
      this.log("boss", `${realmById(m.realmId).name} ${m.gx * 2 + 1},${m.gy * 2 + 1}`,
        "the Shadow rushes — and spends itself");
      b.state = "exposed"; b.t = 0;
    }
  }

"""
sub(anchor, boss + anchor)

# 4) The pure gate + phase functions, exported for the suite and the
#    view. Placed just before the gravity scroll section's exports —
#    anchor on the AGGRO_TICKS export block's end (TRAVERSAL_CELLS).
sub(
"""export const TRAVERSAL_CELLS = 10; // EE 1023: the traversal lend's reach, in Life cells""",
"""export const TRAVERSAL_CELLS = 10; // EE 1023: the traversal lend's reach, in Life cells

// EE 1037 (item 3): the Shadow's phase, from its wounds alone —
// phase 1 unwounded-ish (hp 5–6), phase 2 at hp <= 4 (it learns
// the rush), phase 3 at hp <= 2 (shorter tells, shorter mercy).
export function guardianPhase(m) {
  if (!m || m.kind !== "guardian") return 0;
  return m.hp <= 2 ? 3 : m.hp <= 4 ? 2 : 1;
}

// EE 1037 (item 3): what a strike against the Shadow is WORTH, in
// hit points of damage — the Heart gate, pure so the suite pins it
// and the view quotes it. Exposed Heart: the weapon's damage, +1
// for a charged blow (item 4). Shuttered Heart: a charged blow
// cracks the shutter for 1; anything else glances — 0. Non-guardian
// things are not gated: the weapon's damage stands.
export function guardianStrikeDamage(m, opts = {}) {
  const base = opts.damage ?? 1;
  if (!m || m.kind !== "guardian") return base;
  const exposed = !!(m.boss && m.boss.state === "exposed");
  if (exposed) return base + (opts.charged ? 1 : 0);
  return opts.charged ? 1 : 0;
}""")

p.write_text(t, encoding="utf-8")
print("world.js edits applied")
