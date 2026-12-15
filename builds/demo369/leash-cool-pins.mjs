// AAA leash cool — PIN-LEASH-*. The disengage count is unchanged.
// Run: node leash-cool-pins.mjs
import { readFileSync } from "node:fs";

function between(src, a, b) {
  const i = src.indexOf(a);
  const j = i >= 0 ? src.indexOf(b, i + a.length) : -1;
  return i >= 0 && j > i ? src.slice(i, j) : "";
}

export async function leashCoolPins(check, treeUrl) {
  const game = readFileSync(new URL("./game3.js", treeUrl), "utf8");
  const world = readFileSync(new URL("./world.js", treeUrl), "utf8");
  const block = between(game, "// LEASH-COOL-BEGIN", "// LEASH-COOL-END");
  const sync = between(game, "function syncMonsterMeshes(dt) {", "function buildGummyMesh(");
  let L = null;
  try { L = new Function(block + "\nreturn { leashCoolFrac };")(); } catch (err) { L = null; }
  check("PIN-LEASH-1: the cool is 0 at home, half at 5 of 10, and full at the disengage count",
    !!L && L.leashCoolFrac(0, 10) === 0 && L.leashCoolFrac(-1, 10) === 0 &&
    Math.abs(L.leashCoolFrac(5, 10) - 0.5) < 1e-9 && L.leashCoolFrac(10, 10) === 1 &&
    L.leashCoolFrac(40, 10) === 1);
  check("PIN-LEASH-2: the view cools emissive from the shipped disengage count and writes no position",
    sync.includes("applyLeashCool(m, mesh);") &&
    block.includes("leashCoolFrac(m.beyondTicks, DISENGAGE_TICKS)") &&
    world.includes("export const DISENGAGE_TICKS = 10") &&
    !block.includes("m.px") && !block.includes("_monsterMove") && !block.includes("m.beyondTicks ="));
}

if (process.argv[1] && process.argv[1].endsWith("leash-cool-pins.mjs")) {
  let pass = 0, fail = 0;
  const check = (name, ok) => { if (ok) { pass++; console.log("  ok  " + name); } else { fail++; console.log("FAIL  " + name); } };
  await leashCoolPins(check, import.meta.url);
  console.log(`\n${pass} passed, ${fail} failed`);
  process.exit(fail ? 1 : 0);
}
