#!/usr/bin/env python3
D = "/home/wbic16/nf-tune2/builds/demo73/"
def load(n):
    with open(D+n, encoding="utf-8") as f: return f.read()
def save(n, s):
    with open(D+n, "w", encoding="utf-8") as f: f.write(s)
t = load("test3.mjs")
fg41 = r'''
// --- F-GAME-41 (EE 1364): monsters sluggish enough to target and -----------
// circle-strafe. Will (live EE 1333 build): "monsters are too erratic -
// you can't target them - make sure they are sluggish enough to target
// and circle strafe around". Pins: capped heading, no intercept on
// either hunt path, front-arc strikes, orbit lag, mesh facing.
{
  console.log("\n== F-GAME-41: turn cap, no intercept, front-arc strikes, orbit lag ==");
  const DEG = 180 / Math.PI;
  check("F-GAME-41: the turn cap stands at 25 deg/tick and the strike arc at +/-60 deg",
    Math.abs(MONSTER_TURN_RAD_PER_TICK * DEG - 25) < 1e-9 &&
    Math.abs(MONSTER_STRIKE_ARC_RAD * DEG - 60) < 1e-9);
  check("F-GAME-41: the pure turn helper caps, snaps inside the cap, and wraps the short way",
    Math.abs(turnHeadingToward(0, Math.PI) - MONSTER_TURN_RAD_PER_TICK) < 1e-12 &&
    turnHeadingToward(0, 0.1) === 0.1 &&
    Math.abs(angleWrap(turnHeadingToward(170 / DEG, -170 / DEG) - (-170 / DEG))) < 1e-9);

  // The heading is born on engagement, facing the fox.
  {
    const s = new Subspace();
    s.getScroll("nova", 0, 0); s.getScroll("nova", 1, 0);
    s.monsters.length = 0;
    const m = s.spawnMonster("nova", 20, 20, "surface");
    s.tick({ realmId: "nova", bx: 61, bz: 41 }); // the fox at cell (30, 20), due east
    check("F-GAME-41: engagement births the heading, facing the fox",
      m.engaged === true && Math.abs(m.heading - 0) < 1e-12, `heading=${m.heading}`);
  }

  // Scripted circle at the fixture's geometry (sword range 5.2
  // blocks = 2.6 cells, run strafe): the per-tick heading change
  // never exceeds the cap, and the facing error exceeds 45 deg on
  // at least half of ticks 3-12 (the orbit-lag property). The
  // monster is re-centred each tick so the heading state \u2014 the
  // thing under pin \u2014 is measured, not its chase position.
  {
    const s = new Subspace();
    s.getScroll("nova", 0, 0); s.getScroll("nova", 1, 0); s.getScroll("nova", 0, 1); s.getScroll("nova", 1, 1);
    s.monsters.length = 0;
    const m = s.spawnMonster("nova", 30, 30, "surface");
    m.engaged = true; m.heading = 0;
    const R = 2.6, sw = 2.21 / R; // run tangential 2.21 cells/tick at 2.6 cells: 48.7 deg/tick
    let prev = m.heading, maxDelta = 0; const errs = [];
    for (let k = 1; k <= 12; k++) {
      const th = sw * k, fx = 30 + R * Math.cos(th), fy = 30 + R * Math.sin(th);
      m.gx = 30; m.gy = 30;
      s.tick({ realmId: "nova", bx: fx * 2, bz: fy * 2 });
      maxDelta = Math.max(maxDelta, Math.abs(angleWrap(m.heading - prev))); prev = m.heading;
      errs.push(facingErrorRad(m, Math.floor(fx), Math.floor(fy)) * DEG);
    }
    check("F-GAME-41: across a scripted fox circle the heading never turns faster than 25 deg/tick",
      maxDelta <= MONSTER_TURN_RAD_PER_TICK + 1e-9, `maxDelta=${(maxDelta * DEG).toFixed(2)}`);
    check("F-GAME-41: orbit lag \u2014 facing error exceeds 45 deg on at least half of ticks 3-12 at sword range",
      errs.slice(2).filter((e) => e > 45).length >= 5,
      `errs=${errs.map((e) => Math.round(e)).join(",")}`);
  }

  // A 180 deg reversal takes at least 8 ticks to track.
  {
    const s = new Subspace();
    s.getScroll("nova", 0, 0); s.getScroll("nova", 1, 0); s.getScroll("nova", 0, 1); s.getScroll("nova", 1, 1);
    s.monsters.length = 0;
    const m = s.spawnMonster("nova", 30, 30, "surface");
    m.engaged = true; m.heading = 0; // facing east
    const west = { realmId: "nova", bx: 41, bz: 61 }; // the fox at cell (20, 30), due west
    const err = () => facingErrorRad(m, 20, 30) * DEG;
    let e3 = 0, e7 = 0, e8 = 0;
    for (let k = 1; k <= 8; k++) {
      m.gx = 30; m.gy = 30;
      s.tick(west);
      if (k === 3) e3 = err(); if (k === 7) e7 = err(); if (k === 8) e8 = err();
    }
    check("F-GAME-41: a 180 deg reversal is still >90 deg off after 3 ticks (no jink, no snap)",
      e3 > 90, `e3=${e3.toFixed(1)}`);
    check("F-GAME-41: the reversal needs its 8th tick \u2014 still off after 7, tracked on the 8th",
      e7 > 4 && e8 < 0.5, `e7=${e7.toFixed(1)} e8=${e8.toFixed(2)}`);
  }

  // Guardian stalk: no intercept (extension beyond a4cda5f, flagged
  // in the MR). The fox runs south past the Shadow; the stalk aims
  // at his CURRENT cell, so the heading stays on that cell \u2014 the
  // old intercept would have dragged it to his next cell.
  {
    const s = new Subspace();
    s.getScroll("nova", 0, 0);
    s.monsters.length = 0;
    const g = s.spawnMonster("nova", 27, 19, "guardian");
    g.boss = { state: "stalk", t: 0, slamTick: -1, slamCell: null, rushDir: null };
    g.engaged = true;
    g.heading = Math.atan2(-3, 3); // facing the fox's current cell (30, 16)
    s._playerCell = { x: 30, y: 19 }; // he was due east last tick: velocity (0, -3)
    s.tick({ realmId: "nova", bx: 61, bz: 33 }); // the fox at cell (30, 16), running north
    check("F-GAME-41: the guardian's stalk aims at the fox's current cell \u2014 no intercept drag on its heading",
      Math.abs(g.heading - Math.atan2(-3, 3)) < 1e-9, `heading=${g.heading}`);
  }

  // Front-arc strikes, on the real _fightTick body.
  {
    const s = new Subspace();
    s.getScroll("nova", 0, 0); s.getScroll("nova", 1, 0); s.getScroll("nova", 0, 1); s.getScroll("nova", 1, 1);
    s.monsters.length = 0;
    const fire = (m, seq, fx, fy) => {
      m.actionSeq = seq; m.nextActionTick = -1; s.fightEvents.length = 0;
      s._fightTick(m, fx, fy);
      return s.fightEvents.length ? s.fightEvents[s.fightEvents.length - 1].damage : null;
    };
    const m = s.spawnMonster("nova", 30, 30, "surface");
    m.heading = 0; // facing east
    check("F-GAME-41: a lunge from directly behind deals 0 (facing error 180 deg)",
      fire(m, 0, 28, 30) === 0);
    check("F-GAME-41: a lunge in front deals full damage (facing error 0 deg)",
      fire(m, 0, 32, 30) === 1);
    check("F-GAME-41: a spit from directly behind deals 0",
      fire(m, 1, 25, 30) === 0);
    check("F-GAME-41: a spit in front deals full damage",
      fire(m, 1, 35, 30) === 1);
    const g = s.spawnMonster("nova", 30, 34, "guardian");
    g.heading = 0;
    check("F-GAME-41: the guardian's shadow-spit is arc-gated too \u2014 0 behind, full in front",
      fire(g, 0, 25, 34) === 0 && fire(g, 0, 35, 34) === 2);
    check("F-GAME-41: a monster with no heading yet faces its fox by the old rule (never hunted, never gated)",
      (() => { const u = s.spawnMonster("nova", 34, 30, "surface"); u.heading = null; return fire(u, 0, 32, 30) === 1; })());
  }

  // The slam exemption, bounded and stated: the slam is not a
  // _fightTick action at all \u2014 it is the view applying an own-cell
  // 3x3 ground AoE off slamCell, with no heading anywhere in it.
  {
    check("F-GAME-41: the slam is no tracked strike \u2014 the guardian's repertoire carries no slam action",
      !MONSTER_ACTIONS.guardian.includes("slam"));
    const game = readFileSync(new URL("./game3.js", import.meta.url), "utf8");
    const slam = game.slice(game.indexOf("let slamSeenTick"), game.indexOf("function checkMonsterContact"));
    check("F-GAME-41: slam exemption \u2014 the view's slam lands on its own-cell 3x3 regardless of facing (no heading in the slam path)",
      slam.includes("Math.abs(fc.x - sc.gx) <= 1") &&
      slam.includes("hurtPlayer(monsterActionDamage(g, 4)") &&
      !slam.includes("heading"), `slice=${slam.length}b`);
  }

  // The guardian's rush: direction locked from the capped heading
  // at rush start; no mid-rush re-aim.
  {
    const s = new Subspace();
    s.getScroll("nova", 0, 0);
    s.monsters.length = 0;
    const g = s.spawnMonster("nova", 27, 19, "guardian");
    g.hp = 4; // phase 2: the rush is on its wheel
    g.boss = { state: "wind", t: 0, slamTick: -1, slamCell: null, rushDir: null };
    g.engaged = true; g.heading = 0; // facing east; the fox stands due north
    s.tick({ realmId: "nova", bx: 55, bz: 21 }); // the fox at cell (27, 10)
    check("F-GAME-41: the rush direction is taken from the capped heading at rush start (25 deg off east), not from the fox due north",
      g.boss.state === "rush" && g.boss.rushDir.x === 1 && g.boss.rushDir.y === 0,
      `state=${g.boss.state} rushDir=${JSON.stringify(g.boss.rushDir)} heading=${(g.heading * DEG).toFixed(1)}`);
    const gxBefore = g.gx;
    s.tick({ realmId: "nova", bx: 55, bz: 75 }); // the fox teleports south mid-rush: no re-aim
    check("F-GAME-41: the rush runs its locked line \u2014 east, unre-aimed by the fox's move",
      g.gx > gxBefore && g.gy === 19 && g.boss.rushDir.x === 1 && g.boss.rushDir.y === 0,
      `at=${g.gx},${g.gy} rushDir=${JSON.stringify(g.boss.rushDir)}`);
  }

  // Rendered facing follows the heading (conversion pinned on
  // known headings; wiring pinned on the real view source).
  {
    check("F-GAME-41: the mesh yaw conversion \u2014 east heading yaws 0, cell-north yaws +90 deg, cell-south -90 deg",
      Math.abs(monsterMeshYaw(0) - 0) < 1e-12 &&
      Math.abs(monsterMeshYaw(-Math.PI / 2) - Math.PI / 2) < 1e-12 &&
      Math.abs(monsterMeshYaw(Math.PI / 2) - (-Math.PI / 2)) < 1e-12);
    const game = readFileSync(new URL("./game3.js", import.meta.url), "utf8");
    check("F-GAME-41: syncMonsterMeshes derives the mesh rotation from the subspace heading; the wisp keeps the old yaw",
      game.includes("mesh.rotation.y = monsterMeshYaw(m.heading);") &&
      game.includes('m.kind !== "wisp" && m.heading !== null'));
  }
}

'''
tail = 'console.log(`\\n${pass} passed, ${fail} failed`);'
assert t.count(tail) == 1
t = t.replace(tail, fg41 + "\n" + tail)
save("test3.mjs", t)
print("test3 part2 OK")
