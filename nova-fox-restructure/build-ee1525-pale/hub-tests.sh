#!/bin/bash
set +e
cd ~/nf-repo/builds/demo99 || exit 9
python3 - <<'PY'
import pathlib
p = pathlib.Path("test3.mjs")
t = p.read_text()
section = r'''
// --- THE PALE (monster stream, EE 1524 design) -----------------------------
{
  console.log("\n== THE PALE ==");
  const gameSrc = readFileSync(new URL("./game3.js", import.meta.url), "utf8");
  const worldSrc = readFileSync(new URL("./world.js", import.meta.url), "utf8");

  check("pale: the rise hash is deterministic on the scroll's identity",
    paleRises("halycon-vector", 3, 5) === paleRises("halycon-vector", 3, 5) &&
    paleRises("halycon-vector", 3, 5) === (kernels.hash("halycon-vector|pale|3,5") % 4 === 0) &&
    paleRises("halycon-vector", 7, 2) === (kernels.hash("halycon-vector|pale|7,2") % 4 === 0));
  {
    let rises = 0;
    for (let sx = 0; sx < 16; sx++) for (let sy = 0; sy < 16; sy++)
      if (paleRises("halycon-vector", sx, sy)) rises++;
    check("pale: the rise hash says so about one time in four (halycon-vector)",
      rises >= 32 && rises <= 96, `rises=${rises}/256`);
  }
  {
    const s = new Subspace();
    for (let sy = 0; sy < 8; sy++) for (let sx = 0; sx < 8; sx++) s.getScroll("halycon", sx, sy);
    const us = s.monsters.filter((m) => m.kind === "pale");
    check("pale: pales rise in Halycon Vector scrolls", us.length > 0, `pales=${us.length}`);
    check("pale: every scroll-open pale in Halycon Vector stands where its scroll's hash says so",
      us.every((m) => m.realmId === "halycon" &&
        paleRises("halycon-vector", Math.floor(m.gx / LIFE_N), Math.floor(m.gy / LIFE_N))));
    check("pale: Halycon Vector scrolls whose hash says no rise surface things, never pales",
      s.monsters.filter((m) => m.kind === "surface").every((m) =>
        !paleRises("halycon-vector", Math.floor(m.gx / LIFE_N), Math.floor(m.gy / LIFE_N))));
    const sN = new Subspace();
    for (let sy = 0; sy < 3; sy++) for (let sx = 0; sx < 3; sx++) sN.getScroll("nova", sx, sy);
    const sW = new Subspace();
    for (let sy = 0; sy < 3; sy++) for (let sx = 0; sx < 3; sx++) sW.getScroll("willow", sx, sy);
    check("pale: no pale rises in Nova Prime or Best Willow",
      !sN.monsters.some((m) => m.kind === "pale") &&
      !sW.monsters.some((m) => m.kind === "pale"));
  }
  {
    const s = new Subspace();
    s.getScroll("halycon", 0, 0);
    s.monsters.length = 0;
    s.spawnMonster("halycon", 10, 10, "pale");
    s.spawnMonster("halycon", 12, 10, "pale");
    s.spawnMonster("halycon", 14, 10, "surface");
    check("pale: the realm surface count counts pales", s._realmSurfaceCount("halycon") === 3);
    const s2 = new Subspace();
    s2.getScroll("halycon", 0, 0);
    s2.monsters.length = 0;
    for (let i = 0; i < REALM_SURFACE_CAP; i++) {
      const u = s2.spawnMonster("halycon", 200 + i, 200, "pale");
      u.engaged = true;
    }
    const before = s2.monsters.length;
    s2.getScroll("halycon", 7, 7);
    check("pale: a realm full of pales is at the cap — a new scroll rises nothing",
      s2.monsters.length === before, `monsters=${s2.monsters.length}`);
  }
  {
    const s = new Subspace();
    s.getScroll("halycon", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("halycon", 10, 10, "pale");
    check("pale: it rises with 2 hp, always a hunter (never a stalker)", u.hp === 2 && u.role === "hunter");
    check("pale: the guardian's gate is not its gate (damage stands)",
      guardianStrikeDamage(u, { damage: 2, charged: false }) === 2 && guardianPhase(u) === 0);
    check("pale: one bare strike holds, the second fells it (sword x2)",
      s.strikeMonster(u) === false && u.alive && s.strikeMonster(u) === true && !u.alive);
    const u2 = s.spawnMonster("halycon", 12, 12, "pale");
    check("pale: one Star Lance strike (damage 2, landed as two strikes) fells it (lance x1)",
      s.strikeMonster(u2) === false && s.strikeMonster(u2) === true && !u2.alive);
  }
  check("pale: fight-clock tables — stages [6,18] Dusted/Shaled/Bared, actions spit/lunge/guard, base 6",
    JSON.stringify(FIGHT_STAGE_TICKS.pale) === JSON.stringify([6, 18]) &&
    JSON.stringify(FIGHT_STAGE_NAMES.pale) === JSON.stringify(["Dusted", "Shaled", "Bared"]) &&
    JSON.stringify(MONSTER_ACTIONS.pale) === JSON.stringify(["spit", "lunge", "guard"]) &&
    FIGHT_ACTION_BASE_TICKS.pale === 6 &&
    monsterFightStage("pale", 5) === 0 && monsterFightStage("pale", 6) === 1 &&
    monsterFightStage("pale", 18) === 2 &&
    monsterActionInterval("pale", 0) === 6 && monsterActionInterval("pale", 2) === 4);
  check("pale: no MONSTER_ACCEL entry of its own — the default 1.0 accel (the undercut/stratum/thicket/bloom/reach precedent)",
    MONSTER_ACCEL.pale === undefined && monsterAccelFor({ kind: "pale" }) === 1.0);
  check("pale: the spit-range ternary is NOT extended — range 9 stays husk+withe+reach's; the pale's spit is the standard 11",
    worldSrc.includes('const range = m.kind === "guardian" ? 12 : (m.kind === "husk" || m.kind === "withe" || m.kind === "reach") ? 9 : 11;'));
  {
    const s = new Subspace();
    s.getScroll("halycon", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("halycon", 10, 10, "pale");
    const fox = { realmId: "halycon", bx: 21, bz: 21 };
    for (let i = 0; i < 6; i++) s.tick(fox);
    const evs = s.drainFightEvents().filter((e) => e.monsterId === u.id && e.action !== "morph");
    check("pale: its first fight action is the spit (spit leads the cycle)",
      evs.length >= 1 && evs[0].action === "spit",
      `evs=${JSON.stringify(evs.map((e) => e.action))}`);
    for (let i = 0; i < 12; i++) s.tick(fox);
    check("pale: it morphs on its fight clock — Bared at 18 fight ticks",
      u.fightStage === 2 && u.fightTicks === 18, `stage=${u.fightStage} ticks=${u.fightTicks}`);
  }
  {
    const s = new Subspace();
    s.getScroll("halycon", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("halycon", 10, 10, "pale");
    s.tickCount = 100;
    u.actionSeq = 0; u.nextActionTick = 100;
    s._fightTick(u, 21, 10);
    const evs11 = s.drainFightEvents().filter((e) => e.monsterId === u.id && e.action === "spit");
    check("pale: its spit reaches at range 11 (the standard range)", evs11.length === 1 && evs11[0].damage === 1,
      `evs=${JSON.stringify(evs11)}`);
    u.actionSeq = 0; u.nextActionTick = 100;
    s._fightTick(u, 22, 10);
    const evs12 = s.drainFightEvents().filter((e) => e.monsterId === u.id && e.action === "spit");
    check("pale: its spit does NOT reach at range 12", evs12.length === 0,
      `evs=${JSON.stringify(evs12)}`);
  }
  // Solitary: NO pack strike-share and NO pack memory in EITHER direction.
  {
    const s = new Subspace();
    s.getScroll("halycon", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("halycon", 12, 12, "pale");
    const pal = s.spawnMonster("halycon", 15, 12, "surface");
    s.strikeMonster(u);
    check("pale: striking a pale wakes no pack — it is solitary",
      u.aggro === true && !pal.aggro && !pal.engaged);
    const s2 = new Subspace();
    s2.getScroll("halycon", 0, 0);
    s2.monsters.length = 0;
    const m2 = s2.spawnMonster("halycon", 12, 12, "surface");
    const u2 = s2.spawnMonster("halycon", 15, 12, "pale");
    s2.strikeMonster(m2);
    check("pale: a struck glimmer's pack call never reaches a pale",
      m2.aggro === true && !u2.aggro && !u2.engaged);
    const s3 = new Subspace();
    s3.getScroll("halycon", 0, 0);
    s3.monsters.length = 0;
    const u3 = s3.spawnMonster("halycon", 12, 12, "pale");
    const kin = s3.spawnMonster("halycon", 15, 12, "pale");
    s3.strikeMonster(u3);
    check("pale: striking one pale wakes no pale kin either",
      u3.aggro === true && !kin.aggro && !kin.engaged);
    s2._noteSeen(m2, 12, 12);
    check("pale: the pack's shared memory is NOT told to a pale",
      u2.lastKnown === null && u2.mode === null);
    check("pale: a pale's sighting is never shared to the pack (no _noteSeen call-site names pale)",
      !worldSrc.includes('m.kind === "pale") this._noteSeen') &&
      !worldSrc.includes('"pale") this._noteSeen'));
  }
  {
    const s = new Subspace();
    s.getScroll("halycon", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("halycon", 12, 12, "pale");
    u.guardTicks = 3;
    const hp0 = u.hp;
    check("pale: a guarded strike glances — no damage, guard spent, no recoil",
      s.strikeMonster(u) === false && u.hp === hp0 &&
      u.guardTicks === 0 && (u.recoilTicks || 0) === 0);
    check("pale: the glance spends the guard — the next strike lands true",
      s.strikeMonster(u) === false && u.hp === hp0 - 1);
    const u2 = s.spawnMonster("halycon", 20, 12, "pale");
    u2.heading = 0; u2.guardTicks = 3;
    const hp2 = u2.hp;
    check("pale: a guarded REAR strike glances too (the shared rule — no frontal-only exception)",
      s.strikeMonster(u2, { x: u2.gx - 2, y: u2.gy }) === false && u2.hp === hp2 && u2.guardTicks === 0);
  }
  const stagePale = (snareTicks) => {
    const s = new Subspace();
    s.getScroll("delta", 0, 0); s.getScroll("delta", 1, 0);
    s.monsters.length = 0;
    const m = s.spawnMonster("delta", 30, 10, "pale");
    m.aggro = false; m.engaged = false;
    m.hx = m.gx; m.hy = m.gy;
    if (snareTicks) m.snareTicks = snareTicks;
    for (let i = 0; i < 12; i++) s.tick({ realmId: "delta", bx: 21, bz: 21 });
    return m.gx;
  };
  check("pale: a hunter at normal pace — twelve cells in twelve ticks (the thicket/bloom hunter lane)",
    stagePale(0) === 18, `gx=${stagePale(0)}`);
  check("pale: the snare reaches it at the standard factor — six cells in twelve ticks",
    stagePale(999) === 24 && stagePale(999) > stagePale(0), `gx=${stagePale(999)}`);
  check("pale: the flute's body does NOT skip it (only the husk is deaf)",
    !gameSrc.slice(gameSrc.indexOf("function fluteSnare()"), gameSrc.indexOf("function fluteSnare()") + 700).includes("pale"));
  {
    const s = new Subspace();
    s.getScroll("halycon", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("halycon", 12, 12, "pale");
    u.engaged = false;
    u.phase = 0;
    check("pale: it shows on phase 0", s.monsterVisible(u) === true);
    u.phase = 1;
    check("pale: it STAYS shown on phase 1 — visible phase!=2, held by the brightest light", s.monsterVisible(u) === true);
    u.phase = 2;
    check("pale: it is hidden only on phase 2 — visible phase!=2", s.monsterVisible(u) === false);
  }
  {
    const s = new Subspace();
    s.getScroll("halycon", 0, 0); s.getScroll("nova", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("halycon", 12, 12, "pale");
    check("pale: it can be carried through a rift, like a surface thing",
      s.carryMonster(u, "nova", 40, 41) === true && u.realmId === "nova");
    check("pale: carrying never rewrites where it rose", u.nativeRealmId === "halycon");
    for (let i = 0; i < 2; i++) s.strikeMonster(u);
    const bx = 40 * 2 + 1, bz = 41 * 2 + 1, by = heightAt("nova", bx, bz) + 1;
    check("pale: on death it leaves the scar, and only the scar",
      !u.alive && s.getOverride("nova", bx, by, bz) === BLOCK.SCAR);
    check("pale: fallen abroad, its scar line names Halycon Vector as where it rose",
      s.wal.some((wr) => wr.op === "scar" && (wr.detail || "").includes("Halycon Vector")));
  }
  check("pale: the intro card stands under its own name",
    gameSrc.includes('pale: { name: "THE PALE"') &&
    gameSrc.includes('if (kind === "pale") return "pale"') &&
    gameSrc.includes("buildMonsterMesh"));
  check("pale: its mesh is a low wide flattened body with NO PointLight of its own",
    gameSrc.includes('if (kind === "pale")') &&
    gameSrc.includes("flattened and spread thin") &&
    gameSrc.includes("body.scale.set(1.35, 0.55, 1.1)") &&
    !gameSrc.slice(gameSrc.indexOf("flattened and spread thin"), gameSrc.indexOf("flattened and spread thin") + 1400).includes("THREE.PointLight"));
}

'''
anchor = '''  check("reach: its mesh is a long low body with NO PointLight of its own",
    gameSrc.includes('if (kind === "reach")') &&
    gameSrc.includes("drawn long and low") &&
    !gameSrc.slice(gameSrc.indexOf("drawn long and low"), gameSrc.indexOf("drawn long and low") + 1400).includes("THREE.PointLight"));
}
'''
assert t.count(anchor)==1, t.count(anchor)
t = t.replace(anchor, anchor + section)
p.write_text(t)
print("test3.mjs ok, pale checks:", t.count('check("pale:'))
PY
echo "py_exit=$?"
node --check test3.mjs && echo "check_test3=OK"
