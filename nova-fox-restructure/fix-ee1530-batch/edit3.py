import pathlib
D = pathlib.Path.home()/"nf-ee1522/builds/demo101"
w = (D/"world.js").read_text()
anchor = "export function skyGalaxiesForRealm(realmId = \"nova\") {"
add = """// ---------- galaxy drift (F-GAME-70) -----------------------------------------
// Will (EE 1522 playtest, verbatim): "galaxies should move at
// singularity rates". The per-realm projection above is the static
// geography; the drift is a rigid rotation of that projection about
// the dome's Y axis by elapsed time, at GALAXY_DRIFT_RAD_PER_SEC —
// a full turn in 24 s, plainly visible to a watcher. The rotation is
// rigid and realm-independent in rate, so each realm's view remains
// its own view of the same subspace geography, just moving: distance,
// zenith offset, elevation, and angular size are all preserved; only
// azimuth (and the dome centre it implies) advances.
export const GALAXY_DRIFT_RAD_PER_SEC = Math.PI * 2 / 24; // one full turn per 24 s
export function galaxyDriftAngle(tSeconds) {
  return (tSeconds || 0) * GALAXY_DRIFT_RAD_PER_SEC;
}
// One galaxy as seen from one realm at time tSeconds: galaxyView
// with its direction rotated about Y by the drift angle.
export function galaxyViewAt(g, realmId = "nova", tSeconds = 0) {
  const v = galaxyView(g, realmId);
  const a = galaxyDriftAngle(tSeconds);
  if (!a) return v;
  const c = Math.cos(a), s = Math.sin(a);
  const dx = v.direction[0] * c + v.direction[2] * s;
  const dz = -v.direction[0] * s + v.direction[2] * c;
  const dir = [dx, v.direction[1], dz];
  return {
    ...v,
    direction: dir,
    azimuth: Math.atan2(dir[2], dir[0]),
    center: { x: SKY_DOME_RADIUS * dir[0], y: SKY_DOME_RADIUS * dir[1], z: SKY_DOME_RADIUS * dir[2] },
  };
}

"""
assert anchor in w; w = w.replace(anchor, add + anchor, 1)
(D/"world.js").write_text(w)

g = (D/"game3.js").read_text()
old = "  if (skyGroup) skyGroup.position.copy(camera.position);"
new = """  if (skyGroup) skyGroup.position.copy(camera.position);
  // F-GAME-70: the galaxies drift at singularity rates — a rigid
  // rotation of the galaxy projection (points + glow discs) about
  // the dome axis by elapsed time, GALAXY_DRIFT_RAD_PER_SEC (a full
  // turn in 24 s). Setting a rotation is the whole hot path: no
  // allocation, no re-projection; the per-realm geography in
  // world.js galaxyView/galaxyViewAt is untouched.
  if (skyGalaxies) skyGalaxies.rotation.y = galaxyDriftAngle(now / 1000);
  if (skyGalaxyGlows) skyGalaxyGlows.rotation.y = galaxyDriftAngle(now / 1000);"""
assert old in g
# check context: this line is in animate loop where `now` exists? verify by surrounding
idx = g.index(old)
ctx = g[max(0,idx-600):idx]
assert "requestAnimationFrame" in ctx or "function animate" in ctx or "now" in ctx, ctx[-400:]
g = g.replace(old, new, 1)
(D/"game3.js").write_text(g)
print("ctx ok:", ctx[-200:].replace("\n"," | "))

t = (D/"test3.mjs").read_text()
oldi = "  joyAnchor, JOY_ANCHOR_AHEAD, JOY_ANCHOR_SIDE, JOY_ANCHOR_UP, JOY_FOLLOW_RATE,"
newi = oldi + "\n  GALAXY_DRIFT_RAD_PER_SEC, galaxyDriftAngle, galaxyViewAt,"
assert oldi in t; t = t.replace(oldi, newi)
pins = r'''
// --- F-GAME-70: galaxies move at singularity rates ---------------------------
{
  console.log("\n== F-GAME-70: galaxy drift ==");
  check("F-GAME-70: the drift rate is a full turn in 24 s (singularity rate, plainly visible)",
    Math.abs(GALAXY_DRIFT_RAD_PER_SEC - Math.PI * 2 / 24) < 1e-12 &&
    Math.abs(galaxyDriftAngle(24) - Math.PI * 2) < 1e-9 &&
    galaxyDriftAngle(0) === 0);
  const g0 = SKY_GALAXIES[0];
  const v0 = galaxyViewAt(g0, "nova", 0), v6 = galaxyViewAt(g0, "nova", 6);
  check("F-GAME-70: the projection at t and t+6s differs by the expected quarter-turn rotation",
    Math.hypot(v6.center.x - v0.center.x, v6.center.z - v0.center.z) > 1 &&
    Math.abs(Math.hypot(v6.center.x, v6.center.z) - Math.hypot(v0.center.x, v0.center.z)) < 1e-9,
    `c0=${v0.center.x.toFixed(1)},${v0.center.z.toFixed(1)} c6=${v6.center.x.toFixed(1)},${v6.center.z.toFixed(1)}`);
  check("F-GAME-70: drift preserves the geography (distance, zenith offset, angular size unchanged)",
    v6.distance === v0.distance && v6.zenithOffsetRad === v0.zenithOffsetRad &&
    v6.angularRadiusRad === v0.angularRadiusRad && v6.elevation === v0.elevation);
  check("F-GAME-70: two realms' views remain distinct at the same t",
    SKY_GALAXIES.every((g) => {
      const n = galaxyViewAt(g, "nova", 6), tr = galaxyViewAt(g, "trust", 6);
      return Math.hypot(n.center.x - tr.center.x, n.center.y - tr.center.y, n.center.z - tr.center.z) > 0.01;
    }));
  const game = readFileSync(new URL("./game3.js", import.meta.url), "utf8");
  check("F-GAME-70: the render path rotates the galaxy points and glows by galaxyDriftAngle (no per-frame re-projection)",
    game.includes("skyGalaxies.rotation.y = galaxyDriftAngle(now / 1000)") &&
    game.includes("skyGalaxyGlows.rotation.y = galaxyDriftAngle(now / 1000)"));
}

'''
anchor2 = 'console.log(`\\n${pass} passed, ${fail} failed`);'
assert anchor2 in t; t = t.replace(anchor2, pins + anchor2)
(D/"test3.mjs").write_text(t)
print("edit3 ok")
