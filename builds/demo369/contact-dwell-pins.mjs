// AAA contact-dwell rear — PIN-CDWELL-*. The 350 ms gate is unchanged.
// Run: node contact-dwell-pins.mjs
import { readFileSync } from "node:fs";

function between(src, a, b) {
  const i = src.indexOf(a);
  const j = i >= 0 ? src.indexOf(b, i + a.length) : -1;
  return i >= 0 && j > i ? src.slice(i, j) : "";
}

export async function contactDwellPins(check, treeUrl) {
  const game = readFileSync(new URL("./game3.js", treeUrl), "utf8");
  const block = between(game, "// CONTACT-DWELL-BEGIN", "// CONTACT-DWELL-END");
  const sync = between(game, "function syncMonsterMeshes(dt) {", "function buildGummyMesh(");
  const gate = between(game, "function checkMonsterContact()", "const contactDwell = new Map()");
  let D = null;
  try {
    const qi = game.indexOf("const Q4_MUFFIN_STAGES");
    const qj = game.indexOf("// Q4-END");
    const H = new Function(game.slice(qi, qj) + "; return { shapeRecipe };")();
    D = new Function("shapeRecipe", block + "\nreturn { CONTACT_DWELL_MS, contactDwellFrame };")(H.shapeRecipe);
  } catch (err) { D = null; }

  check("PIN-CDWELL-1: the rear fills across the shipped 350 ms, TURN on the kind's beast, flicker still, Captain at half",
    !!D && D.CONTACT_DWELL_MS === 350 && (() => {
      const a = D.contactDwellFrame("husk", 0);
      const b = D.contactDwellFrame("husk", 350);
      const f = D.contactDwellFrame("flicker", 350);
      const g = D.contactDwellFrame("guardian", 350);
      return a && a.verb === "TURN" && a.family === "BEAST" && a.turn === 0 && a.primitive === "monster-husk" &&
        b && Math.abs(b.turn - 0.32) < 1e-9 && b.frac === 1 &&
        f && f.turn === 0 && f.motion === 0 &&
        g && Math.abs(g.turn - 0.16) < 1e-9 && g.motion === 0.5 &&
        D.contactDwellFrame("nope", 10) === null;
    })());

  check("PIN-CDWELL-2: the mesh rears from the dwell map and the 350 ms gate in checkMonsterContact is unchanged",
    sync.includes("applyContactDwell(m, mesh, now);") &&
    gate.includes("performance.now() - dwellSince < 350") &&
    block.includes("contactDwell.get(m.id)") &&
    !block.includes("m.px") && !block.includes("hurtPlayer"));
}

if (process.argv[1] && process.argv[1].endsWith("contact-dwell-pins.mjs")) {
  let pass = 0, fail = 0;
  const check = (name, ok) => { if (ok) { pass++; console.log("  ok  " + name); } else { fail++; console.log("FAIL  " + name); } };
  await contactDwellPins(check, import.meta.url);
  console.log(`\n${pass} passed, ${fail} failed`);
  process.exit(fail ? 1 : 0);
}
