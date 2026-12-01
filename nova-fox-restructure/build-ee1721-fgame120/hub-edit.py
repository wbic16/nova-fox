import pathlib, sys
D = pathlib.Path.home() / "nf-build-ee1721/builds/demo165"
def rep(path, old, new, n=1):
    t = path.read_text()
    c = t.count(old)
    assert c == n, f"{path.name}: expected {n} occurrence(s), found {c} for: {old[:80]!r}"
    path.write_text(t.replace(old, new))
    print(f"OK {path.name}: {old[:60]!r}...")

# ---------- world.js: approachProgress after tunnelProgress ----------
w = D / "world.js"
old = """export function tunnelProgress(end, x, z) {
  const rx = x - (end.mx + 0.5), rz = z - (end.mz + 0.5);
  return { along: rx * end.dx + rz * end.dz,
    lat: rx * end.dz - rz * end.dx };
}"""
new = old + """

// F-GAME-120 (EE 1721): a point's place along the APPROACH line —
// the land -> ring vector the fox actually walked, as a unit
// vector { x, z } captured when the transit began. `along` blocks
// from the mouth plane measured along that line (negative at the
// fox's back, the way he came), `lat` the signed offset from it.
// The bore is axis-snapped (tunnelEndSpec), so an exactly diagonal
// approach reads along/lat 1:1 in the bore's frame and a walk on
// the approach line strayed out of the bore frame long before it
// could complete; in its own frame the same walk is straight.
export function approachProgress(end, approach, x, z) {
  if (!approach) return null;
  const rx = x - (end.mx + 0.5), rz = z - (end.mz + 0.5);
  return { along: rx * approach.x + rz * approach.z,
    lat: rx * approach.z - rz * approach.x };
}"""
rep(w, old, new)

# ---------- game3.js Part 1: standFeetY reads edited ground ----------
g = D / "game3.js"
old = """function standFeetY(realmId, x, z) {
  if (sub.gravityOf(realmId, scrollOfBlock(x), scrollOfBlock(z)) < 0)
    return CEIL_Y - 1;
  return heightAt(realmId, Math.floor(x), Math.floor(z));
}"""
new = """function standFeetY(realmId, x, z) {
  if (sub.gravityOf(realmId, scrollOfBlock(x), scrollOfBlock(z)) < 0)
    return CEIL_Y - 1;
  // F-GAME-120 (EE 1721): the ring stands on the ground AS EDITED
  // — Subspace.groundHeightAt, the ground the fox physically
  // stands on (carved / placed / tunnel-stamped columns
  // included) — not generation's heightAt, so ring Y, riftStep's
  // dy reference, tunnelEndSpec's floorY and the portal view
  // anchor (all derived from end.feetY) sit on the real ground
  // where a ring cell's edited ground differs from generation.
  return sub.groundHeightAt(realmId, Math.floor(x), Math.floor(z));
}"""
rep(g, old, new)

# ---------- game3.js Part 2a: beginTransit captures the approach ----------
old = """  const carried = computeCarried(r);
  const tunnel = link.tunnel || ensureTunnelsForLink(link);
  state.flying = false; // the tunnel is walked, not flown
  state.transit = { link, fromEnd, other, carried, tunnel, t0: performance.now(), crossed: false };"""
new = """  const carried = computeCarried(r);
  const tunnel = link.tunnel || ensureTunnelsForLink(link);
  // F-GAME-120 (EE 1721): the approach line — the land -> ring
  // vector of THIS end, the line the fox actually walked to get
  // here — captured as a unit vector for transitStep's second
  // progress frame (see there).
  const endLike = link[fromEnd];
  const rawX = endLike.x - endLike.landX, rawZ = endLike.z - endLike.landZ;
  const rawLen = Math.hypot(rawX, rawZ);
  const approach = rawLen > 0 ? { x: rawX / rawLen, z: rawZ / rawLen } : null;
  state.flying = false; // the tunnel is walked, not flown
  state.transit = { link, fromEnd, other, carried, tunnel, approach, t0: performance.now(), crossed: false };"""
rep(g, old, new)

# ---------- game3.js Part 2b: transitStep reads both frames ----------
old = """  const p = tunnelProgress(end, state.pos.x, state.pos.z);
  if (p.along >= TUNNEL_LEN - 3) {
    T.crossed = true;
    crossThroughRift(T.carried); // the arrival is the crossing's own
    endTransit();
    return;
  }
  if (p.along < -2 || Math.abs(p.lat) > 3) {"""
new = """  const p = tunnelProgress(end, state.pos.x, state.pos.z);
  // F-GAME-120 (EE 1721): the walk is read in two frames — the
  // bore's own axis (tunnelProgress, as shipped) and the approach
  // line the fox actually walked (approachProgress, captured at
  // beginTransit). A walk on either line completes the crossing:
  // the exactly-diagonal approach is no longer stranded by
  // tunnelEndSpec's axis-snap tie-break, which sent its bore due
  // west while the walk ran north-west, so |lat| grew 1:1 with
  // along and the abort fired ~4 blocks in. An axis-aligned
  // planting reads identically in both frames, so it crosses
  // exactly as before; following the bore still crosses on the
  // bore frame. The crossing is unmade only by walking back out
  // (along < -2 in either frame — the line he came in on, or the
  // bore's) or by straying sideways out of BOTH frames at once.
  const a = approachProgress(end, T.approach, state.pos.x, state.pos.z);
  if (p.along >= TUNNEL_LEN - 3 || (a && a.along >= TUNNEL_LEN - 3)) {
    T.crossed = true;
    crossThroughRift(T.carried); // the arrival is the crossing's own
    endTransit();
    return;
  }
  if (p.along < -2 || (a && a.along < -2) ||
      (Math.abs(p.lat) > 3 && (!a || Math.abs(a.lat) > 3))) {"""
rep(g, old, new)

# ---------- test3.mjs: import + new F-GAME-120 block ----------
t = D / "test3.mjs"
rep(t,
  "parseTunnelScroll, resolveTunnels, tunnelKey, tunnelBlockAt, tunnelProgress, tunnelServes, tunnelServesLink,",
  "parseTunnelScroll, resolveTunnels, tunnelKey, tunnelBlockAt, tunnelProgress, approachProgress, tunnelServes, tunnelServesLink,")

anchor = """
// --- EE 1034: monsters with intent -----------------------------------------"""
block = """
// --- F-GAME-120 (EE 1721): a standing rift crosses from its own cell's ground
{
  const game = readFileSync(new URL("./game3.js", import.meta.url), "utf8");
  // Part 1 — planting reads the EDITED ground. The spawn geometry
  // numbers are the fixture's own (EE 1656, recomputed EE 1720):
  // the tuner cell (8, 8) generates 17, the ring cell (6, 10) 18.
  check("F-GAME-120: the fixture's ground numbers stand (tuner cell 17, ring cell 18)",
    heightAt("nova", 8, 8) === 17 && heightAt("nova", 6, 10) === 18);
  const sPlain = new Subspace();
  check("F-GAME-120: unedited, the edited-ground read is generation's ground",
    sPlain.groundHeightAt("nova", 6, 10) === heightAt("nova", 6, 10));
  const sEdit = new Subspace();
  const hRing = heightAt("nova", 6, 10);
  sEdit.setOverride("nova", 6, hRing + 1, 10, BLOCK.STONE);
  check("F-GAME-120: edited ground +1 in the ring column reads +1",
    sEdit.groundHeightAt("nova", 6, 10) === hRing + 1,
    `ground=${sEdit.groundHeightAt("nova", 6, 10)} h=${hRing}`);
  const sfSeg = game.slice(game.indexOf("function standFeetY"),
    game.indexOf("function surfaceStandY"));
  check("F-GAME-120: standFeetY plants from the edited ground (groundHeightAt), not generation",
    sfSeg.includes("return sub.groundHeightAt(realmId, Math.floor(x), Math.floor(z));") &&
    !sfSeg.includes("return heightAt("));
  check("F-GAME-120: the inverted-gravity branch still wins inside standFeetY (CEIL_Y - 1 first)",
    sfSeg.includes("return CEIL_Y - 1;") &&
    sfSeg.indexOf("return CEIL_Y - 1;") < sfSeg.indexOf("return sub.groundHeightAt("));
  const openSeg120 = game.slice(game.indexOf("function openRift"),
    game.indexOf("function carryMonsterThrough"));
  check("F-GAME-120: the F-GAME-60 Hall override ordering stands (Hall override still wins underground)",
    openSeg120.includes("underHall ? foxFeetY : undefined") &&
    game.includes("? feetY : standFeetY(realmId, x, z),"));
  check("F-GAME-120: the entry gate's 2.4 bound is untouched (Option A rejected in design)",
    game.includes("Math.abs(dy) < 2.4"));

  // Part 2 — completion on the approach line. The verdict below
  // is transitStep's own composition of the world's two progress
  // frames, restated here exactly as game3.js composes it (the
  // suite's standing style for game3, which is not importable
  // headless); the source pins after it hold the composition.
  const verdict = (end, approach, x, z) => {
    const p = tunnelProgress(end, x, z);
    const a = approachProgress(end, approach, x, z);
    return { p, a,
      crossed: p.along >= TUNNEL_LEN - 3 || (a && a.along >= TUNNEL_LEN - 3),
      aborted: p.along < -2 || (a && a.along < -2) ||
        (Math.abs(p.lat) > 3 && (!a || Math.abs(a.lat) > 3)) };
  };
  // The tune-168 spawn planting: land (8.5, 8.5), ring at
  // (6.0958, 10.9042) — exactly diagonal — so tunnelEndSpec's
  // tie-break snaps the bore due west (dx -1, dz 0).
  const diagEnd = { realmId: "nova", mx: 6, mz: 10, dx: -1, dz: 0, floorY: 18, gdir: 1 };
  const u = Math.SQRT1_2;
  const diagApproach = { x: -u, z: u };
  const mouth = { x: 6.5, z: 10.5 };
  const onApproach = (t) => [mouth.x + t * diagApproach.x, mouth.z + t * diagApproach.z];
  {
    let strandedAt = null, crossedAt = null;
    for (let t = 0; t <= 12.001; t += 0.25) {
      const [x, z] = onApproach(t);
      const v = verdict(diagEnd, diagApproach, x, z);
      if (v.aborted && strandedAt === null) strandedAt = t;
      if (v.crossed && crossedAt === null) crossedAt = t;
    }
    check("F-GAME-120: the diagonal-approach bore walk completes on the approach line",
      crossedAt !== null && crossedAt <= 12 && strandedAt === null,
      `crossedAt=${crossedAt} strandedAt=${strandedAt}`);
    const [gx, gz] = onApproach(4.5);
    const gv = verdict(diagEnd, diagApproach, gx, gz);
    check("F-GAME-120: at 4.5 blocks the bore frame alone would already have aborted (the gap this closes)",
      Math.abs(gv.p.lat) > 3 && !gv.aborted && !gv.crossed,
      `p.lat=${gv.p.lat} a.lat=${gv.a.lat}`);
  }
  {
    // The counterpoint stands: following the bore's own axis
    // (~12 blocks) still crosses, on the bore frame.
    let crossedAt = null, aborted = false;
    for (let t = 0; t <= 12.001; t += 0.25) {
      const v = verdict(diagEnd, diagApproach, mouth.x - t, mouth.z);
      if (v.aborted) aborted = true;
      if (v.crossed && crossedAt === null) crossedAt = t;
    }
    check("F-GAME-120: the bore-axis walk on a diagonal planting still crosses (counterpoint)",
      crossedAt === 12 && !aborted, `crossedAt=${crossedAt} aborted=${aborted}`);
    // Genuinely leaving: back out the way he came.
    const [bx, bz] = onApproach(-3);
    check("F-GAME-120: walking back out on the approach line still aborts (crossing unmade)",
      verdict(diagEnd, diagApproach, bx, bz).aborted === true);
    // Genuinely leaving: sideways beyond tolerance relative to
    // the travelled path (out of BOTH frames at once).
    const sx = mouth.x + 2 * diagApproach.x + 4 * u, sz = mouth.z + 2 * diagApproach.z + 4 * u;
    const sv = verdict(diagEnd, diagApproach, sx, sz);
    check("F-GAME-120: straying sideways beyond tolerance (both frames) still aborts",
      sv.aborted === true && Math.abs(sv.p.lat) > 3 && Math.abs(sv.a.lat) > 3,
      `p.lat=${sv.p.lat} a.lat=${sv.a.lat}`);
  }
  {
    // Axis-aligned regression: approach == bore axis, so both
    // frames read identically and every verdict is the shipped
    // bore-only verdict.
    const axEnd = { realmId: "nova", mx: 20, mz: 8, dx: 1, dz: 0, floorY: 12, gdir: 1 };
    const axApproach = { x: 1, z: 0 };
    let same = true;
    for (const [x, z] of [[32.5, 8.5], [33.5, 8.5], [18.0, 8.5], [26.5, 12.0], [26.5, 5.0], [26.5, 8.5]]) {
      const v = verdict(axEnd, axApproach, x, z);
      const boreOnly = { crossed: v.p.along >= TUNNEL_LEN - 3,
        aborted: v.p.along < -2 || Math.abs(v.p.lat) > 3 };
      if (v.crossed !== boreOnly.crossed || v.aborted !== boreOnly.aborted) same = false;
      if (v.a.along !== v.p.along || v.a.lat !== v.p.lat) same = false;
    }
    check("F-GAME-120: axis-aligned plantings cross exactly as today (frames identical, verdicts identical)",
      same);
    check("F-GAME-120: the axis-aligned bore-axis walk crosses at TUNNEL_LEN - 3 as shipped",
      verdict(axEnd, axApproach, 20 + TUNNEL_LEN - 3 + 0.5, 8.5).crossed === true);
  }
  // Source pins: transitStep composes the two frames as tested,
  // and beginTransit captures the approach from the link's end.
  const tsSeg = game.slice(game.indexOf("function transitStep"),
    game.indexOf("function disposeTransitMeshes"));
  check("F-GAME-120: transitStep reads the approach frame beside the bore frame",
    tsSeg.includes("approachProgress(end, T.approach, state.pos.x, state.pos.z)") &&
    tsSeg.includes("a.along >= TUNNEL_LEN - 3") &&
    tsSeg.includes("Math.abs(p.lat) > 3 && (!a || Math.abs(a.lat) > 3)"));
  const btSeg = game.slice(game.indexOf("function beginTransit"),
    game.indexOf("function buildTransitMeshes"));
  check("F-GAME-120: beginTransit captures the land -> ring approach of the end entered",
    btSeg.includes("endLike.x - endLike.landX") && btSeg.includes("endLike.z - endLike.landZ") &&
    btSeg.includes("approach,"));
}
""" + anchor
rep(t, anchor, block)
print("ALL EDITS OK")
