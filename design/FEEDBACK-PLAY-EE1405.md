# FEEDBACK — Play EE 1405 (demo80 install)

Recorded EE 1416 (2026-11-28 21:07 CST). Will played the
EE 1405 build (demo80 — portal code 168 / The Workshop +
#24 harness hardening, installed by Will) and gave four
items. A requirements window is open on this batch: the
items are recorded verbatim and fixtured (F-GAME-50..53);
fixes dispatch when the window closes. CLAIMED-BY-CHAT —
the dev-loop cron does not pick these up mid-window.

## Will's items, verbatim

1. "stop calling The Hall 'The Barrow' - wtf is that? AI SLOP"
2. "monster motion is not realistic - they should control accel, not vel or pos"
3. "portals do not actually connect realms - they often just travel around the same single map"
4. "monster combat just isn't fun"

## Fixtures

- F-GAME-50 — naming: no player-visible text names the Hall
  "The Barrow" (item 1).
- F-GAME-51 — monster motion is acceleration-controlled
  (item 2).
- F-GAME-52 — portals connect genuinely different realms
  (item 3).
- F-GAME-53 — combat fun: Will's played verdict after the
  motion + portal fixes (item 4).

## Recon (EE 1416, read-only, demo80 lineage)

Evidence class: read-back from the hub tree ~/nf-repo/
builds/demo80 (the EE 1405 ship Will played) + git history.
Raw output: ~/workspace/nova-fox-restructure/recon-ee1416/
(recon1.out, recon2.out, recon3.out + leg scripts).

### Item 1 — "The Barrow" (F-GAME-50)

- The word lives in exactly one source: speedrun.js:45,
  the split table — `{ beat: "BEAT-barrow", name: "The
  Barrow Hall" }` — plus its own RUN_FINISH_RULE ("reach
  the Deep Stone (the Nova Heart) in the barrow").
  Everything else carrying the string is a copy of that
  source: the built index.html / _built_module3.mjs, one
  hit in each shipped world package (assets/*/nova-fox
  .phext — the package embeds the module source), a pin in
  test3.mjs:2487, and one line in the dev-only PLAN.md:459.
- It IS player-visible: game3.js srFireSplit() toasts
  `${split.name} — ${time}` when the beat fires, so a run
  shows "The Barrow Hall — <time>" on screen, and the
  splits record carries the name.
- The Hall's authorized name in the game's own text is
  "The Unexpected Hall": the very same beat's line in
  game3.js:1672 reads "The Unexpected Hall, Fox. Find the
  Shadow, strike at the Heart…", and world.js names it The
  Unexpected Hall throughout (inTheHall, the Fox Vision
  comments, Will 2026-11-26). "Barrow" is an internal
  codename for the shaft/dungeon under the Hall that
  leaked into a display name.
- Entry point: the string is already present in the
  repo's canonical-home import (f32f6f7, EE 966) — the
  speedrun leg is demo16-era work, merged into the main
  line at EE 987 (1e312bf). The dev record was using
  "barrow" as a place word by EE 1032 (demo30 commit:
  "vault cap over the barrow shaft"). No commit in the
  record shows Will naming the Hall "The Barrow".

### Item 2 — monster motion (F-GAME-51)

- There is no velocity state to control. A grep for
  .vx / .vy / velocity across demo80 world.js returns
  zero hits. A monster's position IS its cell (m.gx,
  m.gy), and _monsterStep (world.js:1818) writes m.gx /
  m.gy directly to the adjacent cell it greedily chooses
  toward the target (axes ordered by distance, diagonal
  corner-cut, wall-slides, the F-GAME-44 fox-cell refusal).
- Speed is a step count: every movement path — hunt
  (world.js:1708), search (:2030), drift home (:1737),
  the guardian's stalk (:2311) — runs
  `for (step < speed) _monsterStep(...)` per 650 ms tick.
  Position and effective velocity are both set by the
  steering code each tick; nothing integrates over time.
  A monster is at full speed the tick it starts and at a
  dead stop the tick it arrives — Will's "not realistic"
  is the literal mechanism.
- Tuning v2's caps sit on top of that step machine: the
  pursuit cap is the step-count limit, and the heading
  (F-GAME-41) is a separate facing state — born on
  engagement (world.js:1605), turned by turnHeadingToward
  at MONSTER_TURN_RAD_PER_TICK = 25°/tick (:368, :387) —
  which bends the hunt's AIM cell (headingAimCell, :393)
  but does not govern the step: the step still teleports
  the monster one whole cell per step along the aim.
- Where acceleration has to enter: a continuous velocity
  per monster, integrated from a bounded acceleration
  toward the aim, with position integrated from the
  velocity and the cell derived from it. The existing caps
  map onto that model as limits, not writes — the pursuit
  cap becomes a velocity ceiling, the 25°/tick turn cap
  becomes a bound on the acceleration's lateral component
  — and _monsterStep's passability / separation rules
  (_monsterPassable, the fox-cell refusal) become the
  constraints the integrated position is checked against
  instead of the movement itself.

### Item 3 — portals (F-GAME-52)

One portal traced end-to-end (dial chord → chordTarget,
world.js:3113 → doCross, game3.js:7321):

- chordTarget resolves almost every chord to the SAME
  realm: the generic result is `{ type: "pocket",
  realmId: <current realm>, sx: sx+dx, sy: sy+dy }` with
  the hash offset dx, dy ∈ [−2, 2] scrolls; portal codes
  666 / 867 / 539 / 314 resolve the same way with
  `{ type: "portal", kind, realmId: <current realm>, … }`.
  Only three things ever produce a realm target: the
  bridge chord 1-4-9 (nova ↔ ashfall only), code 168
  (Workshop), and standing links.
- doCross switches state.realm ONLY in its type:"realm"
  branch. The else branch — every pocket and every
  non-workshop portal code — calls getScroll(state.realm,
  sx, sy) (a scroll OF THE REALM YOU ARE ALREADY IN),
  sets pocketChord / pocketScroll, and teleports state
  .pos to that scroll's center at heightAt(state.realm,
  …). The destination realm is never loaded because the
  target was built carrying the origin realmId: the
  crossing is a hop to another scroll of the same map,
  with the code's effect (a toast, an encounter) riding
  it. Will's "travel around the same single map" is the
  literal code path.
- portalDestInfo (game3.js:6689) has the same shape for
  the standing rift's far end: realm / point / workshop
  targets resolve to a true destination; the fallthrough
  resolves pocket/portal targets to a scroll center in
  target.realmId — and its EE ~1395 comment names the
  defect exactly: the pocket arithmetic "would land the
  far ring mid-scroll of the fox's current realm" (the
  Workshop was special-cased around it).
- The true-crossing machinery exists and works — doCross
  viaLink crossings (game3.js:7003-7005) land at the far
  end's ground in the other realm, apply its sky, and
  leave the door standing. The dial/pocket path simply
  never routes there except for 1-4-9 and 168.

### Item 4 — combat fun (F-GAME-53)

No recon, per the batch's shape: the verdict stands on
the fight loop's existing record — F-GAME-33 (monster
aggression), F-GAME-41 (targetability / circle strafe),
F-GAME-42 (flee-to-safety) — and is judged after the
F-GAME-51 and F-GAME-52 fixes ship, with Grok's fun score
as the second instrument.
