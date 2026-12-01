#!/usr/bin/env python3
"""F-GAME-62 edits: world.js joyAnchor + game3.js stepJoy + test3.mjs pins.
Each replacement is asserted to occur exactly once."""
import pathlib, sys

root = pathlib.Path.home() / "nf-ee1427" / "builds" / "demo88"

def sub(path, old, new, count=1):
    p = root / path
    s = p.read_text()
    n = s.count(old)
    assert n == count, f"{path}: expected {count} occurrence(s), found {n} for: {old[:80]!r}"
    p.write_text(s.replace(old, new))
    print(f"OK {path}: {old[:60]!r}...")

# ---------------- world.js: the pure anchor ----------------
world_anchor_old = """export function foxVisionReveals(m, pcx, pcy) {"""
world_anchor_new = """// ---------- Joy's station (F-GAME-62) --------------------------------------
// Will (EE 1427 playtest, verbatim): "joy hides / doesn't stay in
// view". Joy is a companion light meant to be seen (EE 995, item 8:
// "Joy should be present, visually"), but stepJoy stationed her
// BEHIND the fox (back 1.15, side 0.95, up 2.35): with forward =
// (-sin yaw, -cos yaw) and right = (cos yaw, -sin yaw) — the code's
// own convention (cf. riftEnd's dirx/dirz) — that anchor sits in the
// camera's blind spot, and every turn re-anchored her behind the
// new facing. The anchor geometry was the whole defect; she was
// never visibility-flagged off.
//
// Her new station is the front-quarter: AHEAD of the fox and to the
// same (right) side, at her unchanged hovering height. The numbers
// are forced by the real camera rig (game3.js: PerspectiveCamera
// vertical FOV 74 deg, half-angle 37 deg; eye at pos.y + 1.62;
// standing pitch -0.05 rad): the anchor's perpendicular offset from
// the view axis can never fall below ~1.24 blocks (side 0.95 across,
// up 2.35 - 1.62 = 0.73 above the eye), so a forward reach of 1.35
// would still sit 43.4 deg off axis at rest — outside the cone. At
// ahead 2.8 the rest angle is 25.0 deg, and the movement sims in
// test3.mjs (run at 6.8 blocks/s; full turns at 1.5 rad/s, bob
// included) stay inside the cone with margin. Side and up are the
// original station's values, unchanged: only the forward sign and
// reach moved, and the follow rate below.
//
// The follow keeps stepJoy's exponential law, k = 1 - exp(-rate*dt),
// stiffened from 3.2 to JOY_FOLLOW_RATE: at 3.2 the run steady-state
// lag (speed / rate = 6.8 / 3.2 = 2.13 blocks) trails her back out
// of the cone (run sim worst 61.7 deg at the new station); at 10 the
// lag is 0.68 blocks and every sim stays <= 32.5 deg.
export const JOY_ANCHOR_AHEAD = 2.8; // blocks ahead of the fox (was: 1.15 BEHIND)
export const JOY_ANCHOR_SIDE = 0.95; // blocks to his right (unchanged)
export const JOY_ANCHOR_UP = 2.35; // blocks above his feet (unchanged hovering height)
export const JOY_FOLLOW_RATE = 10; // exponential chase rate, 1/s (was 3.2)

// Joy's anchor point for a fox at pos facing yaw — pure so the
// suite can pin it (the foxVisionToggle idiom). The sin(now/340)
// bob is NOT here; stepJoy adds it to the returned y.
export function joyAnchor(pos, yaw) {
  const sx = Math.sin(yaw), cz = Math.cos(yaw);
  return {
    x: pos.x - sx * JOY_ANCHOR_AHEAD + cz * JOY_ANCHOR_SIDE,
    y: pos.y + JOY_ANCHOR_UP,
    z: pos.z - cz * JOY_ANCHOR_AHEAD - sx * JOY_ANCHOR_SIDE,
  };
}

export function foxVisionReveals(m, pcx, pcy) {"""
sub("world.js", world_anchor_old, world_anchor_new)

# ---------------- game3.js: stepJoy uses the anchor ----------------
stepjoy_old = """  const back = 1.15, side = 0.95, up = 2.35;
  const sx = Math.sin(state.yaw), cz = Math.cos(state.yaw);
  const tx = state.pos.x + sx * back + cz * side;
  const tz = state.pos.z + cz * back - sx * side;
  const ty = state.pos.y + up + Math.sin(now / 340) * 0.12;
  const k = 1 - Math.exp(-dt * 3.2);"""
stepjoy_new = """  // F-GAME-62: Joy's station is the front-quarter anchor (world.js
  // joyAnchor) — ahead of the fox, in view; she was stationed
  // behind him (back 1.15) and hid by construction.
  const anchor = joyAnchor(state.pos, state.yaw);
  const tx = anchor.x;
  const tz = anchor.z;
  const ty = anchor.y + Math.sin(now / 340) * 0.12;
  const k = 1 - Math.exp(-dt * JOY_FOLLOW_RATE);"""
sub("game3.js", stepjoy_old, stepjoy_new)

# ---------------- test3.mjs: import ----------------
sub("test3.mjs",
    "  inTheHall, foxVisionToggle, foxVisionReveals, FAMILIAR_RANGE_CELLS,\n",
    "  inTheHall, foxVisionToggle, foxVisionReveals, FAMILIAR_RANGE_CELLS,\n"
    "  joyAnchor, JOY_ANCHOR_AHEAD, JOY_ANCHOR_SIDE, JOY_ANCHOR_UP, JOY_FOLLOW_RATE,\n")

print("all edits applied")
