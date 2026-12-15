// BA-3 (EE 3007) — "The sand, kept quick" (immersion row 64): the
// pre-registered pins PIN-BA3-1..3 (DESIGN-BA-SURFACES-ee2972 §4),
// house style: state assertions on the tree's own source, no browser.
// ba3Pins(treeUrl, baseUrl) runs every pin against the tree at treeUrl;
// baseUrl is the pristine tree PIN-BA3-3 compares behaviour against.
// The same logic run against pristine demo320 is the fail-on-baseline
// evidence: demo320 must FAIL PIN-BA3-1 and PIN-BA3-2 and HOLD PIN-BA3-3.
import { readFileSync, existsSync } from "node:fs";
import { createHash } from "node:crypto";

const BANNED = ["harness", "probe", "instrumentation", "telemetry", "snapshot", "micro-optimization", "modularization", "part_names", "cache"];

function funcSrc(src, head) {
  const i = src.indexOf(head);
  if (i < 0) return "";
  const j = src.indexOf("\n}\n", i);
  return j < 0 ? "" : src.slice(i, j + 2);
}
// A real game function from source, run against stubs (sloppy-mode
// `with`, the melt-pins idiom): its free names resolve on the scope.
function fnFrom(src, head, scope) {
  const body = funcSrc(src, head);
  if (!body) throw new Error("missing " + head);
  return new Function("S", "with (S) { return (" + body + "); }")(scope);
}
function q6Of(src) {
  const b = src.indexOf("// Q6-BEGIN"), e = src.indexOf("// Q6-END");
  if (b < 0 || e <= b) return null;
  return new Function(src.slice(b, e) + "; return { surfaceRecipe };")();
}
const safe = (f) => { try { return !!f(); } catch (e) { return false; } };

// PIN-BA3-3's face-write rig: one mock chunk geometry, four quads
// (top, side, bottom, top), tinted through a scripted warmth sequence.
function tintRun(src, withCounter) {
  const faces = [{ x: 0, ny: 1 }, { x: 1, ny: 0 }, { x: 2, ny: -1 }, { x: 3, ny: 1 }];
  const P = [], N = [];
  for (const f of faces) for (let k = 0; k < 4; k++) { P.push([f.x + (k & 1) * 0.999, 5 + (f.ny === 0 ? (k >> 1) * 0.999 : 0), (k >> 1) * 0.999]); N.push(f.ny); }
  const pos = { count: P.length, getX: (i) => P[i][0], getY: (i) => P[i][1], getZ: (i) => P[i][2] };
  const nor = { getY: (i) => N[i] };
  const col = { array: new Float32Array(P.length * 3).map((_, i) => 0.3 + 0.01 * (i % 7)), needsUpdate: false };
  const geo = { getAttribute: (n) => (n === "position" ? pos : n === "normal" ? nor : n === "color" ? col : null) };
  const field = { realmId: "logos", cells: new Map() };
  const S = {
    xsBaseColors: new WeakMap(), chiselYield: () => ({ block: 0 }), sub: { groundHeightAt: () => 5 },
    state: { realm: "logos" }, BLOCK: { GLASS: 19 }, isSandBearingAt: () => true,
    sandGrainMix: (r, x) => [1 - 0.01 * x, 1, 1 + 0.01 * x], glassLiftFromLight: () => [1, 1, 1], viewLight: () => ({}),
    // Consumer rig completion (EE 3043, ship 19): B-c's tint-pass insert calls
    // the world grain helpers by name, as the shipped sandGrainMix mock above
    // already anticipated for its own helper — the rig mocks them faithfully
    // (packing class 0..3, mobility table, a fixed glint) so the extracted
    // tint pass runs whole; the registration branch writes no colours, so the
    // trace comparison below is unchanged in strength.
    sandGrainPacking: (r, x, y, z) => (x + z) & 3, GRAIN_MOBILITY: [0, 1, 2, 3], sandGrainGlint: () => 0.5,
    thermalWarmthAt: (fl, x, z) => fl.cells.get(x + "," + z) || 0, xsThermalField: field, THERMAL_MELT_AT: 1.5,
    thermalMeltMultiplier: (r, x) => [2 + 0.1 * x, 1.2, 0.4], thermalWarmMultiplier: (r, w) => [1 + w, 1 + w / 2, 1 - w / 4],
    THERMAL_SIDE_SHARE: 0.7,
  };
  if (withCounter) S.xsSandWork = { meltPresses: 0, setPresses: 0, lastPress: null, warmed: 0, cooled: 0, unwritten: 0 };
  const tint = fnFrom(src, "function tintChunkGroup(group) {", S);
  const steps = [{}, { "0,0": 0.25 }, { "0,0": 0.25 }, { "0,0": 0.5, "1,0": 0.25 }, { "3,0": 2 }, { "3,0": 2 }, {}];
  const trace = [];
  for (const st of steps) {
    field.cells = new Map(Object.entries(st));
    col.needsUpdate = false;
    tint({ children: [{ geometry: geo }] });
    trace.push([Array.from(col.array).map((v) => v.toFixed(6)).join(","), col.needsUpdate]);
  }
  return { trace: JSON.stringify(trace), work: S.xsSandWork || null };
}

export async function ba3Pins(treeUrl, baseUrl) {
  const game = readFileSync(new URL("game3.js", treeUrl), "utf8");
  const base = readFileSync(new URL("game3.js", baseUrl), "utf8");
  const pins = [];
  const pin = (id, ok) => pins.push({ id, ok: !!ok });
  let Q = null;
  try { Q = q6Of(game); } catch (e) { Q = null; }
  const desc = (f) => { try { return Q ? Q.surfaceRecipe("sandwork", f) : null; } catch (e) { return "THREW"; } };
  const sample = { meltPresses: 3, setPresses: 1, lastPress: "set", warmed: 41, cooled: 17, unwritten: 2093, melting: false };

  // PIN-BA3-1 (FAIL on baseline): kind sandwork resolves; sampled counters render as lines.
  pin("PIN-BA3-1", safe(() => {
    const d0 = desc(null), du = desc(undefined), d = desc(sample);
    const dm = desc({ ...sample, melting: true, lastPress: "melt" });
    if (![d0, du, d, dm].every((x) => x && x !== "THREW" && x.family === "sandwork" && x.surface === "workshop" && x.row === 64 && Array.isArray(x.lines))) return false;
    const empty = d0.lines.length === 1 && d0.lines[0].startsWith("No sand has been worked yet this visit") && du.lines[0] === d0.lines[0];
    const nums = ["Presses made: 4", "3 times", "1 time", "41 times", "17 times", "2093 faces"].every((n) => d.lines.some((l) => l.includes(n)));
    const legs = d0.accent === "S-EARTH" && d.accent === "S-EARTH" && dm.accent === "S-EMBER" &&
      d0.shapeVerb === null && d.shapeVerb === "FILL" && dm.shapeVerb === "SPLIT" &&
      d.sound.family === "melt" && d.sound.stage === "warm" && d.touch.material === "M6" && d.touch.action === "A8" &&
      d.counts.presses === 4 && d.counts.unwritten === 2093;
    const words = [d0, d, dm].every((x) => [x.title, ...x.lines].every((l) => !BANNED.some((w) => String(l).toLowerCase().includes(w))));
    return empty && nums && legs && words && Q.surfaceRecipe("sandwork-nothing", sample) === null && Q.surfaceRecipe("deathrecord", null) !== null;
  }));

  // PIN-BA3-2 (FAIL on baseline): the counter read sits on the thermalTick
  // seam (source adjacency), the look seam stands and rests it, and a
  // sampled tick with saved-work facts advances the surface's numbers.
  pin("PIN-BA3-2", safe(() => {
    const st = funcSrc(game, "function stepThermal(now) {");
    const at = (s) => st.indexOf(s);
    const adj = at("ba3SnapField(xsThermalField)") > 0 && at("ba3SnapField(xsThermalField)") < at("thermalTick(xsThermalField") &&
      at("thermalTick(xsThermalField") < at("ba3CountTick(ba3Before, xsThermalField)") &&
      at("ba3CountTick(ba3Before, xsThermalField)") < at("applyThermalTint();") && at("applyThermalTint();") < at("ba3SandWorkTick()") &&
      funcSrc(game, "function useViewport(vm) {").includes("ba3ShowSandWork(true)") &&
      funcSrc(game, "function endViewportLook() {").includes("ba3ShowSandWork(false)") &&
      funcSrc(game, "function ba3SandWorkTick() {").includes("ba3RenderSandWork()") &&
      funcSrc(game, "function ba3RenderSandWork() {").includes('surfaceRecipe("sandwork", ba3SandWorkFacts())');
    if (!adj) return false;
    const before = new Map([["1,1", 0.5], ["2,2", 0.3], ["3,3", 0.04]]);
    let rereads = 0;
    const S = {
      xsSandWork: { meltPresses: 0, setPresses: 0, lastPress: null, warmed: 0, cooled: 0, unwritten: 0 },
      xsThermalField: { realmId: "logos", cells: new Map(before), sawWarm: true }, xsThermalAt: 0,
      state: { realm: "logos", pos: { x: 1.5, z: 1.5 } }, sub: {},
      thermalTick: (f, sub, realm) => {
        if (f.realmId !== realm) { f.cells.clear(); f.realmId = realm; }
        f.cells.set("1,1", 0.75); f.cells.set("2,2", 0.25); f.cells.delete("3,3"); f.cells.set("4,4", 0.25);
        return { firstWarm: false };
      },
      applyThermalTint: () => {}, ba3SandWorkTick: () => { rereads++; },
      // Consumer rig completion (EE 3051, ship 20): M2 batch 1's stepThermal
      // lines call stepMeltFlow and washCueTick by name inside the extracted
      // function — the rig mocks them (they move no warmth, so the counted
      // tick below is unchanged in strength), the same completion B-c's
      // tint insert required of this file at EE 3043.
      stepMeltFlow: () => {}, washCueTick: () => {}, xsWashCue: {},
      noteDiscoveryGlue: () => {}, playBeat: () => {}, toast: () => {}, BEAT_LINES: {}, sfx: { warmBreath: () => {} },
    };
    S.ba3SnapField = fnFrom(game, "function ba3SnapField(field) {", S);
    S.ba3CountTick = fnFrom(game, "function ba3CountTick(before, field) {", S);
    const step = fnFrom(game, "function stepThermal(now) {", S);
    const d0 = Q.surfaceRecipe("sandwork", { ...S.xsSandWork });
    step(1000);
    const w1 = { ...S.xsSandWork };
    step(1050); // inside the 120 ms gate: no pass, no count, no re-read
    const gated = S.xsSandWork.warmed === w1.warmed && rereads === 1;
    const d1 = Q.surfaceRecipe("sandwork", { ...S.xsSandWork });
    // A realm change: the pass forgets the old realm's cells — not counted as cooling.
    S.state.realm = "nova"; S.thermalTick = (f, sub, realm) => { if (f.realmId !== realm) { f.cells.clear(); f.realmId = realm; } return { firstWarm: false }; };
    const stepB = fnFrom(game, "function stepThermal(now) {", S);
    stepB(2000);
    return w1.warmed === 2 && w1.cooled === 2 && gated && rereads === 2 && S.xsSandWork.cooled === 2 &&
      d0.counts.warmed === 0 && d1.counts.warmed === 2 && d1.counts.cooled === 2 &&
      d1.lines.some((l) => l.includes("warmed under your paws 2 times")) && d1.lines.join("|") !== d0.lines.join("|");
  }));

  // PIN-BA3-3 (GUARD): the micro-optimizations' behaviour-identical
  // discipline stands with the surface present — world.js (the thermal
  // pass, the height cache, the excluded-column set) is byte-identical
  // to the baseline's outside the marked GRAIN-WORLD block (the EE 3043
  // consumer re-pin for B-c's named change; see the worldSame leg below),
  // sampled chunk heights and thermal passes agree
  // across the two trees' world.js, and the tint pass writes the same
  // colours and upload flags as the baseline's over a scripted warmth
  // sequence, while its skipped faces are counted.
  let worldSame = false, heightsSame = false;
  try {
    // Consumer re-pin (EE 3043, ship 19 composition): B-c (row 65) legitimately
    // changed world.js after BA-3 shipped, inside the marked GRAIN-WORLD block
    // only (PIN-GRAIN-10 proves the same on its side). The guard's byte-identity
    // leg now reads: world.js with the GRAIN-WORLD block removed is
    // byte-identical to the baseline's — the same claim, with the named changer
    // carved out, at the same strength.
    const stripGrain = (t) => { const i = t.indexOf("\n// GRAIN-WORLD-BEGIN"), e = "// GRAIN-WORLD-END\n", j = t.indexOf(e); return (i < 0 || j < i) ? t : t.slice(0, i) + t.slice(j + e.length); };
    // Consumer re-pin (EE 3051, ship 20): outside the GRAIN block, world.js
    // stands in exactly one of two byte-accounted states — the baseline's own
    // bytes (the fail-on-baseline run) or the M2-stacked world (sha
    // 73187fed..., M2 batch 1 the named second changer, its bytes accounted
    // by PIN-M2's guards and PIN-GRAIN-10's re-pin). Any third state fails.
    // Consumer re-pin (EE 3058, ship 22): a third byte-accounted state —
    // the M2+WATER-stacked world (sha 61806109..., EE 3044 WATER the
    // named third changer, its bytes accounted by PIN-WATER-1..6, the P10/P9
    // world-sha re-pins and PIN-GRAIN-10's re-pin). Any fourth state fails.
    // Consumer re-pin (EE 3063, ship 23): a fourth byte-accounted state —
    // the M2+WATER+WHISTLER-stacked world (sha 66789b29..., EE 3044
    // WHISTLER-REWORK the named fourth changer, its bytes accounted by
    // PIN-WHISTLER-1..5, the P10/P9 world-sha re-pins and PIN-GRAIN-10's
    // re-pin). Composition note: the producer's
    // region-comparison form of this leg was NOT taken — its premise (only
    // the Whistler delta differs from the baseline) does not hold on the
    // composed stack; the state enumeration keeps the guard byte-exact.
    // Consumer re-pin (EE 3068, ship 25): a fifth byte-accounted state —
    // the M2+WATER+WHISTLER+GUARDIAN-stacked world (sha 553d50ab...,
    // EE 3049 GUARDIAN-DORMANCY the named fifth changer, its bytes
    // accounted by PIN-GUARDIAN-1..9, the P10/P9 world-sha re-pins and
    // PIN-GRAIN-10's re-pin). Any sixth state fails. Composition note:
    // the producer's region-comparison form of this leg was NOT taken
    // (same reason as ship 23) — the state enumeration keeps the
    // guard byte-exact.
    // Producer re-pin (EE 3454): a sixth byte-accounted state —
    // the M2+WATER+WHISTLER+GUARDIAN+SEAS-stacked world (sha a0d344a2...,
    // EE 3454 SEAS-IN-EVERY-REALM the named sixth changer, its bytes
    // accounted by PIN-WATER-1..6, PIN-WATER-SEA-SET, the P10/P9 world-sha
    // re-pins and PIN-GRAIN-10's re-pin). Any seventh state fails.
    // DARK-BASE (EE 3051) named re-pin, composed at ship 28: the DARKBASE block
    // (world.js, after L6-WORLD-END) is stripped before the grain strip; the
    // five-state enumeration below then stands as recorded.
    // BOSS-IMMUNITY restore (Grok/xAI lane): the marked BOSS-IMMUNITY block is restored to the shipped
    // gate (restoreBoss) between the DARK-BASE strip and the grain strip; the six-state enumeration stands.
    const restoreBoss = (t) => { const i = t.indexOf("// BOSS-IMMUNITY-BEGIN\n"), e = "// BOSS-IMMUNITY-END\n", j = t.indexOf(e); return (i < 0 || j < i) ? t : t.slice(0, i) + "export function guardianStrikeDamage(m, opts = {}) {\n  const base = opts.damage ?? 1;\n  if (!m || m.kind !== \"guardian\") return base;\n  const exposed = !!(m.boss && m.boss.state === \"exposed\");\n  if (exposed) return base + (opts.charged ? 1 : 0);\n  return opts.charged ? 1 : 0;\n}\n" + t.slice(j + e.length); };
    const stripBore = (t) => { const i = t.indexOf("\n  // BORE-BEGIN"), e = "  // BORE-END\n", j = t.indexOf(e); return (i < 0 || j < i) ? t : t.slice(0, i) + t.slice(j + e.length); }; // EE 4041 BORE named re-pin: the marked BORE block (genChunk bore-interior re-assertion) is stripped before this guard reads; accounted by PIN-BORE-1..3
    const stripTell = (t) => { const mark = "\n// ATTACK-TELL-BEGIN\n", i = t.indexOf(mark), e = "\n// ATTACK-TELL-END\n", j = t.indexOf(e); return (i < 0 || j < i) ? t : t.slice(0, i + 1) + t.slice(j + e.length); }; // AAA wind-up named re-pin (REBASE-49, EE 4883): the marked ATTACK-TELL block is stripped before this byte guard, as PR #49 did for PIN-GRAIN-10
const darkStripped = ((t) => { const i = t.indexOf("\n// ---------- DARK-BASE (EE 3051)"), e = "// DARKBASE-END\n", j = t.indexOf(e); return (i < 0 || j < i) ? t : t.slice(0, i) + t.slice(j + e.length); })(stripTell(readFileSync(new URL("world.js", treeUrl), "utf8")));
    const boreStripped = stripBore(darkStripped); // EE 4041 BORE re-pin composed here
    const strippedSha = createHash("sha256").update(stripGrain(restoreBoss(boreStripped))).digest("hex");
    worldSame = strippedSha === "2380a051341e82ec2960290a8e20ad7d3070061520aef54c8ef6b7d7cf4b80b9" ||
      strippedSha === "73187fed76d5b548a019e71b1c1d93784cccae544e10b644bc8e2c58c8732acd" ||
      strippedSha === "61806109a36b67d3762affc5010f13aeb7638b5a0a8e83a525f80dd9a3957cbb" ||
      strippedSha === "66789b29a27dc80979242b735012cc4074f4bb6d05d6dbd281d4674a2974c3e7" ||
      strippedSha === "553d50aba823d7ec3d336c9f69f1b491008ccdf468db06407eb17d4c4be84c1e" ||
      strippedSha === "a0d344a23297c2b49a7b6e25760660ea44a0f2f56ef684a41ecb79a8d78325f7";
    const WA = await import(new URL("world.js", treeUrl).href), WB = await import(new URL("world.js", baseUrl).href);
    const sa = new WA.Subspace(), sb = new WB.Subspace();
    let same = true;
    for (let x = -24; x < 40 && same; x += 3) for (let z = -24; z < 40; z += 5) {
      for (const r of ["logos", "nova", "workshop"]) {
        if (sa.groundHeightAt(r, x, z) !== sb.groundHeightAt(r, x, z) || WA.isSandBearingAt(sa, r, x, z) !== WB.isSandBearingAt(sb, r, x, z)) { same = false; break; }
      }
    }
    const fa = WA.newThermalField(), fb = WB.newThermalField();
    for (let i = 0; i < 30 && same; i++) {
      const x = 4.5 + (i % 7), z = 2.5 + (i % 5);
      WA.thermalTick(fa, sa, "logos", x, z); WB.thermalTick(fb, sb, "logos", x, z);
      if (JSON.stringify([...fa.cells]) !== JSON.stringify([...fb.cells])) same = false;
    }
    heightsSame = same && fa.cells.size > 0;
  } catch (e) { heightsSame = false; }
  pin("PIN-BA3-3", safe(() => {
    const a = tintRun(game, true), b = tintRun(base, false);
    const counted = game.includes("xsSandWork") ? a.work && a.work.unwritten > 0 : true;
    return worldSame && heightsSame && a.trace === b.trace && counted;
  }));
  return { pins, failed: pins.filter((p) => !p.ok).map((p) => p.id) };
}

// Standalone: node ba3-pins.mjs [treeDir] — runs the pins on treeDir
// (default: this tree) against pristine ../demo320.
if (import.meta.url === new URL(process.argv[1], "file://").href || process.argv[1].endsWith("ba3-pins.mjs")) {
  const here = new URL("./", import.meta.url);
  const tree = process.argv[2] ? new URL(process.argv[2].replace(/\/?$/, "/"), "file://" + process.cwd() + "/") : here;
  const baseUrl = new URL("../demo320/", here);
  if (!existsSync(new URL("game3.js", baseUrl))) { console.log("baseline demo320 absent"); process.exit(2); }
  const r = await ba3Pins(tree, baseUrl);
  for (const p of r.pins) console.log(`${p.ok ? "HOLD" : "FAIL"}  ${p.id}`);
}
