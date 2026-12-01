
// --- F-GAME-44 (EE 1446): the phantom mechanisms, closed -----------
// Will (EE 1445, on the EE 1440 ship): "still have phantom monsters
// I can't target/see attacking me". The EE 1445 recon
// (FEEDBACK-PLAY-EE1440.md) ranked the mechanisms that can damage
// the fox while unseen or untargetable; these pins run the REAL
// bodies (the view functions extracted from game3.js, the real
// Subspace) against each: (a) fight damage crossed floors and
// ceilings because the fight layer is 2D; (b) the contact dwell ran
// behind the fox's view; (c) the mesh stood on unedited generation
// while passability read the edited ground; (d) the flicker could
// engage but never disengage.
{
  console.log("\n== F-GAME-44 (EE 1446): phantom fixes — height gate, front hemisphere, edited ground, flicker flee law ==");
  const game = readFileSync(new URL("./game3.js", import.meta.url), "utf8");

  // (a) The vertical gate in stepFightEvents, on the real body.
  {
    const src = game.slice(game.indexOf("function stepFightEvents()"), game.indexOf("let slamSeenTick"));
    const TOL = Number((game.match(/const FIGHT_HEIGHT_TOLERANCE = ([\d.]+);/) || [])[1]);
    check("F-GAME-44 (EE 1446) (a): the gate stands in stepFightEvents, band 2.5 (between contact's 2.1 and the slam's 2.6)",
      src.includes("Math.abs(state.pos.y - p.y) <= FIGHT_HEIGHT_TOLERANCE") && TOL === 2.5);
    const fightFn = new Function("sub", "state", "monsterWorldPos", "sfx", "damagePopup", "FIGHT_STAGE_NAMES", "hurtPlayer", "FIGHT_HEIGHT_TOLERANCE",
      src + "; return stepFightEvents();");
    const run = (ev, centreY, feetY) => {
      const hurts = [];
      const m = { id: 99, alive: true, realmId: "nova", kind: ev.kind || "surface" };
      fightFn(
        { monsters: [m], drainFightEvents: () => [ev] },
        { realm: "nova", pos: { x: 0, y: feetY, z: 0 } },
        () => ({ x: 0, y: centreY, z: 0 }),
        { monsterMorph() {}, noise() {} }, () => {},
        { surface: ["", "", ""], guardian: ["", "", ""] },
        (d) => hurts.push(d), TOL);
      return hurts;
    };
    check("F-GAME-44 (EE 1446) (a): the Shadow's shadow-spit no longer crosses the Hall's ceiling — centre at the hall floor (5), fox walking the hill above (21): no damage",
      run({ monsterId: 99, realmId: "nova", action: "shadow-spit", damage: 3, kind: "guardian" }, DUNGEON.floorY + 1, 21).length === 0);
    check("F-GAME-44 (EE 1446) (a): a surface thing's spit no longer crosses the Hall's floor — centre on the hill (25), fox inside the Hall (5): no damage",
      run({ monsterId: 99, realmId: "nova", action: "spit", damage: 2 }, 25, DUNGEON.floorY + 1).length === 0);
    check("F-GAME-44 (EE 1446) (a): the Hall fight itself is untouched — the guardian's shadow-spit on the hall floor, fox standing on it (dy 0), lands",
      JSON.stringify(run({ monsterId: 99, realmId: "nova", action: "shadow-spit", damage: 3, kind: "guardian" }, DUNGEON.floorY + 1, DUNGEON.floorY + 1)) === "[3]");
    check("F-GAME-44 (EE 1446) (a): a same-stand lunge lands (centre 20, feet 19 — the stand's own offset)",
      JSON.stringify(run({ monsterId: 99, realmId: "nova", action: "lunge", damage: 1 }, 20, 19)) === "[1]");
    check("F-GAME-44 (EE 1446) (a): the band's edge is the band — a spit lands at tolerance − 0.5 and is refused at tolerance + 0.5",
      run({ monsterId: 99, realmId: "nova", action: "spit", damage: 2 }, 20, 20 + TOL - 0.5).length === 1 &&
      run({ monsterId: 99, realmId: "nova", action: "spit", damage: 2 }, 20, 20 + TOL + 0.5).length === 0);
  }

  // (b) The front-hemisphere dwell in checkMonsterContact, real body.
  {
    const src = game.slice(game.indexOf("function checkMonsterContact()"), game.indexOf("const contactDwell"));
    check("F-GAME-44 (EE 1446) (b): the hemisphere gate stands in checkMonsterContact (the fox's own forward: -sin/-cos of yaw)",
      src.includes("fx * (p.x - state.pos.x) + fz * (p.z - state.pos.z) <= 0"));
    const contactFn = new Function("state", "sub", "familiarSeen", "monsterWorldPos", "contactDwell", "performance", "hurtPlayer", "monsterActionDamage", "setGuardianEncounter", "playBeat", "toast", "BEAT_LINES", "sfx", "realmName", "cellOfBlock",
      src + "; return checkMonsterContact();");
    const stage = () => {
      const dwell = new Map();
      const perf = { t: 0, now() { return this.t; } };
      const st = { dead: false, realm: "nova", yaw: 0, hp: 20, pos: { x: 0, y: 20, z: 0 } };
      const m = { id: 7, alive: true, realmId: "nova", kind: "surface", gx: 0, gy: 0 };
      let mp = { x: 0, y: 20, z: -1 }; // dead ahead at yaw 0 (forward is -z)
      const hurts = [];
      const run = () => contactFn(st,
        { monsters: [m], _monsterStepBack() {}, log() {} },
        () => true, () => mp, dwell, perf,
        (d) => { hurts.push(d); st.hp -= d; }, () => 1,
        () => {}, () => {}, () => {}, {}, { contactNoise() {} }, () => "Nova",
        (b) => Math.floor(b / 2));
      return { dwell, perf, st, hurts, run, setMp: (v) => { mp = v; } };
    };
    {
      const c = stage();
      c.run(); // t=0: the dwell starts
      const started = c.dwell.has(7) && c.hurts.length === 0;
      c.perf.t = 400; c.run(); // past the 350 ms telegraph: the touch lands
      check("F-GAME-44 (EE 1446) (b): contact in front dwells and deals exactly as before",
        started && JSON.stringify(c.hurts) === "[1]", `hurts=${JSON.stringify(c.hurts)}`);
    }
    {
      const c = stage();
      c.setMp({ x: 0, y: 20, z: 1 }); // directly behind at yaw 0
      c.run(); c.perf.t = 1000; c.run(); // a full second at closest approach
      check("F-GAME-44 (EE 1446) (b): contact directly behind deals nothing — and the dwell never runs there",
        c.hurts.length === 0 && c.dwell.size === 0, `hurts=${JSON.stringify(c.hurts)} dwell=${c.dwell.size}`);
      c.st.yaw = Math.PI; // the fox turns: the same thing is in front now
      c.run(); // the dwell starts (t=1000)
      c.perf.t = 1400; c.run();
      check("F-GAME-44 (EE 1446) (b): once the fox turns, the same thing can reach him",
        JSON.stringify(c.hurts) === "[1]", `hurts=${JSON.stringify(c.hurts)}`);
    }
  }

  // (c) monsterWorldPos stands on the edited ground: real body, real Subspace.
  {
    const src = game.slice(game.indexOf("function monsterWorldPos(m)"), game.indexOf("function cuteMotion"));
    check("F-GAME-44 (EE 1446) (c): the placement reader reads the edited ground (sub.groundHeightAt), not generation heightAt",
      src.includes("sub.groundHeightAt(m.realmId, bx, bz)") && !src.includes("heightAt(m.realmId, bx, bz)"));
    const s = new Subspace();
    const posFn = new Function("DUNGEON", "heightAt", "sub", src + "; return monsterWorldPos;")(DUNGEON, heightAt, s);
    const m = { kind: "surface", realmId: "nova", gx: 10, gy: 10 }; // blocks (21, 21)
    const h = heightAt("nova", 21, 21);
    check("F-GAME-44 (EE 1446) (c): on unedited ground the mesh stands where it always stood (generation + 1)",
      posFn(m).y === h + 1, `y=${posFn(m).y} h=${h}`);
    let carved = true;
    for (let y = h; y > h - 5; y--) { if (!s.chiselBlock("nova", 21, y, 21).ok) carved = false; }
    check("F-GAME-44 (EE 1446) (c): after a 5-block carve under it, the mesh renders at the EDITED height — the ground its own passability reads",
      carved && posFn(m).y === s.groundHeightAt("nova", 21, 21) + 1 && posFn(m).y === h - 5 + 1,
      `y=${posFn(m).y} ground=${s.groundHeightAt("nova", 21, 21)}`);
    check("F-GAME-44 (EE 1446) (c): the guardian's placement is definitional and untouched (the dungeon floor + 1)",
      posFn({ kind: "guardian", realmId: "nova", gx: 10, gy: 10 }).y === DUNGEON.floorY + 1);
  }

  // (d) The flicker under the flee law, on the real Subspace.
  {
    const s = new Subspace();
    s.getScroll("nova", 0, 0); s.getScroll("nova", 1, 0); s.getScroll("nova", 2, 0);
    s.monsters.length = 0;
    const m = s.spawnMonster("nova", 12, 8, "flicker"); // row 8: the F-GAME-42 flee lane
    for (let i = 0; i < 5 && !m.engaged; i++) s.tick({ realmId: "nova", bx: 25, bz: 17 }); // the fox at cell (12, 8)
    check("F-GAME-44 (EE 1446) (d): the staged flicker engages like the others",
      m.engaged === true);
    let fx = 38; // the fox's cell: 26 cells out (beyond the radius, inside the hard break), fleeing east +1 a tick — the flicker's burst cycle (3 on, 6 still) cannot close that, and the count, not the hard break, is what is measured
    const flee = () => { fx += 1; return { realmId: "nova", bx: fx * 2 + 1, bz: 17 }; };
    for (let i = 0; i < 9; i++) s.tick(flee());
    check("F-GAME-44 (EE 1446) (d): 9 ticks beyond the radius — the flicker still holds (the count is the same count)",
      m.engaged === true, `beyond=${m.beyondTicks}`);
    s.tick(flee());
    check("F-GAME-44 (EE 1446) (d): the 10th tick breaks the flicker's pursuit — it disengages under the flee law, window open",
      m.engaged === false && (m.reengageTicks || 0) === REENGAGE_TICKS,
      `engaged=${m.engaged} reengage=${m.reengageTicks}`);
    for (let i = 0; i < 10; i++) s.tick(flee());
    check("F-GAME-44 (EE 1446) (d): the flicker's hysteresis window counts down like the others' (the countdown names it too)",
      (m.reengageTicks || 0) === REENGAGE_TICKS - 10, `reengage=${m.reengageTicks}`);
    for (let i = 0; i < REENGAGE_TICKS - 10; i++) s.tick(flee());
    check("F-GAME-44 (EE 1446) (d): and the window runs out — a flicker that let go can be met again on the same terms as any other kind",
      (m.reengageTicks || 0) === 0, `reengage=${m.reengageTicks}`);
    const s2 = new Subspace();
    s2.getScroll("nova", 0, 0); s2.getScroll("nova", 1, 0);
    s2.monsters.length = 0;
    const f2 = s2.spawnMonster("nova", 14, 12, "flicker");
    f2.engaged = true; f2.fightTicks = 50; // a pre-login engagement, staged (the F-GAME-43 shape)
    s2.armLoginGuard(12, 12);
    check("F-GAME-44 (EE 1446) (d): arming the login guard clears a flicker's pre-existing engagement at once",
      f2.engaged === false && f2.fightTicks === 0);
  }
}

