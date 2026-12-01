import pathlib
D = pathlib.Path.home()/"nf-ee1522/builds/demo101"
w = (D/"world.js").read_text()
anchor = "// ---------- Joy's talk-pulse (F-GAME-67) -------------------------------------"
add = """// ---------- Joy's waypoint lean (F-GAME-72) ----------------------------------
// Will (EE 1522 playtest, verbatim): "Joy should subtly guide the user
// toward the waypoint". Her anchor is computed exactly as F-GAME-62
// ships it (joyAnchor), then its horizontal offset is rotated toward
// the waypoint's bearing by JOY_WAYPOINT_LEAN of the angular gap —
// a lean, never a pointing: the offset's length and height are
// preserved, and the result is clamped to JOY_GUIDE_MAX_OFF_AXIS_RAD
// from the fox's forward axis, inside the F-GAME-62 cone (rest angle
// 25.0 deg of the 37 deg half-cone; the clamp keeps the guided
// anchor at ~32.8 deg worst). With no waypoint, the anchor passes
// through value-for-value unchanged.
export const JOY_WAYPOINT_LEAN = 0.35;
export const JOY_GUIDE_MAX_OFF_AXIS_RAD = 0.52; // ~29.8 deg in the xz-plane
export function joyGuidedAnchor(anchor, pos, yaw, waypoint) {
  if (!waypoint) return { x: anchor.x, y: anchor.y, z: anchor.z };
  const ox = anchor.x - pos.x, oz = anchor.z - pos.z;
  const len = Math.hypot(ox, oz);
  if (!(len > 0)) return { x: anchor.x, y: anchor.y, z: anchor.z };
  const fx = -Math.sin(yaw), fz = -Math.cos(yaw);
  const rel = (vx, vz) => {
    let a = Math.atan2(vx * fz - vz * fx, vx * fx + vz * fz);
    return a;
  };
  const aOff = rel(ox, oz);
  const wx = waypoint.x - pos.x, wz = waypoint.z - pos.z;
  if (!(Math.hypot(wx, wz) > 0)) return { x: anchor.x, y: anchor.y, z: anchor.z };
  const aWp = rel(wx, wz);
  let d = aWp - aOff;
  while (d > Math.PI) d -= Math.PI * 2;
  while (d < -Math.PI) d += Math.PI * 2;
  let aNew = aOff + d * JOY_WAYPOINT_LEAN;
  aNew = Math.max(-JOY_GUIDE_MAX_OFF_AXIS_RAD, Math.min(JOY_GUIDE_MAX_OFF_AXIS_RAD, aNew));
  const base = Math.atan2(-fx, -fz) + Math.PI; // world angle of the offset frame
  // offset world direction: forward rotated by aNew (sign convention:
  // rel() measures from forward toward the right vector (cos yaw, -sin yaw))
  const rx = Math.cos(yaw), rz = -Math.sin(yaw);
  const dx = fx * Math.cos(aNew) + rx * Math.sin(aNew);
  const dz = fz * Math.cos(aNew) + rz * Math.sin(aNew);
  void base;
  return { x: pos.x + dx * len, y: anchor.y, z: pos.z + dz * len };
}

"""
assert anchor in w; w = w.replace(anchor, add + anchor, 1)
(D/"world.js").write_text(w)

g = (D/"game3.js").read_text()
old = """  const anchor = joyAnchor(state.pos, state.yaw);
  const tx = anchor.x;"""
new = """  let anchor = joyAnchor(state.pos, state.yaw);
  // F-GAME-72: while the Hall waypoint is active (the same showing
  // condition stepWaypoint uses), Joy's anchor leans subtly toward
  // the waypoint's bearing — a bounded rotation of her station, no
  // text, no arrow, no drag. No waypoint: the anchor is joyAnchor's,
  // unchanged.
  if (state.realm === "nova" && !sub.questDone && !playerInHall()) {
    anchor = joyGuidedAnchor(anchor, state.pos, state.yaw,
      { x: DUNGEON.shaftX + 0.5, z: DUNGEON.shaftZ + 0.5 });
  }
  const tx = anchor.x;"""
assert old in g; g = g.replace(old, new)
(D/"game3.js").write_text(g)

t = (D/"test3.mjs").read_text()
oldi = "  JOY_TALK_PULSE_MAX, joyTalkPulse,"
newi = oldi + "\n  JOY_WAYPOINT_LEAN, JOY_GUIDE_MAX_OFF_AXIS_RAD, joyGuidedAnchor,"
assert oldi in t; t = t.replace(oldi, newi)
pins = r'''
// --- F-GAME-72: Joy subtly guides toward the waypoint -------------------------
{
  console.log("\n== F-GAME-72: Joy waypoint lean ==");
  const pos0 = { x: 10, y: 20, z: -4 };
  check("F-GAME-72: with no waypoint the anchor is value-for-value today's joyAnchor",
    [0, 0.7, 1.9, 3.4, 5.5].every((yaw) => {
      const a = joyAnchor(pos0, yaw), b = joyGuidedAnchor(a, pos0, yaw, null);
      return a.x === b.x && a.y === b.y && a.z === b.z;
    }));
  const bearingErr = (p, wp) => {
    const a = Math.atan2(wp.x - pos0.x, wp.z - pos0.z), b = Math.atan2(p.x - pos0.x, p.z - pos0.z);
    let d = a - b; while (d > Math.PI) d -= 2 * Math.PI; while (d < -Math.PI) d += 2 * Math.PI;
    return Math.abs(d);
  };
  let improved = 0, runs = 0, lenOk = true, coneOk = true;
  const EYE_UP = 1.62, PITCH = -0.05, HALF_RAD = 37 * Math.PI / 180;
  const coneAngle = (fox, yaw, p) => {
    const cp = Math.cos(PITCH);
    const fx = -cp * Math.sin(yaw), fy = Math.sin(PITCH), fz = -cp * Math.cos(yaw);
    const vx = p.x - fox.x, vy = p.y - (fox.y + EYE_UP), vz = p.z - fox.z;
    const n = Math.hypot(vx, vy, vz);
    return Math.acos(Math.min(1, Math.max(-1, (vx * fx + vy * fy + vz * fz) / n)));
  };
  for (let i = 0; i < 36; i++) {
    const yaw = i * Math.PI / 18;
    for (let j = 0; j < 12; j++) {
      const wa = j * Math.PI / 6 + 0.13;
      const wp = { x: pos0.x + Math.sin(wa) * 40, z: pos0.z + Math.cos(wa) * 40 };
      const a = joyAnchor(pos0, yaw);
      const gu = joyGuidedAnchor(a, pos0, yaw, wp);
      runs++;
      if (bearingErr(gu, wp) < bearingErr(a, wp) - 1e-9) improved++;
      const la = Math.hypot(a.x - pos0.x, a.z - pos0.z), lg = Math.hypot(gu.x - pos0.x, gu.z - pos0.z);
      if (Math.abs(la - lg) > 1e-9 || gu.y !== a.y) lenOk = false;
      if (coneAngle(pos0, yaw, gu) > HALF_RAD) coneOk = false;
    }
  }
  check("F-GAME-72: over a yaw x waypoint-bearing run, the guided anchor's bearing error vs the waypoint is smaller than the unguided anchor's",
    improved > runs * 0.5, `improved=${improved}/${runs}`);
  check("F-GAME-72: the lean preserves offset length and height (a rotation, not a drag)",
    lenOk);
  check("F-GAME-72: the guided anchor stays inside the F-GAME-62 cone at every yaw and bearing (clamped)",
    coneOk);
  const game = readFileSync(new URL("./game3.js", import.meta.url), "utf8");
  const sj = game.slice(game.indexOf("function stepJoy(now, dt)"));
  const sjBody = sj.slice(0, sj.indexOf("\nfunction "));
  check("F-GAME-72: stepJoy applies joyGuidedAnchor only while the Hall waypoint is active (quest unfinished, in Nova, outside the Hall)",
    sjBody.includes("joyGuidedAnchor(anchor, state.pos, state.yaw") &&
    sjBody.includes('state.realm === "nova" && !sub.questDone && !playerInHall()') &&
    sjBody.includes("joyAnchor(state.pos, state.yaw)"));
}

'''
anchor2 = 'console.log(`\\n${pass} passed, ${fail} failed`);'
assert anchor2 in t; t = t.replace(anchor2, pins + anchor2)
(D/"test3.mjs").write_text(t)
print("edit5 ok")
