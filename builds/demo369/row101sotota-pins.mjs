// ROW101-SOTOTA (EE 4764): PIN-R101-* — Graphics #1, realm palettes
// (row 101): the missing sound (So), touch->sound (To) and
// taste->shape (Ta) legs, keyed to the palette record where
// applyRealmPalette applies it.
// runRow101SoToTa(gameUrl) reads one tree's game3.js (+ its world.js
// beside it) and returns { pins: [{ id, ok, note }] }. test3.mjs runs
// it on this tree (every pin must pass) and on pristine demo368 (the
// base). On demo368 every leg pin (0-5) must FAIL by name and the
// GUARD must PASS.
import { readFileSync } from "node:fs";

export async function runRow101SoToTa(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  const g = readFileSync(gameUrl, "utf8");
  const W = await import(new URL("./world.js", gameUrl).href);
  const block = (a, b) => { const i = g.indexOf(a), j = g.indexOf(b, i); return i >= 0 && j > i ? g.slice(i, j) : null; };

  let H = null;
  try {
    const i = g.indexOf("const Q4_MUFFIN_STAGES");
    const j = g.indexOf("// Q4-END");
    if (i >= 0 && j > i) H = new Function(g.slice(i, j) + "; return { shapeRecipe, m6FamilyOf };")();
  } catch (err) { H = null; }

  let P = null;
  const pure = block("// ROW101SOTOTA-BEGIN", "// ROW101SOTOTA-END");
  if (pure && H) {
    try {
      P = new Function("shapeRecipe", "REALM_PALETTES", "lightFor", "WHISTLE_BASE_HZ", "scentSurfaceTint", "scentSurfaceClass", "SCENT_UI_ALPHA_MAX",
        pure + "\nreturn { ROW101_SOTOTA, ROW101_TOUCH, ROW101_STEP_MS, ROW101_HOLD_MS, ROW101_FADE_MS, row101LightMax, row101PaletteKey, row101PaletteFrame, row101Edge, playRow101Voice, playRow101Touch, row101MarkLevel };")(
        H.shapeRecipe, W.REALM_PALETTES, W.lightFor, W.WHISTLE_BASE_HZ, W.scentSurfaceTint, W.scentSurfaceClass, W.SCENT_UI_ALPHA_MAX);
    } catch (err) { P = null; }
  }
  const ids = ["nova", ...Object.keys(W.REALM_PALETTES)];
  const frame = (id, ee, lights = false) => P.row101PaletteFrame(id, id === "workshop" ? W.workshopPalette(lights) : W.paletteFor(id),
    id === "workshop" ? { sunI: W.workshopPalette(lights).sunI } : W.phasedAppliedLight(id, ee), lights);

  const bi = g.indexOf("// ROW101SOTOTA-BEGIN");
  pin("PIN-R101-0: game3.js carries the ROW101SOTOTA pure block in the carrier region (after ROW103SOTO-END, before ROW104TOTA-BEGIN); its record names row 101, legs So+To+Ta, and applyRealmPalette as the site",
    !!P && bi > g.indexOf("// ROW103SOTO-END") && bi < g.indexOf("// ROW104TOTA-BEGIN") &&
      P.ROW101_SOTOTA.row === 101 && P.ROW101_SOTOTA.legs === "So+To+Ta" && /applyRealmPalette/.test(P.ROW101_SOTOTA.site));

  let ta = false, taNote = "";
  if (P && H) {
    const max = Math.max(...ids.map((id) => W.lightFor(id).sunI));
    const all = ids.every((id) => [0, 1, 2, 3].every((ee) => {
      const f = frame(id, ee), sunI = W.phasedAppliedLight(id, ee).sunI;
      return f && f.twelfths === Math.max(1, Math.min(12, Math.round(sunI / max * 12))) && f.family === "ANGULAR" && f.verb === "FILL" &&
        f.segments === 12 && f.filledSegments === f.twelfths && Math.abs(f.fill - f.twelfths / 12) < 1e-12;
    }));
    const top = ids.reduce((a, b) => (W.lightFor(a).sunI >= W.lightFor(b).sunI ? a : b));
    const dayTop = frame(top, 1), dawnTop = frame(top, 0), nightTop = frame(top, 3), ws = frame("workshop", 0, true);
    ta = all && P.row101LightMax() === max && dayTop.twelfths === 12 && dawnTop.twelfths < dayTop.twelfths && nightTop.twelfths < dayTop.twelfths &&
      ws && ws.key === "workshop|on" && H.m6FamilyOf("credit") === "ANGULAR" && P.row101PaletteFrame("nova", null, {}) === null && P.row101PaletteFrame("nova", W.paletteFor("nova"), { sunI: NaN }) === null;
    taNote = `max ${max.toFixed(3)} (${top}); ${top} day/dawn/night ${dayTop.twelfths}/${dawnTop.twelfths}/${nightTop.twelfths}; nova day ${frame("nova", 1).twelfths}; workshop ${ws && ws.twelfths}`;
  }
  pin("PIN-R101-1: the Ta frame is the palette's own measure: the applied light's strength (phasedAppliedLight sunI: day, dawn/dusk, the moon at night) over the brightest realm's day light (row101LightMax from lightFor over every palette), in twelfths (at least 1), through shapeRecipe('credit') -> ANGULAR, verb FILL, 12 segments — on every real palette and all four phases", ta, taNote);

  let so = false, soNote = "";
  if (P) {
    const tones = [];
    const kit = { ctx: {}, muted: false, stats: {}, tone: (hz, o) => tones.push([hz, o]) };
    const fa = frame("ashfall", 1), fn = frame("nova", 1), fo = frame("orchid", 1);
    P.playRow101Voice(kit, fa); P.playRow101Voice(kit, fn);
    const base = W.WHISTLE_BASE_HZ / 4;
    so = fa.hueTwelfth === Math.round(W.paletteFor("ashfall").hue / 30) % 12 && fn.hueTwelfth === 0 && fo.hueTwelfth === 4 &&
      tones.length === 4 && Math.abs(tones[0][0] - base * Math.pow(2, fa.hueTwelfth / 12)) < 1e-9 && Math.abs(tones[1][0] - tones[0][0] * 1.5) < 1e-9 &&
      tones[1][1].delay > 0 && Math.abs(tones[2][0] - base) < 1e-9 && tones[0][1].type === "sine" &&
      tones[0][1].peak > tones[2][1].peak === (fa.share > fn.share) && kit.stats.paletteVoices101 === 2 && P.playRow101Voice(null, fa) === null &&
      P.row101Edge(null, fa) === null && P.row101Edge("ashfall", frame("ashfall", 3)) === null && P.row101Edge("nova", fa) === "palette" &&
      P.row101Edge("workshop|off", frame("workshop", 0, true)) === "palette" && P.row101Edge("workshop|on", frame("workshop", 2, true)) === null &&
      !/footfall|playBeat|m5Seam|row103SkyStep|windBed/.test(pure.replace(/\/\/.*$/gm, ""));
    soNote = `ashfall ${fa.hz.toFixed(1)}Hz (tw ${fa.hueTwelfth}), nova ${fn.hz.toFixed(1)}Hz, orchid tw ${fo.hueTwelfth}`;
  }
  pin("PIN-R101-2: the So leg is the palette's own dyad: root at the accent hue read as a pitch class (hue / 30 -> twelfths over WHISTLE_BASE_HZ / 4; grey at the root), a fifth over it, level by the light's share, counted in sfx.stats.paletteVoices101; it fires only on a NEW palette key (a realm entered, the Workshop lights flipped) — the first application only records, and an EE rollover (same key, new phase) stays silent (Row 103's So, not re-labelled)", so, soNote);

  let to = false, toNote = "";
  if (P) {
    const hits = [];
    const kit = { ctx: {}, muted: false, stats: {}, impactSound: (...a) => { hits.push(a); return { ok: 1 }; } };
    const fa = frame("ashfall", 1), fn = frame("nova", 3);
    P.playRow101Touch(kit, fa, "M3"); P.playRow101Touch(kit, fn, "M6");
    to = hits.length === 2 && hits.every((h) => h[1] === "A5") && hits[0][0] === "M3" && hits[1][0] === "M6" &&
      Math.abs(hits[0][2] - (0.25 + 0.35 * fa.share)) < 1e-9 && Math.abs(hits[1][2] - (0.25 + 0.35 * fn.share)) < 1e-9 &&
      kit.stats.r101PaletteTouches === 2 && P.playRow101Touch(kit, fa, null) === null && P.ROW101_TOUCH.row === 101 && P.ROW101_TOUCH.action === "A5" &&
      g.includes('101: { fam: "M4-F2", feature: "Graphics #1 realm palettes", seam: null');
    toNote = `forces ${hits.map((h) => h[2].toFixed(3)).join(",")}`;
  }
  pin("PIN-R101-3: the To leg is the row's own record ROW101_TOUCH: A5 (landing) on the landing surface's material, force 0.25 + 0.35 x share, counted in sfx.stats.r101PaletteTouches; M4_ROWS[101] stays seam:null byte-identical", to, toNote);

  let mk = false, mkNote = "";
  if (P) {
    const L = P.row101MarkLevel, T = P.ROW101_STEP_MS, Hd = P.ROW101_HOLD_MS, F = P.ROW101_FADE_MS;
    const fa = frame("ashfall", 1);
    mk = L(0, 9).lit === 1 && L(T, 9).lit === 2 && L(8 * T, 9).lit === 9 && L(20 * T, 9).lit === 9 && L(Hd, 9).k === 1 &&
      Math.abs(L(Hd + F / 2, 9).k - 0.5) < 1e-9 && L(Hd + F, 9) === null && L(-1, 9) === null && T === 120 && Hd === 2400 && F === 600 &&
      fa.hex === W.scentSurfaceTint(W.paletteFor("ashfall").accent, W.scentSurfaceClass("rift")) && fa.alpha === W.SCENT_UI_ALPHA_MAX &&
      !/0x[0-9a-f]{6}|#[0-9a-f]{6}/i.test(pure);
    mkNote = `stage 0..9: ${[0, 1, 2, 3, 4, 5, 6, 7, 8].map((k) => L(k * T, 9).lit).join(",")}`;
  }
  pin("PIN-R101-4: the mark is staged on the palette: row101MarkLevel lights one segment per ROW101_STEP_MS (120 ms) up to the measure, holds to ROW101_HOLD_MS (2400 ms), fades linearly over ROW101_FADE_MS (600 ms), then hides; it wears the rift ring's own colour formula scentSurfaceTint(accent, scentSurfaceClass('rift')) at the SCENT_UI_ALPHA_MAX cap; no hex literal", mk, mkNote);

  const rt = block("// ROW101-RUNTIME-BEGIN", "// ROW101-RUNTIME-END");
  const ap = block("function applyRealmPalette(realmId) {", "\n}\n");
  const ph = block("const wasGround = state.onGround;", "state.fallFromY = null;");
  const an = block("function animate() {", "humTick(now);");
  pin("PIN-R101-5: the legs are wired at the palette's own surface: applyRealmPalette ends by calling row101PaletteApplied(realmId) (viewPalette + viewLight + the Workshop lights register; an edge plays the dyad, arms the landing and shows the mark); the fox's landing (!wasGround inside landedY) calls row101Landed, which plays ROW101_TOUCH once on landingSurfaceMaterial(); animate() steps row101StepMark(now) drawing the 12-segment hex mark at the fox's feet; readable in play (paletteShape101 hook)",
    !!rt && !!ap && !!ph && !!an && ap.includes("row101PaletteApplied(realmId)") &&
      rt.includes("row101PaletteFrame(realmId, viewPalette(realmId), viewLight(realmId), state.workshopLights)") && rt.includes("row101Edge(row101Key, f)") &&
      rt.includes("row101Armed = true;") && rt.includes("row101Armed = false;") && rt.includes("playRow101Touch(typeof sfx !== \"undefined\" ? sfx : null, row101PaletteLast, landingSurfaceMaterial())") &&
      ph.includes("if (!wasGround && typeof row101Landed === \"function\") row101Landed(performance.now());") &&
      an.includes("row101StepMark(now)") && rt.includes("row101MarkLevel(now - row101ShowAt, f.twelfths)") && rt.includes("segs[i].material.color.setHex(f.hex)") &&
      rt.includes("row101Mark.visible = false") && g.includes("paletteShape101: () => row101PaletteLast || null"));

  const vl = block("function viewLight(realmId) {", "\n}\n");
  pin("PIN-R101-G (GUARD): row 101's standing legs stand as shipped — paletteFor / scentTintFor (= the palette accent) / phasedAppliedLight are exported and pure, viewLight returns phasedAppliedLight(realmId, phaseEE), stepPhase re-applies the palette and still sounds Row 103's sky step, the bore lamp carries scentTintFor, and M4_ROWS[101] stays seam:null",
    typeof W.paletteFor === "function" && W.scentTintFor("ashfall") === W.paletteFor("ashfall").accent &&
      JSON.stringify(W.phasedAppliedLight("ashfall", 5)) === JSON.stringify(W.phasedAppliedLight("ashfall", 5)) &&
      !!vl && vl.includes("return phasedAppliedLight(realmId, phaseEE);") &&
      /function stepPhase\(now\) \{[^}]*applyRealmPalette\(state\.realm\);[^}]*row103SkyStep\(/.test(g) &&
      g.includes("new THREE.PointLight(scentTintFor(T.other.realmId), 6, 18, 1.2)") &&
      g.includes('101: { fam: "M4-F2", feature: "Graphics #1 realm palettes", seam: null'));

  return { pins };
}
