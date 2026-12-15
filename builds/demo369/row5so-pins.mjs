// ROW5-SO (EE 4767): PIN-R5-* — World geometry wg7+wg8+wg9 (row 5):
// the missing sound (So) leg at the wg7 palette surface -- a voice of
// the coordinate region (the realm coordinate's lower triplets: T2
// ground, T3 sky), sounded once per crossing into a different region.
// runRow5So(gameUrl) reads one tree's game3.js (+ world.js beside it)
// and returns { pins: [{ id, ok, note }] }.
// test3.mjs runs it on this tree (every pin must pass) and on
// pristine demo368 (the base). On demo368 every leg pin (0-3)
// must FAIL by name and the GUARD must PASS.
import { readFileSync } from "node:fs";

export async function runRow5So(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  const g = readFileSync(gameUrl, "utf8");
  const W = await import(new URL("./world.js", gameUrl).href);
  const wsrc = readFileSync(new URL("./world.js", gameUrl), "utf8");
  const block = (a, b) => { const i = g.indexOf(a), j = g.indexOf(b); return i >= 0 && j > i ? g.slice(i, j) : null; };
  const funcBody = (name) => { const i = g.indexOf(`function ${name}(`); if (i < 0) return ""; const j = g.indexOf("\n}\n", i); return j > i ? g.slice(i, j) : ""; };

  let P = null;
  const pure = block("// ROW5SO-BEGIN", "// ROW5SO-END");
  if (pure) {
    try {
      P = new Function("WHISTLE_BASE_HZ", pure + "\nreturn { ROW5_SO, ROW5_SKY_DELAY, row5RegionKey, row5WheelStep, row5RegionFrame, row5Crossing, row5RegionVoice };")(W.WHISTLE_BASE_HZ);
    } catch (err) { P = null; }
  }
  const REALMS = ["nova", "willow", "trust", "ashfall", "ni-knight", "logos", "elven", "orchid", "halycon", "delta", "plain"];
  const frame = (k) => P.row5RegionFrame(k, W.realmCoord(k), W.paletteFor(k));

  const bi = g.indexOf("// ROW5SO-BEGIN");
  pin("PIN-R5-0: game3.js carries the ROW5SO pure block in the carrier region (after ROW103SOTO-END, before ROW104TOTA-BEGIN); its record names row 5, leg So, the wg7 palette surface (paletteFor / derivedPaletteFor of realmCoord), the T2/T3 region key and row5StepRegion in animate(), and names applyRealmPalette's change as Row 101's, not this leg's",
    !!P && bi > g.indexOf("// ROW103SOTO-END") && bi < g.indexOf("// ROW104TOTA-BEGIN") &&
      P.ROW5_SO.row === 5 && P.ROW5_SO.legs === "So" && /paletteFor\(state\.realm\)/.test(P.ROW5_SO.site) && /derivedPaletteFor of realmCoord/.test(P.ROW5_SO.site) &&
      /T2 ground, T3 sky/.test(P.ROW5_SO.site) && /row5StepRegion in animate\(\)/.test(P.ROW5_SO.site) && /applyRealmPalette.*Row 101's/.test(P.ROW5_SO.site));

  let key = false, keyNote = "";
  if (P) {
    const regions = {};
    for (const k of REALMS) { const f = frame(k); if (f) (regions[f.key] = regions[f.key] || []).push(k); }
    const ks = Object.keys(regions);
    const sig = new Set(ks.map((k) => { const f = frame(regions[k][0]); return `${f.pcGround},${f.pcSky}`; }));
    key = REALMS.every((k) => !!frame(k)) && ks.length === 4 && sig.size === 4 &&
      regions["1.1.1/1.1.1"].join() === "nova,willow,trust" && regions["1.1.1/1.10.10"].join() === "ashfall,ni-knight,logos" &&
      regions["1.2.1/1.10.1"].join() === "elven,orchid,halycon,delta" && regions["1.1.1/7.7.7"].join() === "plain" &&
      P.row5RegionFrame("workshop", W.realmCoord("workshop"), W.paletteFor("workshop")) === null &&
      P.row5RegionKey([1, 2, 3]) === null &&
      // the region key ignores T1 (the accent Row 101 voices): two realms that differ only in T1 share a region
      P.row5RegionKey([10, 10, 1, 1, 1, 1, 1, 10, 10]) === P.row5RegionKey([10, 10, 3, 1, 1, 1, 1, 10, 10]) &&
      frame("ashfall").notes.map((n) => n.hz).join() === frame("logos").notes.map((n) => n.hz).join() &&
      W.paletteFor("ashfall").accent !== W.paletteFor("logos").accent;
    keyNote = ks.map((k) => `${k}:${regions[k].join("+")}`).join(" | ");
  }
  pin("PIN-R5-1: the voice keys to the wg7 coordinate the realm palette's accent does not: the realm coordinate's lower triplets (T2 = c3..c5 ground, T3 = c6..c8 sky) group the realms into four regions with four distinct voices; realms differing only in T1 (ashfall / logos: different accents, Row 101's pitch) share one region and one voice; the Workshop (workshopPalette, the ruled exception) is no region", key, keyNote);

  let voice = false, voiceNote = "";
  if (P) {
    const calls = [];
    const kit = { ctx: {}, muted: false, stats: {}, tone: (hz, o) => calls.push({ hz, ...o }) };
    const fA = frame("ashfall"), fB = frame("elven"), fC = frame("nova"), fD = frame("plain");
    P.row5RegionVoice(kit, fA);
    const muted = { ctx: {}, muted: true, stats: {}, tone: () => {} };
    P.row5RegionVoice(muted, fA);
    const base = W.WHISTLE_BASE_HZ;
    const near = (a, b) => Math.abs(a - b) < 1e-6;
    voice = calls.length === 2 && calls.every((c) => c.type === "triangle") && near(calls[0].hz, base / 8) && calls[0].delay === 0 &&
      near(calls[1].hz, (base / 2) * Math.pow(2, 6 / 12)) && calls[1].delay === P.ROW5_SKY_DELAY && P.ROW5_SKY_DELAY === 0.18 &&
      fA.pcGround === 0 && fA.pcSky === 6 && fB.pcGround === 4 && fB.pcSky === 4 && fC.pcSky === 8 && fD.pcSky === 10 &&
      P.row5WheelStep(0x00ffff) === 6 && P.row5WheelStep(0x808080) === 6 && P.row5WheelStep(0x000000) === 0 &&
      kit.stats.wg7Regions5 === 1 && !muted.stats.wg7Regions5 && P.row5RegionVoice(null, fA) === null && P.row5RegionVoice(kit, null) === null &&
      !/m5Seam|uiSound\(|impactSound\(|m4Touch\(|applyRealmPalette\(|playRow101/.test(pure.replace(/\/\/.*$/gm, ""));
    voiceNote = calls.map((c) => c.hz.toFixed(1)).join("/");
  }
  pin("PIN-R5-2: the region voice is the derived palette's own two registers through sfx.tone: a triangle ground note (hemiGround's wheel step over WHISTLE_BASE_HZ/8) then a triangle sky note 180 ms later (sun's wheel step over WHISTLE_BASE_HZ/2); the wheel step is the hue in twelfths, or the lightness in twelfths for a grey; counted in sfx.stats.wg7Regions5 (not while muted); no uiSound, impact, M4/M5 seam or Row 101 call in the block", voice, voiceNote);

  let once = false, onceNote = "";
  if (P) {
    // a walk: load in nova, trust (same region), ashfall (cross), logos (same region), elven (cross), elven again, nova (cross)
    const walk = ["nova", "trust", "ashfall", "logos", "elven", "elven", "nova"];
    let k = null; const sounded = [];
    for (const r of walk) { const c = P.row5Crossing(k, frame(r)); k = c.key; if (c.sound) sounded.push(r); }
    once = sounded.join() === "ashfall,elven,nova" && P.row5Crossing("x", null).sound === false && P.row5Crossing("x", null).key === "x";
    onceNote = `sounded at ${sounded.join(",")}`;
  }
  const rt = block("// ROW5-RUNTIME-BEGIN", "// ROW5-RUNTIME-END");
  const an = funcBody("animate");
  pin("PIN-R5-3: once per crossing, for a present fox: the first region seen is recorded silently; a realm change inside the region (nova -> trust, ashfall -> logos) is silent; each crossing into a different region sounds once and the standing region never repeats; animate() calls row5StepRegion(), which waits while the splash stands, the fox is dead or in transit, skips the Workshop, reads realmCoord + paletteFor of state.realm and plays through sfx; applyRealmPalette is untouched; readable in play (wg7Region5 hook)",
    once && !!rt && an.includes("row5StepRegion();") && rt.includes("if (state.splash || state.dead || state.transit) return null;") &&
      rt.includes('if (state.realm === "workshop") return null;') && rt.includes("row5RegionFrame(state.realm, realmCoord(state.realm), paletteFor(state.realm))") &&
      rt.includes("row5Crossing(row5Key, f)") && rt.includes('row5RegionVoice(typeof sfx !== "undefined" ? sfx : null, f)') &&
      !/row5/.test(funcBody("applyRealmPalette")) && g.includes("wg7Region5: () => row5RegionLast || null"), onceNote);

  pin("PIN-R5-G (GUARD): row 5's shipped legs stand as shipped -- world.js still derives every realm's palette from its rift coordinate (paletteFor -> derivedPaletteFor: accent from T1, accent2/hemiGround from T2, sun from T3), applyRealmPalette still applies viewPalette (the Workshop's workshopPalette exception), the gummy bears still amble and bob (Ti: _gummyTick, the Math.sin(now / 520 + id) bob), M4_ROWS[5] still has no seam, and world.js carries no ROW5 code",
    wsrc.includes("export function paletteFor(realmId) {\n  return derivedPaletteFor(realmId);") &&
      wsrc.includes("const k1 = coordTripletHex([c[0], c[1], c[2]]);") && wsrc.includes("const k2 = coordTripletHex([c[3], c[4], c[5]]);") &&
      wsrc.includes("const k3 = coordTripletHex([c[6], c[7], c[8]]);") && wsrc.includes("hemiSky: mixHex(k3, 0xffffff, 0.45), hemiGround: darkHex(k2, 0.14),") &&
      funcBody("applyRealmPalette").includes("const pal = viewPalette(realmId);") && g.includes('return realmId === "workshop"\n    ? workshopPalette(state.workshopLights) : paletteFor(realmId);') &&
      /_gummyTick/.test(wsrc) && /Math\.sin\(now \/ 520 \+/.test(g) &&
      g.includes('5: { fam: "M4-F2", feature: "World geometry wg7+wg8+wg9", seam: null') && !/ROW5SO|row5Region/.test(wsrc));

  return { pins };
}
