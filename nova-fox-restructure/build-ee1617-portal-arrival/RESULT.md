# EE 1617–1619 — BUILD — Portal Integration Slice 1: "Arrival tells the truth" (F-GAME-52)

**EE 1619** (built EE 1617–1619, 2026-11-29 CST). Producer build ONLY:
producer branch pushed; NOT staged, NOT stamped, no game-tree merge
pushed to exo, no awsbox contact. Evidence class: unit + build,
hub-side, read-back from the committed tree.

## Base / stack state (named deviations from the brief, not smoothed)

- The brief named exo head `e0d4a67` (demo126, EE 1603) and tree
  demo131. At build start (EE 1617, fetch-verified hub-side) exo had
  MOVED: consumer EE 1614–1617 landed THE MOSS + PRESENCE FIX +
  F-GAME-45 as demo131 and shipped it EE 1616 (head
  `e63b21e324195fe35b9f1d90caf21d25129c533e`). demo131 was therefore
  TAKEN (the shipped tree), and F-GAME-97's design had claimed
  demo132 (its producer worktree `~/nf-threat-ee1616` carries an
  untracked builds/demo132/). Following the brief's own rule (base
  on the current head tree; take the next free number), this build's
  delta base is **demo131 @ e63b21e** and its tree is
  **builds/demo133** (verified free across `~/nf-repo/builds/` and
  every `~/nf-*` worktree). Unit baseline at the new head:
  **2177 passed / 0 failed** (re-verified on demo133 pre-edit).
- Pending-MR intersection check (the brief's stacking rule): the
  game3.js deltas of every earlier-queued MR were diffed against
  demo126 and their hunk ranges + arrival markers checked —
  F-GAME-93 (demo129), F-GAME-94 (demo128), F-GAME-95 (demo128),
  F-GAME-92 (demo128, REBASE-NEEDED), F-GAME-96 (demo130; game3.js
  byte-identical to demo126). NONE touches the doCross/arrival
  region (~8469–8572 in demo126; no hunk names doCross, BEAT-cross,
  joyMorseOnExplore, or crossThroughRift). Head-only base with the
  stack state named here, per the F-GAME-96 precedent.

## The build — three changes, all inside doCross's arrival moment

1. **Per-realm arrival lines (all 14 realms).** The binary branch
   (`ashfall → BEAT-cross-ashfall; everything else →
   BEAT-cross-nova`) is gone. New pure helper in world.js:
   `arrivalBeatId(realmId) = "BEAT-cross-" + realmId` — Nova keeps
   BEAT-cross-nova and Ashfall keeps BEAT-cross-ashfall by the same
   rule. Twelve new BEAT_LINES in game3.js, each naming its realm
   first, then one clause true of that realm from its identity in
   world.js (Ni-Knight's stone pillars, Elven Path's dense tall
   shade, Halycon's bare ground, Delta Wood's river channel, Best
   Willow's drooping willows, Trust Fall's music-less quiet, the
   Workshop's two crafting tables, the Blade Guide's Aetheris,
   the Jenny Codex's record). No line promises safety the realm
   doesn't keep — the "monsters cannot find you here" promise now
   exists ONLY in Nova's line. All twelve beats join narration's
   EVENT_KEEP set (durable place announcements, never stale);
   text-first beats, degrading to the toast line where no voice
   take exists (the quest-giver precedent).
2. **The arrival line is the last word.** doCross's own
   `joyMorseOnExplore("enter")` call is removed (replaced by a
   comment recording why). The function's other callers stand:
   the `"explore"` trigger and dialArrive's own `"enter"` call
   are untouched — the change is scoped to the crossing call site
   exactly as briefed. (Named, pre-existing and out of scope: the
   portal-kind arrival effects — blade-guide/call/weave/round —
   still toast after the arrival line on portal-code crossings,
   as they did before this slice; they name the encounter, and
   slice 1's brief names only the Morse lesson.)
3. **Arrival faces the way home, and says so.** On a via-link
   landing (position byte-identical — the `state.pos.set(land.
   landX, surfaceStandY(...), land.landZ)` block stands verbatim),
   doCross now sets `state.yaw = yawFacing(land.landX, land.landZ,
   land.x, land.z)` — the pure world.js helper in the game's own
   heading convention (forward = (−sin yaw, −cos yaw)) — turning
   the fox to face the return ring standing at the far end of his
   link (the riftEnd behind:true end; land.x/land.z is that ring's
   position). The arrival announcement for a via-link crossing is
   composed by the pure `arrivalLineFor(line, viaLink)`: the
   realm's line + " The ring home stands before you."

## The preserved silence (F-GAME-56)

How the rescue is distinguishable at the seam: `rescueArrive`
(game3.js) never calls doCross — it sets the realm directly and
plants the return rift via `openRift(..., { silent: true })`.
That silence now threads the seam: openRift stores
`silent: !!opts.silent` on the link, crossThroughRift passes
`silent: !!link.silent` into both doCross calls, and in doCross
the arrival beat + toast are guarded by `if (!silentArrival)` and
the yaw turn by `if (!opts.silent)`. A crossing through the
rescue's link fires no arrival beat, writes no arrival toast, and
does not turn the fox; rescueArrive itself is byte-unchanged.
Voluntary crossings (tune, realms panel, Workshop viewports —
none of which plant a silent link) get the full announcement.

## Pins (test3.mjs, new `portal-arrival` block, 17 checks)

- Pure: beat selected per destination realm (nova → BEAT-cross-
  nova; ashfall → BEAT-cross-ashfall; 14 distinct beats);
  yawFacing faces the return ring (dot > 0.999, ~2.6° tolerance)
  for departure headings all around the compass, computed from
  riftEnd's behind:true geometry; arrivalLineFor composes the
  ring naming only for via-link arrivals.
- Source (stated as such): BEAT_LINES carries all 14 lines, each
  naming its realm first; a panel realm (Logos) speaks its own
  line; the Workshop line carries no safety promise;
  BEAT-cross-nova fires for NO non-Nova arrival (its promise text
  exists in no other line); doCross selects via arrivalBeatId and
  the binary branch is gone; EVENT_KEEP covers all 14; doCross
  contains NO joyMorseOnExplore call at all (#comms at the arrival
  instant is the arrival announcement, Morse lesson absent) while
  the lesson's other triggers stand; the landing pos.set block is
  verbatim and the turn writes yaw only; the silence threading
  (link store, crossThroughRift pass-through, both doCross
  guards) is present; rescueArrive fires no playBeat, no toast,
  no state.yaw, and still plants `{ silent: true }`.

## Gates

- Baseline (demo133 pre-edit, == demo131): **2177 passed, 0 failed**.
- Final: **2194 passed, 0 failed** (2177 + 17 new), exit 0.
- `node --check` clean on world.js / game3.js / test3.mjs.
- Full build exit 0 (`python3 build3.py`; narration 38 beats
  embedded); index.html 6,499,395 B, sha256
  `c23bcf2d0007043654b245c5c037d394598708418ad88759712f4a1a7e2871be`;
  the new beats verified present in the built artifact.
  NF_SHIP_EE:1616 stands inherited from demo131 — NOT stamped by
  this producer. E2E NOT run — Jenkins is the consumer's gate.

## Git

- Worktree: `~/nf-portal-ee1617` on aletheia-core, branch
  `ee1617-portal-arrival`.
- Commit: `f1498fc04cf1c68bf68f040c6761a94162526ee4`
  ("demo133: F-GAME-52 portal integration slice 1 — arrival tells
  the truth … — unit 2194/0"), pushed; ls-remote verified == local
  HEAD. exo untouched at `e63b21e` (verified after push).
- Delta footprint (demo133 vs demo131, `diff -rq`: exactly 5 files
  differ, 0 only-in either tree): hand-edited `world.js`
  (275,790 → 277,045 B, 24 diff lines), `game3.js`
  (649,876 → 652,739 B, 58 diff lines), `test3.mjs`
  (771,751 → 777,359 B, 73 diff lines, +17 `portal-arrival`
  checks); regenerated `index.html` and `_built_module3.mjs`
  (82 diff lines each). All other demo133 files are the carried-
  over demo131 tree.

## Not in this build (per design, named out of scope)

Tunnel/bore geometry, the cut position, the second flash,
panel/instrument presentation, pocket-hop naming, link-fold
announcement, key remapping, bore healing, landing squares,
chordTarget routing, PORTAL_ORDER/DIAL_REALMS membership, the
flight gate — none touched. Slices 2–4 are not this build.
