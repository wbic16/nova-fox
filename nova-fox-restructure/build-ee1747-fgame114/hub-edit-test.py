#!/usr/bin/env python3
import pathlib
p = pathlib.Path.home() / "nf-build-ee1747/builds/demo171/test3.mjs"
src = p.read_text()
anchor = "  // Low-HP white-out: the pure curve."
assert src.count(anchor) == 1
pins = r'''  // F-GAME-114 (EE 1747): the guardian never enters the wall. At every
  // phase (hp 30/20/10), under every movement source (stalk pursuit,
  // F-GAME-96 recoil, rush, settle-carried velocity), the guardian's
  // BODY BOX — centre at the shipped mesh position (px*2+1.5,
  // py*2+1.5), half-extent GUARDIAN_BODY_HALF_BLOCKS — never overlaps
  // a solid block of the Hall (perimeter, the six pillar columns, the
  // Deep Stone pedestal), read through the same baseBlockAt/isSolid
  // oracle the fox collides against. Heart gating is out of scope.
  {
    const HALF114 = WORLD.GUARDIAN_BODY_HALF_BLOCKS ?? 0.8;
    check("fgame114: the guardian body half-extent constant stands at 0.8 blocks (mesh scale 1.7, torso ~1.33x1.56)",
      WORLD.GUARDIAN_BODY_HALF_BLOCKS === 0.8, `half=${WORLD.GUARDIAN_BODY_HALF_BLOCKS}`);
    const bodyClear114 = (s, m) => {
      const cx = m.px * 2 + 1.5, cz = m.py * 2 + 1.5;
      if (cx - HALF114 < DUNGEON.x0 + 1 || cx + HALF114 > DUNGEON.x1 ||
          cz - HALF114 < DUNGEON.z0 + 1 || cz + HALF114 > DUNGEON.z1) return { clear: false, at: "perimeter-span" };
      const bx0 = Math.floor(cx - HALF114), bx1 = Math.floor(cx + HALF114 - 1e-9);
      const bz0 = Math.floor(cz - HALF114), bz1 = Math.floor(cz + HALF114 - 1e-9);
      for (let bx = bx0; bx <= bx1; bx++) for (let bz = bz0; bz <= bz1; bz++)
        for (let y = DUNGEON.floorY + 1; y <= DUNGEON.floorY + 2; y++)
          if (WORLD.isSolid(baseBlockAt(s, m.realmId, bx, y, bz))) return { clear: false, at: `${bx},${y},${bz}` };
      return { clear: true, at: "" };
    };
    const stage114 = (hp, gx, gy) => {
      const s = new Subspace(); s.getScroll("nova", 0, 0); s.monsters.length = 0;
      const g = s.spawnMonster("nova", gx, gy, "guardian"); g.hp = hp; return { s, g };
    };
    // Drive a move source; return the first body-overlap detail or "".
    const drive114 = (fn, s, g, ticks) => {
      let worst = "";
      for (let i = 0; i < ticks; i++) { fn(i); const c = bodyClear114(s, g); if (!c.clear && !worst) worst = `tick${i} solid@${c.at} pos=${g.px.toFixed(2)},${g.py.toFixed(2)}`; }
      return worst;
    };
    for (const hp of [30, 20, 10]) {
      const ph = guardianPhase({ kind: "guardian", hp });
      // Direct passability: pillar cell, pedestal cell and the
      // wall-adjacent cell refuse the body; open floor admits it.
      {
        const { g } = stage114(hp, 27, 19);
        check(`fgame114: phase ${ph} (hp ${hp}) — _monsterPassable refuses pillar/pedestal/wall-adjacent cells, admits open floor`,
          g && stage114(hp, 27, 19).s._monsterPassable(g, 26, 15) === false &&
          stage114(hp, 27, 19).s._monsterPassable(g, 30, 17) === false &&
          stage114(hp, 27, 19).s._monsterPassable(g, 20, 17) === false &&
          stage114(hp, 27, 19).s._monsterPassable(g, 27, 19) === true &&
          stage114(hp, 27, 19).s._monsterPassable(g, 27, 17) === true);
      }
      // Stalk pursuit at every pillar, the pedestal, and all four walls.
      {
        const runs = [
          [21, 17, 24, 14], [24, 15, 28, 15], [28, 15, 33, 15],
          [21, 18, 24, 21], [24, 20, 28, 20], [28, 20, 33, 20],
          [28, 17, 33, 17], [30, 18, 30, 14],
          [23, 17, 18, 17], [28, 18, 33, 18], [27, 16, 27, 11], [27, 21, 27, 24],
        ];
        let worst = "";
        for (const [sx, sy, tx, ty] of runs) {
          const { s, g } = stage114(hp, sx, sy);
          const w = drive114(() => s._monsterMove(g, tx, ty, ph === 3 ? 2 : 1, { hunt: true }), s, g, 10);
          if (w && !worst) worst = `stage ${sx},${sy} -> ${tx},${ty}: ${w}`;
        }
        check(`fgame114: phase ${ph} (hp ${hp}) — stalk pursuit never puts the body in a pillar, the pedestal, or a wall`, !worst, worst);
      }
      // Recoil from a landed strike (F-GAME-96 path), carried by settle.
      {
        let worst = "";
        for (const [sx, sy, fx] of [[24, 15, 23], [23, 17, 24]]) {
          const { s, g } = stage114(hp, sx, sy);
          s.strikeMonster(g, { x: fx, y: sy }); g.hp = hp; // the phase stands as staged; the kick is the F-GAME-96 impulse
          const w = drive114(() => s._monsterSettle(g), s, g, 8);
          if (w && !worst) worst = `stage ${sx},${sy} struck from ${fx},${sy}: ${w}`;
        }
        check(`fgame114: phase ${ph} (hp ${hp}) — strike recoil carried by the settle never puts the body in geometry`, !worst, worst);
      }
      // Rush (the wheel unlocks it at phase >= 2; the integrator path
      // is phase-independent and is pinned at every phase).
      {
        let worst = "";
        for (const [sx, sy, dx, dy] of [[24, 15, 1, 0], [28, 17, 1, 0]]) {
          const { s, g } = stage114(hp, sx, sy);
          let travelled = 0;
          const w = drive114(() => {
            const remain = 4 - travelled;
            const dv = Math.min(4, MONSTER_SPEED_CEILING, remain);
            const res = s._monsterMove(g, g.px + dx * dv * 4, g.py + dy * dv * 4, 0,
              { desired: { x: dx * dv, y: dy * dv }, accel: GUARDIAN_RUSH_ACCEL });
            travelled += res.moved;
          }, s, g, 6);
          if (w && !worst) worst = `stage ${sx},${sy} rush east: ${w}`;
        }
        check(`fgame114: phase ${ph} (hp ${hp}) — the rush never tunnels or enters a pillar / the pedestal`, !worst, worst);
      }
      // Settle with a carried velocity beside geometry.
      {
        let worst = "";
        for (const [sx, sy] of [[24, 15], [28, 17]]) {
          const { s, g } = stage114(hp, sx, sy);
          g.vx = 1.5; g.vy = 0; // a carried recoil-speed velocity, east toward the obstacle
          const w = drive114(() => s._monsterSettle(g), s, g, 8);
          if (w && !worst) worst = `stage ${sx},${sy} vx=1.5: ${w}`;
        }
        check(`fgame114: phase ${ph} (hp ${hp}) — settle-carried velocity never puts the body in geometry`, !worst, worst);
      }
      // Regression: on open floor the guardian still reaches slam
      // reach of the fox in every phase (the fix must not strand him).
      {
        const { s, g } = stage114(hp, 27, 19);
        const w = drive114(() => s._monsterMove(g, 27, 16, ph === 3 ? 2 : 1, { hunt: true }), s, g, 14);
        const reach = Math.max(Math.abs(27 - g.gx), Math.abs(16 - g.gy));
        check(`fgame114: phase ${ph} (hp ${hp}) — regression: the guardian still reaches slam reach on open floor, body clear throughout`,
          !w && reach <= 1, `worst=${w} reach=${reach} pos=${g.px.toFixed(2)},${g.py.toFixed(2)}`);
      }
    }
  }

'''
src = src.replace(anchor, pins + anchor)
p.write_text(src)
print("pins inserted")
