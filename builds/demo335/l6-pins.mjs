// l6-pins.mjs — PIN-L6-* and PIN-NOC-* (L6 "The Breathing Day" + NOCTURNAL ENEMIES, EE 2972).
// Pure state assertions against a build tree's world.js + game3.js: no screenshots, no browser.
//   runL6(treeUrl) -> { pins: [{ id, ok, note }] }   (one named entry per pin)
//   node l6-pins.mjs <treeDir>   prints the truth table — used for the fail-on-baseline run against
//                                 PRISTINE demo316 (no file is added to demo316; the pins live here).
// A tree that lacks the mechanism (the baseline) fails the phase and nocturnal pins BY NAME, because each
// pin names a function or property that does not exist there; the guard pins (lightFor identity, the
// existing seams) hold on both — they are the record that the record is pinned.
import { readFileSync } from "node:fs";
import { pathToFileURL, fileURLToPath } from "node:url";
import { deepStrictEqual } from "node:assert";

const fnv = (s) => { let h = 0x811c9dc5; for (let i = 0; i < s.length; i++) { h ^= s.charCodeAt(i); h = Math.imul(h, 0x01000193) >>> 0; } return h >>> 0; };
const LIGHTFOR_DIGEST = 2443478743, LIGHTFOR_TEXT_FNV = 1441460834, LIGHTFOR_TEXT_LEN = 611; // demo316's lightFor, the pinned record
const NORMALS = [[1, 0, 0], [-1, 0, 0], [0, 1, 0], [0, -1, 0], [0, 0, 1], [0, 0, -1]];
const ROSTER_IN_NAMES = ["flicker", "mesa", "pillar", "thicket", "whistler", "withe"];
const ROSTER_IN_KINDS = ["flicker", "mesa", "pillar", "thicket", "withe"];
const DAY_TABLE = { flicker: "sluggish", withe: "sleep", thicket: "sluggish", pillar: "sleep", mesa: "withdraw" }; // flicker: Will EE 2978 ruling (sluggish, not sleep) applied at composition
const OUT_KINDS = ["guardian", "bouncer", "surface", "smallone", "bracehold", "undercut", "stratum", "bloom", "pale", "reach", "wisp"];
const EE_DAWN = 2832, EE_DAY = 2833, EE_DUSK = 2834, EE_NIGHT = 2835;
const near = (a, b, e = 1e-9) => Math.abs(a - b) <= e;

export async function runL6(treeUrl) {
  const base = new URL("./", treeUrl);
  const W = await import(new URL("./world.js", base).href);
  const wSrc = readFileSync(new URL("./world.js", base), "utf8");
  const gSrc = readFileSync(new URL("./game3.js", base), "utf8");
  let identity = null; try { identity = await import(new URL("./identity.js", base).href); } catch (e) { identity = null; }
  const pins = [];
  const pin = (id, fn) => { let ok = false, note = ""; try { ok = !!fn(); } catch (e) { ok = false; note = String(e && e.message || e).slice(0, 120); } pins.push({ id, ok, note }); };
  const realms = W.REALMS.map((r) => r.id);
  const has = (...names) => names.every((n) => typeof W[n] === "function" || typeof W[n] === "object" || typeof W[n] === "number");
  const ph = (ee) => W.lightPhaseFor(ee);
  const pl = (r, ee) => W.phasedLightFor(r, ee);

  pin("PIN-L6-a: lightPhaseFor(EE).c == EE mod 4 over a spread of EEs; pure (n, n+1, n: first and third deep-equal); epochEE counts the stamp's epoch (and equals identity.js's currentEE)", () => {
    if (!has("lightPhaseFor", "epochEE")) return false;
    for (const n of [1, 2, 3, 4, 5, 100, 2832, 2833, 2834, 2835, 2972, 2973, 3001, 123456]) {
      if (ph(n).c !== n % 4) return false;
      const a = ph(n), b = ph(n + 1), c = ph(n);
      deepStrictEqual(a, c);
      if (b.c !== (n + 1) % 4) return false;
    }
    const before = JSON.stringify([ph(7), pl("nova", 7)]);
    ph(8); pl("ashfall", 9); ph(7);
    if (JSON.stringify([ph(7), pl("nova", 7)]) !== before) return false;
    const I = identity; if (I) for (const ms of [1795327200 * 1000, (1795327200 + 5000) * 1000, 1796575938 * 1000]) if (W.epochEE(ms) !== I.currentEE(ms)) return false; // one clock: identity.js's currentEE and world.js's epochEE agree
    return W.epochEE(1795327200 * 1000) === 1 && W.epochEE((1795327200 + 420) * 1000) === 2 && W.epochEE((1795327200 + 419) * 1000) === 1;
  });

  pin("PIN-L6-b: named EEs 2832/2833/2834/2835 walk the whole cycle (dawn, day, dusk, night) with the designed factors, in every realm", () => {
    if (!has("lightPhaseFor", "phasedLightFor", "duskVariantFor")) return false;
    const d = ph(EE_DAWN), y = ph(EE_DAY), k = ph(EE_DUSK), n = ph(EE_NIGHT);
    if (!(d.c === 0 && d.sunFactor === 0.2 && d.nightFactor === 0 && d.skyMix === 0.5 && d.azimuthOffset === -5)) return false;
    if (!(y.c === 1 && y.sunFactor === 1.0 && y.nightFactor === 0 && y.skyMix === 1 && y.azimuthOffset === 5)) return false;
    if (!(k.c === 2 && k.sunFactor === 0.2 && k.nightFactor === 0 && k.azimuthOffset === 5)) return false;
    if (!(n.c === 3 && n.sunFactor === 0 && n.nightFactor === 1 && n.lampFactor === 1.6 && n.glowFactor === 1.5 && n.moonFactor === 0.18)) return false;
    for (const r of realms) {
      const rec = W.lightFor(r), D = pl(r, EE_DAWN), Y = pl(r, EE_DAY), K = pl(r, EE_DUSK), N = pl(r, EE_NIGHT);
      if (Y.palette !== "record" || Y.fogColor !== rec.fogColor || Y.hemiSky !== rec.hemiSky || Y.hemiGround !== rec.hemiGround) return false; // day: the record whole
      if (D.palette !== "dawn" || D.hemiSky !== W.mixHex(N.hemiSky, rec.hemiSky, 0.5) || D.fogColor !== W.mixHex(N.fogColor, rec.fogColor, 0.5)) return false; // dawn: halfway night -> record
      const dv = W.duskVariantFor(r);
      if (K.palette !== "dusk" || K.fogColor !== dv.fogColor || K.hemiSky !== dv.hemiSky || K.hemiGround !== dv.hemiGround) return false; // dusk: the realm's dusk variant
      if (K.fogColor === D.fogColor && K.hemiSky === D.hemiSky) return false; // dawn and dusk differ in colour
      if (N.palette !== "night" || N.nightFactor !== 1 || N.lampFactor !== 1.6 || N.glowFactor !== 1.5) return false;
      if (!near(N.fogNear, rec.fogNear * 0.8) || !near(N.fogFar, rec.fogFar * 0.8)) return false; // night fog x0.8
    }
    return true;
  });

  pin("PIN-L6-c: phased sun intensity == record x sunFactor at c=0,1,2; at c=3 the sun is 0 and the moon is 0.18 x the record's sun, direction the antipode, colour mixed halfway to the hemi sky", () => {
    if (!has("phasedLightFor", "phasedAppliedLight")) return false;
    for (const r of realms) {
      const rec = W.lightFor(r);
      for (const ee of [EE_DAWN, EE_DAY, EE_DUSK]) if (!near(pl(r, ee).sunI, rec.sunI * ph(ee).sunFactor, 1e-9)) return false;
      const N = pl(r, EE_NIGHT);
      if (N.sunI !== 0 || !near(N.moonI, 0.18 * rec.sunI, 1e-9)) return false;
      if (N.moonPosition.some((v, i) => v !== 0 - rec.sunPosition[i])) return false;
      if (N.sunPosition.some((v, i) => v !== N.moonPosition[i])) return false; // the shading direction at night IS the moon
      if (N.moonColor !== W.mixHex(rec.sunColor, rec.hemiSky, 0.5)) return false;
      const A = W.phasedAppliedLight(r, EE_NIGHT);
      if (!near(A.sunI, 0.18 * rec.sunI, 1e-9) || A.sunColor !== N.moonColor) return false; // the one directional light carries the moon
    }
    return true;
  });

  pin("PIN-L6-d: applyLamp for a fixed fox is 1.6x at c=3 vs c=1 (ratio in [1.55,1.65]); the factor is exactly 1.0 at c=0, 1, 2", () => {
    if (!has("lightPhaseFor")) return false;
    const a = gSrc.indexOf("function lampIntensity()"), b = gSrc.indexOf("function toggleLamp()");
    if (a < 0 || b < a) return false;
    const mk = new Function("ladderLampBonuses", "eco", "state", `let lampLight = { intensity: 0, distance: 0, angle: 0 }; let l6LampFactor = 1;\n${gSrc.slice(a, b)}\nreturn { applyLamp, lampLight, set: (v) => { l6LampFactor = v; } };`);
    const env = mk(() => ({ intensity: 0.5, distance: 8, angle: 0.1 }), {}, { lamp: true, charms: { bright: false } });
    const out = (ee) => { env.set(ph(ee).lampFactor); env.applyLamp(); return env.lampLight.intensity; };
    const i1 = out(EE_DAY), i3 = out(EE_NIGHT), i0 = out(EE_DAWN), i2 = out(EE_DUSK);
    const ratio = i3 / i1;
    return ratio >= 1.55 && ratio <= 1.65 && ph(EE_DAY).lampFactor === 1 && ph(EE_DAWN).lampFactor === 1 && ph(EE_DUSK).lampFactor === 1 && i0 === i1 && i2 === i1;
  });

  pin("PIN-L6-e0 (guard): lightFor is byte-identical to demo316's — outputs digest and function text — the record is pinned", () => {
    const ids = [...W.REALMS.map((r) => r.id), "workshop", "blade-guide", "jenny-codex", "nowhere"];
    if (fnv(JSON.stringify(ids.map((id) => W.lightFor(id)))) !== LIGHTFOR_DIGEST) return false;
    const a = wSrc.indexOf("export function lightFor("), b = wSrc.indexOf("\n}\n", a) + 3, t = wSrc.slice(a, b);
    return fnv(t) === LIGHTFOR_TEXT_FNV && t.length === LIGHTFOR_TEXT_LEN;
  });

  pin("PIN-L6-e: with the phase system present lightFor is untouched; the phased record is constant within an EE; every rollover changes >=1 of {sunFactor, skyMix/palette, nightFactor}", () => {
    if (!has("phasedLightFor", "epochEE")) return false; // the system must be present for the statement to be about it
    const ids = [...W.REALMS.map((r) => r.id), "workshop", "blade-guide", "jenny-codex", "nowhere"];
    if (fnv(JSON.stringify(ids.map((id) => W.lightFor(id)))) !== LIGHTFOR_DIGEST) return false;
    const t0 = (1795327200 + (EE_DAY - 1) * 420) * 1000 + 1000;
    if (W.epochEE(t0) !== EE_DAY || W.epochEE(t0 + 419000 - 1000) !== EE_DAY) return false;
    for (const r of realms) deepStrictEqual(pl(r, W.epochEE(t0)), pl(r, W.epochEE(t0 + 418000)));
    for (let ee = 2800; ee < 3100; ee++) {
      const x = ph(ee), y = ph(ee + 1), px = pl("nova", ee), py = pl("nova", ee + 1);
      if (x.sunFactor === y.sunFactor && x.skyMix === y.skyMix && x.nightFactor === y.nightFactor && px.palette === py.palette) return false;
    }
    return true;
  });

  pin("PIN-L6-f: L1 preserved under phase — the best-azimuth face outshines its opposite at all four steps, in every realm", () => {
    if (!has("phasedLightFor")) return false;
    const fm = gSrc.match(/function sunTrueFaceShades\(sunPosition\) \{[\s\S]*?\n\}\n/), cs = gSrc.match(/const SUNTRUE_FLOOR = [^;]+;/);
    if (!fm || !cs) return false;
    const fn = new Function("FACES", `${cs[0]}\n${fm[0]}\nreturn sunTrueFaceShades;`)(NORMALS.map((dir) => ({ dir })));
    const side = [0, 1, 4, 5];
    for (const r of realms) for (const ee of [EE_DAWN, EE_DAY, EE_DUSK, EE_NIGHT]) {
      const L = pl(r, ee), sh = fn(L.sunPosition).shade;
      const az = L.azimuthDeg * Math.PI / 180, h = [Math.cos(az), Math.sin(az)];
      let best = side[0], bd = -Infinity;
      for (const f of side) { const d = NORMALS[f][0] * h[0] + NORMALS[f][2] * h[1]; if (d > bd) { bd = d; best = f; } }
      if (!(sh[best] > sh[best ^ 1])) return false;
    }
    return true;
  });

  pin("PIN-L6-w (wiring): the phase rides the applied-light seam; the view re-derives at realm entry and EE rollover only (a clock compare per frame, never a per-frame re-derivation); lightFor still unedited; no new light source", () => {
    const va = gSrc.indexOf("function viewLight("), vb = gSrc.indexOf("function osPrefersLight");
    const vl = gSrc.slice(va, vb);
    const sp = gSrc.slice(gSrc.indexOf("function stepPhase("), gSrc.indexOf("// L6-GAME-END"));
    const callers = (gSrc.match(/stepPhase\(/g) || []).length; // the definition + the one frame-loop call
    return vl.includes("phasedAppliedLight(realmId, phaseEE)") && vl.includes("workshopPalette(state.workshopLights)") &&
      /function stepPhase\(now\) \{\n  if \(epochEE\(\) === phaseEE\) return;/.test(sp) && sp.includes("applyRealmPalette(state.realm)") &&
      callers === 2 && gSrc.includes("function stepAtmosphere(now) {\n  if (!motePts) buildMotes();\n  stepPhase(now);") &&
      /function applyRealmPalette\(realmId\) \{\n  const pal = viewPalette\(realmId\);\n  l6SyncPhase\(\);/.test(gSrc) &&
      gSrc.includes("fogBaseNear = light.fogNear * fogScale75; fogBaseFar = light.fogFar * fogScale75;") &&
      gSrc.includes("updateSkyForPalette(phasedSkyPalette(pal, light))") && gSrc.includes("lampIntensity() * (typeof l6LampFactor") &&
      (gSrc.match(/new THREE\.DirectionalLight\(/g) || []).length === 3 && (gSrc.match(/new THREE\.(PointLight|SpotLight)\(/g) || []).length === 5;
  });

  pin("PIN-L6-glow (wiring): L3's pool intensity write exists in demo316's form and multiplies by glowFactor (1.5 at night)", () => {
    return gSrc.includes("s.light.intensity = GLOW_BASE_INTENSITY[s.block] * glowSizeGain(s.n) * glowIntensity(s.block, tick, s.phase) * s.gain * (typeof l6GlowFactor") &&
      gSrc.includes("l6GlowFactor = ph.glowFactor");
  });

  // ---- nocturnal ----
  pin("PIN-NOC-1 (roster): the nocturnal kinds are exactly the roster {whistler, flicker, withe, thicket, pillar, mesa} (whistler and flicker are the one kind id `flicker`); one dayBehavior each; eyeShine hex == the kind's eye-table hex; the 11 OUT kinds carry none", () => {
    if (!has("NOCTURNAL_KINDS", "NOCTURNAL_ROSTER", "nocturnalRecordFor")) return false;
    const names = Object.keys(W.NOCTURNAL_ROSTER).sort(), kinds = Object.keys(W.NOCTURNAL_KINDS).filter((k) => W.NOCTURNAL_KINDS[k].nocturnal === true).sort();
    if (JSON.stringify(names) !== JSON.stringify(ROSTER_IN_NAMES) || JSON.stringify(kinds) !== JSON.stringify(ROSTER_IN_KINDS)) return false;
    if (Object.values(W.NOCTURNAL_ROSTER).some((k) => !W.NOCTURNAL_KINDS[k])) return false;
    for (const k of kinds) {
      const r = W.NOCTURNAL_KINDS[k];
      if (!["sleep", "withdraw", "sluggish"].includes(r.dayBehavior) || r.nightSurge !== W.NOCTURNAL_SURGE) return false;
      if (r.eyeShine.hex !== W.SCENT_COLORS[k] || typeof r.eyeShine.factor !== "number") return false;
    }
    if (new Set(kinds.map((k) => W.NOCTURNAL_KINDS[k].eyeShine.hex)).size !== kinds.length) return false; // distinct where the eye table is distinct
    if (JSON.stringify([...W.NOCTURNAL_OUT].sort()) !== JSON.stringify([...OUT_KINDS].sort())) return false;
    if (!OUT_KINDS.every((k) => !W.NOCTURNAL_KINDS[k] && W.nocturnalRecordFor(k) === null)) return false;
    // BIOLUM (EE 3007) supersedes the data-only clause: Will's EE 3007 direction names L4's eyeShine hook as
    // bioluminescence's eyes component, so the view now reads it — ONLY inside the pure BIOLUM block (biolumBodyRecipe).
    const bB = gSrc.indexOf("// BIOLUM-BEGIN"), bE = gSrc.indexOf("// BIOLUM-END");
    const outside = bB >= 0 && bE > bB ? gSrc.slice(0, bB) + gSrc.slice(bE) : gSrc;
    return !/eyeShine/.test(outside); // outside the BIOLUM block the hook stays unread
  });

  pin("PIN-NOC-2 (wake/sleep at c boundaries): sleepers rest by day and wake at the rollover into c=2; withdraw leaves the unengaged and keeps the engaged; sluggish kinds take the slug; no transition at a non-boundary step", () => {
    if (!has("nocturnalStateFor", "NOCTURNAL_DAY_SLUG") || typeof W.Subspace !== "function") return false;
    for (const k of ROSTER_IN_KINDS) {
      const beh = DAY_TABLE[k];
      let prev = null;
      for (let ee = 2832; ee < 2848; ee++) {
        const st = W.nocturnalStateFor(k, ee), c = ee % 4;
        if (c === 0 || c === 1) {
          if (st.awake !== (beh === "sluggish") ) return false;
          if (beh === "sleep" && !(st.resting && st.accelFactor === 0)) return false;
          if (beh === "withdraw" && !(st.withdrawing && !st.resting)) return false;
          if (beh === "sluggish" && !(st.accelFactor === W.NOCTURNAL_DAY_SLUG && st.fightClockRate === W.NOCTURNAL_DAY_SLUG && !st.resting && !st.withdrawing)) return false;
        } else if (!(st.awake && !st.resting && !st.withdrawing && st.accelFactor === 1)) return false;
        if (prev && prev.c === c) deepStrictEqual(prev, st); // c unchanged => state unchanged
        prev = st;
      }
    }
    const run = (kind, ee, opts = {}) => {
      const s = new W.Subspace(); s.setPhaseEE(ee);
      for (let sy = 0; sy < 2; sy++) for (let sx = 0; sx < 2; sx++) s.getScroll("nova", sx, sy);
      s.monsters.length = 0;
      const m = s.spawnMonster("nova", opts.far ? 60 : 14, opts.far ? 60 : 10, kind);
      if (opts.engaged) m.engaged = true;
      const x0 = m.px, y0 = m.py;
      for (let i = 0; i < 12; i++) s.tick({ realmId: "nova", bx: 21, bz: 21 });
      const q = s.monsters.find((o) => o.id === m.id);
      return q ? { present: true, engaged: q.engaged, moved: q.px !== x0 || q.py !== y0, ft: q.fightTicks } : { present: false };
    };
    for (const k of ["withe", "pillar"]) { // sleep: in place, no engage, no fight clock by day; awake at dusk (flicker left this list at composition: EE 2978 ruling — sluggish, checked with thicket below)
      const d = run(k, EE_DAY), n = run(k, EE_DUSK);
      if (!(d.present && !d.engaged && !d.moved && d.ft === 0) || !(n.present && n.engaged && n.moved)) return false;
    }
    const mu = run("mesa", EE_DAY, { far: true }), me = run("mesa", EE_DAY, { engaged: true }), mn = run("mesa", EE_DUSK, { far: true });
    if (mu.present || !me.present || !mn.present) return false; // withdraw: the unengaged leaves, the engaged fights on, dusk keeps it
    const th = run("thicket", EE_DAY), tn = run("thicket", EE_DUSK);
    const fl = run("flicker", EE_DAY), fn = run("flicker", EE_DUSK);
    return th.present && th.engaged && tn.engaged && th.ft > 0 && th.ft < tn.ft && // sluggish: engages, its fight clock kindles at half rate
      fl.present && fl.engaged && fn.engaged && fl.ft > 0 && fl.ft < fn.ft; // flicker likewise sluggish by day (EE 2978 ruling)
  });

  pin("PIN-NOC-3 (surge bounds): at c=2,3 accel == min(accel x 1.25, 2.0) and strike damage == base x 1.25; surge is exactly 1.0 at c=0,1; every OUT kind's accel and damage are identical at all four phases", () => {
    if (!has("nocturnalAccelFor", "nocturnalDamageFor", "NOCTURNAL_SURGE")) return false;
    if (W.NOCTURNAL_SURGE !== 1.25 || W.NOCTURNAL_DAY_SLUG !== 0.5) return false;
    for (const k of ROSTER_IN_KINDS) {
      const base = W.MONSTER_ACCEL[k] ?? 1.0;
      for (const ee of [EE_DUSK, EE_NIGHT]) {
        if (W.nocturnalAccelFor(k, base, ee) !== Math.min(base * 1.25, 2.0) || W.nocturnalDamageFor(k, 2, ee) !== 2 * 1.25) return false;
        if (W.nocturnalAccelFor(k, base, ee) > 2.0 + 1e-12) return false;
      }
      for (const ee of [EE_DAWN, EE_DAY]) if (W.nocturnalStateFor(k, ee).surge !== 1 || W.nocturnalDamageFor(k, 2, ee) !== 2) return false;
    }
    if (W.nocturnalAccelFor("flicker", 2.0, EE_NIGHT) !== 2.0 || W.nocturnalAccelFor("withe", 2.0, EE_DUSK) !== 2.0) return false; // the clamp: never above the shipped spool ceiling
    for (const k of OUT_KINDS) for (const ee of [EE_DAWN, EE_DAY, EE_DUSK, EE_NIGHT]) {
      const base = W.MONSTER_ACCEL[k] ?? 1.0, st = W.nocturnalStateFor(k, ee);
      if (W.nocturnalAccelFor(k, base, ee) !== base || W.nocturnalDamageFor(k, 3, ee) !== 3 || st.surge !== 1 || st.nocturnal) return false;
    }
    return true;
  });

  pin("PIN-NOC-4 (night calls): IN kinds call in the night variant at c=2,3; the whistler's call is silent at c=0,1 and sounds at c=2,3; OUT kinds' calls are phase-invariant; the view wires the call mode", () => {
    if (!has("nocturnalStateFor")) return false;
    for (const k of ROSTER_IN_KINDS) for (const ee of [EE_DUSK, EE_NIGHT]) if (W.nocturnalStateFor(k, ee).call !== "night") return false;
    for (const ee of [EE_DAWN, EE_DAY]) if (W.nocturnalStateFor("flicker", ee).call !== "silent") return false; // the Whistler: night-only
    for (const k of ["withe", "thicket", "pillar", "mesa"]) for (const ee of [EE_DAWN, EE_DAY]) if (W.nocturnalStateFor(k, ee).call !== "day") return false;
    for (const k of OUT_KINDS) for (const ee of [EE_DAWN, EE_DAY, EE_DUSK, EE_NIGHT]) if (W.nocturnalStateFor(k, ee).call !== "day") return false;
    return gSrc.includes("sfx.voiceMode = nocturnalStateFor(m.kind, phaseEE).call;") && gSrc.includes('if (callMode === "silent") return;') &&
      gSrc.includes('const wCall = nocturnalStateFor(m.kind, phaseEE).call;') && gSrc.includes('else if (wCall !== "silent") sfx.whistlerWhistle();') &&
      W.NOCTURNAL_NIGHT_REGISTER === 0.75;
  });

  pin("PIN-NOC-5 (day behaviour per kind): whistler/flicker (one kind id) SLUGGISH by day (Will's EE 2978 ruling: the design §3 flicker row as written; the producer's sleep choice under FLAG-WHISTLER-IS-FLICKER was overruled at composition; the night-only call stands), withe sleep, thicket sluggish, pillar sleep, mesa withdraw", () => {
    if (!has("NOCTURNAL_KINDS")) return false;
    for (const [k, b] of Object.entries(DAY_TABLE)) if (W.NOCTURNAL_KINDS[k]?.dayBehavior !== b) return false;
    return W.NOCTURNAL_ROSTER.whistler === "flicker" && W.NOCTURNAL_ROSTER.flicker === "flicker" && W.NOCTURNAL_KINDS[W.NOCTURNAL_ROSTER.whistler].dayBehavior === "sluggish";
  });

  pin("PIN-NOC-7 (purity): nocturnal state is a pure function of (kind record, EE) — same EE, same record; no module state mutated between calls; non-nocturnal kinds are the identity", () => {
    if (!has("nocturnalStateFor", "NOCTURNAL_KINDS")) return false;
    const snap = JSON.stringify(W.NOCTURNAL_KINDS);
    for (const k of [...ROSTER_IN_KINDS, ...OUT_KINDS, "husk", "moss"]) for (const ee of [2832, 2833, 2834, 2835, 2972]) {
      const a = W.nocturnalStateFor(k, ee); W.nocturnalStateFor(k, ee + 1); W.nocturnalAccelFor(k, 1, ee + 2); const b = W.nocturnalStateFor(k, ee);
      deepStrictEqual(a, b);
    }
    for (const k of ["husk", "moss", ...OUT_KINDS]) {
      const n = W.nocturnalStateFor(k, 2834), b = W.nocturnalStateFor(k, null);
      if (n.nocturnal || n.surge !== 1 || n.accelFactor !== 1 || n.awake !== true || b.surge !== 1) return false;
    }
    const noClock = W.nocturnalStateFor("flicker", null);
    return JSON.stringify(W.NOCTURNAL_KINDS) === snap && noClock.surge === 1 && noClock.awake === true && noClock.call !== "silent";
  });

  return { pins };
}

if (process.argv[1] && fileURLToPath(import.meta.url) === process.argv[1]) {
  const dir = process.argv[2] || ".";
  const url = pathToFileURL(new URL(dir.endsWith("/") ? dir : dir + "/", pathToFileURL(process.cwd() + "/")).pathname + "x");
  const r = await runL6(url);
  console.log(`tree ${dir}`);
  for (const p of r.pins) console.log(`${p.ok ? "HOLDS" : "FAILS"}  ${p.id.split(":")[0]}${p.note ? "  [" + p.note + "]" : ""}`);
}
