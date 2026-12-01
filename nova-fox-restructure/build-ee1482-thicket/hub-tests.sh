#!/bin/bash
set +e
cd ~/nf-repo/builds/demo94 || exit 9
python3 - <<'PY'
import pathlib
p = pathlib.Path("test3.mjs")
t = p.read_text()
section = r'''
// --- THE THICKET (monster stream, EE 1481 design) ---------------------------
{
  console.log("\n== THE THICKET ==");
  const gameSrc = readFileSync(new URL("./game3.js", import.meta.url), "utf8");

  check("thicket: the rise hash is deterministic on the scroll's identity",
    thicketRises("elven-path", 3, 5) === thicketRises("elven-path", 3, 5) &&
    thicketRises("elven-path", 3, 5) === (kernels.hash("elven-path|thicket|3,5") % 4 === 0) &&
    thicketRises("elven-path", 7, 2) === (kernels.hash("elven-path|thicket|7,2") % 4 === 0));
  {
    let rises = 0;
    for (let sx = 0; sx < 16; sx++) for (let sy = 0; sy < 16; sy++)
      if (thicketRises("elven-path", sx, sy)) rises++;
    check("thicket: the rise hash says so about one time in four (elven-path)",
      rises >= 32 && rises <= 96, `rises=${rises}/256`);
  }
  {
    const s = new Subspace();
    for (let sy = 0; sy < 6; sy++) for (let sx = 0; sx < 6; sx++) s.getScroll("elven", sx, sy);
    const us = s.monsters.filter((m) => m.kind === "thicket");
    check("thicket: thickets rise in Elven Path scrolls", us.length > 0, `thickets=${us.length}`);
    check("thicket: every scroll-open thicket in Elven Path stands where its scroll's hash says so",
      us.every((m) => m.realmId === "elven" &&
        thicketRises("elven-path", Math.floor(m.gx / LIFE_N), Math.floor(m.gy / LIFE_N))));
    check("thicket: Elven Path scrolls whose hash says no rise surface things, never thickets",
      s.monsters.filter((m) => m.kind === "surface").every((m) =>
        !thicketRises("elven-path", Math.floor(m.gx / LIFE_N), Math.floor(m.gy / LIFE_N))));
    const sN = new Subspace();
    for (let sy = 0; sy < 3; sy++) for (let sx = 0; sx < 3; sx++) sN.getScroll("nova", sx, sy);
    const sD = new Subspace();
    for (let sy = 0; sy < 3; sy++) for (let sx = 0; sx < 3; sx++) sD.getScroll("trust", sx, sy);
    check("thicket: no thicket rises in Nova Prime or Trust Fall",
      !sN.monsters.some((m) => m.kind === "thicket") &&
      !sD.monsters.some((m) => m.kind === "thicket"));
  }
  {
    const s = new Subspace();
    s.getScroll("elven", 0, 0);
    s.monsters.length = 0;
    s.spawnMonster("elven", 10, 10, "thicket");
    s.spawnMonster("elven", 12, 10, "thicket");
    s.spawnMonster("elven", 14, 10, "surface");
    check("thicket: the realm surface count counts thickets", s._realmSurfaceCount("elven") === 3);
    const s2 = new Subspace();
    s2.getScroll("elven", 0, 0);
    s2.monsters.length = 0;
    for (let i = 0; i < REALM_SURFACE_CAP; i++) {
      const u = s2.spawnMonster("elven", 200 + i, 200, "thicket");
      u.engaged = true;
    }
    const before = s2.monsters.length;
    s2.getScroll("elven", 7, 7);
    check("thicket: a realm full of thickets is at the cap — a new scroll rises nothing",
      s2.monsters.length === before, `monsters=${s2.monsters.length}`);
  }
  {
    const s = new Subspace();
    s.getScroll("elven", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("elven", 10, 10, "thicket");
    check("thicket: it rises with 3 hp, always a hunter (never a stalker)", u.hp === 3 && u.role === "hunter");
    check("thicket: the guardian's gate is not its gate (damage stands)",
      guardianStrikeDamage(u, { damage: 2, charged: false }) === 2 && guardianPhase(u) === 0);
    check("thicket: two bare strikes hold, the third fells it (sword x3)",
      s.strikeMonster(u) === false && s.strikeMonster(u) === false &&
      u.alive && s.strikeMonster(u) === true && !u.alive);
    const u2 = s.spawnMonster("elven", 12, 12, "thicket");
    check("thicket: one Star Lance strike (damage 2) wounds, the second fells it (lance x2)",
      s.strikeMonster(u2) === false && s.strikeMonster(u2) === false && u2.alive && u2.hp === 1 &&
      s.strikeMonster(u2) === true && !u2.alive);
  }
  check("thicket: fight-clock tables — stages [6,16] Shaded/Canopied/Crowned, actions guard/spit/lunge, base 5",
    JSON.stringify(FIGHT_STAGE_TICKS.thicket) === JSON.stringify([6, 16]) &&
    JSON.stringify(FIGHT_STAGE_NAMES.thicket) === JSON.stringify(["Shaded", "Canopied", "Crowned"]) &&
    JSON.stringify(MONSTER_ACTIONS.thicket) === JSON.stringify(["guard", "spit", "lunge"]) &&
    FIGHT_ACTION_BASE_TICKS.thicket === 5 &&
    monsterFightStage("thicket", 5) === 0 && monsterFightStage("thicket", 6) === 1 &&
    monsterFightStage("thicket", 16) === 2 &&
    monsterActionInterval("thicket", 0) === 5 && monsterActionInterval("thicket", 2) === 3);
  check("thicket: no MONSTER_ACCEL entry of its own — the default 1.0 accel (the undercut/stratum precedents)",
    MONSTER_ACCEL.thicket === undefined && monsterAccelFor({ kind: "thicket" }) === 1.0);
  {
    const s = new Subspace();
    s.getScroll("elven", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("elven", 10, 10, "thicket");
    const fox = { realmId: "elven", bx: 21, bz: 21 };
    for (let i = 0; i < 5; i++) s.tick(fox);
    const evs = s.drainFightEvents().filter((e) => e.monsterId === u.id && e.action !== "morph");
    check("thicket: its first fight action is the guard (guard leads the cycle)",
      evs.length >= 1 && evs[0].action === "guard",
      `evs=${JSON.stringify(evs.map((e) => e.action))}`);
    for (let i = 0; i < 11; i++) s.tick(fox);
    check("thicket: it morphs on its fight clock — Crowned at 16 fight ticks",
      u.fightStage === 2 && u.fightTicks === 16, `stage=${u.fightStage} ticks=${u.fightTicks}`);
  }
  {
    const s = new Subspace();
    s.getScroll("elven", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("elven", 10, 10, "thicket");
    s.tickCount = 100;
    u.actionSeq = 1; u.nextActionTick = 100;
    s._fightTick(u, 21, 10);
    const evs11 = s.drainFightEvents().filter((e) => e.monsterId === u.id && e.action === "spit");
    check("thicket: its spit reaches at range 11 (the generic rule)", evs11.length === 1 && evs11[0].damage === 1,
      `evs=${JSON.stringify(evs11)}`);
    u.actionSeq = 1; u.nextActionTick = 100;
    s._fightTick(u, 22, 10);
    const evs12 = s.drainFightEvents().filter((e) => e.monsterId === u.id && e.action === "spit");
    check("thicket: its spit does not reach at range 12", evs12.length === 0,
      `evs=${JSON.stringify(evs12)}`);
  }
  // A PACK kind, like surface/flicker/undercut: strike share and
  // shared memory in BOTH directions (the undercut precedent).
  {
    const s = new Subspace();
    s.getScroll("elven", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("elven", 12, 12, "thicket");
    const pal = s.spawnMonster("elven", 15, 12, "surface");
    s.strikeMonster(u);
    check("thicket: striking a thicket wakes the pack, as a glimmer's blow does",
      u.aggro === true && pal.aggro === true && pal.engaged === true);
    const s2 = new Subspace();
    s2.getScroll("elven", 0, 0);
    s2.monsters.length = 0;
    const m2 = s2.spawnMonster("elven", 12, 12, "surface");
    const u2 = s2.spawnMonster("elven", 15, 12, "thicket");
    s2.strikeMonster(m2);
    check("thicket: a struck glimmer's pack call wakes the thicket",
      m2.aggro === true && u2.aggro === true && u2.engaged === true);
    const s3 = new Subspace();
    s3.getScroll("elven", 0, 0);
    s3.monsters.length = 0;
    const u3 = s3.spawnMonster("elven", 12, 12, "thicket");
    const kin = s3.spawnMonster("elven", 15, 12, "thicket");
    s3.strikeMonster(u3);
    check("thicket: striking one thicket wakes its thicket kin",
      u3.aggro === true && kin.aggro === true && kin.engaged === true);
    s2._noteSeen(m2, 12, 12);
    check("thicket: the pack's shared memory is told to a thicket",
      u2.lastKnown !== null && u2.mode !== null);
    const s4 = new Subspace();
    s4.getScroll("elven", 0, 0);
    s4.monsters.length = 0;
    const u4 = s4.spawnMonster("elven", 12, 12, "thicket");
    const pal4 = s4.spawnMonster("elven", 15, 12, "surface");
    s4._noteSeen(u4, 12, 12);
    check("thicket: a thicket's sighting is shared to the pack",
      pal4.lastKnown !== null);
    // The hunt-tick call-site itself: a hunting thicket tells the pack (source pin, the stratum/bracehold precedent surface).
    const worldSrc = readFileSync(new URL("./world.js", import.meta.url), "utf8");
    check("thicket: its hunt tick carries its own _noteSeen call-site",
      worldSrc.includes('if (m.kind === "thicket") this._noteSeen(m, pcx, pcy)'));
  }
  {
    const s = new Subspace();
    s.getScroll("elven", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("elven", 12, 12, "thicket");
    u.guardTicks = 3;
    const hp0 = u.hp;
    check("thicket: a guarded strike glances — no damage, guard spent, no recoil",
      s.strikeMonster(u) === false && u.hp === hp0 &&
      u.guardTicks === 0 && (u.recoilTicks || 0) === 0);
    check("thicket: the glance spends the guard — the next strike lands true",
      s.strikeMonster(u) === false && u.hp === hp0 - 1);
    const u2 = s.spawnMonster("elven", 20, 12, "thicket");
    u2.heading = 0; u2.guardTicks = 3;
    const hp2 = u2.hp;
    check("thicket: a guarded REAR strike glances too (the shared rule — no frontal-only exception)",
      s.strikeMonster(u2, { x: u2.gx - 2, y: u2.gy }) === false && u2.hp === hp2 && u2.guardTicks === 0);
  }
  // A hunter at normal pace, and it HEARS the flute at the standard
  // factor. Staged in Delta Wood (a placed thicket), the undercut
  // precedent lane — the movement discipline is realm-independent.
  const stageThicket = (snareTicks) => {
    const s = new Subspace();
    s.getScroll("delta", 0, 0); s.getScroll("delta", 1, 0);
    s.monsters.length = 0;
    const m = s.spawnMonster("delta", 30, 10, "thicket");
    m.aggro = false; m.engaged = false;
    m.hx = m.gx; m.hy = m.gy;
    if (snareTicks) m.snareTicks = snareTicks;
    for (let i = 0; i < 12; i++) s.tick({ realmId: "delta", bx: 21, bz: 21 });
    return m.gx;
  };
  check("thicket: a hunter at normal pace — twelve cells in twelve ticks (no half-step, no burst)",
    stageThicket(0) === 18, `gx=${stageThicket(0)}`);
  check("thicket: the snare reaches it at the standard factor — six cells in twelve ticks",
    stageThicket(999) === 24 && stageThicket(999) > stageThicket(0), `gx=${stageThicket(999)}`);
  check("thicket: the flute's body does NOT skip it (only the husk is deaf)",
    !gameSrc.slice(gameSrc.indexOf("function fluteSnare()"), gameSrc.indexOf("function fluteSnare()") + 700).includes("thicket"));
  {
    const s = new Subspace();
    s.getScroll("elven", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("elven", 12, 12, "thicket");
    u.engaged = false;
    u.phase = 0;
    check("thicket: it shows on phase 0, like a glimmer", s.monsterVisible(u) === true);
    u.phase = 1;
    check("thicket: it is hidden on phase 1, like a glimmer", s.monsterVisible(u) === false);
    u.phase = 2;
    check("thicket: it is hidden on phase 2, like a glimmer", s.monsterVisible(u) === false);
  }
  {
    const s = new Subspace();
    s.getScroll("elven", 0, 0); s.getScroll("nova", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("elven", 12, 12, "thicket");
    check("thicket: it can be carried through a rift, like a surface thing",
      s.carryMonster(u, "nova", 40, 41) === true && u.realmId === "nova");
    check("thicket: carrying never rewrites where it rose", u.nativeRealmId === "elven");
    for (let i = 0; i < 3; i++) s.strikeMonster(u);
    const bx = 40 * 2 + 1, bz = 41 * 2 + 1, by = heightAt("nova", bx, bz) + 1;
    check("thicket: on death it leaves the scar, and only the scar",
      !u.alive && s.getOverride("nova", bx, by, bz) === BLOCK.SCAR);
    check("thicket: fallen abroad, its scar line names Elven Path as where it rose",
      s.wal.some((wr) => wr.op === "scar" && (wr.detail || "").includes("Elven Path")));
  }
  check("thicket: the intro card stands under its own name",
    gameSrc.includes('thicket: { name: "THE THICKET"') &&
    gameSrc.includes('if (kind === "thicket") return "thicket"') &&
    gameSrc.includes("buildMonsterMesh"));
  check("thicket: its mesh is stem strokes with NO PointLight of its own",
    gameSrc.includes('if (kind === "thicket")') &&
    !gameSrc.slice(gameSrc.indexOf('if (kind === "thicket")'), gameSrc.indexOf('if (kind === "thicket")') + 1200).includes("PointLight"));
}

'''
anchor = '''  check("stratum: the intro card stands under its own name",
    gameSrc.includes('stratum: { name: "THE STRATUM"') &&
    gameSrc.includes('if (kind === "stratum") return "stratum"') &&
    gameSrc.includes("buildMonsterMesh"));
}
'''
assert t.count(anchor)==1, t.count(anchor)
t = t.replace(anchor, anchor + section)
p.write_text(t)
print("test3.mjs ok, thicket checks:", t.count('check("thicket:'))
PY
echo "py_exit=$?"
node --check test3.mjs && echo "check_test3=OK"
