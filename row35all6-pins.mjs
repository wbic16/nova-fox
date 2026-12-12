// ROW35ALL6 (EE 4193): PIN-R35-* — crossHomeToNova timeout
// follow-up (row 35): ALL SIX legs (Si, So, To, Sm, Ta, Ti),
// pre-registered, on the M2 §2.4 carrier crossingRetryAt.
// runRow35All6(gameUrl) reads one tree's game3.js (+ its
// world.js beside it) and returns { pins: [...] }.
// test3.mjs runs it on this tree (every pin must pass) and
// on pristine demo368 (the baseline the row pins compare to).
// On demo368 every leg pin (0-7) must FAIL by name and the
// GUARD must PASS.
import { readFileSync } from "node:fs";

export async function runRow35All6(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  const g = readFileSync(gameUrl, "utf8");
  const W = await import(new URL("./world.js", gameUrl).href);
  const block = (a, b) => { const i = g.indexOf(a), j = g.indexOf(b); return i >= 0 && j > i ? g.slice(i, j) : null; };
  const slice = (a, b) => { const i = g.indexOf(a); if (i < 0) return ""; const j = g.indexOf(b, i + a.length); return j < 0 ? "" : g.slice(i, j); };

  let H = null;
  try {
    const i = g.indexOf("const Q4_MUFFIN_STAGES");
    const j = g.indexOf("// Q4-END");
    if (i >= 0 && j > i) H = new Function(g.slice(i, j) + "; return { shapeRecipe };")();
  } catch (err) { H = null; }

  // The M4 table + resolver, the PIN-M4 idiom (Q2-IMPACT block).
  let V = null;
  try {
    const q0 = g.indexOf("// Q2-IMPACT-BEGIN"), q1 = g.indexOf("// Q2-IMPACT-END");
    const ns = (g.match(/const NOTE_SCALE = \[[^\]]+\];/) || [""])[0];
    if (q0 >= 0 && q1 > q0) V = new Function("WHISTLE_SEMITONES", "whistleNoteHz", ns + "\n" + g.slice(q0, q1) +
      "; return { M4_ROWS, m4Resolve, impactRecipe, materialForBlockName };")([0, 2, 4, 5, 7, 9, 11, 12], (i) => 440 * Math.pow(2, i / 12));
  } catch (err) { V = null; }

  const PURE_NAMES = "ROW35_ALL6, ROW35_HOME, ROW35_COOLDOWN_MS, ROW35_RETRY_MS, ROW35_SO, row35IsHomeCrossing, row35StallTwelfths, row35TwelfthsAt, row35CrossingRetryAt, row35RetryDue, row35ScentClass, row35Hex, row35ShapeFrame, row35RetryRecord, row35TimeFrame";
  let P = null;
  const pure = block("// ROW35ALL6-BEGIN", "// ROW35ALL6-END");
  if (pure && H) {
    try {
      P = new Function("shapeRecipe", "scentClassForBlock", "SCENT_CLASSES",
        pure + `\nreturn { ${PURE_NAMES} };`)(H.shapeRecipe, W.scentClassForBlock, W.SCENT_CLASSES);
    } catch (err) { P = null; }
  }

  // The runtime block, run against stubs: the stall seam, the
  // frame-loop step, the retry fire and the lapse.
  const runtime = block("// ROW35-RUNTIME-BEGIN", "// ROW35-RUNTIME-END");
  const mkRuntime = () => {
    if (!runtime || !pure || !H || !V) return null;
    const clock = { t: 100000 };
    const calls = { touch: [], sound: [] };
    const state = { realm: "ashfall", transit: null,
      rift: { x: 10.5, z: 10.5, end: "a", armed: false, mesh: null, geo: { radius: 1.7 } },
      riftLink: { id: 7, a: { realmId: "ashfall" }, b: { realmId: "nova" } } };
    const sfx = { ctx: {}, muted: false, stats: {}, impactSound(m, a, f) { calls.sound.push({ m, a, f }); return { m, a, f }; } };
    const BLOCK = { AIR: 0, STONE: 3, GRASS: 1 };
    const sub = { groundHeightAt: () => 20 };
    try {
      const R = new Function("shapeRecipe", "scentClassForBlock", "SCENT_CLASSES", "state", "sub", "BLOCK", "baseBlockAt",
        "materialForBlockName", "m4Touch", "sfx", "TUNNEL_LEN", "epochEE", "Date", "document", "THREE", "$", "scentUiAccent",
        pure + "\n" + runtime + `\nreturn { ${PURE_NAMES}, row35CrossingStall, row35StepRetry, playRow35Voice, row35RingBlockName, get crossingRetryAt() { return crossingRetryAt; }, get record() { return row35Record; }, get shape() { return row35ShapeLast; }, get time() { return row35TimeLast; } };`)(
        H.shapeRecipe, W.scentClassForBlock, W.SCENT_CLASSES, state, sub, BLOCK, () => 3,
        V.materialForBlockName, (row, ctx) => { calls.touch.push({ row, ctx, res: V.m4Resolve(row, ctx) }); return true; }, sfx, 15,
        (ms) => 4000 + Math.floor(ms / 420000), { now: () => clock.t }, undefined, undefined, undefined, undefined);
      return { R, clock, calls, state, sfx };
    } catch (err) { return null; }
  };

  const bi = g.indexOf("// ROW35ALL6-BEGIN");
  pin("PIN-R35-0: game3.js carries the ROW35ALL6 block in the carrier region (after ROW10SMTATI-END, before stepGrains — outside the Q4/Q5 blocks); its record names row 35, all six legs Si+So+To+Sm+Ta+Ti, the M2 §2.4 carrier crossingRetryAt and the transitStep site",
    !!P && bi > g.indexOf("// ROW10SMTATI-END") && bi < g.indexOf("function stepGrains(now)") &&
      P.ROW35_ALL6.row === 35 && P.ROW35_ALL6.legs === "Si+So+To+Sm+Ta+Ti" &&
      /crossingRetryAt/.test(P.ROW35_ALL6.site) && /transitStep/.test(P.ROW35_ALL6.site) && P.ROW35_HOME === "nova");

  // Si
  let si = false, siNote = "";
  const step = slice("function row35StepRetry(now)", "// ROW35-RUNTIME-END");
  const render = slice("function row35RenderRetry(frame, time)", "function row35CrossingStall(");
  const arc = slice("function row35RenderArc(frame)", "function row35RenderRetry(");
  si = !!runtime && render.includes("ba2-35-glyph") && render.includes("ba2-35-time") && render.includes("ba2-35-phase") &&
    render.includes("dataset.row35scent") && render.includes("scentUiAccent(frame.scentClass)") && render.includes("row35RenderArc(frame)") &&
    arc.includes("new THREE.TorusGeometry(") && arc.includes("frame.fill * Math.PI * 2") && arc.includes("color: frame.hex") && arc.includes("r.mesh.add(arc)") &&
    step.includes("row35RenderRetry(frame, time)") &&
    g.includes("  row35StepRetry(now); // ROW35") && g.slice(g.indexOf("function animate()"), g.indexOf("function animate()") + 3000).includes("row35StepRetry(now);") &&
    g.includes("crossRetryShape35: () => row35ShapeLast || null") && g.includes("crossRetryTime35: () => row35TimeLast || null") &&
    g.includes("crossingRetryAt35: () => crossingRetryAt");
  siNote = si ? "glyph+time line+ring arc, stepped in animate" : "draw surface missing";
  pin("PIN-R35-1 (Si): the retry state is DRAWN on the row's own surfaces every frame it stands, never data-only — row35RenderRetry draws the ba2-35 glyph (FILL height, the ground class's accent through scentUiAccent, dataset.row35scent) and the ba2-35-time line with its phase bar into #topleft, and row35RenderArc draws the kept walk progress as an arc (TorusGeometry, fill·2π, the class hex) on the home ring's own mesh; row35StepRetry rides animate() and re-renders; the crossRetryShape35 / crossRetryTime35 / crossingRetryAt35 play hooks expose it", si, siNote);

  // So + To + Ti (behaviour, via the runtime run)
  const S = mkRuntime();
  let beh = null, behNote = "no runtime";
  if (S) {
    try {
      const { R, clock, calls, state, sfx } = S;
      const T = { other: state.riftLink.b, link: state.riftLink };
      const f0 = R.row35CrossingStall(T, 6, 4.5);           // stall at 100000, best progress 6/12 of the 12-block span
      const armedAt = R.crossingRetryAt;
      const silentAtStall = calls.touch.length === 0 && calls.sound.length === 0;
      clock.t = 101000; R.row35StepRetry(0);
      const early = { armed: state.rift.armed, tw: R.shape && R.shape.twelfths, pending: R.time && R.time.pending, nextMs: R.time && R.time.nextMs, touches: calls.touch.length };
      clock.t = 101300; R.row35StepRetry(0);
      const fired = { armed: state.rift.armed, retryAt: R.crossingRetryAt, retries: R.record && R.record.retries, touch: calls.touch[0], sound: calls.sound[0], stat: sfx.stats.crossRetries35 };
      clock.t = 103100; R.row35StepRetry(0);
      const drained = { tw: R.shape && R.shape.twelfths, sounds: calls.sound.length, touches: calls.touch.length, age: R.time && R.time.ageS };
      // a walk to elsewhere is not a home crossing: nothing arms
      const before = R.record.stalls;
      const nonHome = R.row35CrossingStall({ other: { realmId: "trust" }, link: state.riftLink }, 9, null);
      const nonHomeOk = nonHome === null && R.record.stalls === before && R.crossingRetryAt === null;
      // a second home stall renews; the ring folds before the retry: it lapses, silent
      clock.t = 110000; state.rift.armed = false; R.row35CrossingStall(T, 12, null);
      const renewed = { stalls: R.record.stalls, openedAt: R.record.openedAt, retryAt: R.crossingRetryAt, tw: R.shape && R.shape.twelfths };
      const rift = state.rift; state.rift = null;
      clock.t = 111400; R.row35StepRetry(0);
      const lapsed = { lapses: R.record.lapses, retries: R.record.retries, sounds: calls.sound.length, touches: calls.touch.length, retryAt: R.crossingRetryAt };
      state.rift = rift;
      beh = { f0, armedAt, silentAtStall, early, fired, drained, nonHomeOk, renewed, lapsed };
      behNote = JSON.stringify({ armedAt, early, fired: { ...fired, touch: fired.touch && { row: fired.touch.row, ctx: fired.touch.ctx } }, drained, renewed, lapsed });
    } catch (err) { beh = null; behNote = String(err); }
  }

  const so = !!beh && !!P && beh.fired.sound && beh.fired.sound.m === "M8" && beh.fired.sound.a === "A10" && beh.fired.sound.f === 0.35 &&
    beh.fired.stat === 1 && beh.silentAtStall && beh.drained.sounds === 1 && beh.lapsed.sounds === 1 &&
    P.ROW35_SO.action === "A10" && !!V && V.materialForBlockName("CRYSTAL") === "M8" &&
    step.includes("playRow35Voice(sfx)") && !slice("function row35CrossingStall(", "function row35StepRetry(").includes("playRow35Voice");
  pin("PIN-R35-2 (So): the retry has a voice of its own — playRow35Voice plays the held A10 envelope on the rift's own material (materialForBlockName('CRYSTAL') = M8 glimmer) at force 0.35, counted in sfx.stats.crossRetries35, ONCE at the retry's fire in row35StepRetry; the stall itself stays silent (TRAVEL-VOCAB's walk-back silence) and a lapsed retry sounds nothing", so, behNote);

  const to = !!beh && !!V && (() => {
    const rec = V.M4_ROWS["35"];
    const res = V.m4Resolve(35, { block: "STONE" });
    const t = beh.fired.touch;
    return !!rec && typeof rec.seam === "string" && rec.seam.length > 10 && /crossingRetryAt/.test(rec.seam) && rec.action === "A4" && rec.mat === "block" && rec.force === 0.4 &&
      !!res && res.material === "M3" && res.action === "A4" && V.m4Resolve(35, { block: "GRASS" }).material === V.materialForBlockName("GRASS") &&
      !!t && t.row === 35 && t.ctx && t.ctx.block === "STONE" && !!t.res && t.res.material === "M3" &&
      beh.early.touches === 0 && beh.drained.touches === 1 && beh.lapsed.touches === 1 &&
      /m4Touch\(35[,)]/.test(step);
  })();
  pin("PIN-R35-3 (To): M4_ROWS[35] is wired to a real seam, not just filled — A4 placement, mat 'block', force 0.4, seam naming row35StepRetry / crossingRetryAt; m4Touch(35, {block}) fires in row35StepRetry at the retry's fire with the ground block the home ring stands on (STONE resolves M3 through materialForBlockName), once per fire, never before the retry is due and never on a lapse", to, behNote);

  let sm = false, smNote = "";
  if (P) {
    const f = P.row35ShapeFrame({ block: "STONE", twelfths: 6 });
    sm = P.row35ScentClass("STONE") === "S-STONE" && P.row35ScentClass("STONE") === W.scentClassForBlock("STONE") &&
      P.row35Hex("STONE") === W.SCENT_CLASSES["S-STONE"].hex && P.row35ScentClass("GRASS") === "S-GROWTH" &&
      P.row35ScentClass("WATER") === "S-WATER" && P.row35ScentClass("NOPE") === null && P.row35ScentClass(null) === null &&
      !!f && f.scentClass === "S-STONE" && f.hex === W.SCENT_CLASSES["S-STONE"].hex &&
      !!beh && beh.f0 && beh.f0.scentClass === "S-STONE" &&
      !W.SCENT_CLASSES[P.row35ScentClass("STONE")].state && Object.keys(W.SCENT_CLASSES).filter((k) => W.SCENT_CLASSES[k].state).every((k) => P.row35ShapeFrame({ block: "STONE", twelfths: 1 }).scentClass !== k);
    smNote = `STONE ${P.row35ScentClass("STONE")} ${P.row35Hex("STONE")}`;
  }
  pin("PIN-R35-4 (Sm): the retry wears the GROK-1B class of the ground the home ring stands on — read at the stall by row35RingBlockName (the ring's own column), resolved through scentClassForBlock (STONE = S-STONE, GRASS = S-GROWTH, WATER = S-WATER), hex from SCENT_CLASSES itself; state-marked classes refused (S-DANGER never a resting class), an unknown block resolves null — the same block the To leg's material is read from (touch and smell agree)", sm, smNote);

  let ta = false, taNote = "";
  if (P && H) {
    const a = P.row35ShapeFrame({ block: "STONE", twelfths: 6 });
    const z = P.row35ShapeFrame({ block: "STONE", twelfths: 0 });
    const rec = H.shapeRecipe("credit", { twelfths: 6 });
    ta = !!a && !!z && !!rec && a.verb === "FILL" && a.family === "ANGULAR" && a.family === rec.family &&
      a.primitive === "shield-hex" && a.primitive === rec.primitive && Math.abs(a.fill - 0.5) < 1e-12 &&
      a.filledSegments === 6 && a.segments === 12 && z.fill === 0 &&
      P.row35ShapeFrame({ block: "STONE", twelfths: 20 }).twelfths === 12 &&
      P.row35ShapeFrame(null) === null && P.row35ShapeFrame({ block: "STONE" }) === null && P.row35ShapeFrame({ block: "NOPE", twelfths: 3 }) === null &&
      P.row35StallTwelfths(6, 4.5, 12) === 6 && P.row35StallTwelfths(-3, 9, 12) === 9 && P.row35StallTwelfths(-3, null, 12) === 0 && P.row35StallTwelfths(30, null, 12) === 12 &&
      P.row35StallTwelfths(null, null, 12) === null &&
      !!beh && beh.early.tw === 4 && beh.drained.tw === 0 && beh.renewed.tw === 12;
    taNote = beh ? `stall 6 -> ${beh.early.tw} @+1000ms -> ${beh.drained.tw} @+3100ms; renew ${beh.renewed.tw}` : "no runtime";
  }
  pin("PIN-R35-5 (Ta): the retry's shape is the kept walk progress through the M6 resolver itself — row35ShapeFrame keys shapeRecipe('credit', {twelfths}): family ANGULAR, primitive shield-hex, verb FILL (one of GROK-1C's five; no sixth verb), the twelfths = the walk's best progress over the bore's crossing span (bore frame or approach frame, whichever went further), draining one twelfth per ROW35_RETRY_MS tick (6 -> 4 at +1000 ms -> 0) and refilling at the next stall; invalid input resolves null", ta, taNote);

  let ti = false, tiNote = "";
  if (P) {
    const eeOf = (ms) => 4000 + Math.floor(ms / 1000);
    const r1 = P.row35RetryRecord(null, 5000, "stall");
    const r2 = r1 && P.row35RetryRecord(r1, 6300, "retry");
    const r3 = r2 && P.row35RetryRecord(r2, 9000, "stall");
    const t1 = r1 && P.row35TimeFrame(r1, 5650, eeOf);
    const t3 = r3 && P.row35TimeFrame(r3, 12000, eeOf);
    ti = P.ROW35_COOLDOWN_MS === 1300 && P.ROW35_RETRY_MS === 500 &&
      !!r1 && r1.openedAt === 5000 && r1.stalls === 1 && r1.retryAt === 6300 && r1.retries === 0 &&
      !!r2 && r2.openedAt === 5000 && r2.retries === 1 && r2.retryAt === null &&
      !!r3 && r3.openedAt === 5000 && r3.stalls === 2 && r3.retryAt === 10300 &&
      !!t1 && t1.pending && t1.openedEE === 4005 && Math.abs(t1.phase - 0.5) < 1e-12 && t1.nextMs === 650 &&
      !!t3 && t3.ageS === 7 && t3.pending === true && t3.nextMs === 0 && t3.stalls === 2 && t3.retries === 1 &&
      P.row35RetryRecord(null, 5000, "retry") === null && P.row35RetryRecord(null, 0, "stall") === null && P.row35RetryRecord(r1, 7000, "nope") === null &&
      P.row35TimeFrame(null, 1, eeOf) === null && P.row35TimeFrame(r1, 4000, eeOf) === null &&
      P.row35CrossingRetryAt(1000) === 2300 && P.row35RetryDue(2300, 2299) === false && P.row35RetryDue(2300, 2300) === true && P.row35RetryDue(null, 9e9) === false &&
      P.row35TwelfthsAt(6, 1000, 1499) === 6 && P.row35TwelfthsAt(6, 1000, 1500) === 5 && P.row35TwelfthsAt(6, 1000, 9000) === 0 && P.row35TwelfthsAt(6, 1000, 900) === null &&
      !!beh && beh.armedAt === 101300 && beh.early.pending === true && beh.early.nextMs === 300 && beh.early.armed === false &&
      beh.fired.retryAt === null && beh.fired.retries === 1 && beh.drained.age === 3 &&
      beh.renewed.stalls === 2 && beh.renewed.openedAt === 100000 && beh.renewed.retryAt === 111300 &&
      beh.lapsed.lapses === 1 && beh.lapsed.retries === 1 && beh.lapsed.retryAt === null;
    tiNote = t1 ? `retryAt ${r1 && r1.retryAt} phase ${t1.phase} next ${t1.nextMs}ms` : "no time frame";
  }
  pin("PIN-R35-6 (Ti): the follow-up keeps time by its own mechanism — crossingRetryAt arms at stall + ROW35_COOLDOWN_MS 1300 and the kept progress drains per ROW35_RETRY_MS 500 (DERIVED: the auto-capture retry law M2 §2.4 names); the session record (row35RetryRecord) opens at the first home stall and renews per stall / retry / lapse (openedAt stands, counts move, retryAt re-arms and clears), read by row35TimeFrame against the epoch clock — opening EE, age, counts, the countdown phase to crossingRetryAt; in the runtime the retry is not due at +1000 ms (300 ms left), fires at +1300 ms, the record ages, a second stall renews it and a folded ring lapses it", ti, tiNote);

  const abortBr = slice("    // Walked back out, or strayed out of the bore's line: the", "function disposeTransitMeshes");
  const stallFn = slice("function row35CrossingStall(", "function row35StepRetry(");
  const fire = abortBr.includes("row35CrossingStall(T, p.along, a ? a.along : null); // ROW35") &&
    abortBr.indexOf("row35CrossingStall(T,") < abortBr.indexOf("endTransit();") &&
    stallFn.includes("row35IsHomeCrossing(state.realm, T.other.realmId)") && stallFn.includes("crossingRetryAt = rec.retryAt;") &&
    !/sfx\.|m4Touch|impactSound|playRow35Voice/.test(stallFn) &&
    step.includes("row35RetryDue(crossingRetryAt, nowMs)") && step.includes("!state.transit") && step.includes("r.armed = true;") &&
    step.includes("link.id === row35LinkId") &&
    !!beh && beh.fired.armed === true && beh.nonHomeOk && !!P && P.row35IsHomeCrossing("ashfall", "nova") && !P.row35IsHomeCrossing("nova", "nova") && !P.row35IsHomeCrossing("ashfall", "trust");
  pin("PIN-R35-7 (fire seam on the player path): transitStep's walked-back-out branch calls row35CrossingStall(T, p.along, a.along) BEFORE endTransit clears the walk, and it acts only on a walk HOME (far end Nova Prime, fox elsewhere) — silently; row35StepRetry (animate) fires the retry once crossingRetryAt passes with no walk under way and the same home link still standing: the ring re-arms on the clock (the crossing itself retries, no step-clear), a walk elsewhere arms nothing", fire, beh ? `armed after fire ${beh.fired.armed}` : "no runtime");

  pin("PIN-R35-G (GUARD): the shipped crossing legs stand as shipped — the walked-back-out branch still disarms the ring and speaks its own line ('You step back out of the tunnel — the crossing unmade.'), riftStep still re-arms the ring once the fox steps clear (dist2 > 4) and still begins the walk at the disc, the bore still carries its pitch (transitPitchFor in transitStep, TRAVEL-VOCAB's named row-35 carrier — untouched, not credited), endTransit's abort still sounds no release, and every other M4 row stands (all 75 records of the shipped set still present)",
    g.includes('    if (state.rift) state.rift.armed = false;\n    toast("You step back out of the tunnel — the crossing unmade.", 2200);') &&
      g.includes("    if (dist2 > 4) r.armed = true;") && g.includes("    beginTransit(); // EE 995 (items 5+6): the rift is walked through now") &&
      slice("function transitStep(", "function disposeTransitMeshes").includes("transitPitchFor(") &&
      !slice("function endTransit()", "function pulseRift").includes('travelSound("rift"') &&
      !!V && [55,57,58,45,56,59,92,125,24,77,79,96,5,66,101,102,103,104,161,74,113,119,23,10,51,89,117,49,18,118,1,47,61,63,46,83,120,7,90,99,100,114,115,116,106,109,85,107,110,126,95,27,28,54,29,31,26,9,2,11,13,35,37,53,67,70,72,68,82,97,98,121,122,123,"D-2"].every((r) => Object.prototype.hasOwnProperty.call(V.M4_ROWS, r))); // RE-PINNED EE 4239 (DIAG-PIN-COLLISIONS, deviation recorded in MR-ENTRY-PINFIX-ee4239): the diagnosis prescribed the count equality 75 -> 76 for this clause, but PIN-R35-BG requires this same G to PASS on pristine demo368, whose shipped set is 75 — no single equality can hold on both trees. The clause is therefore re-expressed as completeness of the shipped set (every one of the 75 baseline records still present — true on demo368 and in-tree, and it fails if any shipped record is dropped); the exact in-tree total (76, incl. Row 80) is pinned by PIN-M4-rows in test3.mjs.

  return { pins };
}
