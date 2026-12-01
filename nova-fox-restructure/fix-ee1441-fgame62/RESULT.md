# F-GAME-62 — Joy stays in view — RESULT

Built EE 1444–1445, hub-side (aletheia-core), worktree ~/nf-ee1427,
branch `ee1427-fixes`, parent d28ccb5 (F-GAME-61).
Commit: **1bc8826** (one commit, NOT pushed).
Tree: builds/demo88 only (game3.js, world.js, test3.mjs).
Nothing staged for deployment, NF_SHIP_EE untouched (game3.js still
carries exactly 1 × `NF_SHIP_EE:1440` token), awsbox and
~/nf-identity-build untouched, no demo87 tree touched.

Fixture F-GAME-62 STAYS OPEN: its bar is Will's played verdict
("while Joy is present with the fox — walking, turning, and in a
fight — she remains within the player's view in ordinary play").
This build removes the defect by construction and pins the
geometry; Will's next playtest closes it.

## The defect (verified by reading, demo88 game3.js stepJoy)

stepJoy anchored Joy at back 1.15 BEHIND the fox relative to his
yaw, side 0.95, up 2.35, chased by k = 1 − exp(−3.2·dt). With
forward = (−sin yaw, −cos yaw) and right = (cos yaw, −sin yaw) her
target was −1.15·forward + 0.95·right + 2.35 up — the camera's
blind spot, re-anchored behind every turn. Probe numbers for the
old station under the cone rig below (probe-fgame62.out): rest
135.53°, run 161.85°, turns 153.19° / 134.41° off the view axis —
she was never in the cone at all. She was never visibility-flagged
off; the anchor geometry was the whole defect, as recon said.

## Shipped constants, with reasoning

New pure function in world.js (the codebase's "pure so the suite
can pin it" idiom, cf. foxVisionToggle / guardianStrikeDamage;
build3.py strips `export ` and concatenates world.js ahead of
game3.js, so stepJoy calls it directly):

    export function joyAnchor(pos, yaw) -> {x, y, z}
    JOY_ANCHOR_AHEAD = 2.8   (was: 1.15 BEHIND the fox)
    JOY_ANCHOR_SIDE  = 0.95  (right — unchanged from the old station)
    JOY_ANCHOR_UP    = 2.35  (her hovering height — unchanged)
    JOY_FOLLOW_RATE  = 10    (was 3.2; the exponential law is unchanged)

- SIDE and UP keep the old station's values exactly: her side and
  her hovering height were never the complaint; only the forward
  placement was.
- AHEAD: the brief's starting value +1.35 fails the cone math.
  Her perpendicular offset from the view axis cannot fall below
  ~1.24 blocks (side 0.95 across; up 2.35 − eye 1.62 = 0.73 above
  the eye), while at ahead 1.35 the along-axis reach is only ~1.31
  — rest angle 43.38°, outside the 37° half-angle before any
  movement. Ahead 2.4 also fails once movement and bob are in
  (run-with-bob 37.57° at rate 10). Ahead 2.6 passes (≤34.74°)
  but with ≤2.3° of margin. Ahead 2.8 is the shipped value:
  rest 25.01°, and ≥4.6° of margin in every movement sim at the
  shipped rate — margin held against the pitch and frame-rate
  variation the pins do not model.
- The bob (sin(now/340)·0.12) stays in stepJoy, added to the
  anchor's y exactly as before; everything else in stepJoy
  (flare, colors, scale, refreshJoyPortraits) is byte-identical —
  the game3.js diff is the anchor block only (14 lines).

## Lag-rate change (forced, with its numbers)

Old rate 3.2 → JOY_FOLLOW_RATE 10. The exponential law
k = 1 − exp(−rate·dt) is unchanged; only the rate moved.
Forcing numbers (probe-fgame62.mjs / probe-fgame62.out — the same
sim the pins run; new station throughout):

    rate 3.2:  run 61.65°   turn+ 46.98°   turn− 24.03°   (FAILS)
    rate 5:    run 42.13°   turn+ 39.35°                  (fails)
    rate 6:    run 38.28°   turn+ 37.03°                  (fails)
    rate 7:    run 35.91°   turn+ 35.37°                  (passes, ≤1.1° margin)
    rate 8:    run 34.30°   turn+ 34.13°                  (passes, ≤2.7° margin)
    rate 10:   run 32.28°   turn+ 32.41°   turn− 24.14°   (SHIPPED, ≥4.6° margin)

At 3.2 the run steady-state lag is speed/rate = 6.8/3.2 = 2.13
blocks — nearly the whole 2.8 forward station — so she trailed
back out of the cone even from the new anchor. Rate 10 cuts the
steady-state run lag to 0.68 blocks. Rates 7–8 pass the pins but
with thin margins; 10 was chosen for the ≥4.6° margin, at the
cost of a somewhat firmer follow (her lag is still visible:
0.68 blocks at a full run, ~8.5° of bearing lag in a 1.5 rad/s
turn).

## Camera rig used for the cone (read off game3.js)

- camera = new THREE.PerspectiveCamera(74, 1, 0.1, 400)
  (game3.js:3785) — 74° is the VERTICAL fov; conservative cone
  half-angle 37°.
- eye = eyePos() (game3.js:11289): pos + (0, 1.62, 0) under
  normal gravity; the frame sets camera.position = eye and
  camera.quaternion = Euler(pitch, yaw, roll, "YXZ")
  (game3.js:11397–11405).
- standing pitch: state.pitch initial −0.05 rad (game3.js:96).
- look direction: (−cos(pitch)·sin yaw, sin(pitch),
  −cos(pitch)·cos yaw).
- A point inside the 37° circular cone around that axis is
  inside the frustum at any aspect ≥ 1 (the horizontal
  half-angle is wider), so the circular cone is conservative.
- Fox run speed 6.8 blocks/s verified in game3.js:5422
  ((run ? 6.8 : 4.4) × swift) — the pin also asserts the
  literal in source.

## Pins (test3.mjs, F-GAME-62 section, +7 checks, all passing)

1. Rig grounding: the rig literals above stand in game3.js
   source (PerspectiveCamera 74, eye +1.62, pitch −0.05,
   run 6.8).
2. Wiring: stepJoy's body calls joyAnchor(state.pos, state.yaw)
   and JOY_FOLLOW_RATE; the old `const back = 1.15` station and
   `dt * 3.2` are gone from stepJoy.
3. Components: across 64 yaws, the anchor offset's forward
   component is +2.8 (positive — front-quarter, not merely less
   behind), right +0.95, up +2.35 (1e-9), and the shipped
   constants equal those values.
4. Anchor-in-cone at rest: 8 compass points covered by a fine
   1° sweep (360 yaws) — worst 25.01° of 37°.
5. Movement, run: real exponential chase at the shipped rate,
   60 fps slices, bob on the target exactly as stepJoy applies
   it, fox running forward at 6.8 blocks/s for 8 s, cone
   evaluated per step — worst 32.28°.
6. Movement, turn: same chase, fox standing and yawing at a
   constant 1.5 rad/s for 8 s (>1 full turn), one direction —
   worst 32.41°.
7. Movement, turn, other direction — worst 24.14°.

Turn rate justification: 1.5 rad/s ≈ 86°/s, a full turn in
~4.2 s — a brisk exploration turn, the fastest sustained
turning of ordinary play; faster mouse flicks are momentary,
not sustained stations Joy must hold.

## Re-pins

None. No existing pin moved: the only prior Joy pin (test3.mjs,
"Joy is present: a visible companion, built and stepped every
frame") asserts buildJoy/stepJoy presence strings, both
unchanged. All other 1512 baseline checks pass unedited.

## Gates

- `node --check game3.js`: clean. (`node --check world.js` also
  clean.)
- Unit suite in demo88: **1519 passed, 0 failed** (baseline
  1512/0 + 7 new F-GAME-62 checks). Output:
  test3-fgame62.out in this directory.
- Footprint: game3.js +8/−6, world.js +47/−0, test3.mjs +114/−0
  (169 insertions, 6 deletions total).
- One commit on ee1427-fixes, parent d28ccb5, NOT pushed.

## Deviations

- AHEAD shipped at 2.8, not the brief's starting 1.35, and the
  follow rate stiffened 3.2 → 10 — both inside the brief's
  stated bounds ("you may adjust the three constants modestly
  if the cone math demands it"; "you may stiffen the rate"),
  with the forcing numbers above. SIDE and UP are the brief's
  values unchanged.
- joyAnchor lives in world.js rather than game3.js: that is
  where the codebase's pure, suite-pinnable functions live
  (foxVisionToggle, guardianStrikeDamage are world.js exports
  that game3.js calls after build concatenation), and test3.mjs
  imports it from there.
