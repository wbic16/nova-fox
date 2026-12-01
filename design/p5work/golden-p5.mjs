// P-5 golden capture — run against the PRISTINE demo46 tree (pre-P-5).
import { Subspace, heightAt, baseBlockAt, REALMS } from "./engine/integration/world.js";
function fnv(str) {
  let h = 0x811c9dc5;
  for (let i = 0; i < str.length; i++) {
    h ^= str.charCodeAt(i);
    h = Math.imul(h, 0x01000193) >>> 0;
  }
  return h.toString(16).padStart(8, "0");
}
const sub = new Subspace();
const out = {};
for (const r of REALMS) {
  let hs = "", ss = "", cs = "";
  const mix = {};
  for (let z = 0; z < 64; z++) for (let x = 0; x < 64; x++) {
    const h = heightAt(r.id, x, z);
    hs += h + ",";
    const b = baseBlockAt(sub, r.id, x, h, z, h);
    ss += b + ",";
    mix[b] = (mix[b] || 0) + 1;
  }
  for (let z = 0; z < 32; z++) for (let x = 0; x < 32; x++) {
    const h = heightAt(r.id, x, z);
    cs += h + ":";
    for (let y = 0; y <= h + 2; y++) cs += baseBlockAt(sub, r.id, x, y, z, h) + ",";
    cs += ";";
  }
  out[r.id] = { heights: fnv(hs), surface: fnv(ss), columns: fnv(cs), mix };
  console.log(r.id, JSON.stringify(out[r.id]));
}
