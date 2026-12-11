// rift-retreat-pins.mjs — rift-straight crossing trigger fix (EE 4043
// sequential) pins PIN-RIFT-T1..T3, per investigate-rift-ee4042.
// transitStep (game3.js) reads the walk in two frames: the bore's own
// axis (tunnelProgress -> p) and the approach line the fox actually
// walked (approachProgress -> a). Pre-fix, the retreat abort fired on
// EITHER frame alone (p.along < -2 || a.along < -2) while the sideways
// abort beside it required BOTH frames. A served standing tunnel whose
// bore axis opposes the approach (tunnelServesLink checks mouths, not
// axis) therefore unmade a correct forward walk ~2 blocks in and
// disarmed the ring. Fix (1) of the investigation: the retreat abort
// is both-frames, mirroring the lat rule —
//   p.along < -2 && (!a || a.along < -2)
//
// Behavioural where the code allows it: each pin builds its geometry
// with the tree's OWN tunnelProgress/approachProgress/TUNNEL_LEN from
// world.js, extracts transitStep's OWN cross and abort conditions
// from game3.js source, and steps a simulated walk through them in
// transitStep's own order (crossing tested before abort, as shipped).
// Nothing here re-implements the conditions: if the source condition
// changes, the evaluated behaviour changes with it.

import { readFileSync } from "node:fs";

export async function riftRetreatPins(treeUrl) {
  const game = readFileSync(new URL("./game3.js", treeUrl), "utf8");
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note });
  const safe = (fn) => { try { return !!fn(); } catch { return false; } };

  let W = null, conds = null;
  await (async () => {
    try { W = await import(new URL("./world.js", treeUrl).href); } catch { W = null; }
  })();
  safe(() => {
    const i = game.indexOf("function transitStep");
    const j = game.indexOf("function disposeTransitMeshes");
    if (i < 0 || j < i) return false;
    const src = game.slice(i, j);
    const crossM = src.match(/if \((p\.along >= TUNNEL_LEN - 3 \|\| \(a && a\.along >= TUNNEL_LEN - 3\))\) \{/);
    // The abort condition is the `if (` immediately preceding the
    // "Walked back out" comment inside transitStep's abort block.
    const wIdx = src.indexOf("// Walked back out");
    if (!crossM || wIdx < 0) return false;
    const seg = src.slice(0, wIdx);
    const ifIdx = seg.lastIndexOf("if (");
    const condEnd = seg.lastIndexOf(") {");
    if (ifIdx < 0 || condEnd < ifIdx) return false;
    const abortExpr = seg.slice(ifIdx + 4, condEnd).trim();
    if (!abortExpr.includes("p.along < -2")) return false;
    const mk = (expr) => new Function("p", "a", "TUNNEL_LEN", `"use strict"; return (${expr});`);
    conds = { cross: mk(crossM[1]), abort: mk(abortExpr) };
    return true;
  });

  // One simulated transit: end is the bore mouth spec, approach the
  // captured approach unit vector; walkTo steps the fox in 0.5-block
  // increments along the approach line to the given approach-along,
  // evaluating transitStep's cross-then-abort order at each step.
  const simulate = (end, approach, targetAlong) => {
    const st = { crosses: 0, crossed: false, aborted: false, armed: true, steps: 0 };
    const cx = end.mx + 0.5, cz = end.mz + 0.5;
    for (let s = 0; s <= targetAlong + 1e-9; s += 0.5) {
      const x = cx + approach.x * s, z = cz + approach.z * s;
      const p = W.tunnelProgress(end, x, z);
      const a = W.approachProgress(end, approach, x, z);
      st.steps++;
      if (conds.cross(p, a, W.TUNNEL_LEN)) { st.crosses++; st.crossed = true; return st; }
      if (conds.abort(p, a, W.TUNNEL_LEN)) { st.aborted = true; st.armed = false; return st; }
    }
    return st;
  };
  const ready = () => !!(W && conds && W.TUNNEL_LEN === 15 &&
    typeof W.tunnelProgress === "function" && typeof W.approachProgress === "function");

  pin("PIN-RIFT-T1", safe(() => {
    if (!ready()) return false;
    // Approach +x, served bore axis -x (reversed tunnel). Fox stepped
    // to along_approach +3: bore frame reads along -3, approach +3.
    const end = { mx: 0, mz: 0, dx: -1, dz: 0 };
    const st = simulate(end, { x: 1, z: 0 }, 3);
    return !st.aborted && !st.crossed && st.armed;
  }), "abort asymmetry: approach +x against a served reversed bore (-x); fox at along_approach +3 (bore along -3) — transit still live, ring still armed under the both-frames retreat rule (pre-fix either-frame rule aborts here)");

  pin("PIN-RIFT-T2", safe(() => {
    if (!ready()) return false;
    // Approach and bore both +x; fox walks back out to along -3 in
    // BOTH frames: the abort still fires and the ring disarms.
    const end = { mx: 0, mz: 0, dx: 1, dz: 0 };
    const cx = end.mx + 0.5, cz = end.mz + 0.5;
    const p = W.tunnelProgress(end, cx - 3, cz);
    const a = W.approachProgress(end, { x: 1, z: 0 }, cx - 3, cz);
    return p.along === -3 && a.along === -3 && conds.abort(p, a, W.TUNNEL_LEN) === true;
  }), "walk-back still unmakes: approach and bore both +x, fox at along -3 in both frames — abort condition holds (the both-frames rule still unmakes a genuine retreat; armed=false follows in transitStep's abort block)");

  pin("PIN-RIFT-T3", safe(() => {
    if (!ready()) return false;
    // Reversed bore axis as T1; walk the approach line all the way to
    // along_approach >= TUNNEL_LEN - 3 (12): the crossing fires.
    const end = { mx: 0, mz: 0, dx: -1, dz: 0 };
    const st = simulate(end, { x: 1, z: 0 }, W.TUNNEL_LEN - 3);
    return st.crossed && st.crosses === 1 && !st.aborted;
  }), "crossing completes on the approach frame: reversed bore axis, walk to along_approach >= TUNNEL_LEN-3 (12) — crossThroughRift's firing condition is reached (crosses increments) with no abort on the way (pre-fix the walk aborts at approach-along 2.5)");

  return { pins, failed: pins.filter((p) => !p.ok).map((p) => p.id) };
}
