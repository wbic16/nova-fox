// ROW126-SOSMTA (EE 4760): PIN-R126-* — Gameplay #3, the mouse
// auto-capture cut leg (row 126): the missing sound (So),
// smell->color (Sm) and taste->shape (Ta) legs, keyed to the
// auto-capture's hold -- the lock movement intent takes and the
// stillness cut that lets it go.
// runRow126SoSmTa(gameUrl) reads one tree's game3.js (+ its world.js
// beside it) and returns { pins: [{ id, ok, note }] }.
// test3.mjs runs it on this tree (every pin must pass) and on
// pristine demo368 (the base). On demo368 every leg pin (0-4)
// must FAIL by name and the GUARD must PASS.
import { readFileSync } from "node:fs";

export async function runRow126SoSmTa(gameUrl) {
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
  const pure = block("// ROW126SOSMTA-BEGIN", "// ROW126SOSMTA-END");
  if (pure && H && IMP) {
    try {
      P = new Function("shapeRecipe", "scentClassForBlock", "SCENT_CLASSES", "SCENT_UI_ALPHA_MAX", "scentUiAccent", "IMPACT_MATERIALS", "IMPACT_ACTIONS", "materialForBlockName",
        pure + "\nreturn { ROW126_SOSMTA, ROW126_BLOCK, row126ScentClass, row126Twelfths, row126HoldFrame, playRow126Voice };")(
        H.shapeRecipe, W.scentClassForBlock, W.SCENT_CLASSES, W.SCENT_UI_ALPHA_MAX, W.scentUiAccent, IMP.IMPACT_MATERIALS, IMP.IMPACT_ACTIONS, IMP.materialForBlockName);
    } catch (err) { P = null; }
  }
  const RELEASE = (/const AUTO_CAPTURE_RELEASE_MS = (\d+);/.exec(g) || [])[1] | 0;

  const bi = g.indexOf("// ROW126SOSMTA-BEGIN");
  pin("PIN-R126-0: game3.js carries the ROW126SOSMTA pure block in the carrier region (after ROW103SOTO-END, before ROW104TOTA-BEGIN); its record names row 126, legs So+Sm+Ta, and the auto-capture hold (m4CaptureContact's cause==='auto', autoCap.stillSince, AUTO_CAPTURE_RELEASE_MS, autoCap.autoUnlock) as the site",
    !!P && bi > g.indexOf("// ROW103SOTO-END") && bi < g.indexOf("// ROW104TOTA-BEGIN") &&
      P.ROW126_SOSMTA.row === 126 && P.ROW126_SOSMTA.legs === "So+Sm+Ta" &&
      /cause==='auto'/.test(P.ROW126_SOSMTA.site) && /autoCap\.stillSince/.test(P.ROW126_SOSMTA.site) &&
      /AUTO_CAPTURE_RELEASE_MS/.test(P.ROW126_SOSMTA.site) && /autoCap\.autoUnlock/.test(P.ROW126_SOSMTA.site));

  let so = false, soNote = "";
  if (P && IMP) {
    const calls = [];
    const kit = { ctx: {}, muted: false, stats: {}, tone: (hz, o) => calls.push({ hz, ...o }) };
    const f = P.row126HoldFrame(0, RELEASE);
    P.playRow126Voice(kit, f, "lock"); P.playRow126Voice(kit, f, "release");
    const mutedKit = { ctx: {}, muted: true, stats: {}, tone: () => {} };
    P.playRow126Voice(mutedKit, f, "lock");
    const m2 = IMP.IMPACT_MATERIALS[IMP.materialForBlockName("WOOD")];
    const lo = m2.bodyHz * 3, hi = lo * 5 / 4;
    so = calls.length === 4 && calls.every((c) => c.type === "sine") &&
      calls[0].hz === lo && calls[1].hz === hi && calls[1].delay === 0.07 && calls[2].hz === hi && calls[3].hz === lo &&
      calls[2].peak < calls[0].peak && Math.abs(calls[0].decay - IMP.IMPACT_ACTIONS.A4.decay * 1.2) < 1e-9 &&
      kit.stats.autoLocks126 === 1 && kit.stats.autoReleases126 === 1 && !mutedKit.stats.autoLocks126 &&
      P.playRow126Voice(kit, f, "other") === null && P.playRow126Voice(null, f, "lock") === null &&
      !/m5Seam|uiSound\(|impactSound\(|m4Touch\(/.test(pure.replace(/\/\/.*$/gm, ""));
    soNote = `lock ${calls[0] && calls[0].hz}->${calls[1] && calls[1].hz}, release ${calls[2] && calls[2].hz}->${calls[3] && calls[3].hz}`;
  }
  pin("PIN-R126-1: the So leg is the hold's own voice at both ends: at the lock two sine notes a major third UP from the WOOD body's third partial (M2 bodyHz x 3, then x 5/4, 70 ms apart), at the stillness cut the same third DOWN and softer; counted in sfx.stats.autoLocks126 / autoReleases126 (not while muted); not row 85's m5Seam press, not a uiSound, not an impact or M4 touch", so, soNote);

  let sm = false, smNote = "";
  if (P) {
    const f = P.row126HoldFrame(100, RELEASE);
    sm = !!f && P.ROW126_BLOCK === "WOOD" && P.row126ScentClass() === W.scentClassForBlock("WOOD") && f.scentClass === "S-GROWTH" &&
      !W.SCENT_CLASSES["S-GROWTH"].state && f.hex === W.SCENT_CLASSES["S-GROWTH"].hex &&
      f.accent === W.scentUiAccent("S-GROWTH", W.SCENT_UI_ALPHA_MAX) &&
      g.includes('126: { fam: "M4-F5", feature: "Gameplay #3 mouse auto-capture cut leg", action: "A4", mat: "blockname:WOOD"') &&
      !/0x[0-9a-f]{6}|#[0-9a-f]{3,6}\b|rgba?\(/i.test(pure.replace(/\/\/.*$/gm, ""));
    smNote = f ? `${f.scentClass} ${f.accent}` : "no frame";
  }
  pin("PIN-R126-2: the Sm leg wears the hold's own material class: M4_ROWS[126]'s WOOD through the shipped block table, scentClassForBlock('WOOD') = S-GROWTH (state-marked refused; hex only from SCENT_CLASSES; accent via scentUiAccent at the cap; no colour literal in the block)", sm, smNote);

  let ta = false, taNote = "";
  if (P && H) {
    const at = (ms) => P.row126HoldFrame(ms, RELEASE);
    const f0 = at(0), fHalf = at(RELEASE / 2), fJust = at(RELEASE - 1), fCut = at(RELEASE), fOver = at(RELEASE * 3);
    ta = RELEASE === 750 && !!f0 && f0.family === "ANGULAR" && H.m6FamilyOf("block") === "ANGULAR" && f0.primitive === H.shapeRecipe("block", {}).primitive &&
      f0.verb === "FILL" && f0.twelfths === 0 && fHalf.twelfths === 6 && fHalf.fillPct === 50 && Math.abs(fHalf.fill - 0.5) < 1e-9 &&
      fJust.twelfths === 11 && fCut.twelfths === 12 && fCut.fillPct === 100 && fOver.twelfths === 12 &&
      P.row126Twelfths(500, 0) === 0 && P.row126Twelfths(-50, RELEASE) === 0;
    taNote = `window ${RELEASE} ms: 0->${f0 && f0.twelfths} half->${fHalf && fHalf.twelfths} 749->${fJust && fJust.twelfths} 750->${fCut && fCut.twelfths}`;
  }
  pin("PIN-R126-3: the Ta leg is shapeRecipe('block') -> ANGULAR (cube), verb FILL through the credit resolver, keyed to the hold's own quantity: the stillness elapsed toward AUTO_CAPTURE_RELEASE_MS (750), in twelfths (half -> 6/12, 749 ms -> 11/12, the cut -> 12/12, capped)", ta, taNote);

  const rt = block("// ROW126-RUNTIME-BEGIN", "// ROW126-RUNTIME-END");
  const cc = funcBody("m4CaptureContact");
  const an = funcBody("animate");
  const plc = g.slice(g.indexOf('document.addEventListener("pointerlockchange"'), g.indexOf('document.addEventListener("mousemove"'));
  pin("PIN-R126-4: the legs are wired on the hold: m4CaptureContact's cause==='auto' branch calls row126LockFire beside row 85's fire (and only there); pointerlockchange calls row126ReleaseFire(now, autoReleased) on every unlock, after the suppression flag is consumed; animate() calls row126StepHold(now), which reads autoCap.stillSince against AUTO_CAPTURE_RELEASE_MS while locked and takes the bar down at any unlock; the bar stands above the crosshair (accent border, left-to-right fill to fillPct); the release voice answers only the cut; readable in play (autoHold126 hook)",
    !!rt && /cause === "auto"\) \{[\s\S]*?row85CaptureFire\(performance\.now\(\)\);[^\n]*\n\s*row126LockFire\(performance\.now\(\)\);/.test(cc) && cc.split("row126LockFire(").length === 2 &&
      plc.includes("if (wasLocked && !pointerLocked) row126ReleaseFire(performance.now(), autoReleased);") &&
      plc.indexOf("row126ReleaseFire(") > plc.indexOf("autoCap.autoUnlock = false;") &&
      an.includes("row126StepHold(now);") &&
      rt.includes("autoCap.stillSince == null ? 0 : now - autoCap.stillSince") && rt.includes("row126HoldFrame(still, AUTO_CAPTURE_RELEASE_MS)") &&
      rt.includes("if (!pointerLocked) { row126Held = false; row126DrawBar(null);") &&
      rt.includes("if (!cut) return null;") && rt.includes('playRow126Voice(typeof sfx !== "undefined" ? sfx : null, f, "release")') &&
      rt.includes('playRow126Voice(typeof sfx !== "undefined" ? sfx : null, f, "lock")') &&
      rt.includes("margin:-34px 0 0 -24px") && rt.includes("linear-gradient(to right, ${f.accent} 0% ${f.fillPct}%") &&
      g.includes("autoHold126: () => row126HoldLast || null"));

  const step = funcBody("autoCaptureStep");
  pin("PIN-R126-G (GUARD): row 126's shipped legs stand as shipped -- autoCaptureStep still locks on movement with cause 'auto' under the cooldown/retry gates and still releases after AUTO_CAPTURE_RELEASE_MS stillness by raising autoCap.autoUnlock (Si/Ti, 750/1300/500), m4CaptureContact still touches m4Touch(126, {}) on an auto capture (To) beside row 85's touch (row 85's capture fire is NOT guarded: it postdates demo368, BG-FIX EE 4984), the capture edge still carries row 85's m5Seam press and m5Seam(126, 'own'), M4_ROWS[126] still names WOOD A4, and world.js carries no ROW126 code",
    step.includes('m4CaptureCause = "auto";') && step.includes("pointerLocked && now - autoCap.stillSince >= AUTO_CAPTURE_RELEASE_MS") && step.includes("autoCap.autoUnlock = true;") &&
      g.includes("const AUTO_CAPTURE_RELEASE_MS = 750") && g.includes("const AUTO_CAPTURE_COOLDOWN_MS = 1300") && g.includes("const AUTO_CAPTURE_RETRY_MS = 500") &&
      cc.includes("m4Touch(85, {}); m4Touch(126, {});") &&
      g.includes('m5Seam(85, "ui", "press"); m5Seam(107, "own"); m5Seam(110, "own"); m5Seam(126, "own");') &&
      g.includes('126: { fam: "M4-F5", feature: "Gameplay #3 mouse auto-capture cut leg", action: "A4", mat: "blockname:WOOD"') &&
      !/ROW126|row126/.test(readFileSync(new URL("./world.js", gameUrl), "utf8")));

  return { pins };
}
