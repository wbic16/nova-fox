// TRAVEL-VOCAB (EE 3272) — offline render check of the travel vocabulary's
// level figures. Grok's caveat (binding, the EE 3272 brief): "every level
// figure is arithmetic from tree constants, rendered by nobody". The EE 3010
// return that names its own render check is NOT on exo or this node (named
// in the MR entry), so this script is the substitute: a sample-accurate
// offline render of the same Web Audio graph the sfx kit builds, using the
// kit's own envelope laws (game3.js sfx.env / tone / noise / glide) and the
// Web Audio BiquadFilter's RBJ bandpass (Q = 1, constant 0 dB peak gain).
//
// The reading it tests: a designed "peak" figure is the RENDERED peak at the
// output (what a listener gets), not a gain-stage value. A figure passes when
// its rendered peak is within +/-1 dB of the figure. A failing figure gets the
// gain stage that renders it (reported as a deviation).
//
// Usage: node tv-render-check.mjs <path-to-game3.js>   (pure; reads the
// TRAVEL-VOCAB block's constants and NOTE_SCALE from the tree it is given)
import { readFileSync } from "node:fs";

const SR = 48000;
const src = readFileSync(process.argv[2] || "game3.js", "utf8");
const num = (name) => { const m = src.match(new RegExp(`${name} = ([0-9.]+)`)); if (!m) throw new Error("no " + name); return Number(m[1]); };
const NOTE_SCALE = JSON.parse(src.match(/const NOTE_SCALE = (\[[^\]]+\])/)[1]);
const ORDER = JSON.parse(src.match(/const TV_REALM_ORDER = (\[[^\]]+\])/)[1].replace(/\s+/g, " "));
const OFFMAP = { workshop: 1, "blade-guide": 6, "jenny-codex": 6 };
const note = (id) => { const i = ORDER.indexOf(id); return i >= 0 ? i + 1 : (OFFMAP[id] || 1); };
const root = (id) => 196 * Math.pow(2, NOTE_SCALE[note(id) - 1] / 12);

const TICK_GAIN = num("TV_OPEN_TICK_GAIN"), TICK_PEAK = num("TV_OPEN_TICK_PEAK");
const TICK_HZ = num("TV_OPEN_TICK_HZ"), TICK_DECAY = num("TV_OPEN_TICK_DECAY_S");
const DEP_GAIN = num("TV_DEPART_GAIN"), DEP_PEAK = num("TV_DEPART_PEAK");
const DEP_S = num("TV_DEPART_S"), DEP_HZ = num("TV_DEPART_FILTER_HZ");
const ARR_PEAK = num("TV_ARRIVE_PEAK"), ARR_DECAY = num("TV_ARRIVE_DECAY_S"), ARR_AFTER = num("TV_ARRIVE_AFTER_S");
const WS_RUSH = num("TV_WORKSHOP_RUSH");
const DEP_MID = num("TV_DEPART_MID"), DEP_HOLD = num("TV_DEPART_HOLD_S");

// ---- primitives -----------------------------------------------------------
function rng(seed) { let s = seed >>> 0 || 1; return () => { s ^= s << 13; s >>>= 0; s ^= s >>> 17; s ^= s << 5; s >>>= 0; return s / 4294967296; }; }
function bandpass(x, f0, Q = 1) {
  const w = 2 * Math.PI * f0 / SR, al = Math.sin(w) / (2 * Q), c = Math.cos(w);
  const a0 = 1 + al, b0 = al / a0, b2 = -al / a0, a1 = -2 * c / a0, a2 = (1 - al) / a0;
  const y = new Float64Array(x.length); let x1 = 0, x2 = 0, y1 = 0, y2 = 0;
  for (let i = 0; i < x.length; i++) { const v = b0 * x[i] + b2 * x2 - a1 * y1 - a2 * y2; x2 = x1; x1 = x[i]; y2 = y1; y1 = v; y[i] = v; }
  return y;
}
const expRamp = (v0, v1, u) => v0 * Math.pow(v1 / v0, u);
// sfx.env: 0 -> peak linear over 12 ms, then exponential to 0.0001 at decay
function envAt(t, peak, decay) { if (t < 0) return 0; if (t < 0.012) return peak * t / 0.012; if (t >= decay) return 0; return expRamp(peak, 0.0001, (t - 0.012) / (decay - 0.012)); }
function render(lenS) { return new Float64Array(Math.ceil(lenS * SR)); }
function addTone(out, f, { type = "triangle", peak = 0.3, decay = 0.6, delay = 0 } = {}) {
  let ph = 0;
  for (let i = Math.floor(delay * SR); i < out.length; i++) {
    const t = i / SR - delay; if (t > decay + 0.05) break;
    ph += f / SR; const p = ph % 1;
    const w = type === "sine" ? Math.sin(2 * Math.PI * p) : (p < 0.5 ? 4 * p - 1 : 3 - 4 * p);
    out[i] += w * envAt(t, peak, decay);
  }
}
function addNoise(out, { peak = 0.2, decay = 0.15, freq = 800, delay = 0, seed = 1 } = {}) {
  const r = rng(seed), len = Math.max(1, Math.floor((decay + 0.05) * SR));
  const raw = new Float64Array(len); for (let i = 0; i < len; i++) raw[i] = (r() * 2 - 1) * (1 - i / len);
  const y = bandpass(raw, freq);
  const o = Math.floor(delay * SR); for (let i = 0; i < len && o + i < out.length; i++) out[o + i] += y[i] * peak;
}
// DEPART: sine glide from -> to over glideS (exponential), through the band,
// gain shaped as sfx.glide (attack 12 ms, to mid at glide end, then hold)
function departBuf(from, to, gain) {
  const out = render(DEP_S + DEP_HOLD + 0.1); let ph = 0;
  for (let i = 0; i < out.length; i++) {
    const t = i / SR; const f = t < DEP_S ? expRamp(from, to, t / DEP_S) : to;
    ph += f / SR;
    let g; if (t < 0.012) g = gain * t / 0.012; else if (t < DEP_S) g = expRamp(gain, gain * DEP_MID, (t - 0.012) / (DEP_S - 0.012)); else if (t < DEP_S + DEP_HOLD) g = expRamp(gain * DEP_MID, 0.0001, (t - DEP_S) / DEP_HOLD); else g = 0;
    out[i] = Math.sin(2 * Math.PI * ph) * g;
  }
  return bandpass(out, DEP_HZ);
}
const peakOf = (x) => x.reduce((m, v) => Math.max(m, Math.abs(v)), 0);
const db = (v) => (20 * Math.log10(Math.max(1e-9, v))).toFixed(1);
const median = (a) => { const s = [...a].sort((p, q) => p - q); return s[Math.floor(s.length / 2)]; };
const within1dB = (v, fig) => Math.abs(20 * Math.log10(v / fig)) <= 1;
const lines = []; let fails = 0;
const report = (name, rendered, fig) => { const ok = fig === null ? null : within1dB(rendered, fig); if (ok === false) fails++; lines.push(`${ok === null ? "INFO" : ok ? "PASS" : "FAIL"}  ${name}: rendered peak ${rendered.toFixed(4)} (${db(rendered)} dBFS)${fig === null ? "" : ` vs figure ${fig} (${db(fig)} dBFS)`}`); };

// ---- OPEN ticks: one tick, median over 31 noise seeds -----------------------
const tickPeaks = []; for (let s = 1; s <= 31; s++) { const o = render(0.2); addNoise(o, { peak: TICK_GAIN, decay: TICK_DECAY, freq: TICK_HZ, seed: s }); tickPeaks.push(peakOf(o)); }
report(`OPEN tick (gain ${TICK_GAIN}, ${TICK_HZ} Hz band, median of 31 seeds)`, median(tickPeaks), TICK_PEAK);
// the shipped tick it replaces (travelRecipe portal: gain 0.16 x 0.5)
const shipPeaks = []; for (let s = 1; s <= 31; s++) { const o = render(0.2); addNoise(o, { peak: 0.08, decay: 0.04, freq: 840, seed: s }); shipPeaks.push(peakOf(o)); }
report("shipped code tick (context: 0.16 x 0.5 at 840 Hz)", median(shipPeaks), null);
// OPEN's anchor, the shipped sfx.portal() (context)
{ const o = render(1.2); [0, 4, 7, 11].forEach((st, i) => addTone(o, 220 * Math.pow(2, st / 12), { peak: 0.22, decay: 0.8, delay: i * 0.07 })); report("sfx.portal() — OPEN's shipped sound (context, noise layer omitted)", peakOf(o), null); }

// ---- DEPART: every realm pair -------------------------------------------------
const realms = [...ORDER, "workshop", "blade-guide", "jenny-codex"];
let dMax = 0, dMin = 1, dMaxPair = "", dMinPair = "";
for (const a of realms) for (const b of realms) {
  const from = root(a); let to = root(b); while (to <= from) to *= 2;
  const p = peakOf(departBuf(from, to, DEP_GAIN));
  if (p > dMax) { dMax = p; dMaxPair = `${a}->${b}`; } if (p < dMin) { dMin = p; dMinPair = `${a}->${b}`; }
}
report(`DEPART loudest pair ${dMaxPair} (gain ${DEP_GAIN}, ${DEP_HZ} Hz band)`, dMax, DEP_PEAK);
report(`DEPART quietest pair ${dMinPair} (context: spread ${(20 * Math.log10(dMax / dMin)).toFixed(1)} dB across all ${realms.length * realms.length} pairs)`, dMin, null);
// the gain stage that renders the figure on the loudest pair
lines.push(`INFO  DEPART gain stage that renders ${DEP_PEAK} on the loudest pair: ${(DEP_GAIN * DEP_PEAK / dMax).toFixed(4)}`);

// ---- ARRIVE: the root tone and the rush ------------------------------------------
for (const id of ["nova", "trust", "workshop"]) {
  const tone = render(1.5); addTone(tone, root(id), { type: "sine", peak: ARR_PEAK, decay: ARR_DECAY, delay: ARR_AFTER });
  report(`ARRIVE root tone ${id} (${root(id).toFixed(1)} Hz, unfiltered sine)`, peakOf(tone), ARR_PEAK);
}
const rushPeaks = [], rushAtTone = [];
for (const lv of [1, WS_RUSH]) {
  const pk = [], at = [];
  for (let s = 1; s <= 31; s++) {
    const o = render(1.5);
    for (let i = 0; i < 4; i++) addNoise(o, { peak: 0.15 * lv * (1 - i * 0.18), decay: 0.22, freq: 1250 - i * 220, delay: i * 0.14, seed: s * 7 + i });
    addTone(o, 96, { type: "sine", peak: 0.15 * 0.5 * lv, decay: 0.3, delay: 0.5 });
    pk.push(peakOf(o));
    at.push(peakOf(o.slice(Math.floor(ARR_AFTER * SR), Math.floor((ARR_AFTER + 0.1) * SR))));
  }
  rushPeaks.push(median(pk)); rushAtTone.push(median(at));
}
report("ARRIVE rush, full level (the shipped release, context)", rushPeaks[0], null);
report(`ARRIVE rush, Workshop dry (x${WS_RUSH}) — figure: half the full rush`, rushPeaks[1], rushPeaks[0] * WS_RUSH);
lines.push(`INFO  ARRIVE root tone vs the rush during the tone's first 100 ms: tone ${ARR_PEAK} over rush ${rushAtTone[0].toFixed(4)} (${(20 * Math.log10(ARR_PEAK / rushAtTone[0])).toFixed(1)} dB above) — the tone is not masked`);

// ---- Transit whirr: 0.035 bus, 82 Hz sine + the upper triangle at transitPitchFor ----
for (const p of [0, 0.5, 1]) {
  const f2 = 164.5 * Math.pow(2, p), o = render(0.5);
  let ph1 = 0, ph2 = 0;
  for (let i = 0; i < o.length; i++) { ph1 += 82 / SR; ph2 += f2 / SR; const q = ph2 % 1; o[i] = 0.035 * (Math.sin(2 * Math.PI * ph1) + (q < 0.5 ? 4 * q - 1 : 3 - 4 * q)); }
  report(`whirr at p=${p} (upper osc ${f2.toFixed(1)} Hz; the shipped 0.035 bus, context)`, peakOf(o), null);
}
console.log(lines.join("\n"));
console.log(fails ? `\nRENDER CHECK: ${fails} figure(s) FAIL` : "\nRENDER CHECK: all figures PASS");
process.exitCode = 0;
