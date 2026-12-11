// ROW-64-TATI (EE 4052): PIN-R64-* — ExoSand micro-optimizations,
// "The sand, kept quick" (row 64): the missing taste->shape (Ta)
// and TIME (Ti) legs, pre-registered. runRow64TaTi(gameUrl) reads
// one tree's game3.js and returns { pins: [{ id, ok, note }] }.
// test3.mjs runs it on this tree (every pin must pass) and on
// pristine demo368 (the base). On demo368 every leg pin (0-4)
// must FAIL by name and the GUARD must PASS.
import { readFileSync } from "node:fs";

export async function runRow64TaTi(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  const g = readFileSync(gameUrl, "utf8");
  const block = (a, b) => { const i = g.indexOf(a), j = g.indexOf(b); return i >= 0 && j > i ? g.slice(i, j) : null; };
  const funcBody = (name) => { const i = g.indexOf("function " + name + "("); if (i < 0) return ""; const j = g.indexOf("\n}\n", i); return j < 0 ? "" : g.slice(i, j + 2); };

  let H = null;
  try {
    const i = g.indexOf("const Q4_MUFFIN_STAGES");
    const j = g.indexOf("// Q4-END");
    if (i >= 0 && j > i) H = new Function(g.slice(i, j) + "; return { shapeRecipe };")();
  } catch (err) { H = null; }

  let P = null;
  const pure = block("// ROW64TATI-BEGIN", "// ROW64TATI-END");
  if (pure && H) {
    try {
      P = new Function("shapeRecipe",
        pure + "\nreturn { ROW64_TATI, ROW64_TICK_MS, row64SandWorkShapeFrame, row64SandWorkTimeFrame };")(
        H.shapeRecipe);
    } catch (err) { P = null; }
  }

  const qi = g.indexOf("const Q4_MUFFIN_STAGES"), qj = g.indexOf("// Q4-END");
  const bi = g.indexOf("// ROW64TATI-BEGIN");
  pin("PIN-R64-0: game3.js carries the ROW64TATI block inside the Q4/M6 region (after ROW61SMTA-END, before Q4-END); its record names row 64, legs Ta+Ti, kind sandwork, and the ba3RenderSandWork / ba3SandWorkTick site",
    !!P && bi > qi && bi < qj && bi > g.indexOf("// ROW61SMTA-END") &&
      P.ROW64_TATI.row === 64 && P.ROW64_TATI.legs === "Ta+Ti" && P.ROW64_TATI.kind === "sandwork" &&
      /ba3RenderSandWork/.test(P.ROW64_TATI.site) && /ba3SandWorkTick/.test(P.ROW64_TATI.site));

  let ta1 = false, taNote = "";
  if (P && H) {
    const fSet = P.row64SandWorkShapeFrame({ warmed: 3, cooled: 3, unwritten: 6, meltPresses: 0, setPresses: 2, lastPress: "set", melting: false });
    const fMelt = P.row64SandWorkShapeFrame({ warmed: 3, cooled: 3, unwritten: 6, meltPresses: 1, setPresses: 0, lastPress: "melt", melting: true });
    const blk = H.shapeRecipe("block", {});
    const rec = H.shapeRecipe("credit", { twelfths: 6 });
    ta1 = !!fSet && !!fMelt && !!blk && !!rec &&
      blk.family === "ANGULAR" && blk.primitive === "cube" &&
      fSet.family === "ANGULAR" && fSet.family === blk.family &&
      fSet.primitive === "cube" && fSet.primitive === blk.primitive &&
      JSON.stringify(fSet.proportions) === JSON.stringify(blk.proportions) &&
      JSON.stringify(fSet.appendages) === JSON.stringify(blk.appendages) &&
      fSet.verb === "FILL" && fMelt.verb === "SPLIT" && fMelt.melting === true &&
      fSet.fill === 0.5 && fSet.filledSegments === 6 && fSet.segments === 12 && fSet.fill === rec.fill &&
      fSet.total === 12 && fSet.savedShare === 0.5 && fSet.counts.presses === 2 && fSet.lastPress === "set";
    taNote = fSet ? `verb ${fSet.verb} fill ${fSet.fill} prim ${fSet.primitive}` : "no frame";
  }
  pin("PIN-R64-1: the Ta frame resolves through the M6 resolver itself: row64SandWorkShapeFrame keys shapeRecipe('block') — family ANGULAR, primitive cube, the sand block's own codified shape — and the verb is BA-3's own codified assignment kept verbatim (latest press: melt -> SPLIT, set -> FILL), with the frame's proportions/appendages taken from the resolver, not re-stated", ta1, taNote);

  let ta2 = false, ta2Note = "";
  if (P) {
    const fAll = P.row64SandWorkShapeFrame({ warmed: 0, cooled: 0, unwritten: 9, lastPress: null });
    const fNone = P.row64SandWorkShapeFrame({ warmed: 5, cooled: 5, unwritten: 0, lastPress: null });
    const fEmpty = P.row64SandWorkShapeFrame({ warmed: 0, cooled: 0, unwritten: 0, lastPress: null });
    ta2 = !!fAll && !!fNone && !!fEmpty &&
      fAll.fill === 1 && fAll.filledSegments === 12 && fAll.verb === null &&
      fNone.fill === 0 && fNone.filledSegments === 0 &&
      fEmpty.fill === 0 && fEmpty.total === 0 && fEmpty.savedShare === 0 &&
      P.row64SandWorkShapeFrame(null) === null && P.row64SandWorkShapeFrame(42) === null &&
      P.row64SandWorkShapeFrame("sand") === null;
    ta2Note = fAll ? `all-saved fill ${fAll.fill}, none-saved fill ${fNone && fNone.fill}` : "no frame";
  }
  pin("PIN-R64-2: the Ta FILL measure is keyed to the feature's own quantity — the share of reached faces the optimizations left as they were (unwritten / (warmed+cooled+unwritten)), in credit twelfths: all saved -> 12/12 filled, none saved -> 0/12, no work yet -> 0/12 with no verb, and garbage (no facts object) answers null", ta2, ta2Note);

  pin("PIN-R64-3: the Ta leg is rendered on the sand-work panel itself, not data-only. row64RenderSandWork draws the cube glyph (.ba3-64-glyph) whose fill height is the frame's FILL measure, wearing the panel's shipped scentUiAccent(desc.accent), sets the glyph's dataset shapeFamily/shapeVerb/primitive, records the frame in row64SandWorkShapeLast, is called from ba3RenderSandWork, and the play hooks expose the recorded frames",
    g.includes("function row64RenderSandWork(el, desc)") &&
      g.includes("row64RenderSandWork(el, desc);") &&
      g.includes('gly.className = "ba3-64-glyph"') &&
      g.includes("gly.dataset.shapeFamily = frame.family;") &&
      g.includes("gly.dataset.shapeVerb = frame.verb || \"\";") &&
      g.includes("gly.dataset.primitive = frame.primitive;") &&
      g.includes("fillEl.style.height = `${Math.round(frame.fill * 100)}%`;") &&
      g.includes("const acc = scentUiAccent(desc.accent);") &&
      g.includes("row64SandWorkShapeLast = frame;") &&
      g.includes("sandWorkShape64: () => row64SandWorkShapeLast || null") &&
      g.includes("sandWorkTime64: () => row64SandWorkTimeLast || null"));

  let ti1 = false, tiNote = "";
  if (P) {
    const eeOf = (ms) => Math.floor((ms / 1000 - 1795327200) / 420) + 1;
    const tf = P.row64SandWorkTimeFrame(1000000, 7, 1000960, 1005000, eeOf);
    ti1 = !!tf && P.ROW64_TICK_MS === 120 && tf.seamMs === 120 &&
      tf.ageS === 5 && tf.ticks === 7 && tf.openedEE === eeOf(1000000) &&
      tf.phase === Math.max(0, Math.min(1, (1005000 - 1000960) / 120)) &&
      P.row64SandWorkTimeFrame(null, 0, null, 1000, eeOf) === null &&
      P.row64SandWorkTimeFrame(5000, 0, null, 4000, eeOf) === null;
    tiNote = tf ? `age ${tf.ageS}s ticks ${tf.ticks} EE ${tf.openedEE}` : "no frame";
  }
  pin("PIN-R64-4: the Ti leg is a real time carrier on the panel's own surface. row64SandWorkTimeFrame reads the panel's own session record against the live epoch clock (age in seconds, opening EE, renewal count, phase across the standing 120 ms thermal tick; garbage answers null), ba3SandWorkTick renews the record on every tick while the panel stands, ba3ShowSandWork opens and rests the record with the look, and row64RenderSandWork draws the record's line and its .ba3-64-phase bar on the panel",
    ti1 &&
      funcBody("ba3SandWorkTick").includes("ba3SandWorkTicks++;") &&
      funcBody("ba3SandWorkTick").includes("ba3SandWorkTickAt = Date.now();") &&
      funcBody("ba3ShowSandWork").includes("ba3SandWorkOpenedAt = Date.now();") &&
      funcBody("ba3ShowSandWork").includes("ba3SandWorkOpenedAt = null;") &&
      g.includes('bar.className = "ba3-64-phase";') &&
      g.includes("bar.style.width = `${Math.round(time.phase * 100)}%`;") &&
      g.includes("row64SandWorkTimeLast = time;"), tiNote);

  pin("PIN-R64-G (GUARD): row 64's shipped legs stand as shipped — the BA-3 descriptor still resolves kind sandwork with its SPLIT/FILL verb data and S-EARTH/S-EMBER accents, ba3ShowSandWork still sounds warmBreath and the M6/A8 step tick at the opening (So/To), ba3RenderSandWork still wears scentUiAccent(desc.accent) as the panel's border (Sm) and still sets el.dataset.verb, and stepThermal still re-reads the panel through ba3SandWorkTick on the 120 ms tick (the standing seam this port's Ti record rides)",
    g.includes("const BA3_SANDWORK_SPEC") &&
      g.includes('shapeVerb: last === "melt" ? "SPLIT" : last === "set" ? "FILL" : null') &&
      g.includes("sfx.warmBreath({});") &&
      funcBody("ba3ShowSandWork").includes("sfx.impactSound(desc.touch.material, desc.touch.action, desc.touch.force);") &&
      funcBody("ba3RenderSandWork").includes("el.dataset.verb = desc.shapeVerb || \"\";") &&
      funcBody("ba3RenderSandWork").includes("el.style.borderLeft = `3px solid ${accent}`;") &&
      g.includes("ba3SandWorkTick(); // BA-3 (Ti): a standing sand-work counter re-reads on this 120 ms tick"));

  return { pins };
}
