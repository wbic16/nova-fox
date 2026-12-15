// ROW9GATE (EE 4732): PIN-R9G-* — Flight gate (row 9): the gate's
// UNLOCK carries its own smell->colour (Sm), taste->shape (Ta) and
// TIME (Ti) at the purchase-board poll's false->true edge — the
// seam M4B_ASSIGN[9]'s shipped touch fires on. Pre-registered.
// runRow9Gate(gameUrl) reads one tree's game3.js (+ world.js) and
// returns { pins: [...] }. On pristine demo368 every leg pin (0-4)
// must FAIL by name and the GUARD must PASS.
import { readFileSync } from "node:fs";

export async function runRow9Gate(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  const g = readFileSync(gameUrl, "utf8");
  const W = await import(new URL("./world.js", gameUrl).href);
  const block = (a, b) => { const i = g.indexOf(a), j = g.indexOf(b); return i >= 0 && j > i ? g.slice(i, j) : null; };
  let H = null;
  try {
    const i = g.indexOf("const Q4_MUFFIN_STAGES"), j = g.indexOf("// Q4-END");
    if (i >= 0 && j > i) H = new Function(g.slice(i, j) + "; return { shapeRecipe };")();
  } catch (err) { H = null; }
  let P = null;
  const base9 = block("// ROW9SMTATI-BEGIN", "// ROW9SMTATI-END");
  const pure = block("// ROW9GATE-BEGIN", "// ROW9GATE-END");
  if (base9 && pure && H) {
    try {
      P = new Function("shapeRecipe", "scentSurfaceClass", "SCENT_CLASSES",
        base9 + "\n" + pure + "\nreturn { ROW9_GATE, ROW9_GATE_STAGES, ROW9_TICK_MS, row9GateEdge, row9GateStageFrame, row9GateShapeFrame };")(
        H.shapeRecipe, W.scentSurfaceClass, W.SCENT_CLASSES);
    } catch (err) { P = null; }
  }

  const bi = g.indexOf("// ROW9GATE-BEGIN");
  pin("PIN-R9G-0: game3.js carries the ROW9GATE block immediately after ROW9SMTATI-END (outside the Q4/Q5 blocks); its record names row 9, the unlock legs, and the purchase-board poll / m4bTouch(9) edge site",
    !!P && bi === g.indexOf("// ROW9SMTATI-END") + "// ROW9SMTATI-END\n\n".length &&
      P.ROW9_GATE.row === 9 && /unlock/.test(P.ROW9_GATE.legs) && /purchase-board poll/.test(P.ROW9_GATE.site) && /m4bTouch\(9\)/.test(P.ROW9_GATE.site));

  let edge = false, edgeNote = "";
  if (P) {
    const a = P.row9GateEdge(null, true), b = P.row9GateEdge(null, false), c = P.row9GateEdge(false, true),
      d = P.row9GateEdge(true, true), e = P.row9GateEdge(true, false);
    edge = a.held === true && a.fire === false && b.held === false && b.fire === false &&
      c.held === true && c.fire === true && d.fire === false && e.held === false && e.fire === false;
    edgeNote = JSON.stringify([a, b, c, d, e]);
  }
  pin("PIN-R9G-1: the gate's edge is its own: row9GateEdge fires only on a false->true read (the license arriving in hand); the first read only records (a page load holding a license is not an arrival), a held gate never re-fires, a false read re-arms", edge, edgeNote);

  let sm = false, smNote = "";
  if (P) {
    const f = P.row9GateShapeFrame({ stage: 6, via: "paid" });
    sm = !!f && f.scentClass === "S-METAL" && f.scentClass === W.scentSurfaceClass("coin") &&
      f.hex === W.SCENT_CLASSES["S-METAL"].hex && !W.SCENT_CLASSES["S-METAL"].state && f.via === "paid";
    smNote = f ? `${f.scentClass} ${f.hex}` : "no frame";
  }
  pin("PIN-R9G-2: the Sm leg at the unlock is the license's own class: scentSurfaceClass('coin') = S-METAL (the license in hand is metal, M4B row 9 fixed:M4), hex from SCENT_CLASSES, state classes refused — the same class the flight's own glyph wears", sm, smNote);

  let ta = false, taNote = "";
  if (P && H) {
    const s0 = P.row9GateStageFrame(1000, 1000), s1 = P.row9GateStageFrame(1000, 1000 + 3200 / 12 * 3 + 1),
      sH = P.row9GateStageFrame(1000, 2600), sF = P.row9GateStageFrame(1000, 4200), sL = P.row9GateStageFrame(1000, 90000);
    const f0 = P.row9GateShapeFrame({ stage: 0 }), f6 = P.row9GateShapeFrame({ stage: sH.stage }), f12 = P.row9GateShapeFrame({ stage: 12 });
    const rec = H.shapeRecipe("credit", { twelfths: 6 });
    ta = P.ROW9_GATE_STAGES === 12 && P.ROW9_TICK_MS === 3200 &&
      !!s0 && s0.stage === 0 && s0.open === false && !!s1 && s1.stage === 3 &&
      !!sH && sH.stage === 6 && Math.abs(sH.phase - 0.5) < 1e-12 && !!sF && sF.stage === 12 && sF.open === true && !!sL && sL.stage === 12 &&
      P.row9GateStageFrame(0, 10) === null && P.row9GateStageFrame(5000, 4000) === null &&
      !!f0 && f0.fill === 0 && !!f6 && f6.twelfths === 6 && Math.abs(f6.fill - 0.5) < 1e-12 && !!f12 && f12.fill === 1 &&
      f6.verb === "FILL" && f6.family === "ANGULAR" && f6.family === rec.family && f6.primitive === "shield-hex" && f6.primitive === rec.primitive &&
      P.row9GateShapeFrame(null) === null && P.row9GateShapeFrame({ stage: -1 }) === null && P.row9GateShapeFrame({ stage: 1.5 }) === null;
    taNote = `stages ${[s0, s1, sH, sF].map((x) => x && x.stage)}`;
  }
  pin("PIN-R9G-3: Ta + Ti — the gate opens in its own twelve stages: row9GateStageFrame reads the opening against ROW9_TICK_MS 3200 (one stage per 3200/12 ms: 0 at the edge, 6 at half, 12 = open, held open after), and row9GateShapeFrame resolves each stage through shapeRecipe('credit', {twelfths}) — ANGULAR / shield-hex / FILL, fill = stage/12; invalid input resolves null", ta, taNote);

  pin("PIN-R9G-4: the legs are WIRED at the gate's own edge and DRAWN, never data-only: the purchase-board poll calls row9GateFire(flightUnlocked(...)) on the line after the shipped M4b row 9 block; row9StepGate rides animate() beside row9StepFlight; row9RenderGate draws the ba2-9-gate badge in #topleft (glyph dataset shapeFamily/shapeVerb/primitive/twelfths/scentClass, fill = the stage's FILL in the S-METAL accent through scentUiAccent, the class glow, the opening line), removes it when the gate turns false, and the gateShape9 / gateStage9 hooks expose the frames",
    g.includes("          else if (!g9) m4bFlightHeld = false;\n        }\n        row9GateFire(flightUnlocked(eco, BACKEND.sessionPaid, BACKEND.purchaseRows, playerName), Date.now()); // ROW9") &&
      /row9StepFlight\(now\);[^\n]*\n  row9StepGate\(now\); \/\/ ROW9/.test(g) &&
      g.includes("function row9RenderGate(frame, stage)") && g.includes("ba2-9-gate-glyph") && g.includes("ba2-9-gate-fill") &&
      g.includes('`The sky is opening ${stage.stage}/12`') && g.includes("el.dataset.row9gate = frame.scentClass;") &&
      g.includes("gateShape9: () => row9GateShapeLast || null") && g.includes("gateStage9: () => row9GateStageLast || null"));

  pin("PIN-R9G-G (GUARD): row 9's shipped unlock seam stands as shipped — the purchase-board read still computes g9 through flightUnlocked and sounds m4bTouch(9) only on the false->true edge after a recording first read; M4B_ASSIGN[9] still names A7 / fixed:M4 at that read-back",
    g.includes("          const g9 = flightUnlocked(eco, BACKEND.sessionPaid, BACKEND.purchaseRows, playerName).ok;\n          if (m4bFlightHeld === null) m4bFlightHeld = g9;\n          else if (g9 && !m4bFlightHeld) { m4bFlightHeld = true; m4bTouch(9, {}); }\n          else if (!g9) m4bFlightHeld = false;") &&
      g.includes('9:  { fam: "M4B-F6", feature: "Flight gate", action: "A7", mat: "fixed:M4", force: 0.5, seam: "the purchase board read-back'));

  return { pins };
}
