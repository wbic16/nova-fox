// ROW-45-SMTA (EE 3973): PIN-R45-* — the attack animation
// half size (F-GAME-83, row 45): the missing smell->colour (Sm)
// and taste->shape (Ta) legs, pre-registered. runRow45SmTa(gameUrl)
// reads one tree's game3.js (+ its world.js beside it) and returns
// { pins: [{ id, ok, note }] }. test3.mjs runs it on this tree
// (every pin must pass) and on pristine demo368 (the base). On
// demo368 every leg pin (0-4) must FAIL by name and the GUARD
// must PASS.
import { readFileSync } from "node:fs";

export async function runRow45SmTa(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  const g = readFileSync(gameUrl, "utf8");
  const W = await import(new URL("./world.js", gameUrl).href);
  const block = (a, b) => { const i = g.indexOf(a), j = g.indexOf(b); return i >= 0 && j > i ? g.slice(i, j) : null; };
  const funcBody = (name) => { const i = g.indexOf("function " + name + "("); if (i < 0) return ""; const j = g.indexOf("\n}\n", i); return j < 0 ? "" : g.slice(i, j + 2); };

  // --- The Q4/M6 region supplies shapeRecipe (the row43 pins idiom) ---
  let H = null;
  try {
    const i = g.indexOf("const Q4_MUFFIN_STAGES");
    const j = g.indexOf("// Q4-END");
    if (i >= 0 && j > i) H = new Function(g.slice(i, j) + "; return { shapeRecipe };")();
  } catch (err) { H = null; }

  // --- The pure block, run against the tree's own vocabulary ---
  let P = null;
  const pure = block("// ROW45SMTA-BEGIN", "// ROW45SMTA-END");
  if (pure && H) {
    try {
      P = new Function("scentSurfaceClass", "SCENT_CLASSES", "shapeRecipe",
        pure + "\nreturn { ROW45_SMTA, ROW45_SILHOUETTE_KEY, row45SwingScentClass, row45SwingHex, row45SwingShapeFrame };")(
        W.scentSurfaceClass, W.SCENT_CLASSES, H.shapeRecipe);
    } catch (err) { P = null; }
  }

  const qi = g.indexOf("const Q4_MUFFIN_STAGES"), qj = g.indexOf("// Q4-END");
  const bi = g.indexOf("// ROW45SMTA-BEGIN");
  pin("PIN-R45-0: game3.js carries the ROW45SMTA block inside the Q4/M6 region (after ROW43SMTA-END, before Q4-END — the row43 placement, whose boundary guard bars only impactRecipe/sfx calls this block never makes); its record names row 45, legs Sm+Ta, kind attack-animation, and the showSwing + swing frame-loop sites",
    !!P && bi > qi && bi < qj && bi > g.indexOf("// ROW43SMTA-END") &&
      P.ROW45_SMTA.row === 45 && P.ROW45_SMTA.legs === "Sm+Ta" && P.ROW45_SMTA.kind === "attack-animation" &&
      /showSwing/.test(P.ROW45_SMTA.site) && /swingT/.test(P.ROW45_SMTA.site));

  // --- Sm: the swing's colour is metal's own GROK-1B class ---
  let sm1 = false, smNote = "";
  if (P) {
    sm1 = W.scentSurfaceClass("sword") === null &&
      W.scentSurfaceClass("coin") === "S-METAL" && W.scentSurfaceClass("credit") === "S-METAL" &&
      P.row45SwingScentClass() === "S-METAL" && P.row45SwingScentClass() === W.scentSurfaceClass("coin") &&
      P.row45SwingHex() === W.SCENT_CLASSES["S-METAL"].hex && P.row45SwingHex() === 0xffa726 &&
      !W.SCENT_CLASSES["S-METAL"].state;
    smNote = `cls ${P.row45SwingScentClass()} hex ${P.row45SwingHex()}`;
  }
  pin("PIN-R45-1: the Sm frame's colour comes from GROK-1B's own table for metal: there is no surface row for sword (scentSurfaceClass('sword') answers null — no new surface row is added), so the swing resolves the shipped metal surface class, scentSurfaceClass('coin') = scentSurfaceClass('credit') = S-METAL (the metal purse, world.js's own words; the sword is metal gear — its collect tick is M4 metal, game3.js's Q2 line), and row45SwingHex() = SCENT_CLASSES['S-METAL'].hex (anchor #ffa726), never a hand-written hex and never a state-marked class", sm1, smNote);

  // --- Ta: the frame is the M6 resolver's sword recipe, keyed to the swing ---
  let ta1 = false, taNote = "";
  if (P && H) {
    const f0 = P.row45SwingShapeFrame({ t: 0, charged: false, animScale: 0.5 });
    const fh = P.row45SwingShapeFrame({ t: 0.5, charged: false, animScale: 0.5 });
    const f1 = P.row45SwingShapeFrame({ t: 1, charged: false, animScale: 0.5 });
    const fc = P.row45SwingShapeFrame({ t: 0, charged: true, animScale: 0.5 });
    const rec = H.shapeRecipe("sword", { swingT: 0.5 });
    ta1 = !!f0 && !!fh && !!f1 && !!fc && !!rec &&
      rec.primitive === "blade-guard-grip" && rec.family === "POINTED" &&
      fh.verb === "TURN" && fh.family === "POINTED" && fh.family === rec.family &&
      fh.primitive === "blade-guard-grip" && fh.primitive === rec.primitive &&
      JSON.stringify(fh.appendages) === JSON.stringify(["guard", "grip"]) &&
      fh.silhouetteKey === P.ROW45_SILHOUETTE_KEY &&
      Math.abs(f0.turn - (-0.7)) < 1e-12 && Math.abs(fh.turn - 0.25) < 1e-12 && Math.abs(f1.turn - 1.2) < 1e-12 &&
      f0.arcScale === 0.4 && Math.abs(fh.arcScale - 0.525) < 1e-12 && Math.abs(f1.arcScale - 0.65) < 1e-12 &&
      Math.abs(fc.arcScale - 0.54) < 1e-9 &&
      fh.opacity === 0.375 && f1.opacity === 0 && f0.opacity === 0.75 &&
      Math.abs(fh.lift - 1) < 1e-12 && f0.lift === 0 &&
      Math.abs(fh.proportions.w - rec.proportions.w * fh.arcScale) < 1e-12 &&
      Math.abs(fh.proportions.h - rec.proportions.h * fh.arcScale) < 1e-12 &&
      fh.scentClass === "S-METAL" && fh.hex === 0xffa726 && fh.swingT === 0.5 &&
      P.row45SwingShapeFrame({ t: 2, animScale: 0.5 }).swingT === 1 &&
      P.row45SwingShapeFrame(null) === null && P.row45SwingShapeFrame({}) === null &&
      P.row45SwingShapeFrame({ t: "x", animScale: 0.5 }) === null && P.row45SwingShapeFrame(42) === null;
    taNote = fh ? `half turn ${fh.turn} arcScale ${fh.arcScale} prim ${fh.primitive}` : "no frame";
  }
  pin("PIN-R45-2: the Ta frame resolves through the M6 resolver itself: row45SwingShapeFrame(swing) keys shapeRecipe('sword', {swingT}) to the swing's own clock — verb TURN, family POINTED, primitive blade-guard-grip, appendages guard/grip (the codified sword recipe), turn = the shipped swoosh sweep (-0.7 + swingT x 1.9), arcScale = the shipped half-size scale (animScale x (0.8 + swingT x 0.5), x 1.35 when charged), proportions = the recipe's own proportions at that scale, opacity/lift from the same clock, the frame carries the row's Sm class and hex, swingT clamped 0-1, and garbage answers null", ta1, taNote);

  // --- Sm rendered: the swoosh arc wears the class colour at the swing ---
  const fire = funcBody("row45SwingFire");
  pin("PIN-R45-3: the Sm leg is rendered, not data-only. showSwing calls row45SwingFire() on the line after its shipped m5Seam(45) (the swing's own start edge); row45SwingFire reads the frame from state.swingT and sets the swoosh arc's colour from the frame's own hex (setHex), recording scentClass on the arc's userData",
    g.includes("row45SwingFire(); // Row 45 Sm+Ta (EE 3973)") &&
      fire.includes("const frame = row45SwingShapeFrame({ t: state.swingT") &&
      fire.includes("swoosh.material.color.setHex(frame.hex);") &&
      fire.includes("swoosh.userData.scentClass = frame.scentClass;") &&
      fire.includes("swingShape45 = frame;"));

  // --- Ta rendered: the arc's turn/scale/opacity follow the frame every frame ---
  const step = funcBody("row45StepSwingArc");
  pin("PIN-R45-4: the Ta leg is rendered, not data-only. The swing frame loop calls row45StepSwingArc() while state.swingT < 1 (the 0.26 s sweep); the step re-reads the frame from state.swingT / state.swingCharged / ATTACK_ANIM_SCALE every frame, draws the swoosh arc's rotation.z from the frame's turn, its scale from the frame's arcScale (x the shipped lance 1.5 when the lance is in hand), its opacity from the frame, re-sets its colour from the frame's hex, and records the frame in swingShape45 and on the arc's userData (shapeFamily / shapeVerb / silhouetteKey / primitive)",
    g.includes("row45StepSwingArc(); // Row 45 Sm+Ta (EE 3973)") &&
      step.includes("const frame = row45SwingShapeFrame({ t: state.swingT, charged: state.swingCharged, animScale: ATTACK_ANIM_SCALE });") &&
      step.includes("swoosh.rotation.z = frame.turn;") &&
      step.includes("swoosh.scale.setScalar(frame.arcScale * (state.weapon === \"lance\" ? 1.5 : 1));") &&
      step.includes("swoosh.material.opacity = frame.opacity;") &&
      step.includes("swoosh.material.color.setHex(frame.hex);") &&
      step.includes("swingShape45 = frame;") &&
      step.includes("swoosh.userData.shapeVerb = frame.verb;") &&
      step.includes("swoosh.userData.silhouetteKey = frame.silhouetteKey;"));

  // --- GUARD: the row's shipped legs stand as shipped ---
  pin("PIN-R45-G (GUARD): row 45's shipped legs stand as shipped — showSwing still resets state.swingT and fires m5Seam(45, 'own'), m4StrikeContact still fires m4Touch(45) beside m4Touch(55), the held sword still builds at 0.55 x ATTACK_ANIM_SCALE with ATTACK_ANIM_SCALE still 0.5, the frame loop still sweeps swingT on dt / 0.26 and scales the swoosh by ATTACK_ANIM_SCALE, and buildSwordInto still builds blade + guard + grip",
    g.includes("state.swingT = 0; // the frame loop sweeps the arc (see animate)") &&
      g.includes('m5Seam(45, "own")') &&
      g.includes("m4Touch(55, c); m4Touch(45, c);") &&
      g.includes("inner.scale.setScalar(0.55 * ATTACK_ANIM_SCALE);") &&
      g.includes("const ATTACK_ANIM_SCALE = 0.5;") &&
      g.includes("state.swingT = Math.min(1, state.swingT + dt / 0.26);") &&
      g.includes("swoosh.scale.setScalar(sc * ATTACK_ANIM_SCALE * (0.8 + state.swingT * 0.5));") &&
      funcBody("buildSwordInto").includes("glow(0xffd23f)"));

  return { pins };
}
