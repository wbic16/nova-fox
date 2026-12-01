#!/bin/bash
set +e
cd ~/nf-repo/builds/demo98 || exit 9
python3 - <<'PY'
import pathlib
p = pathlib.Path("test3.mjs")
t = p.read_text()
section = r'''
// --- THE REACH (monster stream, EE 1516 design) -----------------------------
{
  console.log("\n== THE REACH ==");
  const gameSrc = readFileSync(new URL("./game3.js", import.meta.url), "utf8");
  const worldSrc = readFileSync(new URL("./world.js", import.meta.url), "utf8");

  check("reach: the rise hash is deterministic on the scroll's identity",
    reachRises("plain-view", 3, 5) === reachRises("plain-view", 3, 5) &&
    reachRises("plain-view", 3, 5) === (kernels.hash("plain-view|reach|3,5") % 4 === 0) &&
    reachRises("plain-view", 7, 2) === (kernels.hash("plain-view|reach|7,2") % 4 === 0));
  {
    let rises = 0;
    for (let sx = 0; sx < 16; sx++) for (let sy = 0; sy < 16; sy++)
      if (reachRises("plain-view", sx, sy)) rises++;
    check("reach: the rise hash says so about one time in four (plain-view)",
      rises >= 32 && rises <= 96, `rises=${rises}/256`);
  }
  {
    // Plain View density is 0.003 — the sparsest meadow ground — and
    // the realm cap holds the sweep total at 32, so the sweep is 8x8
    // (the bloom EE 1508 precedent: a 6x6 sweep can hold no rising
    // scroll of a sparse realm at all).
    const s = new Subspace();
    for (let sy = 0; sy < 8; sy++) for (let sx = 0; sx < 8; sx++) s.getScroll("plain", sx, sy);
    const us = s.monsters.filter((m) => m.kind === "reach");
    check("reach: reaches rise in Plain View scrolls", us.length > 0, `reaches=${us.length}`);
    check("reach: every scroll-open reach in Plain View stands where its scroll's hash says so",
      us.every((m) => m.realmId === "plain" &&
        reachRises("plain-view", Math.floor(m.gx / LIFE_N), Math.floor(m.gy / LIFE_N))));
    check("reach: Plain View scrolls whose hash says no rise surface things, never reaches",
      s.monsters.filter((m) => m.kind === "surface").every((m) =>
        !reachRises("plain-view", Math.floor(m.gx / LIFE_N), Math.floor(m.gy / LIFE_N))));
    const sN = new Subspace();
    for (let sy = 0; sy < 3; sy++) for (let sx = 0; sx < 3; sx++) sN.getScroll("nova", sx, sy);
    const sW = new Subspace();
    for (let sy = 0; sy < 3; sy++) for (let sx = 0; sx < 3; sx++) sW.getScroll("willow", sx, sy);
    check("reach: no reach rises in Nova Prime or Best Willow",
      !sN.monsters.some((m) => m.kind === "reach") &&
      !sW.monsters.some((m) => m.kind === "reach"));
  }
  {
    const s = new Subspace();
    s.getScroll("plain", 0, 0);
    s.monsters.length = 0;
    s.spawnMonster("plain", 10, 10, "reach");
    s.spawnMonster("plain", 12, 10, "reach");
    s.spawnMonster("plain", 14, 10, "surface");
    check("reach: the realm surface count counts reaches", s._realmSurfaceCount("plain") === 3);
    const s2 = new Subspace();
    s2.getScroll("plain", 0, 0);
    s2.monsters.length = 0;
    for (let i = 0; i < REALM_SURFACE_CAP; i++) {
      const u = s2.spawnMonster("plain", 200 + i, 200, "reach");
      u.engaged = true;
    }
    const before = s2.monsters.length;
    s2.getScroll("plain", 7, 7);
    check("reach: a realm full of reaches is at the cap — a new scroll rises nothing",
      s2.monsters.length === before, `monsters=${s2.monsters.length}`);
  }
  {
    const s = new Subspace();
    s.getScroll("plain", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("plain", 10, 10, "reach");
    check("reach: it rises with 3 hp, always a stalker (never a hunter)", u.hp === 3 && u.role === "stalker");
    check("reach: the guardian's gate is not its gate (damage stands)",
      guardianStrikeDamage(u, { damage: 2, charged: false }) === 2 && guardianPhase(u) === 0);
    check("reach: two bare strikes hold, the third fells it (sword x3)",
      s.strikeMonster(u) === false && s.strikeMonster(u) === false &&
      u.alive && s.strikeMonster(u) === true && !u.alive);
    const u2 = s.spawnMonster("plain", 12, 12, "reach");
    check("reach: one Star Lance strike (damage 2) wounds, the second fells it (lance x2)",
      s.strikeMonster(u2) === false && s.strikeMonster(u2) === false && u2.alive && u2.hp === 1 &&
      s.strikeMonster(u2) === true && !u2.alive);
  }
  check("reach: fight-clock tables — stages [7,17] Flat/Level/Crossed, actions lunge/spit/guard, base 5",
    JSON.stringify(FIGHT_STAGE_TICKS.reach) === JSON.stringify([7, 17]) &&
    JSON.stringify(FIGHT_STAGE_NAMES.reach) === JSON.stringify(["Flat", "Level", "Crossed"]) &&
    JSON.stringify(MONSTER_ACTIONS.reach) === JSON.stringify(["lunge", "spit", "guard"]) &&
    FIGHT_ACTION_BASE_TICKS.reach === 5 &&
    monsterFightStage("reach", 6) === 0 && monsterFightStage("reach", 7) === 1 &&
    monsterFightStage("reach", 17) === 2 &&
    monsterActionInterval("reach", 0) === 5 && monsterActionInterval("reach", 2) === 3);
  check("reach: no MONSTER_ACCEL entry of its own — the default 1.0 accel (the undercut/stratum/thicket/bloom precedent)",
    MONSTER_ACCEL.reach === undefined && monsterAccelFor({ kind: "reach" }) === 1.0);
  check("reach: the spit-range ternary IS extended on the withe precedent — range 9 is husk+withe+reach's",
    worldSrc.includes('const range = m.kind === "guardian" ? 12 : (m.kind === "husk" || m.kind === "withe" || m.kind === "reach") ? 9 : 11;'));
  {
    const s = new Subspace();
    s.getScroll("plain", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("plain", 10, 10, "reach");
    const fox = { realmId: "plain", bx: 21, bz: 21 };
    for (let i = 0; i < 6; i++) s.tick(fox);
    const evs = s.drainFightEvents().filter((e) => e.monsterId === u.id && e.action !== "morph");
    check("reach: its first fight action is the lunge (lunge leads the cycle)",
      evs.length >= 1 && evs[0].action === "lunge",
      `evs=${JSON.stringify(evs.map((e) => e.action))}`);
    for (let i = 0; i < 11; i++) s.tick(fox);
    check("reach: it morphs on its fight clock — Crossed at 17 fight ticks",
      u.fightStage === 2 && u.fightTicks === 17, `stage=${u.fightStage} ticks=${u.fightTicks}`);
  }
  {
    const s = new Subspace();
    s.getScroll("plain", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("plain", 10, 10, "reach");
    s.tickCount = 100;
    u.actionSeq = 1; u.nextActionTick = 100;
    s._fightTick(u, 19, 10);
    const evs9 = s.drainFightEvents().filter((e) => e.monsterId === u.id && e.action === "spit");
    check("reach: its spit reaches at range 9 (the short reach)", evs9.length === 1 && evs9[0].damage === 1,
      `evs=${JSON.stringify(evs9)}`);
    u.actionSeq = 1; u.nextActionTick = 100;
    s._fightTick(u, 20, 10);
    const evs10 = s.drainFightEvents().filter((e) => e.monsterId === u.id && e.action === "spit");
    check("reach: its spit does NOT reach at range 10 — the 10-11 band is safe footing", evs10.length === 0,
      `evs=${JSON.stringify(evs10)}`);
  }
  // Solitary: NO pack strike-share and NO pack memory in EITHER direction.
  {
    const s = new Subspace();
    s.getScroll("plain", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("plain", 12, 12, "reach");
    const pal = s.spawnMonster("plain", 15, 12, "surface");
    s.strikeMonster(u);
    check("reach: striking a reach wakes no pack — it is solitary",
      u.aggro === true && !pal.aggro && !pal.engaged);
    const s2 = new Subspace();
    s2.getScroll("plain", 0, 0);
    s2.monsters.length = 0;
    const m2 = s2.spawnMonster("plain", 12, 12, "surface");
    const u2 = s2.spawnMonster("plain", 15, 12, "reach");
    s2.strikeMonster(m2);
    check("reach: a struck glimmer's pack call never reaches a reach",
      m2.aggro === true && !u2.aggro && !u2.engaged);
    const s3 = new Subspace();
    s3.getScroll("plain", 0, 0);
    s3.monsters.length = 0;
    const u3 = s3.spawnMonster("plain", 12, 12, "reach");
    const kin = s3.spawnMonster("plain", 15, 12, "reach");
    s3.strikeMonster(u3);
    check("reach: striking one reach wakes no reach kin either",
      u3.aggro === true && !kin.aggro && !kin.engaged);
    s2._noteSeen(m2, 12, 12);
    check("reach: the pack's shared memory is NOT told to a reach",
      u2.lastKnown === null && u2.mode === null);
    check("reach: a reach's sighting is never shared to the pack (no _noteSeen call-site names reach)",
      !worldSrc.includes('m.kind === "reach") this._noteSeen') &&
      !worldSrc.includes('"reach") this._noteSeen'));
  }
  {
    const s = new Subspace();
    s.getScroll("plain", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("plain", 12, 12, "reach");
    u.guardTicks = 3;
    const hp0 = u.hp;
    check("reach: a guarded strike glances — no damage, guard spent, no recoil",
      s.strikeMonster(u) === false && u.hp === hp0 &&
      u.guardTicks === 0 && (u.recoilTicks || 0) === 0);
    check("reach: the glance spends the guard — the next strike lands true",
      s.strikeMonster(u) === false && u.hp === hp0 - 1);
    const u2 = s.spawnMonster("plain", 20, 12, "reach");
    u2.heading = 0; u2.guardTicks = 3;
    const hp2 = u2.hp;
    check("reach: a guarded REAR strike glances too (the shared rule — no frontal-only exception)",
      s.strikeMonster(u2, { x: u2.gx - 2, y: u2.gy }) === false && u2.hp === hp2 && u2.guardTicks === 0);
  }
  // A stalker at normal pace, and it HEARS the flute at the standard
  // factor. Staged in Delta Wood (a placed reach) on the stratum
  // precedent — the movement discipline itself is realm-independent,
  // and the stratum (the cast's other stalker) holds this same lane.
  const stageReach = (snareTicks) => {
    const s = new Subspace();
    s.getScroll("delta", 0, 0); s.getScroll("delta", 1, 0);
    s.monsters.length = 0;
    const m = s.spawnMonster("delta", 30, 10, "reach");
    m.aggro = false; m.engaged = false;
    m.hx = m.gx; m.hy = m.gy;
    if (snareTicks) m.snareTicks = snareTicks;
    for (let i = 0; i < 12; i++) s.tick({ realmId: "delta", bx: 21, bz: 21 });
    return m.gx;
  };
  check("reach: a stalker at normal pace — it closes and presses at the fox's side in twelve ticks (the stratum lane)",
    stageReach(0) === 11, `gx=${stageReach(0)}`);
  check("reach: the snare reaches it at the standard factor — twelve cells in twelve ticks, short of the fox",
    stageReach(999) === 18 && stageReach(999) > stageReach(0), `gx=${stageReach(999)}`);
  check("reach: the flute's body does NOT skip it (only the husk is deaf)",
    !gameSrc.slice(gameSrc.indexOf("function fluteSnare()"), gameSrc.indexOf("function fluteSnare()") + 700).includes("reach"));
  {
    const s = new Subspace();
    s.getScroll("plain", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("plain", 12, 12, "reach");
    u.engaged = false;
    u.phase = 0;
    check("reach: it shows on phase 0, like a glimmer (monsterVisible NOT extended)", s.monsterVisible(u) === true);
    u.phase = 1;
    check("reach: it is hidden on phase 1, like a glimmer", s.monsterVisible(u) === false);
    u.phase = 2;
    check("reach: it is hidden on phase 2, like a glimmer", s.monsterVisible(u) === false);
  }
  {
    const s = new Subspace();
    s.getScroll("plain", 0, 0); s.getScroll("nova", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("plain", 12, 12, "reach");
    check("reach: it can be carried through a rift, like a surface thing",
      s.carryMonster(u, "nova", 40, 41) === true && u.realmId === "nova");
    check("reach: carrying never rewrites where it rose", u.nativeRealmId === "plain");
    for (let i = 0; i < 3; i++) s.strikeMonster(u);
    const bx = 40 * 2 + 1, bz = 41 * 2 + 1, by = heightAt("nova", bx, bz) + 1;
    check("reach: on death it leaves the scar, and only the scar",
      !u.alive && s.getOverride("nova", bx, by, bz) === BLOCK.SCAR);
    check("reach: fallen abroad, its scar line names Plain View as where it rose",
      s.wal.some((wr) => wr.op === "scar" && (wr.detail || "").includes("Plain View")));
  }
  check("reach: the intro card stands under its own name",
    gameSrc.includes('reach: { name: "THE REACH"') &&
    gameSrc.includes('if (kind === "reach") return "reach"') &&
    gameSrc.includes("buildMonsterMesh"));
  check("reach: its mesh is a long low body with NO PointLight of its own",
    gameSrc.includes('if (kind === "reach")') &&
    gameSrc.includes("drawn long and low") &&
    !gameSrc.slice(gameSrc.indexOf("drawn long and low"), gameSrc.indexOf("drawn long and low") + 1400).includes("PointLight"));
}

'''
anchor = '''  check("bloom: its mesh is broad petal planes with NO PointLight of its own",
    gameSrc.includes('if (kind === "bloom")') &&
    gameSrc.includes("broad petal planes") &&
    !gameSrc.slice(gameSrc.indexOf('if (kind === "bloom")'), gameSrc.indexOf('if (kind === "bloom")') + 1400).includes("PointLight"));
}
'''
assert t.count(anchor)==1, t.count(anchor)
t = t.replace(anchor, anchor + section)
p.write_text(t)
print("test3.mjs ok, reach checks:", t.count('check("reach:'))
PY
echo "py_exit=$?"
node --check test3.mjs && echo "check_test3=OK"
