#!/usr/bin/env python3
# P-3 patch: monsters, second pass — world.js (demo42 lineage).
# Every replacement is anchored on exact text and must match exactly
# once; any miss aborts the whole patch with the file untouched.
import sys

path = sys.argv[1]
src = open(path, encoding="utf-8").read()
orig = src

def rep(old, new):
    global src
    n = src.count(old)
    if n != 1:
        raise SystemExit(f"ANCHOR FAIL ({n}x): {old[:80]!r}")
    src = src.replace(old, new)

# --- A1: constants -----------------------------------------------------------
rep(
"""export const AGGRO_TICKS = 300; // EE 1023: a struck familiar's grudge, in physics ticks (~3 min)""",
"""export const AGGRO_TICKS = 300; // EE 1023: a struck familiar's grudge, in physics ticks (~3 min)
// EE 1088 (P-3): monsters, second pass — the pack remembers, and the
// ground it hunts over is the ground as edited.
export const SEARCH_TICKS = 120; // the pack's brief search at the last known place
export const PACK_SHARE_CELLS = 8; // the pack radius — the strike-aggro radius (EE 1034)
export const RISE_MIN_CELLS = 34; // a rise lands beyond the farthest sight (4 chunks = 32 cells)
export const REALM_SURFACE_CAP = 32; // a realm's standing surface population bound""")

# --- A2: scroll-open spawn respects the realm bound ---------------------------
rep(
"""    if (kernels.hash(`${r.seed}|mon|${sx},${sy}`) % 100 < 70) {""",
"""    // EE 1088 (P-3): the realm's standing bound — a scroll opens its
    // monster only while the realm holds fewer than the cap.
    if (kernels.hash(`${r.seed}|mon|${sx},${sy}`) % 100 < 70 &&
        this._realmSurfaceCount(realmId) < REALM_SURFACE_CAP) {""")

# --- A3: contact is remembered; losing the fox starts the search --------------
rep(
"""        for (let step = 0; step < steps; step++) this._monsterStep(m, tx, ty);
      } else if (m.gx !== m.hx || m.gy !== m.hy) {""",
"""        for (let step = 0; step < steps; step++) this._monsterStep(m, tx, ty);
        // EE 1088 (P-3): contact is remembered — the fox's cell is
        // the pack's last known place, shared with the pack.
        if (m.kind === "surface") this._noteSeen(m, pcx, pcy);
      } else if (m.kind === "surface" && m.lastKnown &&
                 (m.mode === "hunt" || m.mode === "search")) {
        // EE 1088 (P-3): the trail has gone cold — search the last
        // known place briefly, then give up and go home.
        this._monsterSearch(m, speed);
      } else if (m.gx !== m.hx || m.gy !== m.hy) {""")

# --- A4: rise comment ----------------------------------------------------------
rep("(18–40 cells out)",
    "(34–44 cells out since EE 1088 (P-3) — beyond the farthest sight)")

# --- A5: rise lands beyond sight, under the realm bound ------------------------
rep(
"""        if (local < 5) {
          const hsh = kernels.hash(`rise|${this.tickCount}|${this._monsterSeq}`);
          const ang = (hsh % 628) / 100, dist = 18 + ((hsh >> 3) % 23);""",
"""        // EE 1088 (P-3): a rise lands beyond the farthest sight —
        // never in plain view of the fox it will hunt — and the
        // realm's standing bound caps the rise as it caps the
        // scroll-open spawn.
        if (local < 5 && this._realmSurfaceCount(player.realmId) < REALM_SURFACE_CAP) {
          const hsh = kernels.hash(`rise|${this.tickCount}|${this._monsterSeq}`);
          const ang = (hsh % 628) / 100, dist = RISE_MIN_CELLS + ((hsh >> 3) % 11);""")

# --- A6: passable reads the edited ground; new methods --------------------------
rep(
"""    // Surface things walk the surface: a step is fine if the ground
    // doesn't jump by more than a body-height.
    const cur = heightAt(m.realmId, m.gx * 2 + 1, m.gy * 2 + 1);
    const nxt = heightAt(m.realmId, bx, bz);
    return Math.abs(nxt - cur) <= 3;
  }""",
"""    // Surface things walk the surface AS EDITED: a step is fine if
    // the ground — the replayed record's ground, not generation's
    // ghost — doesn't jump by more than a body-height (EE 1088, P-3).
    const cur = this.groundHeightAt(m.realmId, m.gx * 2 + 1, m.gy * 2 + 1);
    const nxt = this.groundHeightAt(m.realmId, bx, bz);
    return Math.abs(nxt - cur) <= 3;
  }

  // EE 1088 (P-3): the surface height of one block column in the
  // world AS EDITED — the ground a monster stands on is the ground
  // the player shaped. Layers resolve exactly as genChunk stamps
  // them: local overrides over the geometry record (P-1's resolved
  // layer, when this Subspace carries one) over base generation. A
  // realm carrying neither edits nor a record returns heightAt
  // untouched, so the unedited world paths exactly as shipped.
  groundHeightAt(realmId, bx, bz) {
    const h = heightAt(realmId, bx, bz);
    const ov = this.overrides.get(realmId);
    const geo = this.geo ? this.geo.get(realmId) : null;
    if ((!ov || ov.size === 0) && (!geo || geo.size === 0)) return h;
    for (let y = WORLD_H - 1; y >= 0; y--) {
      const key = `${bx},${y},${bz}`;
      let b;
      if (ov && ov.has(key)) b = ov.get(key);
      else if (geo && geo.has(key)) b = geo.get(key);
      else if (y > h) continue; // open air above the generated surface
      else {
        b = baseBlockAt(this, realmId, bx, y, bz, h);
        if (b === CARVE) b = BLOCK.AIR;
      }
      if (b !== BLOCK.AIR) return y;
    }
    return 0; // a column carved to the bedrock: the bedrock holds
  }

  // EE 1088 (P-3): how many living surface things a realm holds —
  // the standing bound both automatic sources consult.
  _realmSurfaceCount(realmId) {
    let n = 0;
    for (const m of this.monsters) {
      if (m.alive && m.kind === "surface" && m.realmId === realmId) n++;
    }
    return n;
  }

  // EE 1088 (P-3): contact, remembered and shared. The fox's cell
  // becomes the pack's last known place: packmates within the
  // strike-aggro radius (the pack is the group that already answers
  // a blow together) are told, so when the trail dies the whole
  // pack — not just the one who saw him — searches the same ground.
  _noteSeen(m, pcx, pcy) {
    m.mode = "hunt";
    m.lastKnown = { x: pcx, y: pcy };
    m.searchTicks = 0;
    for (const o of this.monsters) {
      if (o === m || !o.alive || o.kind !== "surface" ||
          o.realmId !== m.realmId) continue;
      const dx = o.gx - m.gx, dy = o.gy - m.gy;
      if (dx * dx + dy * dy > PACK_SHARE_CELLS * PACK_SHARE_CELLS) continue;
      o.lastKnown = { x: pcx, y: pcy };
      if (o.mode === "search") o.searchTicks = SEARCH_TICKS; // fresh trail: full clock
      else if (!o.mode) o.mode = "hunt"; // at rest: it joins the pack's hunt
    }
  }

  // EE 1088 (P-3): the search. The pack has lost the fox; it goes to
  // where he was last known and works the ground briefly — a ring of
  // waypoints around the place, time-sliced so one unreachable point
  // (a trench the player dug is a wall to the searcher too) never
  // eats the whole search — then gives up: the memory clears and the
  // shipped drift home resumes. Written in the log at both ends.
  _monsterSearch(m, speed) {
    if (m.mode === "hunt") {
      m.mode = "search";
      m.searchTicks = SEARCH_TICKS;
      this.log("search", `${realmById(m.realmId).name} ${m.lastKnown.x * 2 + 1},${m.lastKnown.y * 2 + 1}`,
        "the pack has lost the fox — it searches where he was last known");
    }
    if (--m.searchTicks <= 0) {
      m.mode = null;
      m.lastKnown = null;
      m.searchTicks = 0;
      this.log("give-up", `${realmById(m.realmId).name} ${m.gx * 2 + 1},${m.gy * 2 + 1}`,
        "the search cools — the pack disperses, each to where it rose");
      return;
    }
    const lk = m.lastKnown;
    let tx = lk.x, ty = lk.y;
    if (m.gx === lk.x && m.gy === lk.y) {
      // At the place: work the ring. The slice turns every 15 ticks.
      const RING = [[2, 0], [0, 2], [-2, 0], [0, -2],
                    [2, 2], [-2, 2], [2, -2], [-2, -2]];
      const idx = Math.floor((SEARCH_TICKS - m.searchTicks) / 15) % RING.length;
      tx = lk.x + RING[idx][0];
      ty = lk.y + RING[idx][1];
      if (m.gx === tx && m.gy === ty) return; // holding this waypoint
    }
    for (let step = 0; step < speed; step++) this._monsterStep(m, tx, ty);
  }""")

# --- A7: spawn record gains the pack memory -------------------------------------
rep(
"""      restTicks: 0,
      engaged: false, // EE 995: latched forever once it enters the fox's sphere""",
"""      restTicks: 0,
      // EE 1088 (P-3): the pack's memory — where the fox was last
      // known, and what the thing is doing about it.
      mode: null, lastKnown: null, searchTicks: 0,
      engaged: false, // EE 995: latched forever once it enters the fox's sphere""")

# --- A8: carrying clears the memory (a new home, a cold trail) -------------------
rep(
"""    m.hx = gx;
    m.hy = gy;
    m.restTicks = 0;""",
"""    m.hx = gx;
    m.hy = gy;
    m.restTicks = 0;
    m.mode = null; // EE 1088 (P-3): carried through a rift, the trail is cold
    m.lastKnown = null;
    m.searchTicks = 0;""")

if src == orig:
    raise SystemExit("no changes made")
open(path, "w", encoding="utf-8").write(src)
print("world.js patched OK")
