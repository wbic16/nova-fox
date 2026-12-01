#!/bin/bash
set +e
cd ~/nf-repo/builds/demo92 || exit 9
python3 - <<'PY'
import pathlib
p = pathlib.Path("test3.mjs")
t = p.read_text()
section = r'''
// --- THE STRATUM (monster stream, EE 1461 design) ---------------------------
{
  console.log("\n== THE STRATUM ==");
  const gameSrc = readFileSync(new URL("./game3.js", import.meta.url), "utf8");

  // The spawn rule: one in four, hashed on the scroll's own identity.
  check("stratum: the rise hash is deterministic on the scroll's identity",
    stratumRises("trust-fall", 3, 5) === stratumRises("trust-fall", 3, 5) &&
    stratumRises("trust-fall", 3, 5) === (kernels.hash("trust-fall|stratum|3,5") % 4 === 0) &&
    stratumRises("trust-fall", 7, 2) === (kernels.hash("trust-fall|stratum|7,2") % 4 === 0));
  {
    let rises = 0;
    for (let sx = 0; sx < 16; sx++) for (let sy = 0; sy < 16; sy++)
      if (stratumRises("trust-fall", sx, sy)) rises++;
    check("stratum: the rise hash says so about one time in four (trust-fall)",
      rises >= 32 && rises <= 96, `rises=${rises}/256`);
  }

  // Scroll-open spawning: stratums rise only in Trust Fall, and
  // only where the hash says so.
  {
    const s = new Subspace();
    for (let sy = 0; sy < 6; sy++) for (let sx = 0; sx < 6; sx++) s.getScroll("trust", sx, sy);
    const us = s.monsters.filter((m) => m.kind === "stratum");
    check("stratum: stratums rise in Trust Fall scrolls", us.length > 0, `stratums=${us.length}`);
    check("stratum: every scroll-open stratum in Trust Fall stands where its scroll's hash says so",
      us.every((m) => m.realmId === "trust" &&
        stratumRises("trust-fall", Math.floor(m.gx / LIFE_N), Math.floor(m.gy / LIFE_N))));
    check("stratum: Trust Fall scrolls whose hash says no rise surface things, never stratums",
      s.monsters.filter((m) => m.kind === "surface").every((m) =>
        !stratumRises("trust-fall", Math.floor(m.gx / LIFE_N), Math.floor(m.gy / LIFE_N))));
    const sN = new Subspace();
    for (let sy = 0; sy < 3; sy++) for (let sx = 0; sx < 3; sx++) sN.getScroll("nova", sx, sy);
    const sD = new Subspace();
    for (let sy = 0; sy < 3; sy++) for (let sx = 0; sx < 3; sx++) sD.getScroll("delta", sx, sy);
    check("stratum: no stratum rises in Nova Prime or Delta Wood",
      !sN.monsters.some((m) => m.kind === "stratum") &&
      !sD.monsters.some((m) => m.kind === "stratum"));
  }

  // The realm cap counts stratums exactly as surface things.
  {
    const s = new Subspace();
    s.getScroll("trust", 0, 0);
    s.monsters.length = 0;
    s.spawnMonster("trust", 10, 10, "stratum");
    s.spawnMonster("trust", 12, 10, "stratum");
    s.spawnMonster("trust", 14, 10, "surface");
    check("stratum: the realm surface count counts stratums", s._realmSurfaceCount("trust") === 3);
    const s2 = new Subspace();
    s2.getScroll("trust", 0, 0);
    s2.monsters.length = 0;
    for (let i = 0; i < REALM_SURFACE_CAP; i++) {
      const u = s2.spawnMonster("trust", 200 + i, 200, "stratum");
      u.engaged = true; // engaged things never sink — the realm stays full
    }
    const before = s2.monsters.length;
    s2.getScroll("trust", 7, 7); // a fresh scroll that would otherwise rise one
    check("stratum: a realm full of stratums is at the cap — a new scroll rises nothing",
      s2.monsters.length === before, `monsters=${s2.monsters.length}`);
  }

  // The body: hp 3 (the glimmer's count — the read, not the body,
  // is the threat), always a stalker (the first native stalker).
  {
    const s = new Subspace();
    s.getScroll("trust", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("trust", 10, 10, "stratum");
    check("stratum: it rises with 3 hp, always a stalker", u.hp === 3 && u.role === "stalker");
    check("stratum: the guardian's gate is not its gate (damage stands)",
      guardianStrikeDamage(u, { damage: 2, charged: false }) === 2 && guardianPhase(u) === 0);
    check("stratum: two bare strikes hold, the third fells it (sword x3)",
      s.strikeMonster(u) === false && s.strikeMonster(u) === false &&
      u.alive && s.strikeMonster(u) === true && !u.alive);
    const u2 = s.spawnMonster("trust", 12, 12, "stratum");
    check("stratum: one Star Lance strike (damage 2) wounds, the second fells it (lance x2)",
      s.strikeMonster(u2) === false && s.strikeMonster(u2) === false && u2.alive && u2.hp === 1 &&
      s.strikeMonster(u2) === true && !u2.alive);
  }

  // Fight clock: stages [8,20] Layered/Faulted/Sheer, actions
  // guard/lunge/spit (guard first), base 6, spit range 11.
  check("stratum: fight-clock tables — stages [8,20] Layered/Faulted/Sheer, actions guard/lunge/spit, base 6",
    JSON.stringify(FIGHT_STAGE_TICKS.stratum) === JSON.stringify([8, 20]) &&
    JSON.stringify(FIGHT_STAGE_NAMES.stratum) === JSON.stringify(["Layered", "Faulted", "Sheer"]) &&
    JSON.stringify(MONSTER_ACTIONS.stratum) === JSON.stringify(["guard", "lunge", "spit"]) &&
    FIGHT_ACTION_BASE_TICKS.stratum === 6 &&
    monsterFightStage("stratum", 7) === 0 && monsterFightStage("stratum", 8) === 1 &&
    monsterFightStage("stratum", 20) === 2 &&
    monsterActionInterval("stratum", 0) === 6 && monsterActionInterval("stratum", 2) === 4);
  check("stratum: no MONSTER_ACCEL entry of its own — the default 1.0 accel (the undercut precedent)",
    MONSTER_ACCEL.stratum === undefined && monsterAccelFor({ kind: "stratum" }) === 1.0);
  {
    const s = new Subspace();
    s.getScroll("trust", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("trust", 10, 10, "stratum");
    const fox = { realmId: "trust", bx: 21, bz: 21 };
    for (let i = 0; i < 6; i++) s.tick(fox);
    const evs = s.drainFightEvents().filter((e) => e.monsterId === u.id && e.action !== "morph");
    check("stratum: its first fight action is the guard (guard leads the cycle)",
      evs.length >= 1 && evs[0].action === "guard",
      `evs=${JSON.stringify(evs.map((e) => e.action))}`);
    for (let i = 0; i < 14; i++) s.tick(fox);
    check("stratum: it morphs on its fight clock — Sheer at 20 fight ticks",
      u.fightStage === 2 && u.fightTicks === 20, `stage=${u.fightStage} ticks=${u.fightTicks}`);
  }
  {
    // Spit range, read straight off the fight clock: 11 reaches, 12 does not.
    const s = new Subspace();
    s.getScroll("trust", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("trust", 10, 10, "stratum");
    s.tickCount = 100;
    u.actionSeq = 2; u.nextActionTick = 100;
    s._fightTick(u, 21, 10); // the fox 11 cells east — inside spit range
    const evs11 = s.drainFightEvents().filter((e) => e.monsterId === u.id && e.action === "spit");
    check("stratum: its spit reaches at range 11", evs11.length === 1 && evs11[0].damage === 1,
      `evs=${JSON.stringify(evs11)}`);
    u.actionSeq = 2; u.nextActionTick = 100;
    s._fightTick(u, 22, 10); // the fox 12 cells east — beyond spit range
    const evs12 = s.drainFightEvents().filter((e) => e.monsterId === u.id && e.action === "spit");
    check("stratum: its spit does not reach at range 12", evs12.length === 0,
      `evs=${JSON.stringify(evs12)}`);
  }

  // Solitary, like the husk and the bracehold: NO pack strike-share
  // and NO pack memory in EITHER direction (unlike surface/flicker/undercut).
  {
    const s = new Subspace();
    s.getScroll("trust", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("trust", 12, 12, "stratum");
    const pal = s.spawnMonster("trust", 15, 12, "surface");
    s.strikeMonster(u);
    check("stratum: striking a stratum wakes no pack — it is solitary",
      u.aggro === true && !pal.aggro && !pal.engaged);
    const s2 = new Subspace();
    s2.getScroll("trust", 0, 0);
    s2.monsters.length = 0;
    const m2 = s2.spawnMonster("trust", 12, 12, "surface");
    const u2 = s2.spawnMonster("trust", 15, 12, "stratum");
    s2.strikeMonster(m2);
    check("stratum: a struck glimmer's pack call never reaches a stratum",
      m2.aggro === true && !u2.aggro && !u2.engaged);
    const s3 = new Subspace();
    s3.getScroll("trust", 0, 0);
    s3.monsters.length = 0;
    const u3 = s3.spawnMonster("trust", 12, 12, "stratum");
    const kin = s3.spawnMonster("trust", 15, 12, "stratum");
    s3.strikeMonster(u3);
    check("stratum: striking one stratum wakes no stratum kin either",
      u3.aggro === true && !kin.aggro && !kin.engaged);
    s2._noteSeen(m2, 12, 12);
    check("stratum: the pack's shared memory is NOT told to a stratum",
      u2.lastKnown === null && u2.mode === null);
    const s4 = new Subspace();
    s4.getScroll("trust", 0, 0);
    s4.monsters.length = 0;
    const u4 = s4.spawnMonster("trust", 12, 12, "stratum");
    const pal4 = s4.spawnMonster("trust", 15, 12, "surface");
    s4._noteSeen(u4, 12, 12);
    check("stratum: a stratum's sighting is NOT shared to the pack",
      pal4.lastKnown === null && pal4.mode === null);
  }

  // Guard glance on the SHARED rule: one landed strike glances off
  // a guarded stratum from any side — no frontal-only exception
  // (that exception is the bracehold's alone).
  {
    const s = new Subspace();
    s.getScroll("trust", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("trust", 12, 12, "stratum");
    u.guardTicks = 3;
    const hp0 = u.hp;
    check("stratum: a guarded strike glances — no damage, guard spent, no recoil",
      s.strikeMonster(u) === false && u.hp === hp0 &&
      u.guardTicks === 0 && (u.recoilTicks || 0) === 0);
    check("stratum: the glance spends the guard — the next strike lands true",
      s.strikeMonster(u) === false && u.hp === hp0 - 1);
    const u2 = s.spawnMonster("trust", 20, 12, "stratum");
    u2.heading = 0; u2.guardTicks = 3;
    const hp2 = u2.hp;
    check("stratum: a guarded REAR strike glances too (the shared rule — no frontal-only exception)",
      s.strikeMonster(u2, { x: u2.gx - 2, y: u2.gy }) === false && u2.hp === hp2 && u2.guardTicks === 0);
  }

  // A stalker at normal pace, and it HEARS the flute at the standard
  // factor. Staged in Delta Wood (a placed stratum) because Trust
  // Fall's strata terrain blocks this lane for every kind — the
  // movement discipline itself is realm-independent.
  const stageStratum = (snareTicks) => {
    const s = new Subspace();
    s.getScroll("delta", 0, 0); s.getScroll("delta", 1, 0);
    s.monsters.length = 0;
    const m = s.spawnMonster("delta", 30, 10, "stratum");
    m.aggro = false; m.engaged = false;
    m.hx = m.gx; m.hy = m.gy;
    if (snareTicks) m.snareTicks = snareTicks;
    for (let i = 0; i < 12; i++) s.tick({ realmId: "delta", bx: 21, bz: 21 }); // the fox at cell (10, 10)
    return m.gx;
  };
  check("stratum: a stalker at normal pace — it closes and presses at the fox's side in twelve ticks",
    stageStratum(0) === 11, `gx=${stageStratum(0)}`);
  check("stratum: the snare reaches it at the standard factor — twelve cells in twelve ticks, short of the fox",
    stageStratum(999) === 18 && stageStratum(999) > stageStratum(0), `gx=${stageStratum(999)}`);
  check("stratum: the flute's body does NOT skip it (only the husk is deaf)",
    !gameSrc.slice(gameSrc.indexOf("function fluteSnare()"), gameSrc.indexOf("function fluteSnare()") + 700).includes("stratum"));

  // Visible phase 0, like surface: shown only on phase 0 while unengaged.
  {
    const s = new Subspace();
    s.getScroll("trust", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("trust", 12, 12, "stratum");
    u.engaged = false;
    u.phase = 0;
    check("stratum: it shows on phase 0, like a glimmer", s.monsterVisible(u) === true);
    u.phase = 1;
    check("stratum: it is hidden on phase 1, like a glimmer", s.monsterVisible(u) === false);
    u.phase = 2;
    check("stratum: it is hidden on phase 2, like a glimmer", s.monsterVisible(u) === false);
  }

  // Carriable, nativeness kept; the scar, and only the scar — a
  // carried stratum's scar names Trust Fall.
  {
    const s = new Subspace();
    s.getScroll("trust", 0, 0); s.getScroll("nova", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("trust", 12, 12, "stratum");
    check("stratum: it can be carried through a rift, like a surface thing",
      s.carryMonster(u, "nova", 40, 41) === true && u.realmId === "nova");
    check("stratum: carrying never rewrites where it rose", u.nativeRealmId === "trust");
    for (let i = 0; i < 3; i++) s.strikeMonster(u);
    const bx = 40 * 2 + 1, bz = 41 * 2 + 1, by = heightAt("nova", bx, bz) + 1;
    check("stratum: on death it leaves the scar, and only the scar",
      !u.alive && s.getOverride("nova", bx, by, bz) === BLOCK.SCAR);
    check("stratum: fallen abroad, its scar line names Trust Fall as where it rose",
      s.wal.some((wr) => wr.op === "scar" && (wr.detail || "").includes("Trust Fall")));
  }

  // The intro card fires under its own name (view source pins).
  check("stratum: the intro card stands under its own name",
    gameSrc.includes('stratum: { name: "THE STRATUM"') &&
    gameSrc.includes('if (kind === "stratum") return "stratum"') &&
    gameSrc.includes("buildMonsterMesh"));
}

'''
anchor = '''  check("undercut: the intro card stands under its own name",
    gameSrc.includes('undercut: { name: "THE UNDERCUT"') &&
    gameSrc.includes('if (kind === "undercut") return "undercut"') &&
    gameSrc.includes("buildMonsterMesh"));
}
'''
assert t.count(anchor)==1
t = t.replace(anchor, anchor + section)
p.write_text(t)
print("test3.mjs ok, stratum mentions:", t.count("stratum"))
PY
echo "py_exit=$?"
node --check test3.mjs && echo "check_test3=OK"
