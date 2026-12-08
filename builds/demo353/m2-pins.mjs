// M2 batch 1 (EE 3007) — the Ti legs of rows 118 / 95 / 43 / 37 (DESIGN-M2-TIME-ee2972 §3).
// Harness/unit pins, house style: state assertions on the pure helpers + source-adjacency
// assertions on the wiring seams. Run standalone against any tree:  node m2-pins.mjs
// (the pre-change tree must FAIL them), and inside the unit suite via test3.mjs.
// Every carrier here is DERIVED (design §6). Jenkins e2e + stress rung 4 are BLOCKED at producer level;
// unit pins are producer-medium evidence only (design §5).
import { readFileSync } from "node:fs";
import { fileURLToPath } from "node:url";
import { createHash } from "node:crypto";

function between(src, a, b) { const i = src.indexOf(a); const j = i >= 0 ? src.indexOf(b, i + a.length) : -1; return i >= 0 && j > i ? src.slice(i, j) : ""; }
function fnSource(src, head) { const i = src.indexOf(head); if (i < 0) return ""; const j = src.indexOf("\n}\n", i); return j > i ? src.slice(i, j + 2) : ""; }
const stripComments = (t) => t.replace(/\/\*[\s\S]*?\*\//g, "").replace(/(^|[^:"'`])\/\/.*$/gm, "$1");
const BANNED_DEP = /lightPhaseFor|phasedLightFor|\bL6\b|nocturnal/; // the no-dependency rule (design §1)

export async function m2Pins(check, treeUrl) {
  const game = readFileSync(new URL("./game3.js", treeUrl), "utf8");
  const world = readFileSync(new URL("./world.js", treeUrl), "utf8");
  const W = await import(new URL("./world.js", treeUrl)).catch(() => ({}));
  const safe = (fn) => { try { return !!fn(); } catch { return false; } };

  // ---------------------------------------------------------------- row 118
  const flowDefs = between(world, "// M2 row 118 (EE 3007", "// Melt exclusion: the wg8 zones");
  const trySandMelt = fnSource(game, "function trySandMelt()");
  const stepThermal = fnSource(game, "function stepThermal(now)");
  const stepFlow = fnSource(game, "function stepMeltFlow()");
  // run a flow to completion, returning the per-tick accrued series
  const series = (flux, ticks = 40) => {
    const f = W.meltFlowOpen(flux, 5, 5, "logos"); const out = [f.accrued]; let applied = f.applied;
    for (let i = 0; i < ticks; i++) { const t = W.meltFlowTick(f); out.push(t.accrued); applied += t.due; }
    return { out, applied, flow: f };
  };
  check("PIN-M2-118-1a: meltFlowFor is a pure per-tick rate — strictly higher at stored flux 50 than 0, and at 100 than 50 (named values), integer-step like meltDeltaCap",
    safe(() => W.meltFlowFor(0) === W.MELT_FLOW_BASE && W.meltFlowFor(50) > W.meltFlowFor(0) && W.meltFlowFor(100) > W.meltFlowFor(50) &&
      W.meltFlowFor(49) === W.meltFlowFor(0) && W.meltFlowFor(10000) === W.meltFlowFor(100) && W.meltFlowFor(-5) === W.meltFlowFor(0)));
  check("PIN-M2-118-1b: melt depth accrued per thermalTick equals meltFlowFor(flux) at two named flux values (0 and 100), from the press's first block, until the cap",
    safe(() => [0, 100].every((flux) => { const { out } = series(flux); const cap = W.meltDeltaCap(flux), r = W.meltFlowFor(flux);
      for (let i = 1; i < out.length; i++) { const want = Math.min(cap, out[i - 1] + r); if (out[i] !== want) return false; }
      return out[0] === W.MELT_FLOW_FIRST && out[out.length - 1] === cap; })));
  check("PIN-M2-118-1c: the shipped depth cap is KEPT as the cap — accrued depth and total blocks due never exceed meltDeltaCap at any tick, for every stored flux 0..400 (step 7)",
    safe(() => { for (let flux = 0; flux <= 400; flux += 7) { const cap = W.meltDeltaCap(flux); const { out, applied, flow } = series(flux, 60);
      if (Math.max(...out) > cap || applied !== cap || flow.active) return false; } return true; }));
  check("PIN-M2-118-1d: more stored flux melts faster — the tick at which the cap is reached falls strictly from flux 0 to flux 100 in rate terms, and the flow is TIME-extended (a cap-2 melt at flux 0 needs more than one tick)",
    safe(() => { const ticksTo = (flux) => { const f = W.meltFlowOpen(flux, 0, 0, "x"); let n = 0; while (f.active && n < 99) { W.meltFlowTick(f); n++; } return n; };
      return ticksTo(0) > 1 && ticksTo(0) / W.meltDeltaCap(0) > ticksTo(100) / W.meltDeltaCap(100); }));
  check("PIN-M2-118-1e: the helpers are pure — meltFlowFor repeats, an inactive/absent flow ticks to nothing, and meltFlowOpen is pinned to the pressed cell and realm",
    safe(() => W.meltFlowFor(37) === W.meltFlowFor(37) && W.meltFlowTick(null).due === 0 && W.meltFlowTick({ active: false, accrued: 2 }).due === 0 &&
      (() => { const f = W.meltFlowOpen(0, 3.5, 4.5, "logos"); return f.x === 3.5 && f.z === 4.5 && f.realmId === "logos" && f.cap === W.meltDeltaCap(0); })()));
  check("PIN-M2-118-2 (source): ONE step on the existing 120 ms thermalTick — stepThermal's gate precedes stepMeltFlow(), which is the flow's only driver; the press arms the flow from the same purse read as the cap, before the spend",
    !!stepThermal && !!stepFlow && stepThermal.indexOf("now - xsThermalAt < 120") >= 0 &&
    stepThermal.indexOf("now - xsThermalAt < 120") < stepThermal.indexOf("stepMeltFlow()") &&
    (game.match(/\bmeltFlowTick\(/g) || []).length === 1 && stepFlow.includes("meltFlowTick(fl)") &&
    trySandMelt.indexOf("meltDeltaCap(eco.tokens)") < trySandMelt.indexOf("meltFlowOpen(eco.tokens") &&
    trySandMelt.indexOf("meltFlowOpen(eco.tokens") < trySandMelt.indexOf("trySpendFlux(") && trySandMelt.includes("xsMeltFlow = flow;") &&
    /meltCols, MELT_FLOW_FIRST\)/.test(trySandMelt));
  check("PIN-M2-118-3 (GUARD): the shipped cap and price stand — meltDeltaCap's table and MELT_FLUX_STEP / BONUS_MAX / MELT_MAX_DELTA are unchanged, meltWouldFlow still judges against the full cap, the flow is cancelled by death, transit and a realm change",
    safe(() => [[0, 2], [49, 2], [50, 3], [99, 3], [100, 4], [10000, 4]].every(([t, c]) => W.meltDeltaCap(t) === c) && W.MELT_FLUX_STEP === 50 && W.MELT_FLUX_BONUS_MAX === 2 && W.MELT_MAX_DELTA === 2) &&
    /meltWouldFlow\([^)]*meltCols, cap\)/.test(trySandMelt) &&
    stepFlow.includes("state.dead || state.transit || fl.realmId !== state.realm"));
  check("PIN-M2-118-4 (GUARD): no dependency, no write — the flow section and its driver name no lightPhaseFor/phasedLightFor/L6, no record/outbox/storage/emit, and the section is marked DERIVED",
    flowDefs.length > 400 && flowDefs.includes("DERIVED") && !BANNED_DEP.test(flowDefs) && !BANNED_DEP.test(stepFlow) &&
    !/outbox|localStorage|geometryLine|sendBeacon|fetch\(/.test(stripComments(flowDefs) + stripComments(stepFlow)));

  // ---------------------------------------------------------------- row 95
  const fightEv = fnSource(game, "function stepFightEvents()");
  const bandDefs = between(world, "// M2 row 95 (EE 3007", "// F-GAME-95 (EE 1610): the strike-APPLIED animation");
  const tickLoop = between(world, "if ((m.recoilTicks || 0) > 0) m.recoilTicks--;", "if (m.kind === \"guardian\") { if (m.engaged");
  check("PIN-M2-95-1a: the band holds for exactly DEATH_BAND_TICKS fight-clock ticks after a qualifying event and releases on the next tick (never negative, never re-armed by the countdown)",
    safe(() => { const m = {}; if (W.deathBandHolds(m.deathBandTicks)) return false; W.deathBandNote(m);
      const N = W.DEATH_BAND_TICKS; if (!(N >= 2) || m.deathBandTicks !== N) return false;
      for (let k = 0; k < N; k++) { if (!W.deathBandHolds(m.deathBandTicks)) return false; m.deathBandTicks = W.deathBandStep(m.deathBandTicks); }
      return !W.deathBandHolds(m.deathBandTicks) && m.deathBandTicks === 0 && W.deathBandStep(0) === 0 && W.deathBandStep(undefined) === 0 && W.deathBandStep(-3) === 0; }));
  check("PIN-M2-95-1b: a fresh qualifying event mid-hold re-holds the band afresh (the countdown is a state with a lifetime, restarted by the event, not stacked)",
    safe(() => { const m = {}; W.deathBandNote(m); m.deathBandTicks = W.deathBandStep(W.deathBandStep(m.deathBandTicks)); W.deathBandNote(m); return m.deathBandTicks === W.DEATH_BAND_TICKS; }));
  check("PIN-M2-95-2 (source): the countdown sits on the fight clock beside the shipped tick countdowns — one line directly after recoilTicks' own decrement in the monster tick, before any kind-specific branch",
    /m\.recoilTicks--;[^\n]*\n\s*if \(\(m\.deathBandTicks \|\| 0\) > 0\) m\.deathBandTicks = deathBandStep\(m\.deathBandTicks\);[^\n]*\n\s*if \(nocturnalStateFor/.test(tickLoop) &&
    (world.match(/deathBandStep\(/g) || []).length === 2 && // the definition + the one tick step
    world.indexOf("m.recoilTicks--;") < world.indexOf("m.deathBandTicks = deathBandStep(") &&
    world.indexOf("m.deathBandTicks = deathBandStep(") < world.indexOf("nocturnalStateFor(m.kind, this.phaseEE).resting) continue;"));
  // the baseline oracle: EE 1998's two gates restated from the shipped comment block, run against the tree's own stepFightEvents
  const oracleLands = (ev, m, p, st) => {
    let lands = ev.damage > 0 && Math.abs(st.pos.y - p.y) <= 2.5;
    if (lands && (ev.action === "lunge" || ev.action === "spit" || ev.action === "shadow-spit")) {
      const range = ev.action === "lunge" ? 2 : ev.kind === "guardian" ? 12 : (["husk", "withe", "reach", "mesa"].includes(ev.kind) ? 9 : 11);
      const fcx = Math.floor(Math.floor(st.pos.x) / 2), fcy = Math.floor(Math.floor(st.pos.z) / 2);
      if (m.gx !== undefined && m.gy !== undefined && Math.max(Math.abs(fcx - m.gx), Math.abs(fcy - m.gy)) > range) lands = false;
      if (lands) { const dx = p.x - st.pos.x, dz = p.z - st.pos.z;
        if (dx * dx + dz * dz > 1.5 * 1.5) { const fx = -Math.sin(st.yaw), fz = -Math.cos(st.yaw); if (fx * dx + fz * dz <= 0) lands = false; } }
    }
    return lands;
  };
  const runGate = (ev, m, st) => {
    const hurts = []; const S = { sub: { drainFightEvents: () => [ev], monsters: [m] }, state: st, FIGHT_HEIGHT_TOLERANCE: 2.5,
      monsterWorldPos: (mm) => ({ x: mm.px, y: mm.py, z: mm.pz }), sfx: { noise() {}, monsterMorph() {}, captainRoar() {} }, damagePopup() {},
      captainRoarAt: new Map(), FIGHT_STAGE_NAMES: {}, hurtPlayer: (...a) => hurts.push(a), performance: { now: () => 0 } };
    new Function("S", "with (S) { " + fightEv + "; stepFightEvents(); }")(S); return hurts.length > 0;
  };
  check("PIN-M2-95-3 (GUARD): both spatial gates' verdicts are identical to baseline on sampled geometry — 6,000+ (bearing x distance x yaw x action x kind x cell-offset x dy) landings, the tree's stepFightEvents against the EE 1998 gates' own statement",
    safe(() => { let n = 0; for (const yaw of [0, 1.1, 2.6, -2]) for (const action of ["lunge", "spit", "shadow-spit"]) for (const kind of ["surface", "guardian", "husk", "bouncer"])
      for (let b = 0; b < 360; b += 20) for (const d of [0.9, 1.4, 1.6, 2.1, 2.5, 8, 22]) for (const off of [0, 3, 6, 11, 13]) for (const dy of [0, 2.6]) {
        const st = { realm: "nova", pos: { x: 21.3, y: 16, z: 23.7 }, yaw };
        const m = { id: 1, kind, alive: true, gx: 10 + off, gy: 11, px: 21.3 + d * Math.sin(b * Math.PI / 180), pz: 23.7 + d * Math.cos(b * Math.PI / 180), py: 16 + dy };
        const ev = { monsterId: 1, kind, action, damage: 2, realmId: "nova" };
        if (runGate(ev, m, st) !== oracleLands(ev, m, { x: m.px, y: m.py, z: m.pz }, st)) return false; n++; }
      return n > 6000; }));
  check("PIN-M2-95-4 (GUARD): the view's gates are untouched — stepFightEvents carries no band word at all, the gate lines stand byte-for-byte as EE 1998 shipped them (D2 range expression and Chebyshev test, D1 contact radius and forward dot), and the hold is set in exactly two places on the fight clock: the emitted lunge and the emitted spit that will land",
    !/deathBand/.test(fightEv) &&
    fightEv.includes("Math.max(Math.abs(_fcx - m.gx), Math.abs(_fcy - m.gy)) > _rangeCells) fightLands = false; // D2") &&
    fightEv.includes("if (_odx * _odx + _odz * _odz > 1.5 * 1.5) { // D1: beyond contact range only\n") &&
    fightEv.includes("if (_fx * _odx + _fz * _odz <= 0) fightLands = false;") &&
    fightEv.includes('const _rangeCells = ev.action === "lunge" ? 2\n        : ev.kind === "guardian" ? 12\n        : (ev.kind === "husk" || ev.kind === "withe" || ev.kind === "reach" || ev.kind === "mesa") ? 9 : 11;') &&
    (world.match(/if \(ev\.damage > 0\) deathBandNote\(m\);/g) || []).length === 2 && (world.match(/deathBandNote\(/g) || []).length === 3 /* the definition + the two sets */ &&
    /if \(ev\.damage > 0\) deathBandNote\(m\);[^\n]*\n\s*this\.fightEvents\.push\(ev\);/.test(world));
  check("PIN-M2-95-1c (real fight clock): a spit that reaches (range 11) holds the band at DEATH_BAND_TICKS; one that does not (range 12) holds nothing; the hold then counts down on the real tick and releases at 0",
    safe(() => { const mk = () => { const s = new W.Subspace(); s.getScroll("delta", 0, 0); s.monsters.length = 0; const u = s.spawnMonster("delta", 10, 10, "undercut"); s.tickCount = 100; u.actionSeq = 0; u.nextActionTick = 100; return { s, u }; };
      const a = mk(); a.s._fightTick(a.u, 21, 10); const reached = a.u.deathBandTicks;
      const b = mk(); b.s._fightTick(b.u, 22, 10); const missed = b.u.deathBandTicks || 0;
      const fox = { realmId: "delta", bx: 21, bz: 21 }; a.u.nextActionTick = 1e9; const seen = [];
      for (let i = 0; i < W.DEATH_BAND_TICKS + 2; i++) { a.s.tick(fox); seen.push(a.u.deathBandTicks || 0); }
      return reached === W.DEATH_BAND_TICKS && missed === 0 && seen[0] === W.DEATH_BAND_TICKS - 1 && seen[W.DEATH_BAND_TICKS - 1] === 0 && seen[W.DEATH_BAND_TICKS + 1] === 0 &&
        seen.slice(0, W.DEATH_BAND_TICKS).every((v, i) => v === W.DEATH_BAND_TICKS - 1 - i); }));
  check("PIN-M2-95-5: the band's hold is readable on the state surface — monstersNear carries deathBandTicks, defaulting to 0, beside the shipped fight-clock fields",
    /fightTicks: m\.fightTicks \|\| 0, fightStage: m\.fightStage \|\| 0,\s*recoilTicks: m\.recoilTicks \|\| 0, guardTicks: m\.guardTicks \|\| 0, hurtSeq: m\.hurtSeq \|\| 0, deathBandTicks: m\.deathBandTicks \|\| 0/.test(game));
  check("PIN-M2-95-6 (GUARD): no dependency, no write — the band section names no lightPhaseFor/phasedLightFor/L6, no record/outbox/storage, is marked DERIVED, and adds no stored field to the monster record literal",
    bandDefs.length > 400 && bandDefs.includes("DERIVED") && !BANNED_DEP.test(bandDefs) && !/outbox|localStorage|geometryLine/.test(stripComments(bandDefs)) &&
    !/\bdeathBandTicks\s*:/.test(world));

  // ---------------------------------------------------------------- row 43
  const waterDefs = between(world, "// M2 row 43 (EE 3007", "// The sand cue's per-session cap");
  const moveSeam = between(game, "const riverStep = riverEntryStep(washHandsArmed, inRiver);", "state._lean = THREE.MathUtils.lerp");
  check("PIN-M2-43-1a: while wading, cue pulses fire at the named cadence — two pulses in two cadence windows, none inside one (wadePulseAt index advances by exactly 1 per WADE_PULSE_MS)",
    safe(() => { const c = W.newWashCue(), T0 = 5000; W.washCueEnter(c, T0); let fired = 0;
      for (let t = T0; t < T0 + 2 * W.WADE_PULSE_MS - 1; t += 16) if (W.washCueWade(c, t)) fired++;       // just under two windows: ONE pulse (the first window's)
      const justUnder = fired; if (W.washCueWade(c, T0 + 2 * W.WADE_PULSE_MS)) fired++;                     // the second window closes: the second pulse
      return justUnder === 1 && fired === 2 && c.pulses === 3 /* entry + 2 wade pulses */ &&
        W.wadePulseAt(T0, T0) === 0 && W.wadePulseAt(T0, T0 + W.WADE_PULSE_MS - 1) === 0 && W.wadePulseAt(T0, T0 + W.WADE_PULSE_MS) === 1 && W.wadePulseAt(T0, T0 + 2 * W.WADE_PULSE_MS) === 2; }));
  check("PIN-M2-43-1b: after exit the cue cools — strength steps down per thermalTick by exactly THERMAL_COOL_PER_TICK (the melt-warmth step) and reaches 0, staying 0; no pulse fires out of the channel",
    safe(() => { const c = W.newWashCue(); W.washCueEnter(c, 0); W.washCueLeave(c); const seen = [c.strength];
      for (let i = 0; i < 30; i++) seen.push(W.washCueTick(c));
      for (let i = 1; i < 21; i++) if (Math.abs(seen[i - 1] - seen[i] - W.THERMAL_COOL_PER_TICK) > 1e-12) return false;
      return seen[0] === 1 && seen[21] < 1e-9 && seen[30] === 0 && W.washCueWade(c, 99999) === false && c.enteredAt === null; }));
  check("PIN-M2-43-1c: between pulses the cue ebbs on the same tick — one cadence window is exactly WADE_PULSE_MS / 120 thermalTicks, and the pulse restores full strength (a ripple, not a held level)",
    safe(() => { const c = W.newWashCue(); W.washCueEnter(c, 0); const ticks = W.WADE_PULSE_MS / 120; if (!Number.isInteger(ticks)) return false;
      for (let i = 0; i < ticks; i++) W.washCueTick(c); const ebbed = c.strength;
      const fired = W.washCueWade(c, W.WADE_PULSE_MS); return fired && ebbed < 1 && ebbed > 0 && c.strength === 1; }));
  check("PIN-M2-43-1d: the entry latch stays as the FIRST cue, byte-unchanged — riverEntryStep(armed, inRiver) verdicts on the full table, and the entry toast / touch lines stand",
    safe(() => [[true, true, true, false], [true, false, false, true], [false, true, false, false], [false, false, false, true]].every(([a, r, fire, arm]) => { const s = W.riverEntryStep(a, r); return s.fire === fire && s.armed === arm; })) &&
    moveSeam.includes("m4Touch(66, {}); m4Touch(102, {});") && moveSeam.includes('playBeat("BEAT-wash");\n      toast(BEAT_LINES["BEAT-wash"], 4000);'));
  check("PIN-M2-43-2 (source): the wiring is one step in each existing loop — the wade pulse polls at the footstep seam beside the entry latch (inRiver gate, one re-fire of the row-66 touch), the cooling is one line on stepThermal's 120 ms gate, and the cue is readable on the state surface",
    moveSeam.includes("if (inRiver) { if (washCueWade(xsWashCue, performance.now())) m4Touch(66, {}); }") && moveSeam.includes("else washCueLeave(xsWashCue);") &&
    moveSeam.includes("washCueEnter(xsWashCue, performance.now());") &&
    (game.match(/\bwashCueTick\(xsWashCue\)/g) || []).length === 1 && stepThermal.indexOf("now - xsThermalAt < 120") < stepThermal.indexOf("washCueTick(xsWashCue)") &&
    game.includes("washCue: () => ({ ...xsWashCue })"));
  check("PIN-M2-43-3 (GUARD): no pin and no step cites the toast duration, the dependency rule and write discipline hold — the wading section names no toast/4000, no lightPhaseFor/phasedLightFor/L6, no record/outbox/storage, and is marked DERIVED",
    waterDefs.length > 400 && waterDefs.includes("DERIVED") && !/toast\(|\b4000\b/.test(stripComments(waterDefs)) && !BANNED_DEP.test(waterDefs) && !/outbox|localStorage|geometryLine/.test(stripComments(waterDefs)) &&
    !/toast\(/.test(moveSeam.slice(moveSeam.indexOf("if (inRiver) {"))));

  // ---------------------------------------------------------------- row 37
  const strokeDefs = between(game, "// M2 row 37 (EE 3007", "const gesture = { active: false");
  const classifySrc = fnSource(game, "function classifyStroke(pts");
  const cornerWalk = (() => { const i = classifySrc.indexOf("  // Corners: walk the path in strides"); const e = '  return "diamond";\n}'; const j = classifySrc.indexOf(e, i); return i >= 0 && j > i ? classifySrc.slice(i, j + e.length) : ""; })();
  const sha = (t) => createHash("sha256").update(t).digest("hex");
  const SH = (() => { try { return new Function(between(game, "const STROKE_FADE_MS", "const gesture = { active: false") + "; return { STROKE_FADE_MS, strokeAgeAt, strokeTrailOpacity, strokeDurationMs };")(); } catch { return null; } })();
  const mkClassify = () => { const gesture = { active: false, pts: [], acc: { x: 0, y: 0 } };
    return { gesture, run: new Function("gesture", classifySrc + "; return classifyStroke;")(gesture) }; };
  const edgePts = (verts, per, t0 = 0) => { const out = []; for (let e = 0; e < verts.length; e++) { const a = verts[e], b = verts[(e + 1) % verts.length];
    for (let k = 0; k < per; k++) out.push({ x: a[0] + (b[0] - a[0]) * k / per, y: a[1] + (b[1] - a[1]) * k / per }); }
    return out.map((p, i) => ({ ...p, t: t0 + i * 16 })); };
  const circlePts = Array.from({ length: 40 }, (_, i) => ({ x: 60 + 60 * Math.cos(i / 40 * 2 * Math.PI), y: 60 + 60 * Math.sin(i / 40 * 2 * Math.PI), t: i * 16 }));
  const TRI = [[0, 0], [120, 0], [60, 104]], DIA = [[60, 0], [120, 60], [60, 120], [0, 60]];
  const rot = (a, n) => a.slice(n).concat(a.slice(0, n));
  check("PIN-M2-37-1a: trail opacity is a decreasing function of point age and reaches 0 at the named window (STROKE_FADE_MS) — 1 at capture, strictly falling, 0 at and after the window, never outside [0,1]",
    safe(() => { const o = SH.strokeTrailOpacity; let prev = 2;
      for (let a = 0; a <= SH.STROKE_FADE_MS; a += 50) { const v = o(a); if (!(v < prev) || v < 0 || v > 1) return false; prev = v; }
      return o(0) === 1 && o(SH.STROKE_FADE_MS) === 0 && o(SH.STROKE_FADE_MS + 1) === 0 && o(1e9) === 0 && o(-50) === 1 && SH.STROKE_FADE_MS > 0; }));
  check("PIN-M2-37-1b: strokeAgeAt reads each captured point's age at a moment (now - t, never negative, a point with no time is age 0) — older points are strictly older, and the same stroke at a later moment is uniformly older",
    safe(() => { const pts = [{ x: 0, y: 0, t: 100 }, { x: 9, y: 0, t: 300 }, { x: 18, y: 0 }]; const a = SH.strokeAgeAt(pts, 500), b = SH.strokeAgeAt(pts, 900);
      return a[0] === 400 && a[1] === 200 && a[2] === 0 && a[0] > a[1] && b[0] - a[0] === 400 && b[1] - a[1] === 400 && SH.strokeAgeAt(pts, 0)[0] === 0 && SH.strokeAgeAt(null, 5).length === 0; }));
  check("PIN-M2-37-1c: the classifier receives the stroke duration — strokeDurationMs is last capture minus first, and classifyStroke(pts, ms) takes it as a second argument (arguments[1]) and carries it with the stroke",
    safe(() => { const { gesture, run } = mkClassify(); const pts = edgePts(TRI, 10); const ms = SH.strokeDurationMs(pts);
      return ms === (pts.length - 1) * 16 && SH.strokeDurationMs([{ x: 0, y: 0 }]) === 0 && run(pts, ms) === "triangle" && gesture._ms === ms && run(pts) === "triangle" && gesture._ms === 0; }) &&
    classifySrc.startsWith("function classifyStroke(pts) {") && classifySrc.includes("gesture._ms = Number.isFinite(arguments[1]) ? arguments[1] : 0;") && game.includes("classifyStroke(gesture.pts, strokeDurationMs(gesture.pts))"));
  check("PIN-M2-37-2 (GUARD): the seam-fix corner walk is byte-unchanged — the walk from \"// Corners: walk the path in strides\" through the verdict is exactly the EE shipped text (sha256), and its guard head differs only by the one duration line",
    cornerWalk.length === 2412 && sha(cornerWalk) === "bf7f80f6da041933e4f58fcf185311d321d017494590e3e8587d3e2dae71a80a" &&
    !/arguments|gesture\._ms|strokeDurationMs/.test(cornerWalk) && (classifySrc.match(/arguments\[1\]/g) || []).length === 2 && !/durationMs/.test(classifySrc));
  check("PIN-M2-37-3 (GUARD): classifier verdicts are byte-identical to baseline and duration-blind — triangle / circle / diamond / seam-turn (vertex start vs mid-edge start) / too-small / open, at durations 0, 480 and 1e6",
    safe(() => { const { run } = mkClassify(); const D = [0, 480, 1e6]; const same = (mk, want) => D.every((ms) => run(mk(), ms) === want);
      const tri = (n) => () => edgePts(rot(TRI, n), 10), dia = (n) => () => edgePts(rot(DIA, n), 8);
      return [0, 1, 2].every((n) => same(tri(n), "triangle")) && [0, 1, 2, 3].every((n) => same(dia(n), "diamond")) && same(() => circlePts, "circle") &&
        same(() => edgePts([[0, 0], [20, 0], [10, 17]], 3), null) && same(() => edgePts(TRI, 10).slice(0, 18), null) && D.every((ms) => run([], ms) === null && run(null, ms) === null);
    }));
  check("PIN-M2-37-4 (source): the wiring is one step in each existing path — points carry their capture time at every gather site (mouse down/move, touch start/move), both release paths hand the stroke to the trail and pass the duration, and the trail is one step in the frame",
    strokeDefs.includes("DERIVED") &&
    game.includes("gesture.pts = [pointerLocked ? { x: 0, y: 0, t: performance.now() } : { x: e.clientX, y: e.clientY, t: performance.now() }];") &&
    game.includes("gesture.pts.push({ x, y, t: performance.now() });") && game.includes("gesture.pts = [{ x: t.clientX, y: t.clientY, t: performance.now() }];") &&
    game.includes("gesture.pts.push({ x: t.clientX, y: t.clientY, t: performance.now() });") &&
    (game.match(/strokeRelease\(gesture\.pts\);/g) || []).length === 2 &&
    (game.match(/\bstepStrokeTrail\(now\);/g) || []).length === 1 && game.indexOf("stepThermal(now); // XS-1") < game.indexOf("stepStrokeTrail(now);"));
  check("PIN-M2-37-5 (GUARD): no dependency, no write — the stroke section names no lightPhaseFor/phasedLightFor/L6, writes no record/outbox/storage and no toast, and is marked DERIVED; the trail is never pointer-active",
    strokeDefs.length > 400 && !BANNED_DEP.test(strokeDefs) && !/outbox|localStorage|geometryLine|sendBeacon|toast\(/.test(stripComments(strokeDefs)) &&
    fnSource(game, "function stepStrokeTrail(now)").includes("pointer-events:none"));
}

// standalone: node m2-pins.mjs [treeDir]
if (process.argv[1] && fileURLToPath(import.meta.url) === process.argv[1]) {
  let pass = 0, fail = 0;
  const check = (n, c) => { c ? pass++ : fail++; console.log((c ? "  ok  " : "FAIL  ") + n); };
  const tree = process.argv[2] ? new URL("file://" + process.argv[2].replace(/\/?$/, "/") + "x.mjs") : import.meta.url;
  await m2Pins(check, tree);
  console.log(`\n${pass} passed, ${fail} failed`); process.exit(fail ? 1 : 0);
}
