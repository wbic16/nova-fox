// darkbase-pins.mjs — PIN-DARK-* (DARK-BASE, EE 3051: a light floor under base geometry in the dark phases).
// Pure state assertions against a build tree's world.js + game3.js + assets/three.module.js:
// no screenshots, no browser (the l6-pins.mjs precedent).
//   runDarkBase(treeUrl, baselineUrl) -> { pins: [{ id, ok, note }] }
//   node darkbase-pins.mjs <treeDir> [<baselineTreeDir>]   prints the truth table
// The night/dusk pins evaluate the records the played path applies (world.js phasedAppliedLight —
// the viewLight seam's source) through three r160's Lambert irradiance (physical lights, no legacy
// PI), then through world.js darkBaseFloor, the JS transliteration of the shader floor; PIN-DARK-0
// holds the GLSL to that transliteration. A tree without the mechanism (pristine demo326) fails
// PIN-DARK-0/1/2/3 BY NAME (darkBaseFor does not exist there).
import { readFileSync } from "node:fs";
import { pathToFileURL } from "node:url";
import { deepStrictEqual } from "node:assert";

const NORMALS = [[1, 0, 0], [-1, 0, 0], [0, 1, 0], [0, -1, 0], [0, 0, 1], [0, 0, -1]];
const ALBEDOS = [[1, 1, 1], [0.5, 0.4, 0.3], [0.05, 0.2, 0.1], [0.8, 0.1, 0.1], [0.02, 0.02, 0.03]];
const EE_DAWN = 2832, EE_DAY = 2833, EE_DUSK = 2834, EE_NIGHT = 2835;
const R_NIGHT = Math.pow(0.4, 2.2), R_DUSK = Math.pow(0.6, 2.2); // the design note's stated floors
const EPS = 1e-12;
// three r160 ColorManagement: hex (sRGB) -> linear, as THREE.Color.set does.
const s2l = (c) => (c < 0.04045 ? c * 0.0773993808 : Math.pow(c * 0.9478672986 + 0.0521327014, 2.4));
const lin = (hex) => [(hex >> 16) & 255, (hex >> 8) & 255, hex & 255].map((v) => s2l(v / 255));
const Y = (v) => 0.2126 * v[0] + 0.7152 * v[1] + 0.0722 * v[2];
const mul = (a, b) => [a[0] * b[0], a[1] * b[1], a[2] * b[2]];
const unit = (p) => { const l = Math.hypot(p[0], p[1], p[2]) || 1; return [p[0] / l, p[1] / l, p[2] / l]; };

// The graded light a face receives under an applied light record (r160 Lambert, physical):
// (hemi(n) x hemiI + sun x sunI x max(n.d,0)) / PI, per linear channel. Brightness row 1.
function irradiance(light, hemiI, n) {
  const sky = lin(light.hemiSky), gnd = lin(light.hemiGround), sun = lin(light.sunColor);
  const d = unit(light.sunPosition), w = 0.5 * n[1] + 0.5;
  const dot = Math.max(0, n[0] * d[0] + n[1] * d[1] + n[2] * d[2]);
  return [0, 1, 2].map((i) => ((gnd[i] * (1 - w) + sky[i] * w) * hemiI + sun[i] * light.sunI * dot) / Math.PI);
}

export async function runDarkBase(treeUrl, baselineUrl) {
  const base = new URL("./", treeUrl);
  const W = await import(new URL("./world.js", base).href);
  const gSrc = readFileSync(new URL("./game3.js", base), "utf8");
  let threeSrc = ""; try { threeSrc = readFileSync(new URL("./assets/three.module.js", base), "utf8"); } catch (e) { threeSrc = ""; }
  let B = null; if (baselineUrl) { try { B = await import(new URL("./world.js", new URL("./", baselineUrl)).href); } catch (e) { B = null; } }
  const pins = [];
  const pin = (id, fn) => { let ok = false, note = ""; try { ok = !!fn(); } catch (e) { ok = false; note = String(e && e.message || e).slice(0, 140); } pins.push({ id, ok, note }); };
  const realms = W.REALMS.map((r) => r.id);
  const phased = realms.filter((r) => r !== "workshop");
  const need = () => { for (const n of ["darkBaseFor", "darkBaseFloor", "darkBaseDayIrradiance"]) if (typeof W[n] !== "function") throw new Error("no " + n + " in world.js"); };
  // The day irradiance for a face, through the world.js mirror of the GLSL day term.
  const dayIrr = (r, n) => { const d = W.darkBaseFor(r, EE_DAY).day; return W.darkBaseDayIrradiance(lin(d.hemiSky), lin(d.hemiGround), lin(d.sunColor), d.sunDir, d.hemiI, d.sunI, n, 1); };
  // A floored face at an EE: the graded light the played path applies, then the floor.
  const floored = (r, ee, n, alb) => {
    const L = W.phasedAppliedLight(r, ee), hemiI = W.paletteFor(r).hemiI;
    const lit = mul(alb, irradiance(L, hemiI, n));
    return { lit, out: W.darkBaseFloor(lit, alb, dayIrr(r, n), W.darkBaseFor(r, ee).ratio), day: mul(alb, irradiance(W.phasedAppliedLight(r, EE_DAY), hemiI, n)) };
  };

  pin("PIN-DARK-0: the shader floor is installed on base geometry only — opaque + living chunk materials take applyDarkBase (2 sites), glow/glass do not; applyRealmPalette re-syncs; the GLSL is world.js darkBaseFloor transliterated at r160's lights_fragment_end", () => {
    need();
    const a = gSrc.indexOf("// DARKBASE-GAME-BEGIN"), b = gSrc.indexOf("// DARKBASE-GAME-END");
    if (a < 0 || b < a) return false;
    const blk = gSrc.slice(a, b);
    for (const t of ["nfDay = ( mix( nfDayGround, nfDaySky, 0.5 * nfN.y + 0.5 ) + nfDaySun * max( dot( nfN, nfDaySunDir ), 0.0 ) ) * RECIPROCAL_PI",
      "nfLit = reflectedLight.directDiffuse + reflectedLight.indirectDiffuse", "nfTarget = diffuseColor.rgb * nfDay * nfDarkRatio",
      "dot( nfLit, vec3( 0.2126, 0.7152, 0.0722 ) )", "if ( nfYl < nfYt )", "float nfK = nfYt / nfYl", "reflectedLight.indirectDiffuse = nfTarget",
      "vNfDarkN = objectNormal", 'DARK_BASE_ANCHOR = "#include <lights_fragment_end>"']) if (!blk.includes(t)) throw new Error("GLSL/wiring missing: " + t.slice(0, 50));
    const sites = gSrc.match(/applyDarkBase\(new THREE\.MeshLambertMaterial\(/g) || [];
    if (sites.length !== 2) throw new Error("applyDarkBase sites " + sites.length);
    // the glow and glass constructors stay bare
    const mesher = gSrc.slice(gSrc.indexOf('for (const kind of ["opaque", "glow", "glass"])'), gSrc.indexOf("buckets[kind] = mesh;"));
    if (!/kind === "glow"\s*\? new THREE\.MeshLambertMaterial/.test(mesher) || !/kind === "glass"\s*\? new THREE\.MeshLambertMaterial/.test(mesher)) throw new Error("glow/glass wrapped");
    if (!/: applyDarkBase\(new THREE\.MeshLambertMaterial\(/.test(mesher)) throw new Error("opaque not wrapped");
    const arp = gSrc.slice(gSrc.indexOf("function applyRealmPalette(realmId)"), gSrc.indexOf("appliedPaletteRealm = realmId;"));
    if (!arp.includes("syncDarkBase(realmId)")) throw new Error("applyRealmPalette does not re-sync");
    // r160's Lambert fragment carries the anchor, and RECIPROCAL_PI / objectNormal exist there
    if (threeSrc && !(threeSrc.includes("#include <lights_fragment_end>") && threeSrc.includes("#define RECIPROCAL_PI") && threeSrc.includes("vec3 objectNormal = vec3( normal );"))) throw new Error("r160 anchors absent");
    // the transliteration: one sample through darkBaseFloor equals a hand evaluation of the GLSL
    const lit = [0.01, 0.012, 0.02], alb = [0.5, 0.4, 0.3], di = [0.3, 0.3, 0.25], R = 0.2;
    const tgt = mul(alb, di).map((v) => v * R), k = Y(tgt) / Y(lit);
    deepStrictEqual(W.darkBaseFloor(lit, alb, di, R), lit.map((v) => v * k));
    deepStrictEqual(W.darkBaseFloor([0, 0, 0], alb, di, R), tgt);
    return true;
  });

  pin("PIN-DARK-1: at c=3 (night) every base-geometry face in every phased realm renders at or above R3 = 0.4^2.2 x its own day light (all 6 normals, 5 albedos, the played path's applied records), and the floor binds on every realm's top face (night tops sit at 3-6% of day before it)", () => {
    need();
    if (Math.abs(W.darkBaseFor("halycon", EE_NIGHT).ratio - R_NIGHT) > 1e-12) throw new Error("night ratio " + W.darkBaseFor("halycon", EE_NIGHT).ratio);
    for (const r of phased) {
      if (W.darkBaseFor(r, EE_NIGHT).c !== 3) return false;
      for (const n of NORMALS) for (const alb of ALBEDOS) {
        const f = floored(r, EE_NIGHT, n, alb), want = R_NIGHT * Y(mul(alb, dayIrr(r, n)));
        if (Y(f.out) < want - EPS * Math.max(1, want)) throw new Error(`${r} n=${n} below the floor: ${Y(f.out)} < ${want}`);
      }
      const top = floored(r, EE_NIGHT, [0, 1, 0], [1, 1, 1]);
      if (!(Y(top.out) > Y(top.lit))) throw new Error(r + ": the night floor does not bind on the top face");
    }
    return true;
  });

  pin("PIN-DARK-2: at c=2 (dusk) every base-geometry face in every phased realm renders at or above R2 = 0.6^2.2 x its own day light (all 6 normals, 5 albedos), and R2 >= R3", () => {
    need();
    if (Math.abs(W.darkBaseFor("halycon", EE_DUSK).ratio - R_DUSK) > 1e-12) throw new Error("dusk ratio");
    if (!(W.darkBaseFor("nova", EE_DUSK).ratio >= W.darkBaseFor("nova", EE_NIGHT).ratio)) return false;
    for (const r of phased) {
      if (W.darkBaseFor(r, EE_DUSK).c !== 2) return false;
      for (const n of NORMALS) for (const alb of ALBEDOS) {
        const f = floored(r, EE_DUSK, n, alb), want = R_DUSK * Y(mul(alb, dayIrr(r, n)));
        if (Y(f.out) < want - EPS * Math.max(1, want)) throw new Error(`${r} n=${n} below the dusk floor`);
      }
    }
    return true;
  });

  pin("PIN-DARK-3: c=1 (day) is unchanged — ratio exactly 0 in every realm (the Workshop included) at every day EE; the floor at ratio 0 returns its input itself, bit for bit, over a grid (the GLSL lift needs Y(lit) < 0); the day applied record is deep-equal to the baseline's", () => {
    need();
    for (const ee of [1, 5, 2833, 2837, 3053, 123457]) for (const r of realms) if (W.darkBaseFor(r, ee).ratio !== 0 || W.darkBaseFor(r, ee).c !== 1) return false;
    for (const ee of [2832, 2836]) for (const r of realms) if (W.darkBaseFor(r, ee).ratio !== 0) return false; // dawn: outside the item, no floor
    for (const r of realms) for (const ee of [EE_DUSK, EE_NIGHT]) if (r === "workshop" && W.darkBaseFor(r, ee).ratio !== 0) return false; // L6's ruled exception
    for (const a of [0, 1e-9, 0.003, 0.2, 1]) for (const b of [0, 0.01, 0.5]) for (const di of [0, 0.02, 0.4]) {
      const lit = [a, b, a * 0.5];
      if (W.darkBaseFloor(lit, [0.5, 0.5, 0.5], [di, di, di], 0) !== lit) return false;
    }
    if (B) for (const r of realms) deepStrictEqual(W.phasedAppliedLight(r, EE_DAY), B.phasedAppliedLight(r, EE_DAY));
    return true;
  });

  pin("PIN-DARK-4: the cycle still grades — night hemi/fog luminance below day in every phased realm; phasedAppliedLight at all four steps deep-equal to the baseline (sky, fog, moon, sun, hemi untouched: the floor lifts geometry only); every floored night and dusk face stays at or below its own day light", () => {
    need();
    for (const r of phased) {
      const D = W.phasedAppliedLight(r, EE_DAY), N = W.phasedAppliedLight(r, EE_NIGHT);
      if (!(Y(lin(N.hemiSky)) < Y(lin(D.hemiSky)) && Y(lin(N.hemiGround)) < Y(lin(D.hemiGround)) && Y(lin(N.fogColor)) < Y(lin(D.fogColor)))) throw new Error(r + ": night not darker than day");
      for (const ee of [EE_DUSK, EE_NIGHT]) for (const n of NORMALS) for (const alb of ALBEDOS) {
        const f = floored(r, ee, n, alb);
        if (f.out !== f.lit && Y(f.out) > Y(f.day) + EPS) throw new Error(`${r} ee=${ee} n=${n}: the floor lifted above day`);
      }
    }
    if (B) for (const r of realms) for (const ee of [EE_DAWN, EE_DAY, EE_DUSK, EE_NIGHT]) deepStrictEqual(W.phasedAppliedLight(r, ee), B.phasedAppliedLight(r, ee));
    else throw new Error("no baseline tree to compare the record against");
    return true;
  });

  return { pins };
}

// CLI: node darkbase-pins.mjs <treeDir> [<baselineTreeDir>]
if (import.meta.url === pathToFileURL(process.argv[1] || "").href) {
  const tree = pathToFileURL((process.argv[2] || ".").replace(/\/?$/, "/") + "x").href;
  const baseline = process.argv[3] ? pathToFileURL(process.argv[3].replace(/\/?$/, "/") + "x").href : null;
  const { pins } = await runDarkBase(tree, baseline);
  for (const p of pins) console.log(`${p.ok ? "PASS" : "FAIL"}  ${p.id.slice(0, 90)}${p.note ? "  — " + p.note : ""}`);
}
