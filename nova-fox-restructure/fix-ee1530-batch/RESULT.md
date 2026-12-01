# EE 1522 fix batch — RESULT (producer, leaf builder)

- Written: EE 1534 (2026-11-29 10:54 CST). Work executed EE 1531–1534.
- Worktree: hub (aletheia-core) `~/nf-ee1522`, branch `ee1522-fixes`, based on exo
  `e334234c2761bbe49d136b9f175b6b78e14b6fc5`. Work confined to `builds/demo101`
  (fresh copy of `builds/demo99`; demo100 untouched, reserved for the consumer gate).
- Branch pushed to origin (producer branch only, no force):
  `git ls-remote origin refs/heads/ee1522-fixes` →
  `31cc590feb6d9e0e508876442306a39670059ea4` = local HEAD. ✓
- Producer discipline held: NF_SHIP_EE never stamped or changed, awsbox staging
  slot never touched, no staging performed. Merge-ready is the goal.
- Unit suite: baseline (demo101 as copied) **1853 passed, 0 failed** → final
  **1882 passed, 0 failed** (+29 pins). Suite fully green after every item's
  commit. `node --check` clean on the built module (`_built_module3.mjs`,
  which contains world.js + game3.js as built) after every item.
- Build idiom followed per item: `python3 build3.py` then `node test3.mjs`,
  hub-side.

## Item 1 — F-GAME-69, Small Sword damage
- Commit: `90235146af39733fdf82cfb9345c881f673313c8` (this commit also carries
  the demo99 → demo101 tree copy, the batch's base).
- Footprint: `builds/demo101/world.js`, `builds/demo101/test3.mjs`, plus the
  rebuilt `index.html` / `_built_module3.mjs` (build artifacts, every item).
- Change: `ITEM_DEFS.sword.damage` 1 → 2 (the per-weapon damage mechanism the
  strike paths already consume: `tryStrike` / `applyStrikeHit` /
  `stepDashCombat` land `damage` × `strikeMonster`). Sword `use` text updated
  ("hits for 2 … two landed swings fell a glimmer"); the pre-existing F-GROK-9
  pin that asserted the old "three landed swings" text was updated to match —
  named here as a deviation-by-necessity: the old pin encoded the exact
  behaviour the fixture orders changed.
- What the Lance keeps (read from the code, not assumed): range **7.5** vs the
  sword's **5.2** (`ITEM_DEFS`), and its swing renders at **1.5× scale** in the
  fox's hand (game3.js `showSwing`, `state.weapon === "lance" ? 1.5 : 1`).
  The guardian's shuttered-Heart gate (`guardianStrikeDamage`, world.js)
  answers both weapons by the same rule, so damage parity at 2 does not
  collapse the Lance: it remains the longer arm.
- Pins (6, all passing): sword damage = 2 > paw 1; Lance distinction stands
  (range 7.5 > 5.2, both damage 2); TTK flicker (hp 2): paw 2 strikes, sword 1;
  TTK glimmer/surface (hp 3): paw 3 strikes, sword 2. Suite after item: 1859/0.

## Item 2 — F-GAME-71, breakthrough popup cap
- Commit: `498b5a20607c5971d52677332b3fa1aa6652638b`
- Footprint: `builds/demo101/world.js`, `builds/demo101/game3.js`,
  `builds/demo101/test3.mjs` (+ rebuilt artifacts).
- Change: `BREAKTHROUGH_POPUP_CAP = 2` + pure `breakthroughPopupAllowed(n)`
  in world.js. In game3.js, the shaping strike's "broken through — for good"
  popup is gated by module-level `let breakthroughPopupsShown = 0`, incremented
  only when a popup actually shows. Session scoping uses the game's own idiom:
  module load = session, the same scoping as `collectBeaten` ("played this
  session"); the counter is never persisted, so a fresh load/session resets
  the allowance by construction. Break behaviour, yield, noise, and all other
  feedback unchanged. The chisel path's different copy ("shaping strike —
  broken through") is untouched.
- Pins (4): cap = 2 and predicate admits exactly showings 1–2; source pin —
  the popup is gated by the counter (3rd+ qualifying strike shows no popup);
  counter is per-session module state, declared once, never persisted;
  chisel copy untouched by the cap. Suite after item: 1863/0.

## Item 3 — F-GAME-70, galaxies move
- Commit: `5b79f5692e4851048681d9406d22963d109922b8`
- Footprint: `builds/demo101/world.js`, `builds/demo101/game3.js`,
  `builds/demo101/test3.mjs` (+ rebuilt artifacts).
- Change: named rate constant `GALAXY_DRIFT_RAD_PER_SEC = 2π/24` — **one full
  turn in 24 seconds**, plainly visible to a watcher. world.js gains
  `galaxyDriftAngle(t)` and `galaxyViewAt(g, realmId, t)` (rigid Y-rotation of
  `galaxyView`). The render path (game3.js, beside the per-frame skyGroup
  camera follow) sets `skyGalaxies.rotation.y` and `skyGalaxyGlows.rotation.y`
  from elapsed time — a rotation assignment only: no per-frame allocation, no
  re-projection. Per-realm identity holds: the rotation is rigid and
  realm-independent in rate; distance, zenith offset, elevation, and angular
  size are preserved, so each realm's sky remains its own view of the same
  subspace geography, moving.
- Pins (5): rate = full turn in 24 s; projection at t vs t+6 s differs by the
  expected quarter-turn (centre moved, horizontal radius preserved); drift
  preserves geography (distance/zenith/angular size/elevation); two realms'
  views remain distinct at the same t; render-path source pin (both rotations
  set from `galaxyDriftAngle(now / 1000)`). Suite after item: 1868/0.

## Item 4 — F-GAME-67, Joy talk-pulse
- Commit: `50107aa828dbbf5357c5a83e104950ae9a3846cb`
- Footprint: `builds/demo101/world.js`, `builds/demo101/game3.js`,
  `builds/demo101/test3.mjs` (+ rebuilt artifacts).
- Change: `joyTalkPulse(currentTime, duration)` in world.js — an envelope OF
  the stream: a phrase swell (sin over the beat's playback progress) carrying
  a syllabic ripple whose phase is locked to the element's `currentTime`.
  It is a function of stream position alone — pause the stream and the pulse
  freezes; it is not a wall-clock metronome. Read of the audio path: narration
  beats play on plain `Audio` elements (`narration.speaking`) created outside
  the sfx AudioContext, so no AnalyserNode is attached (attaching one would
  mean re-routing the narration elements through a MediaElementSource — a
  larger change than the fixture needs); the brief's timing-envelope path is
  the one used, and this is recorded as the mechanism choice, not a shortcut.
  In `stepJoy`: `talkPulse = joyTalkPulse(narration.speaking.currentTime,
  narration.speaking.duration)` while `speakingId` stands, else exactly 0;
  stored on `joyMesh.userData.talkPulse`. The pulse modulates scale only:
  speaking scale target is now `1 + JOY_TALK_PULSE_MAX (0.45) × talkPulse`,
  replacing the old constant 1.45 speaking swell. Her F-GAME-62 station
  (stepJoy still anchors through `joyAnchor`) and her flare identity
  (fight/flare colours and swell) are unchanged; the F-GAME-62 pins were
  re-run as part of the full suite and pass.
- Pins (5): zero when idle (no position/duration); pulse varies while a beat
  plays (>20 distinct values over a 4 s beat, max > 0.5); pulse is a function
  of stream position alone (same position → same pulse); envelope closes at
  the beat's end and stays in [0, 1]; stepJoy source pin (drives from
  `narration.speaking` position, modulates scale, station intact).
  Suite after item: 1873/0.

## Item 5 — F-GAME-72, Joy waypoint guidance
- Commit: `e3bb5693615e7951139e67d2b0649a5be6ced7e2`
- Footprint: `builds/demo101/world.js`, `builds/demo101/game3.js`,
  `builds/demo101/test3.mjs` (+ rebuilt artifacts).
- Change: `joyGuidedAnchor(anchor, pos, yaw, waypoint)` in world.js with
  named constants `JOY_WAYPOINT_LEAN = 0.35` (fraction of the angular gap
  toward the waypoint bearing) and `JOY_GUIDE_MAX_OFF_AXIS_RAD = 0.52`
  (~29.8° in the xz-plane — the clamp that keeps the guided anchor inside
  the F-GAME-62 cone: unguided rest angle 25.0° of the 37° half-cone,
  guided worst ≈ 32.8°). The lean rotates the anchor's horizontal offset
  only: offset length and height are preserved — a lean, not a drag.
  `stepJoy` applies it only under `stepWaypoint`'s own showing condition
  (`state.realm === "nova" && !sub.questDone && !playerInHall()`), targeting
  the Hall shaft (`DUNGEON.shaftX + 0.5, DUNGEON.shaftZ + 0.5`). No text, no
  arrow. With no waypoint active, `joyGuidedAnchor` is never called and the
  anchor is `joyAnchor`'s, unchanged; the function itself also passes the
  anchor through value-for-value on a null waypoint.
- Pins (5): no-waypoint anchor value-for-value identical across a yaw sweep;
  over a 36-yaw × 12-bearing run (432 cases) the guided anchor's bearing
  error vs the waypoint is smaller than the unguided anchor's in the
  majority of cases (post-fix run: the pin passes; the first build of this
  item leaned the wrong way — a sign error in the relative-angle helper,
  caught by this pin at 156/432 and fixed before commit); lean preserves
  offset length and height; guided anchor stays inside the F-GAME-62 cone
  at every yaw and bearing (real camera-rig cone math, as in F-GAME-62);
  stepJoy source pin (guidance only under the waypoint showing condition).
  The F-GAME-62 pins were re-run in the full suite and pass.
  Suite after item: 1878/0.

## Item 6 — SSO return (verification only; no commit — path sound)
Exercised end-to-end hub-side at EE 1533–1534 against the demo101 build,
served locally by a mock of the documented phext.tech return (mock +
CDP probe kept with this batch: `sso/mock_gateway.py`, `sso/sso_probe.mjs`,
`sso/run.sh` in this directory; hub copies at `~/mock_gateway.py`,
`~/sso_probe.mjs`, `~/run.sh`). Real headless Chromium (Playwright
chromium-1255 build, SwiftShader flags per the tree's own CDP harness)
driving the real built `index.html`. The mock token is a JWT-shaped
HMAC-SHA256-signed token minted by the mock (header.payload.signature,
characters inside `takeLoginToken`'s accepted class `[A-Za-z0-9._-]`).

Per-step record — **PASS on every game-side step**:
1. PASS — game loads; `NOVA_FOX3.loginUrl()` returns the documented handoff:
   `https://phext.tech/api/game-login?back=https%3A%2F%2Ffox.phext.io%2F`.
2. PASS — before the return, no token stands (`hasToken() === false`).
3. PASS — mock `/api/game-login?back=<game URL>` (live-session leg) answers
   302 to the back URL with `#np_token=` in the fragment; the fragment
   arrives and `takeLoginToken` stores the token
   (`localStorage["nova-phox-token"]` = the minted token).
4. PASS — signed-in state visible in the game: `NOVA_FOX3.hasToken() === true`.
5. PASS — fragment scrubbed from the URL after intake
   (`history.replaceState`; final URL carries no `np_token`).
6. PASS — auth prompt decision after intake is
   `{"show": false, "reason": "session-token"}` (no prompt for a signed-in fox).
7. PASS — game still running after intake (board present, no crash).
8. PASS — the mock's no-session leg presents a sign-in form (it does not
   bounce to an app shell).
9. PASS — submitting the mock sign-in completes the SAME return: redirect to
   `?back=` with `#np_token=`, token stored again.

Boundary, named precisely: **the signature gate is not the game's.** The
game performs no signature verification at intake — `takeLoginToken`
(game3.js) accepts the fragment's token by shape and stores it. The
signature is verified by the phext.tech gateway when the game later
presents the token as a Bearer credential on writes; a 401 there clears
the stored token (game3.js, the outbox flush's 401 handling). That
gateway leg cannot be exercised locally — it needs the real phext.tech
gateway (and, for the live-session leg, Will's own session). Everything
up to that gate is verified above. No game-side defect was found, so
item 6 carries no commit, per the brief.

Cross-surface requirement text (for DEV-LOOP-LOG — coordinator appends;
this batch does not edit DEV-LOOP-LOG.md):

> phext.tech /api/game-login must return to the ?back= URL with #np_token= for BOTH session states — with a live session it mints the return directly; without one it must present sign-in and then complete the same return, never bounce to the Phext Edit shell.

## Item 7 — F-GAME-68, Penny v1 font
- Commit: `31cc590feb6d9e0e508876442306a39670059ea4`
- Footprint: `builds/demo101/assets/Penny-v1.woff2` (new),
  `builds/demo101/page3.html`, `builds/demo101/build3.py`,
  `builds/demo101/test3.mjs` (+ rebuilt `index.html`).
- Change: the woff2 was copied from `~/workspace/emise-font/out/Penny-v1.woff2`
  on the hatch VM into the tree at `assets/Penny-v1.woff2` (488,404 bytes;
  sha256 **863fe150f32d3a69874c325597550d7fb326cb86c6617c964af45d0c3f1606bc**,
  identical on both sides of the copy). Wiring follows the build's own asset
  idiom: `build3.py` embeds the font base64 as a `data:font/woff2` URI into
  page3.html's `@font-face` (the narration-audio / WASM-core embed idiom; the
  Lite shell gets the same embed), so the single file still opens from
  file:// with no network fetch. `font-family: "Penny v1"` leads the body
  stack and every Georgia display stack (9 `Georgia, "Times New Roman", serif`
  and 15 `Georgia, serif` stacks rewired); the prior stacks remain as fallback
  after Penny v1 in every case.
- Pins (4): shipped font file's sha256 equals the pinned Penny v1 hash;
  page3.html declares the @font-face and leads body + display stacks with
  Penny v1 (fallbacks kept); built index.html carries the @font-face with the
  font embedded (data URI present, no placeholder token left); the embedded
  data URI decodes to the shipped font file byte-for-byte.
  Suite after item: **1882/0** (final).

## Deviations and notes
- Item 1: one pre-existing pin (F-GROK-9's sword `use`-text pin) was updated
  because it asserted the exact damage text the fixture orders changed;
  recorded under Item 1 above. No other pre-existing pins were modified.
- Item 4: AnalyserNode path not used — narration elements are plain `Audio`
  elements outside the sfx AudioContext; the brief's timing-envelope path is
  used instead (recorded under Item 4).
- Item 5: the first build leaned the wrong way (sign error); the pin caught
  it before commit and the committed code is the fixed version (1878/0).
- Item 6: no commit (verification only, path sound). The mock/probe scripts
  live with this RESULT (not in the game tree).
- Nothing staged, nothing stamped, awsbox untouched. DEV-LOOP-LOG.md and
  ACCEPTANCE-FIXTURES.md were NOT edited by this batch — the texts below are
  for the coordinator to append.

---

## MERGE REQUEST texts (exact, per item)

### MR — Item 1 (F-GAME-69)
```
MERGE REQUEST — F-GAME-69 (EE 1531, producer branch ee1522-fixes, demo101)
Commit: 90235146af39733fdf82cfb9345c881f673313c8
Change: ITEM_DEFS.sword.damage 1 -> 2 in builds/demo101/world.js (sword use text updated to match). The bare paw stays at damage 1; the Star Lance keeps its distinction — range 7.5 vs the sword's 5.2 and its 1.5x swing scale in the view.
Pins: 6 new F-GAME-69 pins (damage ordering, Lance distinction, flicker hp2 paw x2/sword x1, glimmer hp3 paw x3/sword x2). One pre-existing F-GROK-9 pin updated: it asserted the old "three landed swings" use text.
Suite: 1859 passed, 0 failed (baseline 1853/0). node --check clean on the built module.
Ask: consumer gate on demo101, then merge ee1522-fixes to exo.
```

### MR — Item 2 (F-GAME-71)
```
MERGE REQUEST — F-GAME-71 (EE 1531, producer branch ee1522-fixes, demo101)
Commit: 498b5a20607c5971d52677332b3fa1aa6652638b
Change: the shaping strike's "broken through — for good" popup shows at most twice per game session. world.js: BREAKTHROUGH_POPUP_CAP = 2 + breakthroughPopupAllowed. game3.js: module-level breakthroughPopupsShown (module load = session, the collectBeaten idiom; never persisted, so a new session resets it) gates only that popup. Break behaviour, yield, and other feedback unchanged; the chisel path's different copy is untouched.
Pins: 4 new F-GAME-71 pins.
Suite: 1863 passed, 0 failed. node --check clean on the built module.
Ask: consumer gate on demo101, then merge ee1522-fixes to exo.
```

### MR — Item 3 (F-GAME-70)
```
MERGE REQUEST — F-GAME-70 (EE 1531, producer branch ee1522-fixes, demo101)
Commit: 5b79f5692e4851048681d9406d22963d109922b8
Change: galaxies drift at singularity rates. world.js: GALAXY_DRIFT_RAD_PER_SEC = 2pi/24 (one full turn in 24 s), galaxyDriftAngle, galaxyViewAt. game3.js render path rotates the galaxy points and glow discs by elapsed time (rotation assignment only — no per-frame allocation, no re-projection). Per-realm projection identity preserved: distance, zenith offset, and angular size are invariant under the drift; realms' views remain distinct.
Pins: 5 new F-GAME-70 pins.
Suite: 1868 passed, 0 failed. node --check clean on the built module.
Ask: consumer gate on demo101, then merge ee1522-fixes to exo.
```

### MR — Item 4 (F-GAME-67)
```
MERGE REQUEST — F-GAME-67 (EE 1531, producer branch ee1522-fixes, demo101)
Commit: 50107aa828dbbf5357c5a83e104950ae9a3846cb
Change: Joy pulses when she talks, driven by the voice stream. world.js: joyTalkPulse(currentTime, duration) — phrase swell x syllabic ripple locked to the speaking element's playback position; exactly 0 when idle. game3.js stepJoy reads narration.speaking.currentTime/duration and modulates her scale by 1 + JOY_TALK_PULSE_MAX (0.45) x pulse, replacing the constant 1.45 speaking swell. Narration elements are plain Audio elements outside the sfx AudioContext, so the timing envelope is the driver (no AnalyserNode re-route). Her F-GAME-62 station and flare identity are unchanged; F-GAME-62 pins re-run green.
Pins: 5 new F-GAME-67 pins.
Suite: 1873 passed, 0 failed. node --check clean on the built module.
Ask: consumer gate on demo101, then merge ee1522-fixes to exo.
```

### MR — Item 5 (F-GAME-72)
```
MERGE REQUEST — F-GAME-72 (EE 1531, producer branch ee1522-fixes, demo101)
Commit: e3bb5693615e7951139e67d2b0649a5be6ced7e2
Change: Joy subtly guides toward the waypoint. world.js: joyGuidedAnchor with JOY_WAYPOINT_LEAN = 0.35 and JOY_GUIDE_MAX_OFF_AXIS_RAD = 0.52 — joyAnchor's offset rotated toward the waypoint bearing by 0.35 of the gap, clamped inside the F-GAME-62 cone; offset length and height preserved. game3.js stepJoy applies it only while the Hall waypoint is active (stepWaypoint's showing condition). No text, no arrow, no drag; with no waypoint the anchor is byte-for-byte today's.
Pins: 5 new F-GAME-72 pins (no-waypoint identity, bearing-error improvement over 432 yaw x bearing cases, length/height preservation, cone clamp under the real camera rig, stepJoy source condition). F-GAME-62 pins re-run green.
Suite: 1878 passed, 0 failed. node --check clean on the built module.
Ask: consumer gate on demo101, then merge ee1522-fixes to exo.
```

### MR — Item 6 (SSO return, verification only)
```
MERGE REQUEST — SSO return verification (EE 1534, producer branch ee1522-fixes, demo101)
Commit: none — verification only, no game-side defect found.
Record: the game's SSO return path was exercised end-to-end against the demo101 build served locally hub-side, with a local mock of phext.tech's documented /api/game-login return (JWT-shaped HMAC-signed token, 302 to ?back= with #np_token=). All 9 steps PASS: loginUrl() builds the documented handoff; the fragment arrives; takeLoginToken stores the token; NOVA_FOX3.hasToken() stands true; the fragment is scrubbed; the auth-prompt decision becomes session-token; the mock's no-session leg presents sign-in and completes the same return.
Boundary: the game performs no signature verification at intake; the signature is verified by the phext.tech gateway when the token is presented as a Bearer credential (a 401 clears it). That gateway leg needs the real gateway / Will's session and was not exercised.
Cross-surface requirement (for the phext.tech surface, rebuilt in another chat): phext.tech /api/game-login must return to the ?back= URL with #np_token= for BOTH session states — with a live session it mints the return directly; without one it must present sign-in and then complete the same return, never bounce to the Phext Edit shell.
Ask: no merge action for this item; carry the cross-surface requirement to the phext.tech rebuild.
```

### MR — Item 7 (F-GAME-68)
```
MERGE REQUEST — F-GAME-68 (EE 1531, producer branch ee1522-fixes, demo101)
Commit: 31cc590feb6d9e0e508876442306a39670059ea4
Change: the Penny v1 font is the game's font. assets/Penny-v1.woff2 ships in the tree (488404 bytes, sha256 863fe150f32d3a69874c325597550d7fb326cb86c6617c964af45d0c3f1606bc); build3.py embeds it base64 as a data URI into page3.html's @font-face (the build's narration/WASM embed idiom, Lite shell included). "Penny v1" leads the body stack and every Georgia display stack; prior stacks remain as fallback.
Pins: 4 new F-GAME-68 pins (font sha256, page wiring, built index.html carries the embedded @font-face, embedded bytes decode byte-for-byte to the shipped file).
Suite: 1882 passed, 0 failed (final for the batch). node --check clean on the built module.
Ask: consumer gate on demo101, then merge ee1522-fixes to exo.
```

---

## Fixture annotation texts (exact — coordinator appends to ACCEPTANCE-FIXTURES.md)

### F-GAME-69
```
Annotation (EE 1534): BUILT-AWAITING-PLAYED-PATH — producer branch ee1522-fixes, commit 90235146af39733fdf82cfb9345c881f673313c8 (demo101). ITEM_DEFS.sword.damage 1 -> 2; bare paw stays 1; the Star Lance keeps range 7.5 vs the sword's 5.2 and its 1.5x swing scale. TTK pins in test3.mjs: flicker (hp 2) paw x2 / sword x1; glimmer (hp 3) paw x3 / sword x2. Unit suite 1859/0 at the item commit, 1882/0 at batch close. Awaiting the played path on the consumer gate copy.
```

### F-GAME-71
```
Annotation (EE 1534): BUILT-AWAITING-PLAYED-PATH — producer branch ee1522-fixes, commit 498b5a20607c5971d52677332b3fa1aa6652638b (demo101). The shaping "broken through — for good" popup is capped at 2 showings per game session (BREAKTHROUGH_POPUP_CAP + module-level per-session counter in game3.js; a fresh load resets it). Break/yield/other feedback unchanged; the chisel path's different copy untouched. 4 pins in test3.mjs. Unit suite 1863/0 at the item commit, 1882/0 at batch close. Awaiting the played path on the consumer gate copy.
```

### F-GAME-70
```
Annotation (EE 1534): BUILT-AWAITING-PLAYED-PATH — producer branch ee1522-fixes, commit 5b79f5692e4851048681d9406d22963d109922b8 (demo101). Galaxies drift at GALAXY_DRIFT_RAD_PER_SEC = 2pi/24 (one full turn in 24 s): world.js galaxyViewAt + the render path rotates the galaxy points and glow discs by elapsed time, no per-frame allocation or re-projection; per-realm projection identity preserved (distance/zenith/angular size invariant, realms distinct). 5 pins in test3.mjs. Unit suite 1868/0 at the item commit, 1882/0 at batch close. Awaiting the played path on the consumer gate copy.
```

### F-GAME-67
```
Annotation (EE 1534): BUILT-AWAITING-PLAYED-PATH — producer branch ee1522-fixes, commit 50107aa828dbbf5357c5a83e104950ae9a3846cb (demo101). Joy's scale pulses from joyTalkPulse(narration.speaking.currentTime, narration.speaking.duration) — an envelope of the voice stream's own playback position (phrase swell x syllabic ripple), exactly 0 when she is not speaking; JOY_TALK_PULSE_MAX = 0.45. Her F-GAME-62 station and flare identity are unchanged (F-GAME-62 pins re-run green). 5 pins in test3.mjs. Unit suite 1873/0 at the item commit, 1882/0 at batch close. Awaiting the played path on the consumer gate copy.
```

### F-GAME-72
```
Annotation (EE 1534): BUILT-AWAITING-PLAYED-PATH — producer branch ee1522-fixes, commit e3bb5693615e7951139e67d2b0649a5be6ced7e2 (demo101). While the Hall waypoint is active, Joy's anchor leans toward the waypoint bearing: joyGuidedAnchor rotates joyAnchor's offset by JOY_WAYPOINT_LEAN = 0.35 of the angular gap, clamped to JOY_GUIDE_MAX_OFF_AXIS_RAD = 0.52 so she stays in the F-GAME-62 cone (pins re-run green); offset length/height preserved; no waypoint = anchor unchanged value-for-value. 5 pins in test3.mjs. Unit suite 1878/0 at the item commit, 1882/0 at batch close. Awaiting the played path on the consumer gate copy.
```

### F-GAME-68
```
Annotation (EE 1534): BUILT-AWAITING-PLAYED-PATH — producer branch ee1522-fixes, commit 31cc590feb6d9e0e508876442306a39670059ea4 (demo101). Penny v1 ships in the tree at assets/Penny-v1.woff2 (488404 bytes, sha256 863fe150f32d3a69874c325597550d7fb326cb86c6617c964af45d0c3f1606bc) and is embedded by build3.py as a data URI into the @font-face; "Penny v1" leads the body stack and every Georgia display stack, prior stacks kept as fallback. 4 pins in test3.mjs, including the embedded bytes decoding byte-for-byte to the shipped file. Unit suite 1882/0 at batch close. Awaiting the played path on the consumer gate copy.
```
