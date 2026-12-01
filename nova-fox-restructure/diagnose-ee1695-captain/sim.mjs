// Diagnostic simulation (NOT e2e, NOT a fix): replicate the strike-hint
// re-entry geometry at the world.js level, demo158 (no limp) vs demo159
// (Captain limp), following the harness sequence in cdp_test3.mjs:
//   meet (fox teleports onto guardian's cell) -> encounter ticks ->
//   flee (fox away) -> re-meet (fox teleports onto guardian's CURRENT
//   cell) -> measure whether/when the guardian's CONTINUOUS position
//   (monsterWorldPos reads px/py) comes within game3's contact band
//   (dx*dx + dz*dz < 1.5 world units^2) of the stationary fox.
// game3 contact also needs familiarSeen (engaged guardian => visible)
// and |dy| < 2.1 (guardian y is DUNGEON.floorY+1, fox teleported at
// y=5.01 in the Hall — satisfied in the real runs, not modelled here).
import * as W159 from "./w159.mjs";
import * as W158 from "./w158.mjs";

function runSim(W, K, F, fleeVariant) {
  const s = new W.Subspace();
  s.getScroll("nova", 0, 0);
  s.monsters.length = 0;
  const g = s.spawnMonster("nova", W.DUNGEON.guardianCell.gx, W.DUNGEON.guardianCell.gy, "guardian");
  const dist2 = (foxCellX, foxCellY) => {
    const dx = 2 * ((g.px !== undefined ? g.px : g.gx) - foxCellX);
    const dz = 2 * ((g.py !== undefined ? g.py : g.gy) - foxCellY);
    return dx * dx + dz * dz;
  };
  // Phase A: fox stands on the guardian's post cell (encounter 1).
  const foxA = { x: g.gx, y: g.gy };
  const playerA = { realmId: "nova", bx: foxA.x * 2 + 1, bz: foxA.y * 2 + 1 };
  let contactA = false;
  for (let i = 0; i < K; i++) {
    s.tick(playerA);
    if (dist2(foxA.x, foxA.y) < 1.5) {
      contactA = true;
      // game3: a landed contact hit kicks the guardian one step back.
      const away = { x: Math.sign(g.gx - foxA.x) || 1, y: Math.sign(g.gy - foxA.y) || 0 };
      s._monsterStepBack(g, away);
    }
  }
  // Phase B: flee. (i) fox in another realm: guardian tick frozen.
  // (ii) fox far in same realm: guardian sleeps to guard, drifts home.
  if (fleeVariant === "away-realm") {
    const playerB = { realmId: "ashfall", bx: 17, bz: 17 };
    for (let i = 0; i < F; i++) s.tick(playerB);
  } else {
    const playerB = { realmId: "nova", bx: 4 * 2 + 1, bz: 4 * 2 + 1 };
    for (let i = 0; i < F; i++) s.tick(playerB);
  }
  // Phase C: re-meet — fox teleports onto the guardian's CURRENT cell
  // (harness meetShadow reads gx/gy at that moment) and stands still.
  const foxC = { x: g.gx, y: g.gy };
  const playerC = { realmId: "nova", bx: foxC.x * 2 + 1, bz: foxC.y * 2 + 1 };
  const startD2 = dist2(foxC.x, foxC.y);
  let firstContact = -1, minD2 = startD2;
  const trace = [];
  for (let i = 0; i < 46; i++) {
    s.tick(playerC);
    const d2 = dist2(foxC.x, foxC.y);
    if (d2 < minD2) minD2 = d2;
    if (i < 12 || i % 8 === 0) trace.push(`${i}:${g.boss ? g.boss.state : "?"}@${(g.px||0).toFixed(2)},${(g.py||0).toFixed(2)} d2=${d2.toFixed(2)}`);
    if (d2 < 1.5) { firstContact = i; break; }
  }
  return { contactA, startD2, firstContact, minD2,
           endState: g.boss ? g.boss.state : "?", endPx: g.px, endPy: g.py,
           foxC, engaged: g.engaged, trace: trace.join(" ") };
}

for (const fleeVariant of ["away-realm", "same-realm-far"]) {
  for (const K of [4, 6, 8, 10, 14]) {
    for (const F of [2, 4, 6]) {
      const r159 = runSim(W159, K, F, fleeVariant);
      const r158 = runSim(W158, K, F, fleeVariant);
      console.log(`flee=${fleeVariant} K=${K} F=${F}`);
      console.log(`  159(limp): contactA=${r159.contactA} startD2=${r159.startD2.toFixed(2)} firstContactTick=${r159.firstContact} minD2=${r159.minD2.toFixed(2)} end=${r159.endState}@${(r159.endPx||0).toFixed(2)},${(r159.endPy||0).toFixed(2)} engaged=${r159.engaged}`);
      console.log(`  158(base): contactA=${r158.contactA} startD2=${r158.startD2.toFixed(2)} firstContactTick=${r158.firstContact} minD2=${r158.minD2.toFixed(2)} end=${r158.endState}@${(r158.endPx||0).toFixed(2)},${(r158.endPy||0).toFixed(2)} engaged=${r158.engaged}`);
      if (r159.firstContact < 0) console.log(`  159 trace: ${r159.trace}`);
    }
  }
}
console.log("SIM DONE");
