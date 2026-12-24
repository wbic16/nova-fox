// ROW118SMTA (EE 4761): PIN-R118-* — F-GAME-142, stored flux speeds the
// melt (row 118): the melt's own smell->colour (Sm) and taste->shape
// (Ta); To NOT-LOCATED under W-2 and pinned as unforced.
// runRow118(gameUrl) reads one tree's game3.js (+ world.js) and returns
// { pins }. On pristine demo368 every leg pin (0-3) must FAIL by name and
// the GUARD must PASS.
import { readFileSync } from "node:fs";

export async function runRow118(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  const g = readFileSync(gameUrl, "utf8");
  const W = await import(new URL("./world.js", gameUrl).href);
  const block = (a, b) => { const i = g.indexOf(a), j = i >= 0 ? g.indexOf(b, i + a.length) : -1; return i >= 0 && j > i ? g.slice(i, j) : null; };
  let H = null;
  try {
    const i = g.indexOf("const Q4_MUFFIN_STAGES"), j = g.indexOf("// Q4-END");
    if (i >= 0 && j > i) H = new Function(g.slice(i, j) + "; return { shapeRecipe };")();
  } catch (err) { H = null; }
  let P = null;
  const pure = block("// ROW118SMTA-BEGIN", "// ROW118SMTA-END");
  if (pure && H) {
    try {
      P = new Function("shapeRecipe", "scentClassForBlock", "SCENT_CLASSES",
        pure + "\nreturn { ROW118_SMTA, ROW118_HOLD_MS, row118MeltFrame };")(H.shapeRecipe, W.scentClassForBlock, W.SCENT_CLASSES);
    } catch (err) { P = null; }
  }

  const bi = g.indexOf("// ROW118SMTA-BEGIN");
  pin("PIN-R118-0: game3.js carries the ROW118SMTA block in the carrier region (after ROW75SOTOSMTATI-END, before stepGrains); its record names row 118, legs Sm+Ta, and the trySandMelt press site",
    !!P && bi > g.indexOf("// ROW75SOTOSMTATI-END") && bi < g.indexOf("function stepGrains(now)") &&
      P.ROW118_SMTA.row === 118 && P.ROW118_SMTA.legs === "Sm+Ta" && /trySandMelt/.test(P.ROW118_SMTA.site));

  let sm = false, smNote = "";
  if (P) {
    const s1 = P.row118MeltFrame("SANDSTONE", 4, 1), s2 = P.row118MeltFrame("GRASS", 4, 1);
    sm = !!s1 && s1.scentClass === "S-EARTH" && s1.scentClass === W.scentClassForBlock("SANDSTONE") && s1.hex === W.SCENT_CLASSES["S-EARTH"].hex &&
      !!s2 && s2.scentClass === W.scentClassForBlock("GRASS") && P.row118MeltFrame("NOPE", 4, 1) === null && P.row118MeltFrame(null, 4, 1) === null &&
      !W.SCENT_CLASSES["S-EARTH"].state;
    smNote = `SANDSTONE ${s1 && s1.scentClass} GRASS ${s2 && s2.scentClass}`;
  }
  pin("PIN-R118-1: the Sm leg is what is actually melting: the pressed cell's standing block through scentClassForBlock (SANDSTONE = S-EARTH; GRASS its own class), hex from SCENT_CLASSES, state classes refused; a block with no class draws nothing — not the thermal warmth tint", sm, smNote);

  let ta = false, taNote = "";
  if (P && H) {
    const rec = H.shapeRecipe("block");
    const a = P.row118MeltFrame("SANDSTONE", 4, 1), b = P.row118MeltFrame("SANDSTONE", 4, 2), c = P.row118MeltFrame("SANDSTONE", 4, 4), d = P.row118MeltFrame("SANDSTONE", 2, 1);
    ta = P.ROW118_HOLD_MS === 800 && !!rec && !!a && a.twelfths === 9 && Math.abs(a.fill - 0.75) < 1e-12 && a.done === false &&
      !!b && b.twelfths === 6 && !!c && c.twelfths === 0 && c.fill === 0 && c.done === true && !!d && d.twelfths === 6 &&
      a.verb === "SHRINK" && a.family === "ANGULAR" && a.family === rec.family && a.primitive === "cube" &&
      P.row118MeltFrame("SANDSTONE", 0, 0) === null && P.row118MeltFrame("SANDSTONE", 4, -1) === null;
    taNote = `cap4 applied1/2/4 -> ${[a, b, c].map((x) => x && x.twelfths)}`;
  }
  pin("PIN-R118-2: the Ta frame is the melt's own quantity: the flux-fed flow's column standing share (cap - applied) / cap in twelfths, through shapeRecipe('block') (ANGULAR cube) with GROK-1C's dug verb SHRINK — cap 4: applied 1 -> 9/12, 2 -> 6/12, 4 -> 0/12 (done); invalid input resolves null", ta, taNote);

  const melt = block("function trySandMelt() {", "function tryShapeStrike()");
  pin("PIN-R118-3: the legs are WIRED at the melt press and DRAWN over the melt, never data-only: trySandMelt reads the standing block (row118MeltBlock) BEFORE applyMelt and, after the flow is armed and cells changed, opens the mark (row118MeltOpen); row118StepMelt rides animate() beside row69StepForm, reads the shipped flow's cap/applied (never drives it) and draws the melt118 sprite over the pressed cell in the block class's accent (scentUiAccent), held ROW118_HOLD_MS after the flow ends; the melt118 hook exposes the frame",
    !!melt && melt.indexOf("row118MeltBlock(state.realm, state.pos.x, state.pos.z)") > 0 &&
      melt.indexOf("row118MeltBlock(") < melt.indexOf("const r = applyMelt(") &&
      melt.includes('if (r.changed.length && typeof row118MeltOpen === "function") row118MeltOpen(flow, row118Melting);') &&
      /row69StepForm\(now\);[^\n]*\n(  row44StepSandCue\(now\); [^\n]*\n)?  row118StepMelt\(now\); \/\/ ROW118/.test(g) &&
      g.includes("const f = row118MeltFrame(row118Block, fl.cap, fl.applied);") && g.includes("scene.add(row118Mark);") &&
      !/meltFlowTick\(/.test(block("// ROW118-RUNTIME-BEGIN", "// ROW118-RUNTIME-END") || "x meltFlowTick(") &&
      g.includes("melt118: () => row118MeltLast || null"));

  pin("PIN-R118-G (GUARD): row 118's shipped legs and W-2 stand — the melt press still sounds only sfx.meltVoice sized by the cap, no m4Touch(118 / m4bTouch(118 / m5Seam(118 call exists (W-2's retirement holds; To is NOT-LOCATED, not forced), M4_ROWS[118] still stands as the record, and the flow still opens from the same purse read",
    !!melt && melt.includes("sfx.meltVoice({ cells: r.changed.length, deltaSum: r.changed.reduce((s, c) => s + c.delta, 0), cap });") &&
      !/m4Touch\(118[,)]|m4bTouch\(118[,)]|m5Seam\(118[,)]/.test(g) &&
      g.includes('118: { fam: "M4-F3", feature: "F-GAME-142 stored flux speeds the melt"') &&
      melt.includes("const flow = meltFlowOpen(eco.tokens, state.pos.x, state.pos.z, state.realm);"));

  return { pins };
}
