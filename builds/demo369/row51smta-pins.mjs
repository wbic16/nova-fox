// ROW-51-SMTA (EE 3987): PIN-R51-* — ExoSand XS-2, the sand
// skill's set (row 51): the missing smell->colour (Sm) and
// taste->shape (Ta) legs, pre-registered. runRow51SmTa(gameUrl)
// reads one tree's game3.js (+ its world.js beside it) and returns
// { pins: [{ id, ok, note }] }. test3.mjs runs it on this tree
// (every pin must pass) and on pristine demo368 (the base). On
// demo368 every leg pin (0-4) must FAIL by name and the GUARD
// must PASS.
import { readFileSync } from "node:fs";

export async function runRow51SmTa(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  const g = readFileSync(gameUrl, "utf8");
  const W = await import(new URL("./world.js", gameUrl).href);
  const block = (a, b) => { const i = g.indexOf(a), j = g.indexOf(b); return i >= 0 && j > i ? g.slice(i, j) : null; };
  const funcBody = (name) => { const i = g.indexOf("function " + name + "("); if (i < 0) return ""; const j = g.indexOf("\n}\n", i); return j < 0 ? "" : g.slice(i, j + 2); };

  // --- The Q4/M6 region supplies shapeRecipe (the row49 pins idiom) ---
  let H = null;
  try {
    const i = g.indexOf("const Q4_MUFFIN_STAGES");
    const j = g.indexOf("// Q4-END");
    if (i >= 0 && j > i) H = new Function(g.slice(i, j) + "; return { shapeRecipe };")();
  } catch (err) { H = null; }

  // --- The pure block, run against the tree's own vocabulary ---
  let P = null;
  const pure = block("// ROW51SMTA-BEGIN", "// ROW51SMTA-END");
  if (pure && H) {
    try {
      P = new Function("scentClassForBlock", "SCENT_CLASSES", "shapeRecipe",
        pure + "\nreturn { ROW51_SMTA, ROW51_SILHOUETTE_KEY, ROW51_SET_BLOCK, row51SetScentClass, row51SetHex, row51SetShapeFrame };")(
        W.scentClassForBlock, W.SCENT_CLASSES, H.shapeRecipe);
    } catch (err) { P = null; }
  }

  const qi = g.indexOf("const Q4_MUFFIN_STAGES"), qj = g.indexOf("// Q4-END");
  const bi = g.indexOf("// ROW51SMTA-BEGIN");
  pin("PIN-R51-0: game3.js carries the ROW51SMTA block inside the Q4/M6 region (after ROW49SMTA-END, before Q4-END); its record names row 51, legs Sm+Ta, kind sand-set, and the trySandSet site",
    !!P && bi > qi && bi < qj && bi > g.indexOf("// ROW49SMTA-END") &&
      P.ROW51_SMTA.row === 51 && P.ROW51_SMTA.legs === "Sm+Ta" && P.ROW51_SMTA.kind === "sand-set" &&
      /trySandSet/.test(P.ROW51_SMTA.site));

  // --- Sm: the set floater's colour is the set product's own GROK-1B class ---
  let sm1 = false, smNote = "";
  if (P) {
    sm1 = P.ROW51_SET_BLOCK === "GLASS" &&
      W.scentClassForBlock("GLASS") === "S-COLD" &&
      P.row51SetScentClass() === "S-COLD" && P.row51SetScentClass() === W.scentClassForBlock("GLASS") &&
      P.row51SetHex() === W.SCENT_CLASSES["S-COLD"].hex && P.row51SetHex() === 0xc8d4e0 &&
      !W.SCENT_CLASSES["S-COLD"].state &&
      g.includes('sfx.uiSound("fold", { open: true }); // M5b (EE 2875, row 51, DERIVED)');
    smNote = `cls ${P.row51SetScentClass()} hex ${P.row51SetHex()}`;
  }
  pin("PIN-R51-1: the Sm frame's colour comes from GROK-1B's own table for the set's own product: trySandSet sets the melt into GLASS (world.js XS-3: the surface becomes GLASS), the block table resolves scentClassForBlock('GLASS') = S-COLD, and row51SetHex() = SCENT_CLASSES['S-COLD'].hex (anchor #c8d4e0), never a hand-written hex and never a state-marked class; the row's own M5b fold line stands at the same site", sm1, smNote);

  // --- Ta: the frame is the M6 resolver's credit recipe, keyed to the cells set ---
  let ta1 = false, taNote = "";
  if (P && H) {
    const f1 = P.row51SetShapeFrame({ cells: 1 });
    const f6 = P.row51SetShapeFrame({ cells: 6 });
    const f12 = P.row51SetShapeFrame({ cells: 12 });
    const f30 = P.row51SetShapeFrame({ cells: 30 });
    const rec = H.shapeRecipe("credit", { twelfths: 6 });
    ta1 = !!f1 && !!f6 && !!f12 && !!f30 && !!rec &&
      rec.primitive === "shield-hex" && rec.family === "ANGULAR" &&
      f6.verb === "FILL" && f6.family === "ANGULAR" && f6.family === rec.family &&
      f6.primitive === "shield-hex" && f6.primitive === rec.primitive &&
      JSON.stringify(f6.appendages) === JSON.stringify(["facet-ring"]) &&
      f6.silhouetteKey === P.ROW51_SILHOUETTE_KEY &&
      f1.filledSegments === 1 && f6.filledSegments === 6 && f12.filledSegments === 12 && f30.filledSegments === 12 &&
      f1.fill === 1 / 12 && f6.fill === 0.5 && f12.fill === 1 && f30.fill === 1 &&
      f6.segments === 12 && f6.cells === 6 && f30.cells === 30 &&
      f6.proportions.w === rec.proportions.w && f6.proportions.h === rec.proportions.h &&
      f6.scentClass === "S-COLD" && f6.hex === 0xc8d4e0 &&
      P.row51SetShapeFrame(null) === null && P.row51SetShapeFrame({}) === null &&
      P.row51SetShapeFrame({ cells: 0 }) === null && P.row51SetShapeFrame({ cells: -3 }) === null &&
      P.row51SetShapeFrame({ cells: "x" }) === null && P.row51SetShapeFrame(42) === null;
    taNote = f6 ? `cells6 fill ${f6.fill} filled ${f6.filledSegments} prim ${f6.primitive}` : "no frame";
  }
  pin("PIN-R51-2: the Ta frame resolves through the M6 resolver itself: row51SetShapeFrame({cells}) keys shapeRecipe('credit', {twelfths}) to the set's own quantity — the number of cells that set into glass, capped at the glyph's 12 segments — verb FILL, family ANGULAR, primitive shield-hex, appendages facet-ring (the codified credit recipe), fill = twelfths / 12, proportions the recipe's own, the frame carries the row's Sm class and hex, and garbage (no cells, zero, negative, non-numeric) answers null", ta1, taNote);

  // --- Sm rendered: the set floater wears the class colour ---
  const cf = funcBody("coinFloater");
  const ts = funcBody("trySandSet");
  pin("PIN-R51-3: the Sm leg is rendered, not data-only. trySandSet keys the frame on the line before its set floater call (setNextFloaterShape51(row51SetShapeFrame({ cells: r.set.length })) beside the shipped set lines, the floater call itself carrying the row's class); the floater renderer consumes the pending frame and wears it: the floater's text colour is built from the frame's own SCENT_CLASSES hex, its underline rides the shipped UI-accent rule for the frame's class, and the frame is recorded in lastFloaterShape51 and on the element's dataset",
    ts.includes("setNextFloaterShape51(row51SetShapeFrame({ cells: r.set.length }));") &&
      ts.includes("coinFloater(`glass ×${r.set.length}`, row51SetScentClass());") &&
      cf.includes("const shapeFrame51 = nextFloaterShape51; nextFloaterShape51 = null;") &&
      cf.includes("el.style.color = cssHex51;") &&
      cf.includes('const cssHex51 = "#" + (shapeFrame51.hex >>> 0).toString(16).padStart(6, "0");') &&
      cf.includes("scentUiAccent(shapeFrame51.scentClass)") &&
      cf.includes("lastFloaterShape51 = shapeFrame51;") &&
      cf.includes("el.dataset.scentClass = shapeFrame51.scentClass"));

  // --- Ta rendered: the floater leads with the frame's glyph ---
  pin("PIN-R51-4: the Ta leg is rendered, not data-only. The floater renderer draws the frame's glyph through the shipped M6 glyph path (m6FloaterGlyph on the frame — the B-1/Row 49 drawing path) as a coinfloat-glyph span inserted at the floater's head, tinted with the frame's class hex and filled to the frame's fillPct, and stamps shapeFamily / shapeVerb / silhouetteKey on the element's dataset; the B-1 and Row 49 pending seams beside it stand intact, and the play hook exposes the recorded frame",
    cf.includes("m6FloaterGlyph(shapeFrame51)") &&
      cf.includes('gl51.className = "coinfloat-glyph";') &&
      cf.includes("el.insertBefore(gl51, el.firstChild);") &&
      cf.includes("el.dataset.shapeFamily = shapeFrame51.family") &&
      cf.includes("el.dataset.shapeVerb = shapeFrame51.verb") &&
      cf.includes("el.dataset.silhouetteKey = shapeFrame51.silhouetteKey") &&
      g.includes("const shapeFrame = nextFloaterShapeB1; nextFloaterShapeB1 = null;") &&
      g.includes("const shapeFrame49 = nextFloaterShape49; nextFloaterShape49 = null;") &&
      g.includes("sandSetShape51: () => lastFloaterShape51"));

  // --- GUARD: the row's shipped legs stand as shipped ---
  pin("PIN-R51-G (GUARD): row 51's shipped legs stand as shipped — trySandSet still sets through applySet, records the glass overrides, spawns the centre powerup, answers with the shipped damagePopup line, the Row 105 setVoice and the M5b fold tick (row 51's So), tryPlace still fires m4Touch(51) on a placed SANDSTONE (the row's To), and m5MeltDuration still answers the flux-scaled melt length (the row's Ti carrier)",
    ts.includes("const r = applySet(xsMeltLayer, xsThermalField, sub, state.realm,") &&
      ts.includes("sub.setOverride(state.realm, c.x, c.y, c.z, BLOCK.GLASS);") &&
      ts.includes('damagePopup("the melt sets — glass, and it will stand", "#aee6ff");') &&
      ts.includes("sfx.setVoice({ cells: r.set.length });") &&
      ts.includes('sfx.uiSound("fold", { open: true });') &&
      g.includes("if (block === BLOCK.SANDSTONE) m4Touch(51, { surface: blockMaterialOf(block) });") &&
      funcBody("m5MeltDuration").includes("M5_MELT_BASE_S + M5_MELT_PER_FLUX_S * f"));

  return { pins };
}
