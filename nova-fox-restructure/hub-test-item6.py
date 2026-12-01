#!/usr/bin/env python3
import pathlib
D = pathlib.Path.home() / "nf-item6/builds/demo67"
p = D / "test3.mjs"
t = p.read_text(encoding="utf-8")

old = "  SNARE_TICKS, SNARE_FACTOR, snareStepSplit, snaredSteps,\n"
assert t.count(old) == 1
t = t.replace(old, "  SNARE_TICKS, SNARE_FACTOR, snareStepSplit, snaredSteps, huskSteps, huskRises,\n")

section = r'''
// --- Item #6: THE CINDER HUSK (monster stream) ------------------------------
{
  console.log("\n== Item #6: THE CINDER HUSK ==");
  const gameSrc = readFileSync(new URL("./game3.js", import.meta.url), "utf8");

  // The spawn rule: one in four, hashed on the scroll's own identity.
  check("husk: the rise hash is deterministic on the scroll's identity",
    huskRises("ashfall-haven", 3, 5) === huskRises("ashfall-haven", 3, 5));
  let rises = 0;
  for (let sx = 0; sx < 16; sx++) for (let sy = 0; sy < 16; sy++)
    if (huskRises("ashfall-haven", sx, sy)) rises++;
  check("husk: the rise hash says so about one time in four",
    rises >= 32 && rises <= 96, `rises=${rises}/256`);

  // Scroll-open spawning: husks rise only in Ashfall, and only where
  // the hash says so; every other scroll-open monster is a surface thing.
  {
    const s = new Subspace();
    for (let sy = 0; sy < 6; sy++) for (let sx = 0; sx < 6; sx++) s.getScroll("ashfall", sx, sy);
    const husks = s.monsters.filter((m) => m.kind === "husk");
    check("husk: husks rise in Ashfall scrolls", husks.length > 0, `husks=${husks.length}`);
    check("husk: every scroll-open husk stands where its scroll's hash says so",
      husks.every((m) => m.realmId === "ashfall" &&
        huskRises("ashfall-haven", Math.floor(m.gx / LIFE_N), Math.floor(m.gy / LIFE_N))));
    check("husk: Ashfall scrolls whose hash says no rise surface things, never husks",
      s.monsters.filter((m) => m.kind === "surface").every((m) =>
        !huskRises("ashfall-haven", Math.floor(m.gx / LIFE_N), Math.floor(m.gy / LIFE_N))));
    const sN = new Subspace();
    for (let sy = 0; sy < 3; sy++) for (let sx = 0; sx < 3; sx++) sN.getScroll("nova", sx, sy);
    check("husk: no husk rises in Nova Prime",
      !sN.monsters.some((m) => m.kind === "husk"));
  }

  // The realm cap counts husks exactly as surface things.
  {
    const s = new Subspace();
    s.getScroll("ashfall", 0, 0);
    s.monsters.length = 0;
    s.spawnMonster("ashfall", 10, 10, "husk");
    s.spawnMonster("ashfall", 12, 10, "husk");
    s.spawnMonster("ashfall", 14, 10, "surface");
    check("husk: the realm surface count counts husks", s._realmSurfaceCount("ashfall") === 3);
    const s2 = new Subspace();
    s2.getScroll("ashfall", 0, 0);
    s2.monsters.length = 0;
    for (let i = 0; i < REALM_SURFACE_CAP; i++) {
      const h = s2.spawnMonster("ashfall", 200 + i, 200, "husk");
      h.engaged = true; // engaged things never sink — the realm stays full
    }
    const before = s2.monsters.length;
    s2.getScroll("ashfall", 7, 7); // a fresh scroll that would otherwise rise one
    check("husk: a realm full of husks is at the cap — a new scroll rises nothing",
      s2.monsters.length === before, `monsters=${s2.monsters.length}`);
  }

  // Hard: hp 4, every strike true (no Heart gate).
  {
    const s = new Subspace();
    s.getScroll("nova", 0, 0);
    s.monsters.length = 0;
    const h = s.spawnMonster("ashfall", 10, 10, "husk");
    check("husk: it rises with 4 hp, always a hunter", h.hp === 4 && h.role === "hunter");
    check("husk: the guardian's gate is not its gate (damage stands)",
      guardianStrikeDamage(h, { damage: 2, charged: false }) === 2 && guardianPhase(h) === 0);
    check("husk: three bare strikes hold, the fourth fells it (sword x4)",
      s.strikeMonster(h) === false && s.strikeMonster(h) === false &&
      s.strikeMonster(h) === false && h.alive && s.strikeMonster(h) === true && !h.alive);
    const h2 = s.spawnMonster("ashfall", 12, 12, "husk");
    // The view lands a damage-2 blow as two strikeMonster calls (the
    // Lance's built damage) — two such blows fell the husk.
    check("husk: one Star Lance strike (damage 2) wounds, the second fells it (lance x2)",
      s.strikeMonster(h2) === false && s.strikeMonster(h2) === false && h2.alive && h2.hp === 2 &&
      s.strikeMonster(h2) === false && s.strikeMonster(h2) === true && !h2.alive);
  }

  // Slow by nature, deaf to the snare: the P-4 stage, restaged.
  const stageHusk = (snareTicks) => {
    const s = new Subspace();
    s.getScroll("nova", 0, 0); s.getScroll("nova", 1, 0);
    s.monsters.length = 0;
    const m = s.spawnMonster("nova", 30, 10, "husk");
    m.aggro = false; m.engaged = false;
    m.hx = m.gx; m.hy = m.gy;
    if (snareTicks) m.snareTicks = snareTicks;
    for (let i = 0; i < 12; i++) s.tick({ realmId: "nova", bx: 21, bz: 21 }); // the fox at cell (10, 10)
    return m.gx;
  };
  check("husk: half the steps a glimmer takes — six cells in twelve ticks",
    stageHusk(0) === 24, `gx=${stageHusk(0)}`);
  check("husk: the snare leaves its steps unchanged (it does not hear the flute)",
    stageHusk(999) === 24, `gx=${stageHusk(999)}`);
  check("husk: the flute's body skips the husk beside the Shadow and the wisp",
    gameSrc.includes('m.kind === "husk") continue; // Item #6'));

  // Solitary: no pack share in either direction, no shared memory.
  {
    const s = new Subspace();
    s.getScroll("nova", 0, 0);
    s.monsters.length = 0;
    const h = s.spawnMonster("nova", 12, 12, "husk");
    const pal = s.spawnMonster("nova", 15, 12, "surface");
    s.strikeMonster(h);
    check("husk: striking a husk does not wake the pack",
      h.aggro === true && !pal.aggro && !pal.engaged);
    const s2 = new Subspace();
    s2.getScroll("nova", 0, 0);
    s2.monsters.length = 0;
    const m2 = s2.spawnMonster("nova", 12, 12, "surface");
    const h2 = s2.spawnMonster("nova", 15, 12, "husk");
    s2.strikeMonster(m2);
    check("husk: a struck glimmer's pack call does not wake the husk",
      m2.aggro === true && !h2.aggro && !h2.engaged);
    s2._noteSeen(m2, 12, 12);
    check("husk: the pack's shared memory is never told to a husk",
      h2.lastKnown === null && h2.mode === null);
  }

  // Carriable, nativeness kept; shown longer; the scar, and only the scar.
  {
    const s = new Subspace();
    s.getScroll("ashfall", 0, 0); s.getScroll("nova", 0, 0);
    s.monsters.length = 0;
    const h = s.spawnMonster("ashfall", 12, 12, "husk");
    check("husk: it can be carried through a rift, like a surface thing",
      s.carryMonster(h, "nova", 40, 41) === true && h.realmId === "nova");
    check("husk: carrying never rewrites where it rose", h.nativeRealmId === "ashfall");
    h.phase = 1;
    check("husk: it stays shown longer — visible in phase 1, where a glimmer is not",
      s.monsterVisible(h) === true);
    const g = s.spawnMonster("nova", 20, 20, "surface");
    g.phase = 1; g.engaged = false;
    check("husk: (control) a glimmer in phase 1 is between glimpses",
      s.monsterVisible(g) === false);
    for (let i = 0; i < 4; i++) s.strikeMonster(h);
    const bx = 40 * 2 + 1, bz = 41 * 2 + 1, by = heightAt("nova", bx, bz) + 1;
    check("husk: on death it leaves the scar, and only the scar",
      !h.alive && s.getOverride("nova", bx, by, bz) === BLOCK.SCAR);
    check("husk: fallen abroad, its scar line names Ashfall as where it rose",
      s.wal.some((w) => w.op === "scar" && (w.detail || "").includes("Ashfall Haven")));
  }

  // The intro card fires under its own name (view source pins).
  check("husk: the intro card stands under its own name",
    gameSrc.includes('husk: { name: "THE CINDER HUSK"') &&
    gameSrc.includes('|| kind === "husk" ? kind : "surface"') &&
    gameSrc.includes("buildMonsterMesh"));
}
'''

marker = "\nconsole.log(`\\n${pass} passed, ${fail} failed`);"
assert t.count(marker) == 1, t.count(marker)
t = t.replace(marker, section + marker)
p.write_text(t, encoding="utf-8")
print("test3.mjs: husk section added")
