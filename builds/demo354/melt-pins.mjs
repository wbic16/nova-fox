// Row 105 (W-2) — the melt's own sound: PIN-MELT-1..11 (design §6, EE 2819).
// Harness/unit pins. Run standalone against any tree:  node melt-pins.mjs [treeDir]
// (the pre-change tree must FAIL them; the demo312 tree must PASS them), and
// inside the unit suite via test3.mjs. PIN-MELT-10 is HUMAN-EARS evidence and
// is NOT claimable by this harness — it is printed as NOT RUN, never passed.
import { readFileSync } from "node:fs";
import { fileURLToPath } from "node:url";

function sliceBetween(src, a, b) {
  const i = src.indexOf(a), j = src.indexOf(b);
  return i >= 0 && j > i ? src.slice(i, j) : "";
}
function fnSource(src, head) { // a top-level function, up to its closing "\n}\n"
  const i = src.indexOf(head);
  if (i < 0) return "";
  const j = src.indexOf("\n}\n", i);
  return j > i ? src.slice(i, j + 2) : "";
}
function stripComments(t) { return t.replace(/\/\*[\s\S]*?\*\//g, "").replace(/\/\/.*$/gm, ""); }

export function meltPins(check, treeUrl) {
  const game = readFileSync(new URL("./game3.js", treeUrl), "utf8");
  const q2 = sliceBetween(game, "// Q2-IMPACT-BEGIN", "// Q2-IMPACT-END");
  const mb = sliceBetween(game, "// MELT-VOICE-BEGIN", "// MELT-VOICE-END");
  const SEMIS = [0, 2, 4, 7, 9];
  let T = null;
  try {
    T = new Function("WHISTLE_SEMITONES", "whistleNoteHz",
      q2 + "\n" + mb + "; return { IMPACT_MATERIALS, meltRecipe, meltForceFor, playMeltVoice };")(SEMIS, (i) => 784 * Math.pow(2, SEMIS[((i % 5) + 5) % 5] / 12));
  } catch { T = null; }
  const safe = (fn) => { try { return !!fn(); } catch { return false; } };

  // A kit double that records every call (the real sfx methods are thin wrappers over playMeltVoice).
  function mkKit() {
    const calls = [];
    const kit = { ctx: {}, muted: false, stats: {}, calls };
    for (const m of ["noise", "tone", "swell", "glide"]) kit[m] = (...a) => calls.push([m, ...a]);
    kit.impactSound = (...a) => { kit.stats.impactSounds = (kit.stats.impactSounds || 0) + 1; calls.push(["impactSound", ...a]); };
    kit.uiSound = (...a) => calls.push(["uiSound", ...a]); // consumer composition EE 2972: M5b's row-51 fold leg calls sfx.uiSound inside trySandSet — the kit double records it without touching the melt stats these pins count
    kit.meltVoice = (i) => T.playMeltVoice(kit, "melt", i);
    kit.setVoice = (i) => T.playMeltVoice(kit, "set", i);
    kit.glassBreakVoice = (i) => T.playMeltVoice(kit, "break", i);
    kit.warmBreath = (i) => T.playMeltVoice(kit, i && i.refuse ? "refuse" : "warm", i);
    return kit;
  }
  // Run a real game function from source against stubs (sloppy-mode `with`, so its own assignments land on the stub scope).
  function runFn(head, scope, ...args) {
    const src = fnSource(game, head);
    if (!src) throw new Error("no source for " + head);
    const f = new Function("S", "with (S) { return (" + src + "); }")(scope);
    return f(...args);
  }
  const noop = () => {};
  function meltScope(kit, over = {}) {
    const flux = { spent: 0 };
    const S = {
      state: { dead: false, transit: false, flute: false, realm: "nova", pos: { x: 5, z: 5 } },
      xsSandSkill: { held: true }, eco: { tokens: 4 }, sub: {}, xsMeltLayer: {}, xsThermalField: {},
      // M2 batch 1 (EE 3007): the flow/cue doubles — trySandMelt arms the flow; stepThermal drives stepMeltFlow + washCueTick
      meltDeltaCap: () => 4, meltFlowOpen: () => ({ active: true }), MELT_FLOW_FIRST: 1, xsMeltFlow: null, stepMeltFlow: noop, washCueTick: noop, xsWashCue: {}, meltExcludedColumns: () => [], meltWouldFlow: () => true,
      trySpendFlux: (e, c) => { flux.spent += c; return { ok: true }; }, MELT_FLUX_COST: 5, SET_FLUX_COST: 5,
      persistEco: noop, humNoteFoxAction: noop,
      applyMelt: () => ({ changed: [{ x: 1, z: 1, delta: 2 }, { x: 2, z: 1, delta: 1 }, { x: 3, z: 1, delta: 2 }] }),
      chunkKey: (a, b) => a + "," + b, CHUNK: 16, dirtyChunks: new Set(), xsSetTaught: true,
      playBeat: noop, toast: noop, sandSetToastText: () => "", sandMeltCue: noop, noteDiscoveryGlue: noop,
      damagePopup: noop, syncHud: noop, fluteHandsPopup: noop, sfx: kit,
      setWouldSet: () => true, applySet: () => ({ set: [{ x: 1, y: 3, z: 1 }, { x: 2, y: 3, z: 1 }], refused: [] }),
      BLOCK: { GLASS: 19, AIR: 0 }, BACKEND: { geoCoord: "g" }, geometryLine: () => "", playerName: "t", queueEcoLine: noop,
      setCapCells: () => [], reconcileGeometry: noop, xsSetSeq: 0, xsLastSet: null, Date,
      thermalTick: () => ({ firstWarm: true }), applyThermalTint: noop, BEAT_LINES: { "BEAT-warmsand": "x" }, xsThermalAt: 0,
      ...over,
    };
    S.state.pos = { x: 5, z: 5 };
    S.sub = { setOverride: noop, items: [], groundHeightAt: () => 4 };
    S._flux = flux;
    return S;
  }
  const stat = (kit, k) => kit.stats[k] || 0;

  check("PIN-MELT-1 (own leg, melt): a successful melt press raises sfx.stats.meltVoices by exactly 1 and sfx.stats.impactSounds by 0 (the Q2 hiss is off the melt)",
    safe(() => { const kit = mkKit(), S = meltScope(kit); runFn("function trySandMelt()", S);
      return stat(kit, "meltVoices") === 1 && stat(kit, "impactSounds") === 0 && S._flux.spent === 5; }));

  check("PIN-MELT-2 (refusal): a press on unmeltable ground raises warmBreaths by 1, meltVoices by 0, and spends 0 flux",
    safe(() => { const kit = mkKit(), S = meltScope(kit, { meltWouldFlow: () => false }); runFn("function trySandMelt()", S);
      return stat(kit, "warmBreaths") === 1 && stat(kit, "meltVoices") === 0 && S._flux.spent === 0; }) &&
    safe(() => { const kit = mkKit(), S = meltScope(kit); runFn("function stepThermal(now)", S, 1000); // XS-1: firstWarm breathes once
      return stat(kit, "warmBreaths") === 1; }));

  check("PIN-MELT-3 (own leg, set): a successful set raises setVoices by exactly 1 and meltVoices by 0, and the generic noise freq 900 is not called",
    safe(() => { const kit = mkKit(), S = meltScope(kit); runFn("function trySandSet()", S);
      return stat(kit, "setVoices") === 1 && stat(kit, "meltVoices") === 0 &&
        !kit.calls.some((c) => c[0] === "noise" && c[1] && c[1].freq === 900 && c[1].peak === 0.12) &&
        !/sfx\.noise\(\{ peak: 0\.12, decay: 0\.2, freq: 900/.test(fnSource(game, "function trySandSet()")); }));

  check("PIN-MELT-4 (own leg, glass break): a chisel stroke that yields block 19 raises glassBreaks by 1; a stroke yielding no glass raises it by 0 and still plays the generic noise",
    safe(() => {
      const m = /\n(\s*)if \(yielded\[BLOCK\.GLASS\] > 0\) sfx\.glassBreakVoice\([^\n]*\n\s*else sfx\.noise\(\{ peak: 0\.16, decay: 0\.09, freq: broke \? 500 : 1100 \}\);/.exec(game);
      if (!m) return false;
      const snippet = m[0];
      const run = (yielded) => { const kit = mkKit(); new Function("S", "with (S) {" + snippet + "}")({ yielded, BLOCK: { GLASS: 19 }, sfx: kit, broke: 1 }); return kit; };
      const g = run({ 19: 2, 3: 1 }), n = run({ 3: 2 });
      return stat(g, "glassBreaks") === 1 && !g.calls.some((c) => c[0] === "noise" && c[1] && c[1].peak === 0.16) &&
        stat(n, "glassBreaks") === 0 && n.calls.some((c) => c[0] === "noise" && c[1] && c[1].peak === 0.16);
    }));

  check("PIN-MELT-5 (purity): meltRecipe(stage, info) is pure — same input gives an identical recipe; force <= 0 gives null; an unknown stage gives null and never throws; the block has no Math.random / performance.now / Date",
    safe(() => {
      const a = T.meltRecipe("melt", { cells: 12, deltaSum: 20, cap: 3 }), b = T.meltRecipe("melt", { cells: 12, deltaSum: 20, cap: 3 });
      const code = stripComments(mb);
      return JSON.stringify(a) === JSON.stringify(b) && !!a &&
        T.meltRecipe("melt", { cells: 5, force: 0 }) === null && T.meltRecipe("set", { cells: 5, force: -1 }) === null &&
        T.meltRecipe("nope", { cells: 5 }) === null && T.meltRecipe(undefined, null) === null && T.meltRecipe("melt", null) === null &&
        !/Math\.random|performance\.now|Date\b/.test(code);
    }));

  check("PIN-MELT-6 (force law): across force 0.1 -> 1.0 gain and filter frequency are non-decreasing; a deeper cap (4 vs 2) gives a strictly longer body decay",
    safe(() => {
      let pg = -1, pf = -1;
      for (let f = 0.1; f <= 1.0001; f += 0.1) {
        const r = T.meltRecipe("melt", { cells: 10, cap: 2, force: f });
        if (!(r.gain >= pg) || !(r.filterFreq >= pf)) return false; pg = r.gain; pf = r.filterFreq;
      }
      const lo = T.meltRecipe("melt", { cells: 10, cap: 2, force: 0.6 }), hi = T.meltRecipe("melt", { cells: 10, cap: 4, force: 0.6 });
      return hi.decay > lo.decay && hi.glide.glide > lo.glide.glide;
    }));

  check("PIN-MELT-7 (one gesture): meltRecipe('melt').glideEndHz equals meltRecipe('set').glideStartHz (+/-1 Hz) at every force, and the set's pingHz equals the glass break's start frequency",
    safe(() => {
      for (let f = 0.1; f <= 1.0001; f += 0.15) {
        const m = T.meltRecipe("melt", { cells: 8, cap: 3, force: f }), s = T.meltRecipe("set", { cells: 8, force: f }), b = T.meltRecipe("break", { cells: 3, force: f });
        if (Math.abs(m.glideEndHz - s.glideStartHz) > 1 || Math.abs(s.pingHz - b.glideStartHz) > 1) return false;
        if (Math.abs(m.glide.toHz - s.glide.fromHz) > 1 || Math.abs(s.glide.toHz - s.pingHz) > 1) return false;
      }
      return true;
    }));

  check("PIN-MELT-8 (no new pitch literal): every frequency in the block resolves from the Q2 material table (M5/M6/M7/M8 bodyHz/baseFreq) or an exact ratio of one; no numeric literal >= 30 appears in the code other than the 29-cell disc count",
    safe(() => {
      const code = stripComments(mb);
      const lits = (code.match(/\b\d+(\.\d+)?\b/g) || []).map(Number).filter((n) => n >= 30);
      if (lits.some((n) => n !== 29)) return false;
      const M = T.IMPACT_MATERIALS, tab = [];
      for (const k of ["M5", "M6", "M7", "M8"]) tab.push(M[k].bodyHz, M[k].baseFreq);
      const ratios = [1, 0.5, 2, 2 / 5, 6 / 7];
      const ok = (hz) => tab.some((v) => ratios.some((r) => Math.abs(v * r - hz) < 0.01)) ;
      const mr = T.meltRecipe("melt", { cells: 9, cap: 2, force: 0.7 }), sr = T.meltRecipe("set", { cells: 20, force: 0.7 }), br = T.meltRecipe("break", { cells: 3, force: 0.7 });
      const bounded = (hz) => hz >= M.M7.bodyHz - 0.01 && hz <= M.M6.bodyHz + 0.01; // the melt's start lies between two table bodies
      return bounded(mr.glideStartHz) && ok(mr.glideEndHz) && ok(sr.pingHz) && ok(br.glideEndHz) && ok(sr.glideStartHz) &&
        ok(T.meltRecipe("melt", { cells: 14, cap: 4, force: 1 }).grains.at(-1).freq);
    }));

  check("PIN-MELT-9 (no masking): one melt press fires exactly one melt voice — the shipped impactSound(M7/A6) and noise(freq 300) are absent from the melt site, by counter and by source read",
    safe(() => {
      const src = fnSource(game, "function trySandMelt()");
      const kit = mkKit(), S = meltScope(kit); runFn("function trySandMelt()", S);
      return !!src && !/impactSound\(/.test(src) && !/freq:\s*300/.test(src) &&
        stat(kit, "meltVoices") === 1 && stat(kit, "impactSounds") === 0 &&
        !kit.calls.some((c) => c[0] === "impactSound") && kit.calls.filter((c) => c[0] === "noise").every((c) => c[1].decay === 0.035);
    }));

  console.log("  --  PIN-MELT-10 (audible, human): NOT RUN — HUMAN-EARS, deferred to a human listener");

  check("PIN-MELT-11 (state independence): a 3-cell melt and a 29-cell flux-charged melt differ in gain, filterFreq and decay in the recipe",
    safe(() => {
      const a = T.meltRecipe("melt", { cells: 3, deltaSum: 3, cap: 2 }), b = T.meltRecipe("melt", { cells: 29, deltaSum: 116, cap: 4 });
      return a.gain !== b.gain && a.filterFreq !== b.filterFreq && a.decay !== b.decay && b.gain > a.gain && b.filterFreq > a.filterFreq && b.decay > a.decay;
    }));
}

// standalone: node melt-pins.mjs [treeDir]
if (process.argv[1] && fileURLToPath(import.meta.url) === process.argv[1]) {
  const dir = process.argv[2] ? new URL("file://" + process.argv[2].replace(/\/?$/, "/")) : new URL("./", import.meta.url);
  let pass = 0, fail = 0;
  const check = (name, cond) => { if (cond) { pass++; console.log("  ok  " + name); } else { fail++; console.log("  FAIL  " + name); } };
  meltPins(check, new URL("file://" + (process.argv[2] ? new URL(dir).pathname : fileURLToPath(new URL("./", import.meta.url)))));
  console.log(`\n${pass} passed, ${fail} failed`);
  process.exit(fail ? 1 : 0);
}
