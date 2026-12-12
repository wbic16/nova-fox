// AAA hit-stop — PIN-HSTOP-*. A landed strike holds the struck mesh
// for HIT_STOP_MS. The sim is not paused. Run: node hit-stop-pins.mjs
import { readFileSync } from "node:fs";

function between(src, a, b) {
  const i = src.indexOf(a);
  const j = i >= 0 ? src.indexOf(b, i + a.length) : -1;
  return i >= 0 && j > i ? src.slice(i, j) : "";
}

export async function hitStopPins(check, treeUrl) {
  const game = readFileSync(new URL("./game3.js", treeUrl), "utf8");
  const world = readFileSync(new URL("./world.js", treeUrl), "utf8");
  const block = between(game, "// HIT-STOP-BEGIN", "// HIT-STOP-END");
  const sync = between(game, "function syncMonsterMeshes(dt) {", "function buildGummyMesh(");
  let H = null;
  try {
    H = new Function(block + "; return { HIT_STOP_MS, hitStopActive };")();
  } catch (err) { H = null; }
  const fight = between(world, "  _fightTick(m, pcx, pcy) {", "  drainFightEvents()");

  check("PIN-HSTOP-1: the hold is 72 ms, on at the strike and off at the boundary, and a bad clock is not a hold",
    !!H && H.HIT_STOP_MS === 72 && H.hitStopActive(0) && H.hitStopActive(71) &&
    !H.hitStopActive(72) && !H.hitStopActive(-1) && !H.hitStopActive(NaN) &&
    H.HIT_STOP_MS < 650);

  check("PIN-HSTOP-2: the view holds the mesh after the flinch pose and the wind-up, and the fight clock is not paused",
    sync.includes("applyHitStop(m, mesh, now);") &&
    sync.indexOf("applyAttackTell(m, mesh, heat);") < sync.indexOf("applyHitStop(m, mesh, now);") &&
    block.includes("mesh.position.set(held.x, held.y, held.z)") &&
    !block.includes("m.px") && !block.includes("m.vx") && !block.includes("tickCount") &&
    !fight.includes("hitStopActive") && !fight.includes("HIT_STOP"));
}

if (process.argv[1] && process.argv[1].endsWith("hit-stop-pins.mjs")) {
  let pass = 0, fail = 0;
  const check = (name, ok) => { if (ok) { pass++; console.log("  ok  " + name); } else { fail++; console.log("FAIL  " + name); } };
  await hitStopPins(check, import.meta.url);
  console.log(`\n${pass} passed, ${fail} failed`);
  process.exit(fail ? 1 : 0);
}
