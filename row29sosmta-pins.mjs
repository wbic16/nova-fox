// ROW29-SOSMTA (EE 4731): PIN-R29-* — F-GAME-62 Joy stays in
// view (row 29): the missing sound (So), smell->color (Sm) and
// taste->shape (Ta) legs at the rescue pull (rescueArrive), the
// act Will's EE 3054 ruling names as this row's stay.
// runRow29SoSmTa(gameUrl) reads one tree's game3.js (+ its
// world.js beside it) and returns { pins: [{ id, ok, note }] }.
// test3.mjs runs it on this tree (every pin must pass) and on
// pristine demo368 (the base). On demo368 every leg pin (0-4)
// must FAIL by name and the GUARD must PASS.
import { readFileSync } from "node:fs";

export async function runRow29SoSmTa(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  const g = readFileSync(gameUrl, "utf8");
  const W = await import(new URL("./world.js", gameUrl).href);
  const block = (a, b) => { const i = g.indexOf(a), j = g.indexOf(b); return i >= 0 && j > i ? g.slice(i, j) : null; };

  // The shipped M6 resolver, extracted verbatim from this tree's Q4 block.
  let H = null;
  try {
    const i = g.indexOf("const Q4_MUFFIN_STAGES");
    const j = g.indexOf("// Q4-END");
    if (i >= 0 && j > i) H = new Function(g.slice(i, j) + "; return { shapeRecipe, m6FamilyOf };")();
  } catch (err) { H = null; }

  let P = null;
  const pure = block("// ROW29SOSMTA-BEGIN", "// ROW29SOSMTA-END");
  if (pure && H) {
    try {
      P = new Function("shapeRecipe", "scentSurfaceClass", "SCENT_CLASSES", "SCENT_UI_ALPHA_MAX", "humNoteHz",
        pure + "\nreturn { ROW29_SOSMTA, ROW29_RESCUE_MS, ROW29_RESCUE_STEPS, row29RescueScentClass, row29RescueHex, row29RescuePhrase, playRow29Voice, row29RescueFrame };")(
        H.shapeRecipe, W.scentSurfaceClass, W.SCENT_CLASSES, W.SCENT_UI_ALPHA_MAX, W.humNoteHz);
    } catch (err) { P = null; }
  }

  const bi = g.indexOf("// ROW29SOSMTA-BEGIN");
  pin("PIN-R29-0: game3.js carries the ROW29SOSMTA pure block in the carrier region (after ROW103SOTO-END, before ROW104TOTA-BEGIN); its record names row 29, legs So+Sm+Ta, and the rescue pull at rescueArrive as the site",
    !!P && bi > g.indexOf("// ROW103SOTO-END") && bi < g.indexOf("// ROW104TOTA-BEGIN") &&
      P.ROW29_SOSMTA.row === 29 && P.ROW29_SOSMTA.legs === "So+Sm+Ta" && /rescueArrive/.test(P.ROW29_SOSMTA.site));

  let sm = false, smNote = "";
  if (P) {
    const cls = P.row29RescueScentClass();
    sm = cls === "S-GLIMMER" && cls === W.scentSurfaceClass("rift") && !W.SCENT_CLASSES[cls].state &&
      P.row29RescueHex() === W.SCENT_CLASSES["S-GLIMMER"].hex && P.row29RescueHex() === 0xb8a0ff &&
      !/0xb8a0ff|#b8a0ff/i.test(pure);
    smNote = `class ${cls} hex ${P.row29RescueHex()}`;
  }
  pin("PIN-R29-1: the Sm class resolves through the GROK-1B table, never by hand: row29RescueScentClass() = scentSurfaceClass('rift') = S-GLIMMER (small bright magic — Joy is the aperture wisp and her pull is the rift she plants), not state-marked; the hex is SCENT_CLASSES['S-GLIMMER'].hex and no hex literal stands in the block", sm, smNote);

  let ta = false, taNote = "";
  if (P && H) {
    const rec = H.shapeRecipe("joy", {});
    const T = P.ROW29_RESCUE_MS;
    const f0 = P.row29RescueFrame(1000, 1000), fm = P.row29RescueFrame(1000, 1000 + T / 2),
      fe = P.row29RescueFrame(1000, 1000 + T - 1);
    ta = !!rec && rec.family === "ROUND" && H.m6FamilyOf("joy") === "ROUND" &&
      !!f0 && !!fm && !!fe &&
      f0.classId === "joy" && f0.family === "ROUND" && f0.primitive === "octahedron-torus" && f0.verb === "FILL" &&
      f0.twelfths === 1 && fm.twelfths === 7 && fe.twelfths === 12 && fe.fill === 1 &&
      Math.abs(fe.sweep - 2 * Math.PI) < 1e-9 && Math.abs(f0.sweep - Math.PI / 6) < 1e-9 &&
      f0.scentClass === "S-GLIMMER" && f0.hex === 0xb8a0ff && f0.tint === W.SCENT_UI_ALPHA_MAX &&
      P.row29RescueFrame(1000, 1000 + T) === null && P.row29RescueFrame(1000, 999) === null &&
      P.row29RescueFrame(null, 1000) === null && P.row29RescueFrame(1000, NaN) === null &&
      P.row29RescueFrame("1000", 1500) === null;
    taNote = f0 ? `tw ${f0.twelfths}/${fm && fm.twelfths}/${fe && fe.twelfths} family ${f0.family} verb ${f0.verb}` : "no frame";
  }
  pin("PIN-R29-2: the Ta frame is Joy's own Q4 class through the M6 resolver: shapeRecipe('joy') -> family ROUND, primitive octahedron-torus, verb FILL (one of GROK-1C's five), twelfths keyed to the rescue window's own progress (1 at the pull, 7 at mid-window, 12 at its end; sweep = 2 pi x twelfths/12); the frame carries the S-GLIMMER class at the SCENT_UI_ALPHA_MAX cap; outside the window or on garbage input it resolves null", ta, taNote);

  let so = false, soNote = "";
  if (P) {
    const calls = [], sched = [];
    const kit = { ctx: {}, muted: false, stats: {}, humTone: (hz, o) => calls.push([hz, o]) };
    const ph = P.playRow29Voice(kit, (fn, ms) => sched.push([fn, ms]));
    const nowCalls = calls.length;
    for (const [fn] of sched) fn();
    const muted = { ctx: {}, muted: true, stats: {}, humTone: () => {} };
    P.playRow29Voice(muted, null);
    so = !!ph && ph.length === 3 && nowCalls === 1 && calls.length === 3 && sched.length === 2 &&
      sched[0][1] > 0 && sched[1][1] > sched[0][1] &&
      calls[0][0] === W.humNoteHz(0) && calls[1][0] === W.humNoteHz(2) && calls[2][0] === W.humNoteHz(4) &&
      calls[0][0] < calls[1][0] && calls[1][0] < calls[2][0] &&
      kit.stats.joyRescue29 === 1 && !muted.stats.joyRescue29 &&
      P.playRow29Voice(null, null) === null && P.playRow29Voice({}, null) === null;
    soNote = `hz ${calls.map((c) => c[0].toFixed(1)).join(",")} count ${kit.stats.joyRescue29}`;
  }
  pin("PIN-R29-3: the So leg is Joy's own voice: playRow29Voice(kit) strikes her rescue phrase through the shipped kit.humTone (F-GAME-87, her hum voice) on her own hum scale — humNoteHz(0), (2), (4), rising, the first at the pull and the rest scheduled after it — and counts sfx.stats.joyRescue29 once per rescue (not when muted); a missing kit sounds nothing", so, soNote);

  const ra = block("function rescueArrive(deathRealm) {", "let lastIncomingHit = null;");
  const sj = block("function stepJoy(now, dt) {", "// ROW29-RUNTIME-BEGIN");
  const rt = block("// ROW29-RUNTIME-BEGIN", "// ROW29-RUNTIME-END");
  pin("PIN-R29-4: the legs are wired at the row's own act and drawn on Joy's own surface: rescueArrive calls row29JoyRescue (after its m4Touch(29)); stepJoy calls row29StepJoy(u, now); the runtime lerps her ring toward the class hex by the frame's tint and draws the FILL arc as a TorusGeometry of the frame's sweep added to her ring (riding its tilt and spin), hidden outside the window; the frame is readable in play (joyRescue29 hook)",
    !!ra && !!sj && !!rt &&
      ra.indexOf("row29JoyRescue(performance.now())") > ra.indexOf("m4Touch(29, {})") && ra.indexOf("m4Touch(29, {})") >= 0 &&
      sj.includes("row29StepJoy(u, now)") &&
      rt.includes("u.ring.material.color.lerp(") && rt.includes("new THREE.TorusGeometry(0.42, 0.05, 6, 28, f.sweep)") &&
      rt.includes("u.ring.add(u.row29Arc)") && rt.includes("u.row29Arc.visible = false") &&
      rt.includes("playRow29Voice(kit") &&
      g.includes("joyRescue29: () => row29RescueShapeLast || null"));

  pin("PIN-R29-G (GUARD): row 29's shipped legs stand as shipped — rescueArrive still sounds m4Touch(29) (To) and still plants its return rift silently (F-GAME-56: the place is never named), M4_ROWS[29] keeps its rescueArrive seam, CAND-LEGS-1 row 29 So stays site:null (the station record, unedited), buildJoy still builds the octahedron core + torus ring, stepJoy still follows joyAnchor and spins the ring (Si/Ti), and shapeRecipe('joy') is still the codified octahedron-torus",
    g.includes('29: { fam: "M4-F6", feature: "F-GAME-62 Joy stays in view", action: "A7", mat: "kind:fox", force: 0.5, seam: "rescueArrive') &&
      g.includes('29:  { leg: "So", feature: "F-GAME-62 Joy stays in view", site: null') &&
      g.includes('openRift({ type: "realm", realmId: deathRealm }, { silent: true });') &&
      g.includes("m4Touch(29, {}); // M4 (EE 2869): row 29") &&
      g.includes("new THREE.TorusGeometry(0.34, 0.045, 8, 28)") &&
      g.includes("let anchor = joyAnchor(state.pos, state.yaw);") &&
      g.includes("u.ring.rotation.z += dt * 1.4;") &&
      g.includes('case "joy": // codified: octahedron core + torus ring'));

  return { pins };
}
