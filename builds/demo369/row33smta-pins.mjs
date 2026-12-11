// ROW-33-SMTA (EE 3957): PIN-R33-* — the Q5 contact tell ("Contact-noise
// fix", row 33): the missing smell->colour (Sm) and taste->shape (Ta)
// legs, pre-registered. runRow33SmTa(gameUrl) reads one tree's game3.js
// (+ its world.js beside it) and returns { pins: [{ id, ok, note }] }.
// test3.mjs runs it on this tree (every pin must pass) and on pristine
// demo368 (the base). On demo368 every leg pin (0-4) must FAIL by name
// and the GUARD must PASS.
import { readFileSync } from "node:fs";

export async function runRow33SmTa(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  const g = readFileSync(gameUrl, "utf8");
  const W = await import(new URL("./world.js", gameUrl).href);
  const block = (a, b) => { const i = g.indexOf(a), j = g.indexOf(b); return i >= 0 && j > i ? g.slice(i, j) : null; };
  const funcBody = (name) => { const i = g.indexOf("function " + name + "("); if (i < 0) return ""; const j = g.indexOf("\n}\n", i); return j < 0 ? "" : g.slice(i, j + 2); };

  // --- Pure block, run against the tree's own vocabulary: the Q4/M6
  // region supplies shapeRecipe, the Q5 region supplies tellRecipe, and
  // world.js supplies the GROK-1B scent table (the row84 pins idiom) ---
  let H = null;
  try {
    const i = g.indexOf("const Q4_MUFFIN_STAGES");
    const j = g.indexOf("// Q4-END");
    if (i >= 0 && j > i) H = new Function(g.slice(i, j) + "; return { shapeRecipe };")();
  } catch (err) { H = null; }
  let Q5 = null;
  try {
    const b5 = block("// Q5-BEGIN", "// Q5-END");
    if (b5) Q5 = new Function(b5 + "; return { tellRecipe };")();
  } catch (err) { Q5 = null; }
  let P = null;
  const pure = block("// ROW33SMTA-BEGIN", "// ROW33SMTA-END");
  if (pure && H && Q5) {
    try {
      P = new Function("scentClassFor", "SCENT_CLASSES", "shapeRecipe", "tellRecipe",
        pure + "\nreturn { ROW33_SMTA, row33ContactScentClass, row33ContactHex, row33ContactShapeFrame };")(
        W.scentClassFor, W.SCENT_CLASSES, H.shapeRecipe, Q5.tellRecipe);
    } catch (err) { P = null; }
  }

  const qi = g.indexOf("const Q4_MUFFIN_STAGES"), qj = g.indexOf("// Q4-END");
  const bi = g.indexOf("// ROW33SMTA-BEGIN");
  pin("PIN-R33-0: game3.js carries the ROW33SMTA block inside the Q4/M6 region; its record names row 33, legs Sm+Ta, kind contact, and the flashContactTell site",
    !!P && bi > qi && bi < qj &&
      P.ROW33_SMTA.row === 33 && P.ROW33_SMTA.legs === "Sm+Ta" && P.ROW33_SMTA.kind === "contact" &&
      /flashContactTell/.test(P.ROW33_SMTA.site));

  // --- Sm: the ring's colour is the contacting kind's own GROK-1B class ---
  const KINDS = ["guardian", "surface", "husk", "bracehold", "flicker", "undercut", "stratum", "thicket", "withe", "bloom", "reach", "pale", "pillar", "mesa", "moss", "bouncer", "smallone", "wisp"];
  let sm1 = false, smNote = "";
  if (P) {
    sm1 = KINDS.every((k) => {
      const cls = W.scentClassFor(k);
      return cls && P.row33ContactScentClass(k) === cls && P.row33ContactHex(k) === W.SCENT_CLASSES[cls].hex &&
        cls !== "S-DANGER" && P.row33ContactHex(k) !== W.STRUCK_AIR_SCENT;
    }) && P.row33ContactScentClass("bouncer") === "S-METAL" && P.row33ContactHex("bouncer") === 0xffa726 &&
      P.row33ContactHex("husk") === W.SCENT_CLASSES["S-EMBER"].hex &&
      P.row33ContactScentClass("fox") === null && P.row33ContactHex("fox") === null &&
      P.row33ContactScentClass("") === null && P.row33ContactScentClass(null) === null && P.row33ContactHex(42) === null;
    smNote = `bouncer ${P.row33ContactScentClass("bouncer")} husk ${P.row33ContactScentClass("husk")}`;
  }
  pin("PIN-R33-1: the Sm frame's colour comes from GROK-1B's table for every monster kind: row33ContactScentClass(kind) = scentClassFor(kind) and row33ContactHex(kind) = SCENT_CLASSES[that class].hex (bouncer S-METAL #ffa726, husk S-EMBER), never the danger state hex and never S-DANGER; an unclassed kind, empty or garbage input answers null", sm1, smNote);

  // --- Ta: the frame is the M6 resolver's own shape for the kind, and
  // the drawn form is keyed to it ---
  let ta1 = false, taNote = "";
  if (P && H) {
    const frames = KINDS.map((k) => P.row33ContactShapeFrame(k));
    const tuples = new Set();
    ta1 = frames.every((f, idx) => {
      const k = KINDS[idx];
      const rec = H.shapeRecipe("monster:" + k);
      if (!f || !rec) return false;
      const traits = rec.silhouetteKey.split(",").map((s) => s.trim()).filter(Boolean).length;
      const cls = W.scentClassFor(k);
      tuples.add([f.segments, f.ringScale, f.arc].join("/"));
      return f.family === "BEAST" && f.family === rec.family && f.silhouetteKey === rec.silhouetteKey &&
        f.primitive === rec.primitive && f.primitive === "monster-" + k &&
        f.register === k && f.kind === k && f.decayMs === 260 && f.verb === "RING" &&
        f.segments === 12 * traits && f.traits === traits &&
        f.scentClass === cls && f.hex === W.SCENT_CLASSES[cls].hex &&
        Math.abs(f.arc - (Math.PI * 2 - W.SCENT_CLASSES[cls].degree * (Math.PI / 18))) < 1e-12;
    }) && P.row33ContactShapeFrame("husk").ringScale === 1.3 &&
      P.row33ContactShapeFrame("smallone").ringScale === 0.6 &&
      P.row33ContactShapeFrame("guardian").ringScale === 1 &&
      P.row33ContactShapeFrame("stratum").segments === 12 &&
      P.row33ContactShapeFrame("guardian").segments === 48 &&
      tuples.size >= 5 &&
      P.row33ContactShapeFrame("fox") === null && P.row33ContactShapeFrame("") === null &&
      P.row33ContactShapeFrame(null) === null && P.row33ContactShapeFrame(42) === null;
    taNote = `tuples ${tuples.size} husk scale ${P.row33ContactShapeFrame("husk").ringScale}`;
  }
  pin("PIN-R33-2: the Ta frame resolves the tree's own M6 shape for the contacting kind: shapeRecipe('monster:'+kind) supplies family BEAST, the kind's silhouette key and its monster-<kind> primitive; the tell recipe's register is the kind itself and its span the shipped 260 ms; the drawn form is keyed to the frame — segment count = 12 per silhouette trait (stratum 12, guardian 48), ring scale = the key's own size mark (husk x1.3, smallone x0.6, unmarked kinds 1), arc notch = the kind's scent-class degree in tens of degrees — so kinds genuinely differ (at least 5 distinct geometry tuples across the 18 kinds); garbage returns null", ta1, taNote);

  // --- Sm rendered: the ring is coloured from the frame at the flash ---
  const flash = funcBody("flashContactTell");
  pin("PIN-R33-3: the Sm leg is rendered, not data-only. flashContactTell resolves row33ContactShapeFrame(m.kind), creates the ring material with the frame's own hex, re-sets the live ring's colour from the frame (setHex), records scentClass on the ring's userData — and no hand-written hex remains in the function or anywhere in game3.js (the fixed pale-gold constant is gone)",
    flash.includes("const frame33 = row33ContactShapeFrame(m.kind);") &&
      flash.includes("{ color: frame33.hex, transparent: true, opacity: 0 }") &&
      flash.includes("ring.material.color.setHex(frame33.hex);") &&
      flash.includes("ring.userData.scentClass = frame33.scentClass;") &&
      !/0x[0-9a-fA-F]+/.test(flash) && !g.includes("0xfff2b0"));

  // --- Ta rendered: the ring's geometry and records ride the frame, and
  // the decay step reads the flash's own kind ---
  const step = funcBody("q5StepContactFlashes");
  pin("PIN-R33-4: the Ta leg is rendered, not data-only. The ring's TorusGeometry takes its segment count and arc from the frame, a ring built for another kind is rebuilt, the frame's family / silhouette key / verb / scale are recorded on the ring's userData, and q5StepContactFlashes reads tellRecipe for the ring's recorded kind (the fixed husk read is gone) and expands around the frame's own scale",
    flash.includes("frame33 ? frame33.segments : 24") &&
      flash.includes("frame33 ? frame33.arc : Math.PI * 2") &&
      flash.includes("ring.userData.row33Kind !== frame33.kind") &&
      flash.includes("ring.userData.shapeFamily = frame33.family;") &&
      flash.includes("ring.userData.silhouetteKey = frame33.silhouetteKey;") &&
      flash.includes("ring.userData.shapeVerb = frame33.verb;") &&
      flash.includes("ring.userData.row33Scale = frame33.ringScale;") &&
      flash.includes("row33ContactShapeLast = frame33;") &&
      step.includes('tellRecipe("contact", ring.userData.row33Kind || "husk")') &&
      !step.includes('tellRecipe("contact", "husk");') &&
      step.includes("(ring.userData.row33Scale || 1) * (1 + (1 - k) * 0.6)"));

  // --- GUARD: the row's shipped legs stand as shipped ---
  let gd = false;
  if (Q5) {
    const d = Q5.tellRecipe("contact", "husk");
    gd = !!d && d.surface === "point" && d.treatment === "ring" && d.decayMs === 260 && d.register === "husk";
  }
  pin("PIN-R33-G (GUARD): row 33's shipped legs stand as shipped — the contact tell recipe still resolves a point/ring descriptor with the 260 ms span and the kind as register, the contact seam still sounds the contact noise beside flashContactTell, the step still fades at 0.95 x k and expands x1.6 across the span, and flashContactTell still reads the recipe for m.kind and the mesh from monsterMeshes",
    gd &&
      g.slice(g.indexOf("function checkMonsterContact"), g.indexOf("function checkMonsterContact") + 9000).includes("flashContactTell(m)") &&
      g.includes("sfx.contactNoise(m.kind)") &&
      step.includes("ring.material.opacity = 0.95 * k;") &&
      step.includes("1 + (1 - k) * 0.6") &&
      flash.includes('tellRecipe("contact", m.kind)') &&
      flash.includes("monsterMeshes.get(m.id)") &&
      flash.includes("ring.material.opacity = 0.95;"));

  return { pins };
}
