import pathlib
p=pathlib.Path("builds/demo173/world.js")
s=p.read_text()
assert "PRINCE_" not in s
block = r'''
// THE PRINCE (F-GAME-90 slice 5, EE 1760 design): the mesa redesigned
// per MONSTER-REDESIGN-UNCANNY §3.5 — Salten's Prince of the Forest:
// a great stag on the Mesa's high flat ground who does not flee.
// The kind id stays "mesa" — hp 2, FIGHT_STAGE_TICKS [8, 18], stage
// names [Sanded, Stepped, Tabled], MONSTER_ACTIONS [guard, lunge,
// spit], FIGHT_ACTION_BASE_TICKS 6, spit range 9, mesaRises 1-in-4
// in Logos only placed before the bracehold branch, hunter only,
// solitary, carriable, cap-counted, scar-only drops, visibility
// phase 0 only, and NO MONSTER_ACCEL entry are all untouched; this
// is body, head, shadow, motion discipline and voice only.
// Teaching addition (§3.5): some things are not hunting you. They
// are watching you, which is different, and worse.
// --- Antlers: one point too many on the LEFT — an odd count,
// visibly, if the player looks. The counts are named so the mesh
// builds exactly them and the suite can pin them exactly.
export const PRINCE_ANTLER_POINTS_LEFT = 7; // odd, exactly as designed
export const PRINCE_ANTLER_POINTS_RIGHT = 6; // exactly one fewer than the left
export function princeAntlerPoints(side) { return side === "left" ? PRINCE_ANTLER_POINTS_LEFT : PRINCE_ANTLER_POINTS_RIGHT; }
// --- Head: turns to face the fox at a CONSTANT 12 degrees per
// second regardless of distance — a turret's rate, not a neck's.
// princeHeadYaw steps the current yaw toward the target by at most
// the rate times dt, along the shortest arc, never overshooting.
export const PRINCE_HEAD_TURN_DEG_PER_S = 12; // 12 degrees per second, exactly as designed
export function princeHeadTurnRadPerS() { return PRINCE_HEAD_TURN_DEG_PER_S * Math.PI / 180; }
export function princeHeadYaw(currentYaw, targetYaw, dtS) {
  const cur = currentYaw || 0, tgt = targetYaw || 0;
  let diff = tgt - cur;
  while (diff > Math.PI) diff -= Math.PI * 2;
  while (diff < -Math.PI) diff += Math.PI * 2;
  const step = princeHeadTurnRadPerS() * Math.max(0, dtS || 0);
  if (Math.abs(diff) <= step) return tgt;
  return cur + Math.sign(diff) * step;
}
// --- Eyes: deer eyes with the shine DOUBLED — two specular points
// per eye, so the eyes read lit from a place the player is not.
export const PRINCE_SPECULAR_PER_EYE = 2; // two specular points per eye, exactly as designed
export function princeSpecularCount(eyes) { return (eyes || 2) * PRINCE_SPECULAR_PER_EYE; }
// --- Shadow: cast as if the sun were 10 degrees from where the
// realm's sun is. princeShadowAzimuthDeg offsets the realm sun's
// own azimuth (sunDirFor) by the named offset, wrapped to 0..360.
export const PRINCE_SHADOW_SUN_OFFSET_DEG = 10; // 10 degrees off the realm sun, exactly as designed
export function princeShadowAzimuthDeg(realmId) {
  return (sunDirFor(realmId).azimuthDeg + PRINCE_SHADOW_SUN_OFFSET_DEG) % 360;
}
// --- Repositioning: he does not approach; he REPOSITIONS. When
// the fox crosses a distance ring, the stag is simply at the new
// vantage on the player's next look — movement happens in the
// fox's blind intervals (the behind-the-fox discipline from
// F-GAME-44, used here as a feature). Composition, stated
// explicitly: this discipline is a DECISION, never a displacement.
// No helper here writes a position. A caller may move the body
// only to a candidate this decision admits, and that movement
// still integrates through _monsterMove's shipped constraint pass
// (_monsterEnterable: the F-GAME-44 bubble plus _monsterPassable),
// exactly like every other motion — so a reposition can never
// displace the body through walls or occupied ground. The shipped
// hunter movement stands untouched: the hunt path (the fight's own
// stalk, post and lunge, opts.hunt) is never repositioned, gated or
// re-timed by this layer, and MONSTER_ACCEL gains no mesa entry
// (monsterAccelFor still reads the shipped default 1.0), so the
// F-GAME-33/51/96/97 fight, pursuit, recoil and stance pins — which
// measure the shipped hunt spool on this kind — are unaltered.
export const PRINCE_RING_WIDTH_CELLS = 4; // the distance rings are 4 cells wide
export function princeRingIndex(distCells) {
  if (distCells === null || distCells === undefined || !isFinite(distCells) || distCells < 0) return -1;
  return Math.floor(distCells / PRINCE_RING_WIDTH_CELLS);
}
export function princeRingCrossed(prevDistCells, nextDistCells) {
  const a = princeRingIndex(prevDistCells), b = princeRingIndex(nextDistCells);
  return a >= 0 && b >= 0 && a !== b;
}
// The fox can watch a candidate only when it stands in his front
// half-plane (within 90 degrees of his heading). Behind that line
// is a blind interval: the fox cannot watch it happen there.
export const PRINCE_WATCH_HALF_ANGLE_DEG = 90; // the front half-plane the fox can watch
export function princeFoxCanWatch(fox, foxHeadingRad, cand) {
  if (!fox || !cand) return true; // unknown geometry reads as watchable: no reposition on doubt
  const dx = cand.x - fox.x, dy = cand.y - fox.y;
  if (Math.hypot(dx, dy) < 1e-9) return true; // the fox's own ground is always watchable
  let diff = Math.atan2(dy, dx) - (foxHeadingRad || 0);
  while (diff > Math.PI) diff -= Math.PI * 2;
  while (diff < -Math.PI) diff += Math.PI * 2;
  return Math.abs(diff) <= PRINCE_WATCH_HALF_ANGLE_DEG * Math.PI / 180 + 1e-9;
}
export function princeRepositionAllowed(args) {
  const a = args || {};
  if (!princeRingCrossed(a.prevDistCells, a.nextDistCells)) return false; // only on a ring crossing
  if (princeFoxCanWatch(a.fox, a.foxHeadingRad, a.candidate)) return false; // only inside a blind interval
  if (!a.candidate) return false;
  if (a.fox && a.candidate.x === a.fox.x && a.candidate.y === a.fox.y) return false; // never onto the fox
  if (typeof a.passable === "function" && !a.passable(a.candidate.x, a.candidate.y)) return false; // never through walls / refused ground (F-GAME-44 pass)
  if (Array.isArray(a.occupied) && a.occupied.some((o) => o && o.x === a.candidate.x && o.y === a.candidate.y)) return false; // never onto occupied ground
  return true;
}
// --- Sound: a single branch-snap, ONCE, from the wrong direction —
// the audio pan disagrees with his position by ~40 degrees. The
// once-only flag lives on the monster (m._princeSnapFired); this
// helper is its only reader in world terms.
export const PRINCE_BRANCH_SNAP_PAN_OFFSET_DEG = 40; // ~40 degrees off his true position, exactly as designed
export const PRINCE_BRANCH_SNAP_HZ = 1800; // a dry snap
export const PRINCE_BRANCH_SNAP_GAIN = 0.14;
export function princeBranchSnapPanDeg(trueBearingDeg) { return (trueBearingDeg || 0) + PRINCE_BRANCH_SNAP_PAN_OFFSET_DEG; }
export function princeBranchSnapShouldFire(m) { return !!m && !m._princeSnapFired; }
export function princeMarkBranchSnapFired(m) { if (m) m._princeSnapFired = true; return !!m; }
// --- Ears: ear flicks that arrive a HALF-SECOND after the sound
// that caused them.
export const PRINCE_EAR_FLICK_DELAY_MS = 500; // 0.5 s after the causing sound, exactly as designed
export function princeEarFlickAt(soundAtMs) { return (soundAtMs || 0) + PRINCE_EAR_FLICK_DELAY_MS; }
export function princeEarFlickDue(soundAtMs, nowMs) {
  if (soundAtMs === null || soundAtMs === undefined) return false;
  return (nowMs || 0) >= princeEarFlickAt(soundAtMs);
}
// --- Breath: visible in COLD realms only, timed to a resting
// deer's rate — 20% slower than it should be (0.8x resting). The
// cold list names the realms whose air shows breath; Logos Prime,
// his native ground, is not among them — his breath shows only
// when he is carried abroad into the cold.
export const PRINCE_BREATH_RATE_FACTOR = 0.8; // 0.8x resting, exactly as designed
export const PRINCE_RESTING_BREATH_MS = 3000; // a resting deer's breath period
export const PRINCE_COLD_REALMS = ["ashfall", "ni-knight", "halycon", "trust"]; // the cold realms
export function princeBreathPeriodMs() { return PRINCE_RESTING_BREATH_MS / PRINCE_BREATH_RATE_FACTOR; }
export function princeBreathVisible(realmId) { return PRINCE_COLD_REALMS.includes(realmId); }
export function princeBreathScale(realmId, tMs) {
  if (!princeBreathVisible(realmId)) return 1; // no visible breath outside the cold realms
  return 1 + 0.04 * Math.sin((tMs || 0) * Math.PI * 2 / princeBreathPeriodMs());
}

'''
anchor = "// THE BRACEHOLD: its own pace — slow by nature, like the husk's,"
assert anchor in s
s = s.replace(anchor, block + anchor, 1)
p.write_text(s)
print("world ok", len(s))
