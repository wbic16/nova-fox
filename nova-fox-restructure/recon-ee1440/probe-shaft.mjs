// Read-only geometry probe: the Hall dungeon shaft, EE 1427 tree (demo82).
// Imports the tree's own world.js; queries base generation only (no overrides).
import { DUNGEON, heightAt, baseBlockAt, isSolid } from "/home/wbic16/nf-repo/builds/demo82/world.js";

const stub = { gravityOf: () => 1 };
const D = DUNGEON;
const solid = (x, y, z) => isSolid(baseBlockAt(stub, "nova", x, y, z, heightAt("nova", x, z)));
const standable = (x, z, feetY) =>
  solid(x, feetY - 1, z) && !solid(x, feetY, z) && !solid(x, feetY + 1, z);

console.log("== heightAt over shaft + rim (x 42..48, z 28..34) ==");
for (let z = D.shaftZ - 2; z <= D.shaftZ + 4; z++) {
  const row = [];
  for (let x = D.shaftX - 2; x <= D.shaftX + 4; x++) row.push(`${x},${z}:${heightAt("nova", x, z)}`);
  console.log(row.join("  "));
}
console.log("\n== shaft columns: solid blocks y=4..h+3 (B=BRICK via dungeon, .=air, #=other solid) ==");
for (let z = D.shaftZ; z < D.shaftZ + 3; z++) {
  for (let x = D.shaftX; x < D.shaftX + 3; x++) {
    const h = heightAt("nova", x, z);
    let s = "";
    for (let y = 4; y <= h + 3; y++) s += solid(x, y, z) ? "#" : ".";
    console.log(`(${x},${z}) h=${h} y4..${h + 3}: ${s}`);
  }
}
console.log("\n== spiral bricks per level (shaft columns, y=ceilY+1..maxH) ==");
const maxH = Math.max(...[0, 1, 2].flatMap((i) => [0, 1, 2].map((j) => heightAt("nova", D.shaftX + i, D.shaftZ + j))));
for (let y = D.ceilY + 1; y <= maxH + 1; y++) {
  const cells = [];
  for (let z = D.shaftZ; z < D.shaftZ + 3; z++)
    for (let x = D.shaftX; x < D.shaftX + 3; x++)
      if (solid(x, y, z)) cells.push(`(${x},${z})`);
  console.log(`y=${y}: ${cells.length ? cells.join(" ") : "(none)"}`);
}
// BFS climb: start = any standable cell at hall-floor level inside the hall;
// moves = 8-neighborhood standable cells, rise <= J, drop any.
function climb(J) {
  const seen = new Set(), q = [];
  for (let z = D.z0; z <= D.z1; z++) for (let x = D.x0; x <= D.x1; x++)
    if (standable(x, z, D.floorY + 1)) { const k = `${x},${D.floorY + 1},${z}`; seen.add(k); q.push([x, D.floorY + 1, z]); }
  let topReached = 0;
  while (q.length) {
    const [x, fy, z] = q.shift();
    topReached = Math.max(topReached, fy);
    for (const [dx, dz] of [[1,0],[-1,0],[0,1],[0,-1],[1,1],[1,-1],[-1,1],[-1,-1]]) {
      for (let ny = Math.max(1, fy - 14); ny <= fy + J; ny++) {
        const nx = x + dx, nz = z + dz, k = `${nx},${ny},${nz}`;
        if (seen.has(k)) continue;
        if (standable(nx, nz, ny)) { seen.add(k); q.push([nx, ny, nz]); }
      }
    }
  }
  // surface exit: standing at terrain level on any shaft/rim column
  let exit = false;
  for (const k of seen) {
    const [x, fy, z] = k.split(",").map(Number);
    if (fy >= heightAt("nova", x, z) + 1 && !(x >= D.shaftX && x < D.shaftX + 3 && z >= D.shaftZ && z < D.shaftZ + 3)) exit = true;
    if (fy >= heightAt("nova", x, z) + 1) exit = exit || true;
  }
  return { topReached, exit, visited: seen.size };
}
for (const J of [1, 2]) {
  const r = climb(J);
  console.log(`\nclimb (max rise ${J}): highest standable feetY reached = ${r.topReached} (hall floor feetY=${D.floorY + 1}, ceiling brick layer y=${D.ceilY + 1}), surface exit reached: ${r.exit}, standable cells visited: ${r.visited}`);
}
