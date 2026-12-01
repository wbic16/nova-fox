#!/usr/bin/env python3
import pathlib
p = pathlib.Path.home() / "nf-build-ee1747/builds/demo171/test3.mjs"
src = p.read_text()

old_recoil = """        let worst = "";
        for (const [sx, sy, fx] of [[24, 15, 23], [23, 17, 24]]) {
          const { s, g } = stage114(hp, sx, sy);
          s.strikeMonster(g, { x: fx, y: sy }); g.hp = hp; // the phase stands as staged; the kick is the F-GAME-96 impulse
          const w = drive114(() => s._monsterSettle(g), s, g, 8);
          if (w && !worst) worst = `stage ${sx},${sy} struck from ${fx},${sy}: ${w}`;
        }"""
new_recoil = """        let worst = "";
        for (const [sx, sy, fx, tx] of [[24, 15, 23, 28], [23, 17, 24, 18]]) {
          const { s, g } = stage114(hp, sx, sy);
          s.strikeMonster(g, { x: fx, y: sy }); g.hp = hp; // the phase stands as staged; the kick is the F-GAME-96 impulse
          // The kick writes velocity only; the fight's next stalk
          // integrations carry it (a settle alone brakes a 1.0 kick
          // inside the tick, F-GAME-51 — the displacement the fox
          // sees is kick + stalk, which is what this pin drives).
          const w = drive114(() => s._monsterMove(g, tx, sy, ph === 3 ? 2 : 1, { hunt: true }), s, g, 8);
          if (w && !worst) worst = `stage ${sx},${sy} struck from ${fx},${sy}: ${w}`;
        }"""
assert src.count(old_recoil) == 1
src = src.replace(old_recoil, new_recoil)

old_settle = """          g.vx = 1.5; g.vy = 0; // a carried recoil-speed velocity, east toward the obstacle"""
new_settle = """          g.vx = MONSTER_SPEED_CEILING; g.vy = 0; // a carried ceiling-speed velocity (rush-spool / recoil carry), east toward the obstacle"""
assert src.count(old_settle) == 1
src = src.replace(old_settle, new_settle)
p.write_text(src)
print("pins strengthened")
