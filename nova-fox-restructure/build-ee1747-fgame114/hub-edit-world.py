#!/usr/bin/env python3
import pathlib
p = pathlib.Path.home() / "nf-build-ee1747/builds/demo171/world.js"
src = p.read_text()

# 1. Named body half-extent constant, beside GUARDIAN_RUSH_ACCEL.
old = 'export const GUARDIAN_RUSH_ACCEL = 4.0; // the lunge: full rush pace inside one tick, as a body'
new = '''export const GUARDIAN_RUSH_ACCEL = 4.0; // the lunge: full rush pace inside one tick, as a body
// F-GAME-114 (EE 1747): the guardian's BODY half-extent, in blocks.
// Pinned from the shipped mesh: game3.js builds the guardian at
// scale 1.7 with a torso BoxGeometry of 0.78 x 0.72 x 0.92 local
// units — about 1.33 x 1.56 blocks worn — so the deep axis's half
// is 0.78 blocks; the body box tested in subspace is the square of
// half-extent 0.8 blocks about the mesh centre (px*2+1.5,
// py*2+1.5). Before this constant the guardian was a point: its
// passability knew only the Hall's bounding box, and a centre-legal
// position already rendered the body inside pillars and walls.
export const GUARDIAN_BODY_HALF_BLOCKS = 0.8;'''
assert src.count(old) == 1
src = src.replace(old, new)

# 2. The swept body test inside _monsterMove's constraint pass.
old = """    m.vx = nvx; m.vy = nvy; m.px = npx; m.py = npy;
    m.gx = Math.round(m.px); m.gy = Math.round(m.py);"""
new = """    // F-GAME-114: for the guardian the constraint pass above is not
    // enough — it tests the candidate CENTRE cell, destination only,
    // while the body is 1.6 blocks wide and a tick's displacement
    // can reach the 1.94-cell ceiling (rush spool, recoil carry),
    // tunnelling half-cell-wide pillars. So the guardian's accepted
    // displacement is SWEPT: the body box (GUARDIAN_BODY_HALF_BLOCKS
    // about the mesh centre) must stay clear of solid Hall geometry
    // at every sample along the step (0.2-cell samples). A refused
    // sweep falls back to the swept axis projections, mirroring the
    // wall-slide above; if neither axis sweeps clear, the position
    // holds, the velocity zeroes, and the move reports blocked —
    // the rush reads that as spent, exactly as a centre refusal.
    // Strictly guardian-only: no other kind's motion changes.
    if (m.kind === "guardian" && (npx !== oldPx || npy !== oldPy)) {
      const sweptClear = (ex, ey) => {
        const d = Math.hypot(ex - oldPx, ey - oldPy);
        const steps = Math.max(1, Math.ceil(d / 0.2));
        for (let i = 1; i <= steps; i++) {
          if (!this._guardianBodyClearAt(m, oldPx + (ex - oldPx) * (i / steps), oldPy + (ey - oldPy) * (i / steps))) return false;
        }
        return true;
      };
      if (!sweptClear(npx, npy)) {
        if (npx !== oldPx && sweptClear(npx, oldPy)) { npy = oldPy; nvy = 0; }
        else if (npy !== oldPy && sweptClear(oldPx, npy)) { npx = oldPx; nvx = 0; }
        else { npx = oldPx; npy = oldPy; nvx = 0; nvy = 0; blocked = true; }
      }
    }
    m.vx = nvx; m.vy = nvy; m.px = npx; m.py = npy;
    m.gx = Math.round(m.px); m.gy = Math.round(m.py);"""
assert src.count(old) == 1
src = src.replace(old, new)

# 3. The body-clear oracle + the taught _monsterPassable guardian branch.
old = """  _monsterPassable(m, gx, gy) {
    const bx = gx * 2 + 1, bz = gy * 2 + 1;
    if (m.kind === "guardian") {
      // The guardian keeps the hall.
      return bx >= DUNGEON.x0 + 1 && bx <= DUNGEON.x1 - 1 &&
        bz >= DUNGEON.z0 + 1 && bz <= DUNGEON.z1 - 1;
    }"""
new = """  // F-GAME-114: is the guardian's BODY clear at a continuous
  // position? The body box (GUARDIAN_BODY_HALF_BLOCKS about the
  // mesh centre, standing span floorY+1..floorY+2) must stay inside
  // the Hall's interior span and off every solid block column the
  // Hall really has — perimeter brick, the six pillar columns, the
  // Deep Stone pedestal, the shaft's spiral bricks — read through
  // baseBlockAt/isSolid, the same oracle the fox collides against.
  // Outside the dungeon realm there is no Hall geometry to consult
  // and the bounding-box rule alone stands, as shipped.
  _guardianBodyClearAt(m, px, py) {
    if (m.realmId !== DUNGEON.realm) return true;
    const H = GUARDIAN_BODY_HALF_BLOCKS;
    const cx = px * 2 + 1.5, cz = py * 2 + 1.5;
    if (cx - H < DUNGEON.x0 + 1 || cx + H > DUNGEON.x1 ||
        cz - H < DUNGEON.z0 + 1 || cz + H > DUNGEON.z1) return false;
    const bx0 = Math.floor(cx - H), bx1 = Math.floor(cx + H - 1e-9);
    const bz0 = Math.floor(cz - H), bz1 = Math.floor(cz + H - 1e-9);
    for (let bx = bx0; bx <= bx1; bx++) {
      for (let bz = bz0; bz <= bz1; bz++) {
        for (let y = DUNGEON.floorY + 1; y <= DUNGEON.floorY + 2; y++) {
          if (isSolid(baseBlockAt(this, m.realmId, bx, y, bz))) return false;
        }
      }
    }
    return true;
  }

  _monsterPassable(m, gx, gy) {
    const bx = gx * 2 + 1, bz = gy * 2 + 1;
    if (m.kind === "guardian") {
      // The guardian keeps the hall: the bounding box stands as the
      // outer bound, and F-GAME-114 adds the Hall's real geometry —
      // a cell is passable only if the guardian's whole body, centred
      // on that cell, clears every solid column it would occupy.
      if (!(bx >= DUNGEON.x0 + 1 && bx <= DUNGEON.x1 - 1 &&
            bz >= DUNGEON.z0 + 1 && bz <= DUNGEON.z1 - 1)) return false;
      return this._guardianBodyClearAt(m, gx, gy);
    }"""
assert src.count(old) == 1
src = src.replace(old, new)
p.write_text(src)
print("world fix applied")
