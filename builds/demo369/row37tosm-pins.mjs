// ROW-37-TOSM (EE 3963): PIN-R37-* — the classifyStroke seam fix
// (row 37): the missing touch->sound (To) and smell->colour (Sm)
// legs, pre-registered. runRow37ToSm(gameUrl) reads one tree's
// game3.js (+ its world.js beside it) and returns
// { pins: [{ id, ok, note }] }. test3.mjs runs it on this tree
// (every pin must pass) and on pristine demo368 (the base). On
// demo368 every leg pin (0-4) must FAIL by name and the GUARD
// must PASS.
import { readFileSync } from "node:fs";

export async function runRow37ToSm(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  const g = readFileSync(gameUrl, "utf8");
  const W = await import(new URL("./world.js", gameUrl).href);
  const block = (a, b) => { const i = g.indexOf(a), j = g.indexOf(b); return i >= 0 && j > i ? g.slice(i, j) : null; };
  const funcBody = (name) => { const i = g.indexOf("function " + name + "("); if (i < 0) return ""; const j = g.indexOf("\n}\n", i); return j < 0 ? "" : g.slice(i, j + 2); };

  // --- The shipped impact vocabulary, extracted from the tree itself
  // (IMPACT_MATERIALS .. the end of impactRecipe) ---
  let IMP = null;
  try {
    const i = g.indexOf("const IMPACT_MATERIALS");
    const j = g.indexOf("function m4Resolve");
    if (i >= 0 && j > i) IMP = new Function("WHISTLE_SEMITONES", "whistleNoteHz", g.slice(i, j) + "; return { impactRecipe, IMPACT_MATERIALS, IMPACT_ACTIONS };")(W.WHISTLE_SEMITONES, W.whistleNoteHz);
  } catch (err) { IMP = null; }

  // --- The pure block, run against the tree's own vocabulary ---
  let P = null;
  const pure = block("// ROW37TOSM-BEGIN", "// ROW37TOSM-END");
  if (pure && IMP) {
    try {
      P = new Function("scentSurfaceClass", "SCENT_CLASSES", "impactRecipe",
        pure + "\nreturn { ROW37_TOSM, ROW37_TRAIL_SURFACE, row37ScentClass, row37TrailHex, row37TrailRgb, row37TrailStrokeStyle, row37TouchResolve, ROW37_TOUCH };")(
        W.scentSurfaceClass, W.SCENT_CLASSES, IMP.impactRecipe);
    } catch (err) { P = null; }
  }

  const ti = g.indexOf("// TRAVEL-VOCAB-END"), si = g.indexOf("const STROKE_FADE_MS");
  const bi = g.indexOf("// ROW37TOSM-BEGIN");
  pin("PIN-R37-0: game3.js carries the ROW37TOSM block with the gesture section it wires (after TRAVEL-VOCAB-END, before the stroke fade law — outside the Q4 region, whose P12 boundary guard bars impactRecipe/sfx calls; the TV_TOUCH_ROWS precedent); its record names row 37, legs To+Sm, the stroke trail surface, and the resolveGestureShape + stepStrokeTrail sites",
    !!P && bi > ti && bi < si &&
      P.ROW37_TOSM.row === 37 && P.ROW37_TOSM.legs === "To+Sm" &&
      /resolveGestureShape/.test(P.ROW37_TOSM.site) && /stepStrokeTrail/.test(P.ROW37_TOSM.site));

  // --- Sm: the trail's colour is the stroke's own GROK-1B class ---
  let sm1 = false, smNote = "";
  if (P) {
    const cls = W.scentSurfaceClass("rift");
    sm1 = P.ROW37_TRAIL_SURFACE === "rift" &&
      P.row37ScentClass() === "S-GLIMMER" && P.row37ScentClass() === cls &&
      P.row37TrailHex() === W.SCENT_CLASSES["S-GLIMMER"].hex && P.row37TrailHex() === 0xb8a0ff &&
      JSON.stringify(P.row37TrailRgb()) === JSON.stringify([184, 160, 255]) &&
      P.row37TrailStrokeStyle(1) === "rgba(184,160,255,1.000)" &&
      P.row37TrailStrokeStyle(0) === "rgba(184,160,255,0.000)" &&
      P.row37TrailStrokeStyle(0.5) === "rgba(184,160,255,0.500)" &&
      P.row37TrailStrokeStyle(2) === "rgba(184,160,255,1.000)" &&
      P.row37TrailStrokeStyle(-1) === "rgba(184,160,255,0.000)";
    smNote = `cls ${P.row37ScentClass()} hex ${P.row37TrailHex()}`;
  }
  pin("PIN-R37-1: the Sm frame's colour comes from GROK-1B's surface table: the stroke trail wears scentSurfaceClass('rift') = S-GLIMMER (anchor #b8a0ff, 'small bright magic' — the rift the stroke draws), the hex is SCENT_CLASSES['S-GLIMMER'].hex, its RGB is [184,160,255], and row37TrailStrokeStyle clamps the shipped fade law's alpha into the rgba() string (1 -> 1.000, 0 -> 0.000)", sm1, smNote);

  // --- To: the touch resolves through the shipped impact vocabulary ---
  let to1 = false, toNote = "";
  if (P && IMP) {
    const r = P.row37TouchResolve("triangle");
    to1 = !!r && r.row === "37" && r.material === "M8" && IMP.IMPACT_MATERIALS[r.material].name === "glimmer" &&
      r.action === "A7" && IMP.IMPACT_ACTIONS[r.action].name === "pickup" && r.force === 0.4 &&
      !!r.recipe &&
      ["triangle", "circle", "diamond"].every((s) => { const x = P.row37TouchResolve(s); return !!x && x.material === "M8" && x.shape === s; }) &&
      P.row37TouchResolve(null) === null && P.row37TouchResolve("") === null &&
      P.row37TouchResolve("square") === null && P.row37TouchResolve(42) === null &&
      P.ROW37_TOUCH.material === "M8" && P.ROW37_TOUCH.action === "A7" && P.ROW37_TOUCH.force === 0.4;
    toNote = r ? `mat ${r.material} act ${r.action} force ${r.force}` : "no resolve";
  }
  pin("PIN-R37-2: the To frame resolves through the shipped Q2 impact vocabulary: row37TouchResolve(shape) answers, for each classified shape (triangle/circle/diamond), material M8 'glimmer' (DERIVED: the stroke is drawn glimmer magic — no shipped resolver has a stroke subject, which is exactly M4_ROWS[37]'s recorded why), action A7 'pickup', force 0.4, with a real impactRecipe; an unclassified or garbage shape answers null (the whiff rule: unrecognised strokes stay silent)", to1, toNote);

  // --- Sm rendered: the trail draws in the class colour ---
  const trail = funcBody("stepStrokeTrail");
  pin("PIN-R37-3: the Sm leg is rendered, not data-only. stepStrokeTrail sets the stroke style from row37TrailStrokeStyle(a) at the shipped per-point fade alpha — and the fixed pale-blue literal is gone from the function and from game3.js entirely",
    trail.includes('ctx.strokeStyle = row37TrailStrokeStyle(a);') &&
      !trail.includes("174,230,255") && !g.includes("174,230,255") &&
      trail.includes("strokeTrailOpacity(ages[i])"));

  // --- To rendered: the resolve sounds the touch beside the So press ---
  const resolve = funcBody("resolveGestureShape");
  pin("PIN-R37-4: the To leg is rendered, not data-only. resolveGestureShape calls row37Touch(shape) on the line after its shipped M5b press (the row's So leg), so every classified stroke — mouse or touch-draw path, both of which reach only this function — sounds its own glimmer touch exactly once at its resolve; row37Touch records ROW37_SEAMS[37] and the frame in row37TouchLast and plays through sfx.impactSound counted in sfx.stats.r37TouchRows (the tvTouch idiom)",
    resolve.includes('sfx.uiSound("press");') &&
      resolve.includes("row37Touch(shape); // Row 37 To (EE 3963)") &&
      g.includes("function row37Touch(shape)") &&
      g.includes("ROW37_SEAMS[37] = (ROW37_SEAMS[37] || 0) + 1;") &&
      g.includes("row37TouchLast = a;") &&
      g.includes("sfx.impactSound(a.material, a.action, a.force, {})") &&
      g.includes("sfx.stats.r37TouchRows"));

  // --- GUARD: the row's shipped legs stand as shipped ---
  pin("PIN-R37-G (GUARD): row 37's shipped legs stand as shipped — M4_ROWS[37] still records seam:null with its recorded why (the pinned M4 design set is untouched, the TV_TOUCH_ROWS precedent), the classifier still returns circle/triangle/diamond by its corner walk and receives the stroke's duration, the fade law still runs 1 at capture to 0 at STROKE_FADE_MS = 1800, and resolveGestureShape still opens with the M5b press before any shape branch",
    g.includes('37: { fam: "M4-F6", feature: "classifyStroke seam fix", seam: null') &&
      g.includes("const STROKE_FADE_MS = 1800;") &&
      funcBody("strokeTrailOpacity").includes("1 - ageMs / STROKE_FADE_MS") &&
      funcBody("classifyStroke").includes('return "circle"') &&
      funcBody("classifyStroke").includes('return "triangle"') &&
      funcBody("classifyStroke").includes('return "diamond"') &&
      resolve.includes('sfx.uiSound("press"); // M5b (EE 2875, row 37, DERIVED)'));

  return { pins };
}
