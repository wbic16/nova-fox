import { Subspace, heightAt, baseBlockAt } from "./world.js";
function fnv(str) {
  let h = 0x811c9dc5;
  for (let i = 0; i < str.length; i++) { h ^= str.charCodeAt(i); h = Math.imul(h, 0x01000193) >>> 0; }
  return h.toString(16).padStart(8, "0");
}
const sub = new Subspace();
for (const id of ["nova", "ashfall"]) {
  let cs = "";
  for (let z = 0; z < 32; z++) for (let x = 0; x < 32; x++) {
    const h = heightAt(id, x, z);
    cs += h + ":";
    for (let y = 0; y <= h + 2; y++) { if (y === h) continue; cs += baseBlockAt(sub, id, x, y, z, h) + ","; }
    cs += ";";
  }
  console.log(id, "columnsExclSurface:", fnv(cs));
}
