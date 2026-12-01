// EE 1609 diagnosis measurements on the SHIPPED demo126 world.js — read-only.
import * as W from "./tree/world.js";
const sub = new W.Subspace();
const names = Object.fromEntries(Object.entries(W.BLOCK).map(([k, v]) => [v, k]));
function surfName(realm, x, z) {
  const y = W.heightAt(realm, x, z);
  return names[W.baseBlockAt(sub, realm, x, y, z, y)] || ("blk" + W.baseBlockAt(sub, realm, x, y, z, y));
}
function sample(realm, x0, x1, z0, z1, step = 1) {
  let sand = 0, tot = 0; const tally = {};
  for (let x = x0; x <= x1; x += step) for (let z = z0; z <= z1; z += step) {
    const n = surfName(realm, x, z); tally[n] = (tally[n] || 0) + 1; tot++;
    if (n === "SANDSTONE") sand++;
  }
  return { sand, tot, pct: +(100 * sand / tot).toFixed(2), tally };
}

console.log("== (a) SANDSTONE share of surface ==");
console.log("nova whole 0..255 step2:", JSON.stringify(sample("nova", 0, 255, 0, 255, 2)));
console.log("nova spawn r=16 around Arrival(8,8):", JSON.stringify(sample("nova", -8, 24, -8, 24)));
console.log("nova spawn r=6 (first steps):", JSON.stringify(sample("nova", 2, 14, 2, 14)));
console.log("nova corridor spawn->Hall (x 4..56, z 4..40):", JSON.stringify(sample("nova", 4, 56, 4, 40)));
console.log("nova Hall mound area (x 34..64, z 26..46):", JSON.stringify(sample("nova", 34, 64, 26, 46)));
console.log("logos whole 0..127 step2:", JSON.stringify(sample("logos", 0, 127, 0, 127, 2)));
console.log("logos Arrival r=16:", JSON.stringify(sample("logos", -8, 24, -8, 24)));
console.log("halycon whole 0..127 step2:", JSON.stringify(sample("halycon", 0, 127, 0, 127, 2)));
console.log("ashfall whole 0..127 step2:", JSON.stringify(sample("ashfall", 0, 127, 0, 127, 2)));
console.log("delta whole 0..127 step2:", JSON.stringify(sample("delta", 0, 127, 0, 127, 2)));
console.log("elven whole 0..127 step2:", JSON.stringify(sample("elven", 0, 127, 0, 127, 2)));

// nearest sandstone cell to Nova spawn, and a distance histogram of the first sand patch
let best = null;
for (let x = -32; x <= 64; x++) for (let z = -32; z <= 64; z++) {
  if (surfName("nova", x, z) === "SANDSTONE") {
    const d = Math.hypot(x - 8, z - 8);
    if (!best || d < best.d) best = { x, z, d: +d.toFixed(1) };
  }
}
console.log("nearest SANDSTONE to nova spawn (8,8):", JSON.stringify(best));

// contiguous sand patch sizes near the early area (flood fill on step-1 grid -16..80)
{
  const S = new Set();
  for (let x = -16; x <= 80; x++) for (let z = -16; z <= 80; z++)
    if (surfName("nova", x, z) === "SANDSTONE") S.add(x + "," + z);
  const seen = new Set(); const patches = [];
  for (const k of S) {
    if (seen.has(k)) continue;
    let n = 0; const q = [k]; seen.add(k);
    while (q.length) { const c = q.pop(); n++; const [cx, cz] = c.split(",").map(Number);
      for (const [dx, dz] of [[1,0],[-1,0],[0,1],[0,-1]]) { const nk = (cx+dx) + "," + (cz+dz);
        if (S.has(nk) && !seen.has(nk)) { seen.add(nk); q.push(nk); } } }
    patches.push(n);
  }
  patches.sort((a, b) => b - a);
  console.log("nova early-area sand patches (sizes, top 10):", JSON.stringify(patches.slice(0, 10)), "total patches:", patches.length);
}

console.log("\n== (b) tint math ==");
console.log("warmTintFor nova:", W.warmTintFor("nova").toString(16), "logos:", W.warmTintFor("logos").toString(16), "halycon:", W.warmTintFor("halycon").toString(16));
for (const w of [0, 0.25, 0.5, 0.75, 1]) {
  const m = W.thermalWarmMultiplier("nova", w);
  console.log("nova warmth", w, "-> multiplier", JSON.stringify(m));
}
console.log("THERMAL_WARM_PER_TICK", W.THERMAL_WARM_PER_TICK, "COOL", W.THERMAL_COOL_PER_TICK, "RADIUS", W.THERMAL_RADIUS, "AMBIENT_CAP", W.THERMAL_AMBIENT_CAP, "MELT_AT", W.THERMAL_MELT_AT);
