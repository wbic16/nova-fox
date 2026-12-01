// Probe73-A0: spot re-runs F-GAME-7 (table, independent §2.1 recompute)
// and F-GROK-13 (Arrival quest line fits panel; zenith galaxies).
import { boot, sleep, startPlay } from "./rig73.mjs";
const log = (...a) => console.log(...a);
const k = (v) => (v >= 1 ? (((v - 1) % 15) + 1) * 17 : 0);
const K = (t) => ((k(t[0]) << 16) | (k(t[1]) << 8) | k(t[2])) >>> 0;
const mix = (a, b, t) => {
  const ch = (s) => Math.round(((a >> s) & 255) + (((b >> s) & 255) - ((a >> s) & 255)) * t);
  return ((ch(16) << 16) | (ch(8) << 8) | ch(0)) >>> 0;
};
const dark = (hex, f) => {
  const ch = (s) => Math.floor(((hex >> s) & 255) * f);
  return ((ch(16) << 16) | (ch(8) << 8) | ch(0)) >>> 0;
};
function hueSat(hex) {
  const r = ((hex >> 16) & 255) / 255, g = ((hex >> 8) & 255) / 255, bl = (hex & 255) / 255;
  const mx = Math.max(r, g, bl), mn = Math.min(r, g, bl), d = mx - mn;
  if (d === 0) return { hue: 0, sat: 0, grey: true };
  const l = (mx + mn) / 2;
  const sat = l > 0.5 ? d / (2 - mx - mn) : d / (mx + mn);
  let hue;
  if (mx === r) hue = ((g - bl) / d + (g < bl ? 6 : 0)) * 60;
  else if (mx === g) hue = ((bl - r) / d + 2) * 60;
  else hue = ((r - g) / d + 4) * 60;
  return { hue, sat, grey: false };
}
function expectedPalette(c) {
  const k1 = K([c[0], c[1], c[2]]), k2 = K([c[3], c[4], c[5]]), k3 = K([c[6], c[7], c[8]]);
  const hs = hueSat(k1);
  return {
    void: 0, accent: k1, accent2: k2,
    hemiSky: mix(k3, 0xffffff, 0.45), sun: mix(k3, 0xffffff, 0.68),
    fog: dark(k1, 0.16), hemiGround: dark(k2, 0.14), tint: mix(k1, 0xffffff, 0.72),
    hue: hs.grey ? 0 : hs.hue, sat: hs.grey ? 1.0 : Math.max(0.85, Math.min(1.10, hs.sat)),
  };
}
const COORDS = {
  nova: [1,1,1,1,1,1,1,1,1], ashfall: [10,10,1,1,1,1,1,10,10],
  "ni-knight": [10,10,2,1,1,1,1,10,10], logos: [10,10,3,1,1,1,1,10,10],
  elven: [10,1,1,1,2,1,1,10,1], orchid: [1,10,1,1,2,1,1,10,1],
  halycon: [2,10,1,1,2,1,1,10,1], delta: [3,10,1,1,2,1,1,10,1],
  willow: [90,1,1,1,1,1,1,1,1], plain: [3,1,1,1,1,1,7,7,7], trust: [7,1,1,1,1,1,1,1,1],
};
const FIELDS = ["accent", "accent2", "fog", "hemiSky", "hemiGround", "sun", "tint", "hue", "sat", "void"];
const hex = (n) => "#" + (n >>> 0).toString(16).padStart(6, "0");
const b = await boot({ port: 9621 });
try {
  await startPlay(b, log);
  // ---- F-GAME-7 table ----
  const live = await b.evalJs(`(() => {
    const pals = NOVA_FOX3.palettes(); pals.nova = NOVA_FOX3.homePalette();
    const coords = {}; for (const id of Object.keys(${JSON.stringify(COORDS)})) coords[id] = NOVA_FOX3.realmCoord(id);
    return { pals, coords };
  })()`);
  let g7fail = [];
  const tuples = {};
  for (const [id, c] of Object.entries(COORDS)) {
    if (JSON.stringify(live.coords[id]) !== JSON.stringify(c)) g7fail.push(`${id}: live coord ${JSON.stringify(live.coords[id])} != design ${JSON.stringify(c)}`);
    const exp = expectedPalette(c), got = live.pals[id];
    tuples[id] = exp;
    for (const f of FIELDS) {
      const e = exp[f], g = got[f];
      const ok = f === "hue" || f === "sat" ? Math.abs(e - g) < 0.01 : e === g;
      if (!ok) g7fail.push(`${id}.${f}: expected ${f === "hue" || f === "sat" ? e : hex(e)} got ${f === "hue" || f === "sat" ? g : hex(g)}`);
    }
    log(`A0 pal ${id}: accent=${hex(exp.accent)} fog=${hex(exp.fog)} hemiSky=${hex(exp.hemiSky)} sun=${hex(exp.sun)} tint=${hex(exp.tint)} hue=${+exp.hue.toFixed(2)} sat=${+exp.sat.toFixed(3)}`);
  }
  const seen = new Map();
  for (const [id, t] of Object.entries(tuples)) {
    const key = FIELDS.map((f) => t[f]).join(",");
    if (seen.has(key)) g7fail.push(`tuple collision ${id} vs ${seen.get(key)}`);
    seen.set(key, id);
  }
  log(`RESULT F-GAME-7-table ${g7fail.length === 0 ? "PASS" : "FAIL"} realms=11 fields=${FIELDS.length} failures=${JSON.stringify(g7fail)}`);

  // ---- F-GROK-13 (adapted from demo72 probe-e) ----
  await b.evalJs("NOVA_FOX3.teleportTo(8, 8)"); await sleep(400);
  await b.key("b", "KeyB"); await sleep(700);
  const boardText = await b.evalJs("document.getElementById('board-status').textContent");
  log("A0 board-status text:", JSON.stringify(boardText));
  await b.key("b", "KeyB"); await sleep(300);
  const measure = await b.evalJs(`(() => {
    const cv = document.createElement('canvas'); cv.width = 512; cv.height = 288;
    const g = cv.getContext('2d'); g.font = '24px sans-serif';
    const maxW = 512 - 48;
    const wrapLine = (ln) => { if (g.measureText(ln).width <= maxW) return [ln];
      const words = ln.split(' '); const out = []; let cur = '';
      for (const w of words) { const next = cur ? cur + ' ' + w : w;
        if (cur && g.measureText(next).width > maxW) { out.push(cur); cur = w; } else cur = next; }
      if (cur) out.push(cur); return out; };
    const lines = ${JSON.stringify(boardText)}.split(' \\u00b7 ').flatMap(wrapLine);
    return { maxW, lines: lines.map(ln => ({ ln, w: +g.measureText(ln).width.toFixed(1), fits: g.measureText(ln).width <= maxW })) };
  })()`);
  log("A0 wrapped lines:", JSON.stringify(measure));
  const questFull = boardText.includes("the Deep Stone waits in the barrow, east of Arrival.");
  const passI = questFull && measure.lines.every((l) => l.fits) && measure.lines.some((l) => l.ln.includes("Deep Stone"));
  const sky = await b.evalJs("NOVA_FOX3.skyInfo()");
  const recomputed = sky.galaxyViews.map((v) => ({
    name: v.name,
    zenithOffsetDeg: +(Math.acos(Math.max(-1, Math.min(1, v.direction[1]))) * 180 / Math.PI).toFixed(2),
    diameterDeg: +(2 * v.angularRadiusRad * 180 / Math.PI).toFixed(2),
    reportedOffset: +v.zenithOffsetDeg.toFixed(2), reportedDiam: +v.angularDiameterDeg.toFixed(2),
  }));
  log("A0 galaxyViews recomputed:", JSON.stringify(recomputed));
  const near = recomputed.filter((g) => g.zenithOffsetDeg < 25 && g.diameterDeg > 8);
  log("A0 galaxies within 25deg of zenith, diam>8deg:", JSON.stringify(near));
  await b.evalJs("NOVA_FOX3.state.pitch = 1.35; NOVA_FOX3.state.yaw = 0.6;");
  await sleep(1200);
  const shot = await b.screenshot();
  const stats = await b.shotStats(shot, null, true);
  log("A0 zenith screenshot stats:", JSON.stringify(stats));
  const extended = stats.topBlobs && stats.topBlobs.some((bl) => bl.cnt > 200 && bl.w >= 8 && bl.h >= 8);
  const passII = near.length >= 2 && extended;
  log(`RESULT F-GROK-13 ${passI && passII ? "PASS" : "FAIL"} (i)=${passI} (ii)=${passII} nearZenith=${near.length} extendedGlowBlob=${extended}`);
  log("A0 errors:", JSON.stringify(b.errors.slice(0, 3)));
} catch (e) { log("A0 ERROR", e.message); }
b.close(); process.exit(0);
