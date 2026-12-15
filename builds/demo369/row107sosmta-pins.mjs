// ROW107-SOSMTA (EE 4756): PIN-R107-* — F-GAME-132 drag re-captures
// (row 107): the missing sound (So), smell->color (Sm) and
// taste->shape (Ta) legs, keyed to a held drag re-taking the pointer
// lock (m4CaptureContact's cause==="drag" branch).
// runRow107SoSmTa(gameUrl) reads one tree's game3.js (+ its world.js
// beside it) and returns { pins: [{ id, ok, note }] }.
// test3.mjs runs it on this tree (every pin must pass) and on
// pristine demo368 (the base). On demo368 every leg pin (0-4)
// must FAIL by name and the GUARD must PASS.
import { readFileSync } from "node:fs";

export async function runRow107SoSmTa(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  const g = readFileSync(gameUrl, "utf8");
  const W = await import(new URL("./world.js", gameUrl).href);
  const block = (a, b) => { const i = g.indexOf(a), j = g.indexOf(b); return i >= 0 && j > i ? g.slice(i, j) : null; };
  const funcBody = (name) => { const i = g.indexOf(`function ${name}(`); if (i < 0) return ""; const j = g.indexOf("\n}\n", i); return j > i ? g.slice(i, j) : ""; };

  let H = null;
  try {
    const i = g.indexOf("const Q4_MUFFIN_STAGES");
    const j = g.indexOf("// Q4-END");
    if (i >= 0 && j > i) H = new Function(g.slice(i, j) + "; return { shapeRecipe, m6FamilyOf };")();
  } catch (err) { H = null; }
  let IMP = null;
  try {
    const i = g.indexOf("const IMPACT_MATERIALS");
    const j = g.indexOf("function impactRecipe");
    if (i >= 0 && j > i) IMP = new Function(g.slice(i, j) + "; return { IMPACT_MATERIALS, IMPACT_ACTIONS, materialForBlockName };")();
  } catch (err) { IMP = null; }

  let P = null;
  const pure = block("// ROW107SOSMTA-BEGIN", "// ROW107SOSMTA-END");
  if (pure && H && IMP) {
    try {
      P = new Function("shapeRecipe", "scentClassForBlock", "SCENT_CLASSES", "SCENT_UI_ALPHA_MAX", "scentUiAccent", "IMPACT_MATERIALS", "IMPACT_ACTIONS", "materialForBlockName",
        pure + "\nreturn { ROW107_SOSMTA, ROW107_BLOCK, ROW107_LOOK_RAD_PER_PX, ROW107_SPAN_RAD, row107ScentClass, row107LookRad, row107Twelfths, row107DragFrame, playRow107Grip };")(
        H.shapeRecipe, W.scentClassForBlock, W.SCENT_CLASSES, W.SCENT_UI_ALPHA_MAX, W.scentUiAccent, IMP.IMPACT_MATERIALS, IMP.IMPACT_ACTIONS, IMP.materialForBlockName);
    } catch (err) { P = null; }
  }

  const bi = g.indexOf("// ROW107SOSMTA-BEGIN");
  pin("PIN-R107-0: game3.js carries the ROW107SOSMTA pure block in the carrier region (after ROW103SOTO-END, before ROW104TOTA-BEGIN); its record names row 107, legs So+Sm+Ta, and m4CaptureContact's cause==='drag' branch (the pointerlockchange answer to dragCaptureTry) as the site",
    !!P && bi > g.indexOf("// ROW103SOTO-END") && bi < g.indexOf("// ROW104TOTA-BEGIN") &&
      P.ROW107_SOSMTA.row === 107 && P.ROW107_SOSMTA.legs === "So+Sm+Ta" &&
      /m4CaptureContact/.test(P.ROW107_SOSMTA.site) && /cause==='drag'/.test(P.ROW107_SOSMTA.site) && /dragCaptureTry/.test(P.ROW107_SOSMTA.site) && /pointerlockchange/.test(P.ROW107_SOSMTA.site));

  let so = false, soNote = "";
  if (P && IMP) {
    const calls = [];
    const kit = { ctx: {}, muted: false, stats: {}, tone: (hz, o) => calls.push({ hz, ...o }) };
    const f = P.row107DragFrame(0, 1);
    P.playRow107Grip(kit, f);
    const mutedKit = { ctx: {}, muted: true, stats: {}, tone: () => {} };
    P.playRow107Grip(mutedKit, f);
    const m2 = IMP.IMPACT_MATERIALS[IMP.materialForBlockName("WOOD")];
    so = calls.length === 1 && calls[0].hz === m2.bodyHz * 2 && calls[0].slide === m2.bodyHz && calls[0].type === "triangle" &&
      Math.abs(calls[0].decay - IMP.IMPACT_ACTIONS.A4.decay * 1.5) < 1e-9 && calls[0].peak === 0.06 &&
      kit.stats.dragCaptures107 === 1 && !mutedKit.stats.dragCaptures107 &&
      P.playRow107Grip(null, f) === null && P.playRow107Grip(kit, null) === null &&
      !/m5Seam|uiSound\(|impactSound\(|m4Touch\(/.test(pure.replace(/\/\/.*$/gm, ""));
    soNote = calls[0] ? `grip ${calls[0].hz} Hz +${calls[0].slide} ${calls[0].type}` : "no call";
  }
  pin("PIN-R107-1: the So leg is the row's own grip voice: one rising triangle tone through the shipped kit.tone, from the WOOD material's body (M2 bodyHz x 2) up a perfect fifth (slide = half the pitch) over A4's decay x 1.5, counted in sfx.stats.dragCaptures107 (not while muted); not row 85's m5Seam press, not a uiSound, not the M4 impact (To)", so, soNote);

  let sm = false, smNote = "";
  if (P) {
    const f = P.row107DragFrame(1, 1);
    sm = !!f && P.ROW107_BLOCK === "WOOD" && P.row107ScentClass() === W.scentClassForBlock("WOOD") && f.scentClass === "S-GROWTH" &&
      !W.SCENT_CLASSES["S-GROWTH"].state && f.hex === W.SCENT_CLASSES["S-GROWTH"].hex &&
      f.accent === W.scentUiAccent("S-GROWTH", W.SCENT_UI_ALPHA_MAX) &&
      g.includes('107: { fam: "M4-F5", feature: "F-GAME-132 drag re-captures", action: "A4", mat: "blockname:WOOD"') &&
      !/0x[0-9a-f]{6}|#[0-9a-f]{3,6}\b|rgba?\(/i.test(pure.replace(/\/\/.*$/gm, ""));
    smNote = f ? `${f.scentClass} ${f.accent}` : "no frame";
  }
  pin("PIN-R107-2: the Sm leg wears the drag's own material class: M4_ROWS[107]'s WOOD through the shipped block table, scentClassForBlock('WOOD') = S-GROWTH (state-marked refused; hex only from SCENT_CLASSES; the accent through scentUiAccent at the SCENT_UI_ALPHA_MAX cap; no colour literal in the block)", sm, smNote);

  let ta = false, taNote = "";
  if (P && H) {
    const half = P.ROW107_SPAN_RAD;
    const px15 = (Math.PI / 12) / P.ROW107_LOOK_RAD_PER_PX; // pixels of mouse for 15 degrees of look
    const f0 = P.row107DragFrame(0, 1), f3 = P.row107DragFrame(P.row107LookRad(3 * px15 + 1, 0), 1);
    const fBoth = P.row107DragFrame(P.row107LookRad(-3 * px15, 3 * px15 + 2), 1), fBig = P.row107DragFrame(10 * half, 1);
    ta = !!f0 && f0.family === "ANGULAR" && H.m6FamilyOf("block") === "ANGULAR" && f0.primitive === H.shapeRecipe("block", {}).primitive &&
      f0.verb === "FILL" && f0.twelfths === 0 && f0.fillPct === 0 &&
      f3.twelfths === 3 && f3.filledSegments === 3 && Math.abs(f3.fill - 0.25) < 1e-9 && f3.fillPct === 25 &&
      fBoth.twelfths === 6 && fBig.twelfths === 12 && fBig.fillPct === 100 &&
      half === Math.PI && P.ROW107_LOOK_RAD_PER_PX === 0.0023 && g.includes("state.yaw -= e.movementX * 0.0023 * state.gravDir;");
    taNote = `15deg=${Math.round(px15)}px; 45deg -> ${f3 && f3.twelfths}/12; 90deg both axes -> ${fBoth && fBoth.twelfths}/12`;
  }
  pin("PIN-R107-3: the Ta leg is shapeRecipe('block') -> ANGULAR (cube), verb FILL through the credit resolver, keyed to the drag's own quantity: the look turned since the capture (|dx|+|dy| at the shipped 0.0023 rad/px mouselook rate) in twelfths of a half turn -- 15 degrees a twelfth (45 -> 3/12, both axes add, capped at 12/12); a new capture starts empty", ta, taNote);

  const rt = block("// ROW107-RUNTIME-BEGIN", "// ROW107-RUNTIME-END");
  const cc = funcBody("m4CaptureContact");
  const an = funcBody("animate");
  const mmAt = g.indexOf("  row107Look(e.movementX, e.movementY);");
  pin("PIN-R107-4: the legs are wired at the re-capture itself and drawn while the drag holds it: m4CaptureContact's cause==='drag' branch calls row107CaptureFire(performance.now()) beside m4Touch(107); the locked mousemove feeds row107Look right before the shipped yaw line; animate() calls row107StepDrag(now); the runtime plays the grip, paints the bar under the crosshair (accent border, left-to-right fill to fillPct), and hides it when the drag lets go or the lock ends; readable in play (dragCapture107 hook)",
    !!rt && /cause === "drag"\) \{ m4Touch\(107, \{\}\);\s*\n\s*row107CaptureFire\(performance\.now\(\)\);/.test(cc) &&
      mmAt > 0 && g.indexOf("  state.yaw -= e.movementX * 0.0023 * state.gravDir;") === g.indexOf("\n", mmAt) + 1 &&
      an.includes("row107StepDrag(now);") &&
      rt.includes("playRow107Grip(typeof sfx !== \"undefined\" ? sfx : null, f)") && rt.includes("if (!row107Held || !dragCap.active || !pointerLocked) return;") &&
      rt.includes("if (!dragCap.active || !pointerLocked) {") && rt.includes('row107Bar.style.display = "none"') &&
      rt.includes("linear-gradient(to right, ${f.accent} 0% ${f.fillPct}%") && rt.includes("1.5px solid ${f.accent}") &&
      g.includes("dragCapture107: () => row107DragLast || null"));

  pin("PIN-R107-G (GUARD): row 107's shipped legs stand as shipped -- dragCaptureTry still asks for the lock with cause 'drag' on the AUTO_CAPTURE_RETRY_MS floor (Si/Ti), m4CaptureContact still touches m4Touch(107, {}) on a drag capture and dragCaptureEnd the drag-land m4Touch(107, { force: 0.3 }) (To), M4_ROWS[107] still names WOOD A4, the pointerlockchange edge still carries row 85's m5Seam press and m5Seam(107, 'own'), and world.js carries no ROW107 code",
    funcBody("dragCaptureTry").includes('m4CaptureCause = "drag";') && funcBody("dragCaptureTry").includes("now - autoCap.lastTryAt < AUTO_CAPTURE_RETRY_MS") &&
      cc.includes("m4Touch(107, {});") && cc.includes('cause === "drag"') &&
      funcBody("dragCaptureEnd").includes("m4Touch(107, { force: 0.3 });") &&
      g.includes('107: { fam: "M4-F5", feature: "F-GAME-132 drag re-captures", action: "A4", mat: "blockname:WOOD"') &&
      g.includes('m5Seam(85, "ui", "press"); m5Seam(107, "own");') &&
      !/ROW107|row107/.test(readFileSync(new URL("./world.js", gameUrl), "utf8")));

  return { pins };
}
