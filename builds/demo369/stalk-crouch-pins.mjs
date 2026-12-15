// AAA stalker pause crouch — PIN-STALK-*. The pause still sets pace 0.
// Run: node stalk-crouch-pins.mjs
import { readFileSync } from "node:fs";

function between(src, a, b) {
  const i = src.indexOf(a);
  const j = i >= 0 ? src.indexOf(b, i + a.length) : -1;
  return i >= 0 && j > i ? src.slice(i, j) : "";
}

export async function stalkCrouchPins(check, treeUrl) {
  const game = readFileSync(new URL("./game3.js", treeUrl), "utf8");
  const world = readFileSync(new URL("./world.js", treeUrl), "utf8");
  const sync = between(game, "function syncMonsterMeshes(dt) {", "function buildGummyMesh(");
  check("PIN-STALK-1: a planted stalker crouches in the mesh sync, the flicker does not, and the pause still only sets pace",
    sync.includes("(m.stalkPauseTicks || 0) > 0 && m.kind !== \"flicker\"") &&
    sync.includes("mesh.scale.y *= 0.84") &&
    sync.includes("mesh.userData.stalkCrouch = true") &&
    world.includes("export const STALK_PAUSE_TICKS = 3") &&
    !sync.includes("m.stalkPauseTicks =") &&
    world.includes("m.stalkPauseTicks = 0"));
}

if (process.argv[1] && process.argv[1].endsWith("stalk-crouch-pins.mjs")) {
  let pass = 0, fail = 0;
  const check = (name, ok) => { if (ok) { pass++; console.log("  ok  " + name); } else { fail++; console.log("FAIL  " + name); } };
  await stalkCrouchPins(check, import.meta.url);
  console.log(`\n${pass} passed, ${fail} failed`);
  process.exit(fail ? 1 : 0);
}
