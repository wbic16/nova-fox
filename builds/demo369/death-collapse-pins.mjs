// AAA death collapse — PIN-DCOLL-*. A kill holds the mesh through
// GROK-1C SHRINK. Run: node death-collapse-pins.mjs
import { readFileSync } from "node:fs";

function between(src, a, b) {
  const i = src.indexOf(a);
  const j = i >= 0 ? src.indexOf(b, i + a.length) : -1;
  return i >= 0 && j > i ? src.slice(i, j) : "";
}

export async function deathCollapsePins(check, treeUrl) {
  const game = readFileSync(new URL("./game3.js", treeUrl), "utf8");
  const world = readFileSync(new URL("./world.js", treeUrl), "utf8");
  const sync = between(game, "function syncMonsterMeshes(dt) {", "function buildGummyMesh(");
  const block = between(game, "// DEATH-COLLAPSE-BEGIN", "// DEATH-COLLAPSE-END");
  const fight = between(world, "  _fightTick(m, pcx, pcy) {", "  drainFightEvents()");
  let D = null;
  try {
    const qi = game.indexOf("const Q4_MUFFIN_STAGES");
    const qj = game.indexOf("// Q4-END");
    const H = new Function(game.slice(qi, qj) + "; return { shapeRecipe, m6VoxelVerbFrame, M6_VOXEL_VERB_MS };")();
    D = new Function("shapeRecipe", "m6VoxelVerbFrame", "M6_VOXEL_VERB_MS",
      block + "\nreturn { DEATH_COLLAPSE_MS, deathCollapseFrame };")(H.shapeRecipe, H.m6VoxelVerbFrame, H.M6_VOXEL_VERB_MS);
  } catch (err) { D = null; }

  check("PIN-DCOLL-1: the collapse is SHRINK on the kind's own beast, full at the kill and gone at 640 ms",
    !!D && D.DEATH_COLLAPSE_MS === 640 && (() => {
      const a = D.deathCollapseFrame("husk", 0);
      const b = D.deathCollapseFrame("guardian", 320);
      const c = D.deathCollapseFrame("surface", 640);
      const rec = a && a.family === "BEAST" && a.verb === "SHRINK" && a.primitive === "monster-husk" &&
        a.silhouetteKey === "near-black, ember seams, ×1.3" && a.active && a.scale === 1 && a.opacity === 1;
      return rec && b && b.active && b.scale < 1 && b.scale > 0 && b.primitive === "monster-guardian" &&
        c && c.active === false && D.deathCollapseFrame("nope", 0) === null;
    })());

  check("PIN-DCOLL-2: a dead thing in this realm collapses in the mesh sync, the note skips the flicker, and the fight clock is untouched",
    sync.includes("if (!m.alive) {") &&
    sync.includes("poseDeathCollapse(m, now)") &&
    block.includes('m.kind !== "flicker"') &&
    block.includes("scentPadHz(scentClassFor(m.kind))") &&
    sync.includes("deathCollapseAt.delete(id)") &&
    !fight.includes("DEATH_COLLAPSE") && !fight.includes("poseDeathCollapse"));
}

if (process.argv[1] && process.argv[1].endsWith("death-collapse-pins.mjs")) {
  let pass = 0, fail = 0;
  const check = (name, ok) => { if (ok) { pass++; console.log("  ok  " + name); } else { fail++; console.log("FAIL  " + name); } };
  await deathCollapsePins(check, import.meta.url);
  console.log(`\n${pass} passed, ${fail} failed`);
  process.exit(fail ? 1 : 0);
}
