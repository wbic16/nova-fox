#!/bin/bash
set +e
cd ~/nf-repo/builds/demo96 || exit 9
python3 - <<'PY'
import pathlib
p = pathlib.Path("test3.mjs")
t = p.read_text()
section = r'''
// --- THE WITHE (monster stream, EE 1497 design) -----------------------------
{
  console.log("\n== THE WITHE ==");
  const gameSrc = readFileSync(new URL("./game3.js", import.meta.url), "utf8");
  const worldSrc = readFileSync(new URL("./world.js", import.meta.url), "utf8");

  check("withe: the rise hash is deterministic on the scroll's identity",
    witheRises("best-willow", 3, 5) === witheRises("best-willow", 3, 5) &&
    witheRises("best-willow", 3, 5) === (kernels.hash("best-willow|withe|3,5") % 4 === 0) &&
    witheRises("best-willow", 7, 2) === (kernels.hash("best-willow|withe|7,2") % 4 === 0));
  {
    let rises = 0;
    for (let sx = 0; sx < 16; sx++) for (let sy = 0; sy < 16; sy++)
      if (witheRises("best-willow", sx, sy)) rises++;
    check("withe: the rise hash says so about one time in four (best-willow)",
      rises >= 32 && rises <= 96, `rises=${rises}/256`);
  }
  {
    const s = new Subspace();
    for (let sy = 0; sy < 6; sy++) for (let sx = 0; sx < 6; sx++) s.getScroll("willow", sx, sy);
    const us = s.monsters.filter((m) => m.kind === "withe");
    check("withe: withes rise in Best Willow scrolls", us.length > 0, `withes=${us.length}`);
    check("withe: every scroll-open withe in Best Willow stands where its scroll's hash says so",
      us.every((m) => m.realmId === "willow" &&
        witheRises("best-willow", Math.floor(m.gx / LIFE_N), Math.floor(m.gy / LIFE_N))));
    check("withe: Best Willow scrolls whose hash says no rise surface things, never withes",
      s.monsters.filter((m) => m.kind === "surface").every((m) =>
        !witheRises("best-willow", Math.floor(m.gx / LIFE_N), Math.floor(m.gy / LIFE_N))));
    const sN = new Subspace();
    for (let sy = 0; sy < 3; sy++) for (let sx = 0; sx < 3; sx++) sN.getScroll("nova", sx, sy);
    const sE = new Subspace();
    for (let sy = 0; sy < 3; sy++) for (let sx = 0; sx < 3; sx++) sE.getScroll("elven", sx, sy);
    check("withe: no withe rises in Nova Prime or Elven Path",
      !sN.monsters.some((m) => m.kind === "withe") &&
      !sE.monsters.some((m) => m.kind === "withe"));
  }
  {
    const s = new Subspace();
    s.getScroll("willow", 0, 0);
    s.monsters.length = 0;
    s.spawnMonster("willow", 10, 10, "withe");
    s.spawnMonster("willow", 12, 10, "withe");
    s.spawnMonster("willow", 14, 10, "surface");
    check("withe: the realm surface count counts withes", s._realmSurfaceCount("willow") === 3);
    const s2 = new Subspace();
    s2.getScroll("willow", 0, 0);
    s2.monsters.length = 0;
    for (let i = 0; i < REALM_SURFACE_CAP; i++) {
      const u = s2.spawnMonster("willow", 200 + i, 200, "withe");
      u.engaged = true;
    }
    const before = s2.monsters.length;
    s2.getScroll("willow", 7, 7);
    check("withe: a realm full of withes is at the cap — a new scroll rises nothing",
      s2.monsters.length === before, `monsters=${s2.monsters.length}`);
  }
  {
    const s = new Subspace();
    s.getScroll("willow", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("willow", 10, 10, "withe");
    check("withe: it rises with 3 hp, always a hunter (never a stalker)", u.hp === 3 && u.role === "hunter");
    check("withe: the guardian's gate is not its gate (damage stands)",
      guardianStrikeDamage(u, { damage: 2, charged: false }) === 2 && guardianPhase(u) === 0);
    check("withe: two bare strikes hold, the third fells it (sword x3)",
      s.strikeMonster(u) === false && s.strikeMonster(u) === false &&
      u.alive && s.strikeMonster(u) === true && !u.alive);
    const u2 = s.spawnMonster("willow", 12, 12, "withe");
    check("withe: one Star Lance strike (damage 2) wounds, the second fells it (lance x2)",
      s.strikeMonster(u2) === false && s.strikeMonster(u2) === false && u2.alive && u2.hp === 1 &&
      s.strikeMonster(u2) === true && !u2.alive);
  }
  check("withe: fight-clock tables — stages [7,18] Hung/Loosed/Fallen, actions lunge/guard/spit, base 6",
    JSON.stringify(FIGHT_STAGE_TICKS.withe) === JSON.stringify([7, 18]) &&
    JSON.stringify(FIGHT_STAGE_NAMES.withe) === JSON.stringify(["Hung", "Loosed", "Fallen"]) &&
    JSON.stringify(MONSTER_ACTIONS.withe) === JSON.stringify(["lunge", "guard", "spit"]) &&
    FIGHT_ACTION_BASE_TICKS.withe === 6 &&
    monsterFightStage("withe", 6) === 0 && monsterFightStage("withe", 7) === 1 &&
    monsterFightStage("withe", 18) === 2 &&
    monsterActionInterval("withe", 0) === 6 && monsterActionInterval("withe", 2) === 4);
  check("withe: MONSTER_ACCEL entry 2.0 — the flicker's spool value",
    MONSTER_ACCEL.withe === 2.0 && monsterAccelFor({ kind: "withe" }) === 2.0);
  check("withe: no burst/stop clock of its own — no hunt-tick branch keys its movement on the flicker clock",
    !worldSrc.includes('m.kind === "withe" && flickerTransit') &&
    !worldSrc.includes('kind === "withe" ? "burst"'));
  {
    const s = new Subspace();
    s.getScroll("willow", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("willow", 10, 10, "withe");
    const fox = { realmId: "willow", bx: 21, bz: 21 };
    for (let i = 0; i < 6; i++) s.tick(fox);
    const evs = s.drainFightEvents().filter((e) => e.monsterId === u.id && e.action !== "morph");
    check("withe: its first fight action is the lunge (lunge leads the cycle)",
      evs.length >= 1 && evs[0].action === "lunge",
      `evs=${JSON.stringify(evs.map((e) => e.action))}`);
    for (let i = 0; i < 12; i++) s.tick(fox);
    check("withe: it morphs on its fight clock — Fallen at 18 fight ticks",
      u.fightStage === 2 && u.fightTicks === 18, `stage=${u.fightStage} ticks=${u.fightTicks}`);
  }
  {
    const s = new Subspace();
    s.getScroll("willow", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("willow", 10, 10, "withe");
    s.tickCount = 100;
    u.actionSeq = 2; u.nextActionTick = 100;
    s._fightTick(u, 19, 10);
    const evs9 = s.drainFightEvents().filter((e) => e.monsterId === u.id && e.action === "spit");
    check("withe: its spit reaches at range 9 (the husk's short range)", evs9.length === 1 && evs9[0].damage === 1,
      `evs=${JSON.stringify(evs9)}`);
    u.actionSeq = 2; u.nextActionTick = 100;
    s._fightTick(u, 20, 10);
    const evs10 = s.drainFightEvents().filter((e) => e.monsterId === u.id && e.action === "spit");
    check("withe: its spit does NOT reach at range 10 — the 10-11 band is safe footing", evs10.length === 0,
      `evs=${JSON.stringify(evs10)}`);
  }
  // Solitary, like the stratum and the husk: NO pack strike-share
  // and NO pack memory in EITHER direction.
  {
    const s = new Subspace();
    s.getScroll("willow", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("willow", 12, 12, "withe");
    const pal = s.spawnMonster("willow", 15, 12, "surface");
    s.strikeMonster(u);
    check("withe: striking a withe wakes no pack — it is solitary",
      u.aggro === true && !pal.aggro && !pal.engaged);
    const s2 = new Subspace();
    s2.getScroll("willow", 0, 0);
    s2.monsters.length = 0;
    const m2 = s2.spawnMonster("willow", 12, 12, "surface");
    const u2 = s2.spawnMonster("willow", 15, 12, "withe");
    s2.strikeMonster(m2);
    check("withe: a struck glimmer's pack call never reaches a withe",
      m2.aggro === true && !u2.aggro && !u2.engaged);
    const s3 = new Subspace();
    s3.getScroll("willow", 0, 0);
    s3.monsters.length = 0;
    const u3 = s3.spawnMonster("willow", 12, 12, "withe");
    const kin = s3.spawnMonster("willow", 15, 12, "withe");
    s3.strikeMonster(u3);
    check("withe: striking one withe wakes no withe kin either",
      u3.aggro === true && !kin.aggro && !kin.engaged);
    s2._noteSeen(m2, 12, 12);
    check("withe: the pack's shared memory is NOT told to a withe",
      u2.lastKnown === null && u2.mode === null);
    check("withe: a withe's sighting is never shared to the pack (no _noteSeen call-site names withe)",
      !worldSrc.includes('m.kind === "withe") this._noteSeen') &&
      !worldSrc.includes('"withe") this._noteSeen'));
  }
  {
    const s = new Subspace();
    s.getScroll("willow", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("willow", 12, 12, "withe");
    u.guardTicks = 3;
    const hp0 = u.hp;
    check("withe: a guarded strike glances — no damage, guard spent, no recoil",
      s.strikeMonster(u) === false && u.hp === hp0 &&
      u.guardTicks === 0 && (u.recoilTicks || 0) === 0);
    check("withe: the glance spends the guard — the next strike lands true",
      s.strikeMonster(u) === false && u.hp === hp0 - 1);
    const u2 = s.spawnMonster("willow", 20, 12, "withe");
    u2.heading = 0; u2.guardTicks = 3;
    const hp2 = u2.hp;
    check("withe: a guarded REAR strike glances too (the shared rule — no frontal-only exception)",
      s.strikeMonster(u2, { x: u2.gx - 2, y: u2.gy }) === false && u2.hp === hp2 && u2.guardTicks === 0);
  }
  const stageWithe = (snareTicks) => {
    const s = new Subspace();
    s.getScroll("delta", 0, 0); s.getScroll("delta", 1, 0);
    s.monsters.length = 0;
    const m = s.spawnMonster("delta", 30, 10, "withe");
    m.aggro = false; m.engaged = false;
    m.hx = m.gx; m.hy = m.gy;
    if (snareTicks) m.snareTicks = snareTicks;
    for (let i = 0; i < 12; i++) s.tick({ realmId: "delta", bx: 21, bz: 21 });
    return m.gx;
  };
  check("withe: a hunter at normal pace — twelve cells in twelve ticks (the thicket hunter lane)",
    stageWithe(0) === 18, `gx=${stageWithe(0)}`);
  check("withe: the snare reaches it at the standard factor — six cells in twelve ticks",
    stageWithe(999) === 24 && stageWithe(999) > stageWithe(0), `gx=${stageWithe(999)}`);
  check("withe: the flute's body does NOT skip it (only the husk is deaf)",
    !gameSrc.slice(gameSrc.indexOf("function fluteSnare()"), gameSrc.indexOf("function fluteSnare()") + 700).includes("withe"));
  {
    const s = new Subspace();
    s.getScroll("willow", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("willow", 12, 12, "withe");
    u.engaged = false;
    u.phase = 0;
    check("withe: it shows on phase 0, like a glimmer", s.monsterVisible(u) === true);
    u.phase = 1;
    check("withe: it is hidden on phase 1, like a glimmer", s.monsterVisible(u) === false);
    u.phase = 2;
    check("withe: it is hidden on phase 2, like a glimmer", s.monsterVisible(u) === false);
  }
  {
    const s = new Subspace();
    s.getScroll("willow", 0, 0); s.getScroll("nova", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("willow", 12, 12, "withe");
    check("withe: it can be carried through a rift, like a surface thing",
      s.carryMonster(u, "nova", 40, 41) === true && u.realmId === "nova");
    check("withe: carrying never rewrites where it rose", u.nativeRealmId === "willow");
    for (let i = 0; i < 3; i++) s.strikeMonster(u);
    const bx = 40 * 2 + 1, bz = 41 * 2 + 1, by = heightAt("nova", bx, bz) + 1;
    check("withe: on death it leaves the scar, and only the scar",
      !u.alive && s.getOverride("nova", bx, by, bz) === BLOCK.SCAR);
    check("withe: fallen abroad, its scar line names Best Willow as where it rose",
      s.wal.some((wr) => wr.op === "scar" && (wr.detail || "").includes("Best Willow")));
  }
  check("withe: the intro card stands under its own name",
    gameSrc.includes('withe: { name: "THE WITHE"') &&
    gameSrc.includes('if (kind === "withe") return "withe"') &&
    gameSrc.includes("buildMonsterMesh"));
  check("withe: its mesh is hanging strands with NO PointLight of its own",
    gameSrc.includes('if (kind === "withe")') &&
    !gameSrc.slice(gameSrc.indexOf('if (kind === "withe")'), gameSrc.indexOf('if (kind === "withe")') + 1400).includes("PointLight"));
}

'''
anchor = '''  check("thicket: its mesh is stem strokes with NO PointLight of its own",
    gameSrc.includes('if (kind === "thicket")') &&
    !gameSrc.slice(gameSrc.indexOf('if (kind === "thicket")'), gameSrc.indexOf('if (kind === "thicket")') + 1200).includes("PointLight"));
}
'''
assert t.count(anchor)==1, t.count(anchor)
t = t.replace(anchor, anchor + section)
p.write_text(t)
print("test3.mjs ok, withe checks:", t.count('check("withe:'))
PY
echo "py_exit=$?"
node --check test3.mjs && echo "check_test3=OK"
