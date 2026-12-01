#!/usr/bin/env python3
from pathlib import Path

# world.js: scope the honey factors to non-hunt movement.
p = Path.home() / "nf-build-ee1710/builds/demo163/world.js"
s = p.read_text(encoding="utf-8")
def rep(old, new, n=1):
    global s
    assert s.count(old) == n, f"anchor count {s.count(old)} != {n}: {old[:80]!r}"
    s = s.replace(old, new, n)

rep(
"""    // THE HONEYBEAR (F-GAME-90 slice 3): the surface kind's rate
    // carries the honey measures — honeybearAccelFactor (defined
    // with the Honeybear measures below; function declarations
    // hoist, its constants are read at call time) scales the rate
    // per step: honey-slow on a plain step, slower still on the
    // hitch step. It only ever LOWERS the forward rate, and the
    // heavy decel (HONEYBEAR_DECEL_FACTOR, at the par clamp below)
    // only ever raises the rate at which velocity dies toward a
    // slower desired velocity — neither writes a position, neither
    // changes a desired velocity's direction, and the EE 1427/1429
    // desired-velocity ceiling clamp below stands untouched.
    const Aeff = m.kind === "surface" ? A * honeybearAccelFactor(m._honeybearStep || 0) : A;""",
"""    // THE HONEYBEAR (F-GAME-90 slice 3): the surface kind's rate
    // carries the honey measures on its NON-HUNT gait — roam,
    // search, drift, home and the held-state settle: the walks by
    // which a player first meets him. honeybearAccelFactor
    // (defined with the Honeybear measures below; function
    // declarations hoist, its constants are read at call time)
    // scales the rate per step: honey-slow on a plain step,
    // slower still on the hitch step. It only ever LOWERS the
    // forward rate, and the heavy decel (HONEYBEAR_DECEL_FACTOR,
    // at the par clamp below) only ever raises the rate at which
    // velocity dies toward a slower desired velocity — neither
    // writes a position, neither changes a desired velocity's
    // direction, and the EE 1427/1429 desired-velocity ceiling
    // clamp below stands untouched. The HUNT path (opts.hunt) is
    // deliberately NOT honeyed: the shipped glimmer fight stands
    // unchanged (EE 1709 design), and the F-GAME-33/51/96 hunt,
    // pursuit and recoil pins measure exactly that shipped spool
    // on this kind — honeying the hunt would rewrite them.
    const honey = m.kind === "surface" && !opts.hunt;
    const Aeff = honey ? A * honeybearAccelFactor(m._honeybearStep || 0) : A;""")

rep(
"""      const parC = Math.max(-(m.kind === "surface" ? Aeff * HONEYBEAR_DECEL_FACTOR : Aeff), Math.min(Aeff, par)); // THE HONEYBEAR: heavy decel — the backward clamp is DECEL_FACTOR x his own (already honey-slow) rate, so he stops like a dropped weight while starting like wading""",
"""      const parC = Math.max(-(honey ? Aeff * HONEYBEAR_DECEL_FACTOR : Aeff), Math.min(Aeff, par)); // THE HONEYBEAR: heavy decel on the non-hunt gait — the backward clamp is DECEL_FACTOR x his own (already honey-slow) rate, so he stops like a dropped weight while starting like wading""")

p.write_text(s, encoding="utf-8")
print("world fix1 ok")

# test3.mjs: the behavioral pin stages the non-hunt gait; add the hunt-stands pin.
p = Path.home() / "nf-build-ee1710/builds/demo163/test3.mjs"
s = p.read_text(encoding="utf-8")
def rep2(old, new, n=1):
    global s
    assert s.count(old) == n, f"test anchor count {s.count(old)} != {n}: {old[:80]!r}"
    s = s.replace(old, new, n)

rep2(
"""    s._monsterMove(m, 20, 12, 1, { hunt: true });
    const vPlain = Math.hypot(m.vx, m.vy);
    m.vx = 0; m.vy = 0; m._honeybearStep = 3;
    s._monsterMove(m, 20, 12, 1, { hunt: true });
    const vHitch = Math.hypot(m.vx, m.vy);""",
"""    s._monsterMove(m, 20, 12, 1);
    const vPlain = Math.hypot(m.vx, m.vy);
    m.vx = 0; m.vy = 0; m._honeybearStep = 3;
    s._monsterMove(m, 20, 12, 1);
    const vHitch = Math.hypot(m.vx, m.vy);
    m.vx = 0; m.vy = 0; m._honeybearStep = 0;
    s._monsterMove(m, 20, 12, 1, { hunt: true });
    const vHunt = Math.hypot(m.vx, m.vy);""")

rep2(
"""    check("honeybear: _monsterMove spools him honey-slow (0.55), slower on the hitch step (0.30), and he stops like a dropped weight (full stop in one settle)",
      Math.abs(vPlain - 0.55) < 1e-9 && Math.abs(vHitch - 0.30) < 1e-9 && m.vx === 0 && m.vy === 0,
      `vPlain=${vPlain} vHitch=${vHitch} vx=${m.vx}`);""",
"""    check("honeybear: _monsterMove spools him honey-slow (0.55), slower on the hitch step (0.30), and he stops like a dropped weight (full stop in one settle)",
      Math.abs(vPlain - 0.55) < 1e-9 && Math.abs(vHitch - 0.30) < 1e-9 && m.vx === 0 && m.vy === 0,
      `vPlain=${vPlain} vHitch=${vHitch} vx=${m.vx}`);
    check("honeybear: the hunt path is NOT honeyed — the shipped fight spool stands (1.0 from rest, as F-GAME-51 pins it)",
      Math.abs(vHunt - 1.0) < 1e-9, `vHunt=${vHunt}`);""")

p.write_text(s, encoding="utf-8")
print("test fix1 ok")
