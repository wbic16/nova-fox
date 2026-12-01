#!/usr/bin/env python3
"""F-GAME-44 (EE 1446) phantom fixes + the identity stack re-pin.
Exact-match replacements; every anchor asserted unique. Run in builds/demo89."""
import sys

def replace(path, old, new, count=1):
    with open(path) as f:
        src = f.read()
    n = src.count(old)
    assert n == count, f"{path}: anchor found {n}x (expected {count}): {old[:80]!r}"
    src = src.replace(old, new)
    with open(path, "w") as f:
        f.write(src)
    print(f"OK {path}: {old.splitlines()[0][:60]!r}...")

G = "game3.js"
W = "world.js"
T = "test3.mjs"

# ---------- (a) stepFightEvents: the vertical gate ----------
replace(G,
"""function stepFightEvents() {""",
"""// F-GAME-44 (EE 1446): the fight layer resolves actions on cell
// distance alone (world.js _fightTick is 2D — it has no Y to read),
// so a damaging action is applied in stepFightEvents only when the
// fox's feet stand within this many blocks of the monster's centre.
// The band sits between the contact rule's 2.1 (a touch, same stand)
// and the slam's 2.6 (stepGuardianSlam's own gate; the slam does not
// travel this path). Without it, a thing could spit or lunge through
// a floor or a ceiling — the Shadow striking up through the Hall's
// roof at a fox walking the hill, a surface thing spitting down at
// a fox inside — damage from a monster the fox can neither see nor
// answer. Same-level stands sit at |dy| ~0-1: untouched.
const FIGHT_HEIGHT_TOLERANCE = 2.5;
function stepFightEvents() {""")

replace(G,
"""    if (ev.damage > 0) {
      if (ev.action === "spit" || ev.action === "shadow-spit") sfx.noise({ peak: 0.18, decay: 0.14, freq: 1500 });
      hurtPlayer(ev.damage, p, ev.action === "lunge" ? "It lunges — and connects." : "A spit of dark catches you.");
    } else if (ev.action === "lunge") {""",
"""    if (ev.damage > 0 && Math.abs(state.pos.y - p.y) <= FIGHT_HEIGHT_TOLERANCE) {
      if (ev.action === "spit" || ev.action === "shadow-spit") sfx.noise({ peak: 0.18, decay: 0.14, freq: 1500 });
      hurtPlayer(ev.damage, p, ev.action === "lunge" ? "It lunges — and connects." : "A spit of dark catches you.");
    } else if (ev.action === "lunge") {""")

# ---------- (b) checkMonsterContact: front-hemisphere dwell ----------
replace(G,
"""      if (m.kind === "guardian") setGuardianEncounter(true);
      // EE 1034 (item 3): the telegraph — a touch must dwell""",
"""      if (m.kind === "guardian") setGuardianEncounter(true);
      // F-GAME-44 (EE 1446): the dwell runs only while the thing is
      // in the fox's front hemisphere. A monster at closest approach
      // directly BEHIND the fox could otherwise dwell out its touch
      // and hurt him while his own strike — which reads only where
      // he looks — could never find it: damage from an attacker he
      // can neither see nor target. Behind him the dwell clears; it
      // starts again only when he turns or the thing comes around.
      const fx = -Math.sin(state.yaw), fz = -Math.cos(state.yaw);
      if (fx * (p.x - state.pos.x) + fz * (p.z - state.pos.z) <= 0) {
        contactDwell.delete(m.id);
        continue;
      }
      // EE 1034 (item 3): the telegraph — a touch must dwell""")

# ---------- (c) monsterWorldPos: edited ground ----------
replace(G,
"""    : heightAt(m.realmId, bx, bz) + 1;""",
"""    : sub.groundHeightAt(m.realmId, bx, bz) + 1; // F-GAME-44 (EE 1446): the mesh stands on the EDITED ground — the ground _monsterPassable reads — never sunk in (or floating off) carved or built geometry (was heightAt: unedited generation)""")

# ---------- (d) world.js: the flicker joins the flee law ----------
replace(W,
"""      if (m.kind === "surface" || m.kind === "husk" || m.kind === "bracehold" || m.kind === "undercut") {
        if ((m.reengageTicks || 0) > 0) {""",
"""      if (m.kind === "surface" || m.kind === "husk" || m.kind === "flicker" || m.kind === "bracehold" || m.kind === "undercut") {
        if ((m.reengageTicks || 0) > 0) {""")

replace(W,
"""      if ((m.kind === "surface" || m.kind === "husk" || m.kind === "bracehold" || m.kind === "undercut") && (m.engaged || m.aggro)) {""",
"""      // F-GAME-44 (EE 1446): the flicker stands in this list now.
      // It has always ENGAGED like the others (the engage list above
      // names it) but could never let go by distance, so an engaged
      // flicker's fight clock fed on indefinitely. It likewise joins
      // the hysteresis countdown above and the login-guard clear in
      // armLoginGuard: _disengage opens the REENGAGE window for
      // every kind it releases, and the window must be able to run
      // out for the release to mean what it means for the others.
      if ((m.kind === "surface" || m.kind === "husk" || m.kind === "flicker" || m.kind === "bracehold" || m.kind === "undercut") && (m.engaged || m.aggro)) {""")

replace(W,
"""    this.loginGuard = { x: cx, y: cy, ticksLeft: LOGIN_GUARD_TICKS };""",
"""    this.loginGuard = { x: cx, y: cy, ticksLeft: LOGIN_GUARD_TICKS };
    // F-GAME-44 (EE 1446): the flicker clears with the others below.""")
replace(W,
"""      if ((m.kind === "surface" || m.kind === "husk" || m.kind === "bracehold" || m.kind === "undercut") && m.engaged) this._disengage(m);""",
"""      if ((m.kind === "surface" || m.kind === "husk" || m.kind === "flicker" || m.kind === "bracehold" || m.kind === "undercut") && m.engaged) this._disengage(m);""")

# ---------- stack re-pin: identity stamp pin binds to the tree's token ----------
replace(T,
"""    check("identity build: the built game carries the identity module, under exactly the inherited ship stamp",
      html.includes("IDENTITY_ATLAS36") && html.includes("holographicCoordinate") &&
      (html.match(/NF_SHIP_EE:1427/g) || []).length === 1 &&""",
"""    // Stack re-pin (EE 1446, F-GAME-44 stack): the literal 1427 was
    // the identity tree's own provenance (its base predated the
    // EE 1440 stamp). On a stacked tree the inherited stamp is the
    // base ship's token — this pin binds to the game source's own
    // token, which is what "the inherited ship stamp" names on any
    // stack. The exactly-one assertions are unchanged.
    check("identity build: the built game carries the identity module, under exactly the inherited ship stamp",
      html.includes("IDENTITY_ATLAS36") && html.includes("holographicCoordinate") &&
      (html.match(new RegExp(game.match(/NF_SHIP_EE:\\d+/)[0], "g")) || []).length === 1 &&""")

print("ALL EDITS APPLIED")
