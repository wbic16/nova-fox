// ROW44SMTATI (EE 4738): PIN-R44-* — F-GAME-86 sand-shaping cue
// (row 44): the missing smell->colour (Sm), taste->shape (Ta) and
// TIME (Ti) legs, pre-registered. runRow44SmTaTi(gameUrl) reads one
// tree's game3.js (+ world.js) and returns { pins }. On pristine
// demo368 every leg pin (0-3) must FAIL by name and the GUARD must
// PASS.
import { readFileSync } from "node:fs";

export async function runRow44SmTaTi(gameUrl) {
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
  const pure = block("// ROW44SMTATI-BEGIN", "// ROW44SMTATI-END");
  if (pure && H) {
    try {
      P = new Function("shapeRecipe", "scentClassForBlock", "SCENT_CLASSES",
        pure + "\nreturn { ROW44_SMTATI, ROW44_BLOCK, ROW44_STAGES, ROW44_STAGE_MS, ROW44_SETTLE_MS, row44SandScentClass, row44SandSettleFrame };")(
        H.shapeRecipe, W.scentClassForBlock, W.SCENT_CLASSES);
    } catch (err) { P = null; }
  }

  const bi = g.indexOf("// ROW44SMTATI-BEGIN");
  pin("PIN-R44-0: game3.js carries the ROW44SMTATI block in the carrier region (after ROW75SOTOSMTATI-END, before stepGrains); its record names row 44, legs Sm+Ta+Ti, and the sandMeltCue / BEAT-sandmelt site",
    !!P && bi > g.indexOf("// ROW75SOTOSMTATI-END") && bi < g.indexOf("function stepGrains(now)") &&
      P.ROW44_SMTATI.row === 44 && P.ROW44_SMTATI.legs === "Sm+Ta+Ti" &&
      /sandMeltCue/.test(P.ROW44_SMTATI.site) && /BEAT-sandmelt/.test(P.ROW44_SMTATI.site));

  let sm = false, smNote = "";
  if (P) {
    const f = P.row44SandSettleFrame(1000, 1000);
    sm = P.ROW44_BLOCK === "SANDSTONE" && P.row44SandScentClass() === "S-EARTH" &&
      P.row44SandScentClass() === W.scentClassForBlock("SANDSTONE") && !W.SCENT_CLASSES["S-EARTH"].state &&
      !!f && f.scentClass === "S-EARTH" && f.hex === W.SCENT_CLASSES["S-EARTH"].hex;
    smNote = `${P.row44SandScentClass()} ${f && f.hex}`;
  }
  pin("PIN-R44-1: the Sm leg is the cue's own class: the block both trigger sites name, scentClassForBlock('SANDSTONE') = S-EARTH, hex from SCENT_CLASSES, state classes refused — not row 111's glow nor row 65's grains", sm, smNote);

  let tati = false, tNote = "";
  if (P && H) {
    const rec = H.shapeRecipe("block");
    const s0 = P.row44SandSettleFrame(1000, 1000), s3 = P.row44SandSettleFrame(1000, 2500), s6 = P.row44SandSettleFrame(1000, 4000),
      s12 = P.row44SandSettleFrame(1000, 7000), sL = P.row44SandSettleFrame(1000, 99000);
    tati = P.ROW44_STAGES === 12 && P.ROW44_STAGE_MS === 500 && P.ROW44_SETTLE_MS === 6000 && !!rec &&
      !!s0 && s0.stage === 0 && s0.twelfths === 12 && s0.scale === 1 && s0.settled === false &&
      !!s3 && s3.stage === 3 && s3.twelfths === 9 && !!s6 && s6.twelfths === 6 && s6.scale === 0.5 &&
      !!s12 && s12.stage === 12 && s12.twelfths === 0 && s12.settled === true && !!sL && sL.stage === 12 &&
      s6.verb === "SHRINK" && s6.family === "ANGULAR" && s6.family === rec.family && s6.primitive === "cube" && s6.primitive === rec.primitive &&
      P.row44SandSettleFrame(0, 10) === null && P.row44SandSettleFrame(5000, 4000) === null;
    tNote = `stages ${[s0, s3, s6, s12].map((x) => x && `${x.stage}:${x.twelfths}`)}`;
  }
  pin("PIN-R44-2: Ta + Ti — the cue's own settle: row44SandSettleFrame resolves shapeRecipe('block') (ANGULAR / cube) with GROK-1C's dug verb SHRINK, twelve stages of 500 ms (ROW44_SETTLE_MS 6000) after the cue, stage n leaving (12 - n) twelfths of sand standing, settled at twelve; invalid times resolve null", tati, tNote);

  const cue = (() => { const i = g.indexOf("function sandMeltCue() {"); const j = i >= 0 ? g.indexOf("\n}\n", i) : -1; return i >= 0 && j > i ? g.slice(i, j + 2) : ""; })();
  pin("PIN-R44-3: the legs are WIRED at the cue and DRAWN, never data-only: sandMeltCue calls row44SandCueFire on the line after its toast (past the cap it never runs); row44StepSandCue rides animate() beside row69StepForm and draws the sand44 mark in #bottombar beside #comms (S-EARTH accent through scentUiAccent, scale = the SHRINK measure, dataset shapeFamily/shapeVerb/primitive/twelfths/scentClass/stage) and removes it when settled; the sandCue44 hook exposes the frame",
    cue.includes('  toast(BEAT_LINES["BEAT-sandmelt"], 4000);\n  row44SandCueFire(Date.now()); // ROW44') &&
      /row69StepForm\(now\);[^\n]*\n  row44StepSandCue\(now\); \/\/ ROW44/.test(g) &&
      g.includes('const host = typeof $ === "function" ? $("bottombar") : null;') && g.includes("sand44-mark") &&
      g.includes("m.style.transform = `scale(${f.scale})`;") && g.includes("m.dataset.shapeVerb = f.verb;") &&
      g.includes("row44SandMark.parentNode.removeChild(row44SandMark);") &&
      g.includes("sandCue44: () => row44SandCueLast || null"));

  pin("PIN-R44-G (GUARD): row 44's shipped legs stand — sandMeltCue still gates on sandMeltCueAllowed, counts sandMeltCuesShown, plays BEAT-sandmelt and toasts its line for 4000 ms; the struck-sandstone and shapedSand trigger sites still call it",
    g.includes("  if (!sandMeltCueAllowed(sandMeltCuesShown)) return;\n  sandMeltCuesShown++;\n  playBeat(\"BEAT-sandmelt\");\n  toast(BEAT_LINES[\"BEAT-sandmelt\"], 4000);\n") &&
      g.includes("if (struckB === BLOCK.SANDSTONE) sandMeltCue();") && g.includes("if (shapedSand) sandMeltCue();"));

  return { pins };
}
