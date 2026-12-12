// AAA recovery drop — PIN-RSPENT-*. The shipped ease lines stay.
// Run: node recovery-spent-pins.mjs
import { readFileSync } from "node:fs";

function between(src, a, b) {
  const i = src.indexOf(a);
  const j = i >= 0 ? src.indexOf(b, i + a.length) : -1;
  return i >= 0 && j > i ? src.slice(i, j) : "";
}

export async function recoverySpentPins(check, treeUrl) {
  const game = readFileSync(new URL("./game3.js", treeUrl), "utf8");
  const block = between(game, "// RECOVERY-SPENT-BEGIN", "// RECOVERY-SPENT-END");
  const sync = between(game, "function syncMonsterMeshes(dt) {", "function buildGummyMesh(");
  let R = null;
  try {
    const qi = game.indexOf("const Q4_MUFFIN_STAGES");
    const qj = game.indexOf("// Q4-END");
    const H = new Function(game.slice(qi, qj) + "; return { shapeRecipe };")();
    R = new Function("shapeRecipe", block + "\nreturn { recoverySpentFrame };")(H.shapeRecipe);
  } catch (err) { R = null; }

  check("PIN-RSPENT-1: the drop is FILL on the kind's beast, strongest while the window is full and gone at zero",
    !!R && (() => {
      const a = R.recoverySpentFrame("withe", 4, 4);
      const b = R.recoverySpentFrame("withe", 0, 4);
      const c = R.recoverySpentFrame("mesa", 2, 4);
      return a && a.verb === "FILL" && a.family === "BEAST" && a.primitive === "monster-withe" &&
        a.fill === 0 && Math.abs(a.drop - 0.22) < 1e-9 &&
        b === null && c && Math.abs(c.drop - 0.11) < 1e-9 && Math.abs(c.fill - 0.5) < 1e-9 &&
        R.recoverySpentFrame("nope", 1, 1) === null;
    })());

  check("PIN-RSPENT-2: the extra drop is applied after the shipped ease, the flicker is skipped, and the ease lines stand",
    sync.includes("mesh.rotation.z += stance97.leanRad * 0.8;") &&
    sync.includes("mesh.scale.y *= (1 + stance97.crouchFrac * 0.5);") &&
    sync.includes('m.kind !== "flicker"') &&
    sync.includes("recoverySpentFrame(m.kind, recTicksR95, m._recoveryTotalTicks)") &&
    block.includes('verb: "FILL"'));
}

if (process.argv[1] && process.argv[1].endsWith("recovery-spent-pins.mjs")) {
  let pass = 0, fail = 0;
  const check = (name, ok) => { if (ok) { pass++; console.log("  ok  " + name); } else { fail++; console.log("FAIL  " + name); } };
  await recoverySpentPins(check, import.meta.url);
  console.log(`\n${pass} passed, ${fail} failed`);
  process.exit(fail ? 1 : 0);
}
