# PRODUCER BUILD EE 1409 — THE BRACEHOLD (monster stream) — demo81

Evidence class: hub-executed, outputs captured verbatim in this run.
Producer tick only — no staging, no NF_SHIP_EE stamp, no merge, no
awsbox contact, no Jenkins trigger, no direct e2e (TEST is next tick).

## Hub verification (before any work)
- `git -C ~/nf-repo rev-parse HEAD` on aletheia-core =
  `f753cdc1b33c8cbaaf8dc324b685b5ccf8285e4a` — matches the required
  EE 1405 stamp HEAD exactly.
- `ls ~/nf-repo/builds/` — demo81 did NOT exist (highest tree demo80).
  Proceeded.

## Build
- Hub-side: `cp -a demo80 demo81` in ~/nf-repo/builds, then world.js /
  game3.js / test3.mjs replaced with the bracehold implementation
  (demo80 never edited).
- `python3 build3.py --lite` in demo81 — exit 0:
  `index.html (Full): 6188023 bytes (module 6121899 bytes)`,
  `assets/1405/: 51 files + manifest.json` (regenerated
  index.html / lite.html / _built_module3.mjs / assets phext+gz).

## Implementation (patterned on husk/flicker)
world.js:
- Fight-clock tables: FIGHT_STAGE_TICKS bracehold [8,20];
  FIGHT_STAGE_NAMES [Settled, Rooted, Entrenched];
  MONSTER_ACTIONS [brace, spit, lunge] (brace first, no new verbs);
  FIGHT_ACTION_BASE_TICKS bracehold 6.
- `braceholdRises(seed,sx,sy)` = hash % 4 === 0 beside huskRises/
  flickerRises; `_createScroll` rise selection for ni-knight/logos
  only; counts toward REALM_SURFACE_CAP (_realmSurfaceCount, rise
  local count, reaper list).
- spawnMonster: hp 4, role always hunter, `_braceAcc` pace ledger.
- Slowest hunter: `braceholdSteps` step-split (half a glimmer's
  steps) through its OWN accumulator in hunt + drift-home; snare
  splits again (it hears the flute — snare-able, husk keeps deafness).
- Ordinary pursuit discipline: bracehold added to the engage,
  disengage, re-engage hysteresis, and login-guard lists
  (surface/husk group).
- Solitary both directions: no pack share on strike (strikeMonster
  share loop stays surface/flicker), never receives pack aggro or
  _noteSeen memory (caller + receiver lists unchanged for it).
- monsterVisible: phase !== 2 (husk precedent). Carriable (carryMonster
  excludes only wisp/guardian).
- Glance: strikeMonster gained an optional `strikerCell` argument.
  For bracehold only, a braced (guardTicks>0) strike glances exactly
  once when frontal (striker inside ±60° heading arc, F-GAME-41 gate
  read the other way); a rear-arc strike lands true and does not
  spend the brace. No striker cell → the pre-existing guardTicks rule
  stands whole for every kind; all other kinds' behavior unchanged.
- Scar: death scar condition/name strings extended — a carried
  bracehold's scar names its native realm (Ni-Knight / Logos Prime).

game3.js:
- buildMonsterMesh bracehold branch: squat wide body on a terrace-step
  plinth, level stud row, low steady amber eyes, no PointLight.
- MONSTER_INTROS bracehold entry + introKindKey early return;
  monsterHurt/monsterMorph bracehold branches (low planted thud /
  82 Hz morph); syncMonsterMeshes scale 1.1.
- Rift carry lists (computeCarried + blunder-crossing) include
  bracehold; fluteSnare does NOT skip it.
- tryStrike / applyStrikeHit pass the fox's cell to strikeMonster
  (the bracehold frontal/rear read).

test3.mjs: import list + bracehold section (37 checks) patterned on
the husk section: rise determinism/rate for both seeds, scroll-open
exclusivity for both realms + none in nova/ashfall, cap counting +
full-realm cap, hp 4 / hunter / lance x2, braced frontal glance
exactly once, rear-arc lands true unspent, no-striker legacy glance,
fight-clock tables + interval, first action is brace, Entrenched at
20 fight ticks, half pace (6 cells/12 ticks), snared quarter pace
(3 cells/12 ticks), flute body does not skip it, solitary both
directions + no shared memory either way, carriable + native realm
kept, visibility phase 1, scar-only death + carried scar names
Ni-Knight and (separately) Logos Prime, intro card pins.

## Unit (hub-side, direct — unit may run directly)
- First run: 1407 passed / 3 failed. The 3 failures were in the new
  section's own pins / one collateral source pin, fixed and re-run:
  (1) husk intro pin broke because introKindKey's return line changed
  shape — bracehold moved to a flicker-style early return, restoring
  the husk line byte-for-byte; (2) snare check compared position
  backwards (gx=27 snared vs gx=24 unsnared IS fewer steps — check
  corrected to pin the quarter pace exactly); (3) sighting-share pin
  now pins the hunt's _noteSeen caller list (surface/flicker only)
  instead of force-calling _noteSeen.
- Final run: **1410 passed / 0 failed**, unit exit 0
  (1373 baseline + 37 new bracehold checks). Hub logs:
  /tmp/nf81-unit.log (first run), /tmp/nf81-unit2.log (final).

## Commit + push (hub-side, never forced)
- Commit `a8e152aba2ff0eb12135f1845c8b96f059cd914c`
  "demo81: THE BRACEHOLD — new monster kind (monster stream, EE 1409 design)"
  — 644 files (the whole demo81 tree, demo80-copy precedent).
- Push: `f753cdc..a8e152a  exo -> exo`; ls-remote read-back =
  a8e152aba2ff0eb12135f1845c8b96f059cd914c = HEAD. 

## Feature delta (demo81 vs demo80, hub `diff`)
- Files differing: world.js, game3.js, test3.mjs + regenerated
  index.html, lite.html, _built_module3.mjs, assets/1405/manifest.json,
  assets/1405/nova-fox.phext, assets/1405/nova-fox.phext.gz. Nothing else.
- Line counts (diff > / < lines): world.js +56/−19, game3.js +29/−9,
  test3.mjs +218/−1.

## Deviations / interpretations (named, not smoothed)
1. Frontal-only brace required a striker position: strikeMonster's
   signature gained an OPTIONAL second argument (default null =
   legacy behavior for every existing caller/kind), and game3's two
   strike call sites pass the fox's cell. This is the smallest change
   that makes "braced frontal glances / rear-arc lands true" real in
   the played path rather than only in tests.
2. "Slowest hunter" implemented as the husk-style half-step pace
   through bracehold's own accumulator (design RESULT.md: "the
   slowest hunter in the cast… hunts on the ordinary pursuit
   discipline"). Snare composes on top (quarter pace), which is what
   makes the snare-reaches-it pin observable in movement.
3. Portraits/audio roster entries remain follow-up legs per the
   EE 1409 design's hot-files line (monsterHurt/monsterMorph sound
   branches WERE included, being in the named hot files).

## Not done this tick (by design)
- No e2e, no Jenkins trigger (TEST stage is the next tick).
- No stamp, no staging, no merge-ready rebase yet (that follows TEST).
