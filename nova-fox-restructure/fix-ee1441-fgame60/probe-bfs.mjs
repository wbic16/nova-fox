// F-GAME-60 BFS standable-path probe — parameterized by tree dir.
// Usage: node probe-bfs.mjs <treeDir>   (e.g. builds/demo86 or builds/demo88)
// Exit 0 if a standable path hall-floor -> surface exists, 1 otherwise.
// Climb model identical to recon probe-shaft.mjs: 8-neighborhood, falls
// allowed (drop up to 14), max rise 2.
import { pathToFileURL } from "node:url";
import { join } from "node:path";
const tree = process.argv[2];
if (!tree) { console.error("usage: node probe-bfs.mjs <treeDir>"); process.exit(2); }
const W = await import(pathToFileURL(join(tree, "world.js")).href);
const { DUNGEON: D, heightAt, baseBlockAt, isSolid } = W;
const stub = { gravityOf: () => 1 };
const solid = (x, y, z) => isSolid(baseBlockAt(stub, "nova", x, y, z, heightAt("nova", x, z)));
const standable = (x, z, feetY) => solid(x, feetY - 1, z) && !solid(x, feetY, z) && !solid(x, feetY + 1, z);
const inShaft = (x, z) => x >= D.shaftX && x < D.shaftX + 3 && z >= D.shaftZ && z < D.shaftZ + 3;
// spiral bricks per level for the record
for (let y = D.floorY + 1; y <= 23; y++) {
  const cells = [];
  for (let z = D.shaftZ; z < D.shaftZ + 3; z++) for (let x = D.shaftX; x < D.shaftX + 3; x++)
    if (solid(x, y, z)) cells.push(`(${x},${z})`);
  console.log(`brick y=${y}: ${cells.length ? cells.join(" ") : "(none)"}`);
}
const seen = new Set(), q = [];
for (let z = D.z0; z <= D.z1; z++) for (let x = D.x0; x <= D.x1; x++)
  if (standable(x, z, D.floorY + 1)) { const k = `${x},${D.floorY + 1},${z}`; seen.add(k); q.push([x, D.floorY + 1, z]); }
let top = 0, exit = false, exitCell = null;
while (q.length && !exit) {
  const [x, fy, z] = q.shift();
  top = Math.max(top, fy);
  if (!inShaft(x, z) && fy >= heightAt("nova", x, z) + 1) { exit = true; exitCell = [x, fy, z]; break; }
  for (const [dx, dz] of [[1,0],[-1,0],[0,1],[0,-1],[1,1],[1,-1],[-1,1],[-1,-1]]) {
    for (let ny = Math.max(1, fy - 14); ny <= fy + 2; ny++) {
      const nx = x + dx, nz = z + dz, k = `${nx},${ny},${nz}`;
      // Bound the search to the hall's neighbourhood: the question is
      // whether the climb REACHES the surface, and an unbounded BFS
      // would wander the endless terrain once it does.
      if (nx < D.x0 - 4 || nx > D.x1 + 4 || nz < D.z0 - 4 || nz > D.z1 + 4) continue;
      if (seen.has(k)) continue;
      if (standable(nx, nz, ny)) { seen.add(k); q.push([nx, ny, nz]); }
    }
  }
}
console.log(`BFS: visited=${seen.size} highestFeetY=${top} surfaceExit=${exit} exitCell=${exitCell}`);
console.log(exit ? "PASS: standable path hall floor -> surface exists" : "FAIL: no standable path hall floor -> surface");
process.exit(exit ? 0 : 1);
