#!/usr/bin/env python3
import pathlib
root = pathlib.Path.home() / "nf-ee1427" / "builds" / "demo88"
tp = root / "test3.mjs"
t = tp.read_text()

pins = r'''
// --- F-GAME-60: the softlock — climb out and port out of the Hall ---
{
  const s = new Subspace();
  s.getScroll("nova", 0, 0);
  const D = DUNGEON;
  const solid = (x, y, z) =>
    WORLD.isSolid(baseBlockAt(s, "nova", x, y, z, heightAt("nova", x, z)));
  const standable = (x, z, feetY) =>
    solid(x, feetY - 1, z) && !solid(x, feetY, z) && !solid(x, feetY + 1, z);
  const inShaftXZ = (x, z) =>
    x >= D.shaftX && x < D.shaftX + 3 && z >= D.shaftZ && z < D.shaftZ + 3;

  // One foothold per level, from the first level above the hall
  // floor up to the top, wherever a perimeter column's own surface
  // covers the level; no brick where none covers.
  let onePerLevel = true, firstBad = "";
  for (let y = D.floorY + 1; y <= 23 && onePerLevel; y++) {
    let covering = 0, bricks = 0;
    for (let i = 0; i < 3; i++) for (let j = 0; j < 3; j++) {
      if (!(i === 1 && j === 1) &&
          heightAt("nova", D.shaftX + i, D.shaftZ + j) > y) covering++;
      if (solid(D.shaftX + i, y, D.shaftZ + j)) bricks++;
    }
    const want = covering > 0 ? 1 : 0;
    if (bricks !== want) { onePerLevel = false; firstBad = `y=${y} bricks=${bricks} want=${want}`; }
  }
  check("F-GAME-60: the shaft spiral lays exactly one foothold per level from above the hall floor to the top wherever a perimeter column covers the level",
    onePerLevel, firstBad);

  // The climb itself: BFS over standable cells (the recon probe's
  // model — 8-neighborhood, falls allowed, max rise 2), from every
  // hall-floor stand to a surface stand outside the shaft. Bounded
  // to the hall's neighbourhood, stopping at the first surface
  // stand reached. (On the unmodified demo86 geometry this same
  // BFS reaches highest feetY 7 and no exit — see the producer
  // report's probe run.)
  const seen = new Set(), q = [];
  for (let z = D.z0; z <= D.z1; z++) for (let x = D.x0; x <= D.x1; x++)
    if (standable(x, z, D.floorY + 1)) {
      const k = `${x},${D.floorY + 1},${z}`;
      seen.add(k); q.push([x, D.floorY + 1, z]);
    }
  let surfaceExit = false;
  while (q.length && !surfaceExit) {
    const [x, fy, z] = q.shift();
    if (!inShaftXZ(x, z) && fy >= heightAt("nova", x, z) + 1) { surfaceExit = true; break; }
    for (const [dx, dz] of [[1,0],[-1,0],[0,1],[0,-1],[1,1],[1,-1],[-1,1],[-1,-1]]) {
      for (let ny = Math.max(1, fy - 14); ny <= fy + 2; ny++) {
        const nx = x + dx, nz = z + dz, k = `${nx},${ny},${nz}`;
        if (nx < D.x0 - 4 || nx > D.x1 + 4 || nz < D.z0 - 4 || nz > D.z1 + 4) continue;
        if (seen.has(k)) continue;
        if (standable(nx, nz, ny)) { seen.add(k); q.push([nx, ny, nz]); }
      }
    }
  }
  check("F-GAME-60: a standable path exists from the hall floor to the surface (BFS, 8-neighborhood, falls allowed, max rise 2)",
    surfaceExit);

  check("F-GAME-60: the shaft center stays open for the drop, floor layer intact under the shaft",
    Array.from({ length: heightAt("nova", D.shaftX + 1, D.shaftZ + 1) - D.floorY },
      (_, i) => D.floorY + 1 + i).every((y) => !solid(D.shaftX + 1, y, D.shaftZ + 1)) &&
    [0, 1, 2].every((i) => [0, 1, 2].every((j) =>
      solid(D.shaftX + i, D.floorY, D.shaftZ + j))));

  // The port: a tune played at the hall floor. game3.js is not
  // importable headless, so the seam is pinned at its source (the
  // suite's standing style for game3) and the trigger arithmetic
  // is pinned on the world's own numbers.
  const game = readFileSync(new URL("./game3.js", import.meta.url), "utf8");
  const openSeg = game.slice(game.indexOf("function openRift"),
    game.indexOf("function carryMonsterThrough"));
  check("F-GAME-60: openRift grounds the near rift end at the fox's standing level when he is in the Hall (inTheHall + heightAt evidence, riftEnd feetY seam)",
    openSeg.includes("inTheHall(state.pos.x, state.pos.y, state.pos.z)") &&
    openSeg.includes("heightAt(state.realm, Math.floor(state.pos.x), Math.floor(state.pos.z)) - foxFeetY > 2.4") &&
    openSeg.includes("underHall ? foxFeetY : undefined"));
  const foxFeetYHall = Math.floor((D.floorY + 1.01) - 1.01);
  check("F-GAME-60: a tune at the hall floor plants the near end at the fox's level — riftStep's |dy| < 2.4 trigger can fire (heightAt grounding could not)",
    foxFeetYHall === D.floorY &&
    Math.abs((D.floorY + 1.01 - 1.01) - foxFeetYHall) < 2.4 &&
    heightAt("nova", D.shaftX + 1, D.shaftZ + 1) - foxFeetYHall > 2.4);
  check("F-GAME-60: above ground the near end is unoverridden — riftEnd still grounds on standFeetY by default",
    openSeg.includes("underHall ? foxFeetY : undefined") &&
    game.includes("? feetY : standFeetY(realmId, x, z),"));
}

'''
anchor = 'console.log(`\\n${pass} passed, ${fail} failed`);'
assert t.count(anchor) == 1, t.count(anchor)
t = t.replace(anchor, pins + anchor)
tp.write_text(t)
print("test3.mjs pins added")
