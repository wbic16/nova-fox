# EE 1034 feedback batch — demo34

Will's feedback, 2026-11-27 00:50 CST (playtest of demo31, staged EE 1034),
clarifications 00:53 CST, permanence addendum 00:55, fork ruling 00:58.
Full record: FEEDBACK-1034.md. Seed: exo 22aad83 (demo32 absorbed demo31 —
packaging + EE 1023 items + phone fix; unit baseline 507). Area: nf-env
`demo33`, CDP port 9416. Staging layout at ship: two-artifact (Lite index +
Full + assets/<EE>/) via build3.py --lite; Lite hard cap 1.9 MB (demo32
staged Lite left ~15.6 KB headroom — code growth is budgeted below).

## Design record (written before the code)

### Item 1 — wormholes: the tunnel, back — in the world, and permanent

demo31's in-place warp envelope (post-pass shader, streaks, FOV punch) is
REMOVED whole — it is the regression Will named ("forced/fake"). Restored:
demo29's walk-through transit semantics (step in → walk → far disc completes
through crossThroughRift; step back out → uncrossed). What changes is where
the passage LIVES. demo29's passage stood in a detached reserved pocket
scroll (512,512) — that detachment is the flaw Will named ("just lacked
integration with the world's geometry").

The tunnel now is a structure IN the world:

- When a rift opens (openRift plants both ends, as it already does), each
  end either finds a standing wormhole tunnel serving its site or the
  opener CRAFTS one: a straight, axis-aligned, level bore of TUNNEL_LEN
  (15) blocks extending from the ring along the walk-through direction,
  cross-section 3 wide × 4 tall of open air, floored/ceilinged/walled in
  real blocks. The near half is lined in the home realm's tunnel block,
  the far half in the destination realm's (per-realm block table in
  world.js, mirroring baseBlockAt's dressing); a CRYSTAL course rings
  the bore every 5 blocks. The bore cuts rises and bridges dips — it
  stays at the mouth's gravity-surface level, as a bored tunnel does.
  Under inverted gravity the bore hangs from the vault underside along
  the fox's walking surface there. No gravity forcing inside (demo29
  forced down=1 in its pocket; an in-world passage keeps the realm's
  own down, which is the integration Will asked for).
- The fox walks it under the game's own physics. The far end is capped
  by a lining wall with the destination disc (the ring's own live
  portal view) set into it; reaching the disc's threshold completes
  the crossing through crossThroughRift — the same arrival every
  crossing has always taken (carried monsters, far ring at the back,
  arrival beats). Demo29's mote field rides inside the bore (the
  aquarium dressing, both realms' colors) — dressing only; the
  passage itself is blocks. No patience timer: a tunnel is a place,
  not an effect; the fox may idle in it. demo31's subspace riftLinks
  stitch stays (it is simulation, not fakery).
- PERMANENCE + SHARING (Will, 00:55 + 00:58): a crafted wormhole is a
  record on the shared chart — new scroll **1.1.1/1.1.8/1.1.1**
  (registry claim added to docs/SCROLL-REGISTRY.md in this commit
  series). Craft lines `tun|...` and retirement lines `tunx|...` are
  append-only inserts through the ecoOutbox, exactly gravity's
  discipline (gravityShiftLine / parseGravityScroll are the model;
  world.js grows tunnelLine / parseTunnelScroll / resolveTunnels).
  Resolution rule (Will's fork, verbatim sense): wormholes are shared
  across all players; per crafter, per unordered realm-pair, at most
  ONE stands — crafting a new one between the same pair retires the
  crafter's old one (a tunx record; reads resolve the standing set).
  Other crafters' wormholes on the same pair stand alongside.
  Read-back (backendFlush + realm entry) merges chart rows with this
  fox's queued lines, reconciles into sub.tunnels, and rebuilds the
  chunks a changed tunnel touches. Local state is a cache; the chart
  is the truth.
- A rift whose end matches a standing tunnel's mouth (same realm pair,
  mouth within 2 blocks) USES that tunnel — re-crossing travels the
  standing passage; no new record is written. The ring stands at the
  tunnel's mouth.
- Named limits, plainly: (a) tunnels are straight and axis-aligned —
  the block world is axis-aligned; a curved bore would need non-block
  geometry, which is the fakery being removed. (b) A tunnel's two ends
  are crafted as one record from one opening; the far end's bore is
  written into the far realm's chart-resolved set the same way —
  players there see it standing whether or not its rift is open.
  (c) When a wormhole is retired, its bore leaves the resolved set
  and its chunks regenerate without it — the world heals; any carves
  a player made inside it keep their own inscriptions, as carves do.

### Item 2 — items must explain themselves

Pickup already shows name + blurb; the mystery Will named is what to
DO next. Changes:
- ITEM_DEFS (world.js) gain a `use` line per kind — what it's for and
  what it does, in the world's terms. The HOW (which key) is composed
  at display time from the player's live bindings (keyName(BIND.x)),
  never hard-coded — a remapped player reads their own keys.
- Pickup: the toast now carries blurb + use (with live key names);
  the center powerup card keeps the name.
- A field-guide section joins the board panel: every ownable item
  (the five world items + ladder rungs a player can hold) listed with
  purpose and use; owned ones marked. The ladder shop rows already
  carry each rung's `effect` text — verified in the shop render; the
  guide covers what the shop doesn't (world items, weapons, equip).
- syncHud's carrying line names the weapon IN HAND, sword included
  (it only ever named the Lance), and owned-but-not-held weapons.

### Item 3 — monsters: dangerous, intelligent, and heard

Why they read as "blobs of dumb" today (measured in the code): a
surface thing has hp 1 (one swat ends it), steps greedily axis-major
toward the fox's cell, touches for 2 HP — and then IT recoils three
cells, apologizing. Pressure, in one word, retreats.

- Threat: surface hp 1 → 2 (the sword now needs two landed strikes,
  the Lance still one, the bare paw two). A landed contact hit costs
  the monster ONE step back, not three; the pack re-approaches at
  speed. Contact requires a beat of presence: a thing must dwell in
  contact range ~0.35 s before its first hit can land (the telegraph
  — it arrives, it gathers, it strikes; a fox who moves or strikes
  first is not hit). hurtPlayer's 1.2 s invulnerability is unchanged.
- Intelligence (world.js monster step): (a) intercept — an engaged or
  aggroed thing aims at where the fox is GOING (player cell + the
  fox's last-tick delta), not only where he stands; (b) wall-slide —
  when both greedy axes are impassable, the thing tries the
  perpendicular step that still closes distance instead of freezing;
  (c) pack answer — when a thing is struck and aggroes, surface
  things within 8 cells of it aggro too (the grudge is shared);
  (d) roles by hash: one in three surface things is a STALKER —
  it prefers the intercept line and steps +1 when beyond 6 cells
  (it runs to cut off, walks to fight). The cute interactions and
  the wisp's exemption stand untouched.
- Battle mode audio (game3 + sfx, no new assets): combat state =
  an engaged/aggro surface thing or the guardian within 12 blocks.
  Entering: sfx.battleIn() — two low tones, quiet (peak 0.12).
  Leaving: sfx.battleOut() — a soft falling tone, quieter. While in
  battle: a low drone loop (two detuned sines through a gain at
  ~0.03, started/stopped with the state) rides under the wind.
  sfx.stats counts battleIn/battleOut for the probes.

### Item 4 — the coin mechanic: diagnosis first

DIAGNOSIS (from the shipped code, demo31/demo32 lineage):
1. The economy EXISTS and ticks: ecoTick runs every 5 s of active
   play; accrue() mints the free drip (20 flux/hr) for everyone and,
   for a paid (generator) player, spew (100 flux/hr) converting at
   1 credit per 10 spewed = 10 credits/hr.
2. But the rates make whole coins rare in real time: the first flux
   token lands after ~3 minutes of active play; a paid player's
   first whole CREDIT after ~6 minutes. A playtest of a few minutes
   honestly shows 0–1 flux and 0 credits.
3. The ONLY display of either balance is a fragment of the
   "carrying:" inventory line in syncHud ("… · 3 flux · 0 credits"),
   small print among the charms. There is no coin surface in the HUD.
4. Minting is silent: accrue() → persistEco() and nothing else. No
   toast, no floater, no sound when a coin lands. Fractions
   (eco.frac) accumulate invisibly — progress toward the next coin
   is nowhere shown.
5. Paid status changes almost nothing visible: if the entitlement
   is set, the same carrying line appends "generator № N". Nothing
   in normal play announces "paid in full", and the one place to
   SPEND (the ladder shop) lives inside the board panel, unhinted
   from the HUD.
So Will's question is the correct read of the shipped game: the
mechanic is present in the ledger and absent from the play.

FIX (the mechanic made present, rates untouched — rates are ruled
modeling values, not this item's to retune):
- A purse surface in the HUD, always visible in normal play:
  flux count, credit count, and — for a paid player — a generator
  chip ("Generator № N · paid in full"; number pending → "Generator
  · paid in full"). It pulses when a number changes.
- Mint feedback: when ecoTick mints a whole flux or credit, a small
  floater rises off the purse ("+1 flux" / "+1 credit") and credits
  chime softly (sfx.chime at low peak via the existing kit).
- Progress shown: a thin progress track under the purse fills with
  the fraction toward the next whole coin (generator: credit
  fraction; everyone: drip fraction) — accrual is visible AS it
  happens, not only when a whole coin lands.
- Spending reachable: the purse names its door — "B — the board:
  the ladder shop" — and clicking the purse opens the board.
- Paid recognized: on the first syncHud of a session where the
  player is a generator, one toast: paid-in-full standing, what it
  earns, and where it's spent. Once per session, never repeated.

### Item 5 — flight, gated exactly as ruled

- Unlock (Will, verbatim): paid member OR dragon-killed.
  economy.js gains the pure, pinned predicate
  flightUnlocked(eco, dragonKilled) → { ok, via }. Paid =
  isGenerator(eco) (a redeemed key / verified purchase). The dragon
  is Beat 2: world.js gains sub.dragonKilled (default false) and a
  wal-logged setter; NOTHING in normal play sets it in this build —
  that absence is correct, named here, and the test console handle
  (NOVA_FOX3.setDragonKilled) exists so the gate's dragon path is
  probe-testable before Christmas.
- Flight is a remappable binding: BINDING_ACTIONS gains
  { id: "fly", label: "Fly", def: "KeyH" } (H is neither a note key
  nor a scheme key — checked against RESERVED_BIND_CODES).
- Behavior: pressing the fly key toggles flight (if unlocked).
  While flying, updatePlayer's gravity term is replaced: vertical
  velocity eases toward rise (jump key held: +FLIGHT_SPEED against
  gravity — up is away from the gravity surface, so under inverted
  gravity rising means descending the world Y), hover (nothing
  held: velocity → 0), and toggling flight off returns the fox to
  gravity's hands. Collision is the same moveAxis path — ceilings
  and floors still stop the body. Flight ends on death and on a
  rift transit. Horizontal movement is the ordinary wish/speed.
- Locked refusal: pressing the fly key with neither unlock gives a
  toast naming both paths — flight belongs to those who have bought
  the game, or killed the dragon — and a low refused tone. The
  bindings panel row for Fly carries the same note while locked.

### Budget note (Lite cap)

Removing demo31's warp pass (shader, render target, streak field,
FOV punch, standing shimmer) frees roughly the space items 2–5 add.
build3.py asserts Lite ≤ 1,900,000 B at ship; if the sum runs over,
the fix is trimming code, never shipping past the cap.

## Build log

- **Renumber (parent steer, 2026-11-27 01:09 CST):** the dev loop's
  Item #1 BUILD-return took builds/demo33 on exo (c876a5f,
  harness-only, demo27 lineage). This batch ships as **builds/demo34**;
  this report keeps its EE 1034 name. The demo34 commit stacks onto
  exo head at ship time without absorbing the loop's demo33 tree.
- **Gate status (Will, 2026-11-27 01:14 CST):** this batch is
  **go-live gate 1 of 2: EE 1034** — Nova Fox does not go live until
  it has shipped and is playable; the EE 1037 batch is gate 2.
- Seed: demo31 @ exo c769f6f, rebased onto demo32's stamp 22aad83
  (EE 1037) per the cake rule. Work hub-side in ~/nf-env/areas/demo33
  (area name predates the renumber), CDP port 9416; Jenkins tree
  ~/nf-repo/builds/demo34.
- All five items coded (world.js tunnels + monster work + dragon
  flag; economy.js flight predicate; game3.js tunnel transit with the
  demo31 warp pass removed whole, item-purpose surfaces, battle
  audio, the #purse HUD, flight; page3.html purse/floater/guide).
- **Unit gate GREEN: 551 passed, 0 failed** (507 baseline + 44
  new/reworked pins). Full build 7,179,088 B; NF_SHIP_EE token
  present exactly once; buildWarpPass count 0 in the built file.
- **Jenkins nova-fox-e2e-demo34-probe #1: 30 passed, 3 failed.**
  Every tunnel leg passed (craft-on-open, walk-the-bore crossing,
  permanence across crossings, served re-open, abort, third
  crossing), every coin leg passed (purse at boot, seen accrual with
  floater, paid standing "Generator № 7 · paid in full", one-click
  shop), every flight leg passed (locked refusal naming both paths,
  paid rise/hover/fall, inverted-gravity rise away from the vault),
  item-purpose legs passed. The 3 failures were all in the monster
  leg and both were probe-environment truths, not game defects:
  (a) the dwelt touch never landed because the Arrival ward
  (isWarded) also holds while the opening lines play — the probe now
  waits for the ward to lift, as a real player's first fight does;
  (b) the battle-cue counters stayed 0 because sfx.unlock had never
  run in the headless page — the probe now sends a real mouse click
  (the gesture a player makes), and battleState() reports the audio
  context's state so the next run shows the truth either way.
  Probe #2 running with both fixes.
- **Probe #2: 33 passed, 1 failed.** The click fixed battle audio
  (cue counters now move). The dwelt touch still did not land with
  the ward verifiably lifted — the block was geometric: the probe
  stood the fox ~a block off the monster's column on unknown slopes
  130 blocks from spawn, and the game's |dy| < 2.1 reach gate
  silently never passed. The probe now stands the fox on the
  monster's own column — the contact a hunter makes when it reaches
  the fox in real play — and dumps geometry if it ever fails again.
- **Probe #3: SUCCESS — 34 passed, 0 failed.** All five items'
  legs green in one run, zero console errors.
- **Full suite #1 (pre-stamp tree): 79 passed, 8 failed** — the
  named baseline set, identical to demo26–32 (the harness-falsified
  rift/gesture cluster + the page-exception abort). No regressions.
- **Lite cap defect, found and solved:** the batch's code growth
  pushed Lite to 1,910,473 (build3.py's measure) — 10,473 over
  Will's 1.9 MB hard cap. No dead code of consequence existed to
  cut (a census found 4 trivial defs). The solve is a packaging
  transform in build3.py, in the same class as the Lite build's
  existing narration/intro swaps: full-line `//` comments are
  stripped from the **Lite module only** by a tokenizer-guarded
  pass (strings, template literals with ${ } nesting, regexes, and
  block comments tracked), fail-closed by `node --check` inside
  the build. Sources keep their comments; the Full artifact is
  byte-untouched. Freed 222,906. **Lite: 1,687,567 by build3's
  count (1,688,448 bytes on disk in UTF-8) — under the cap on both
  measures**, with ~212 KB of headroom restored.
- **Lite gate #1: SUCCESS** — unit 551/551 inside the job, lite
  e2e 16/16 (boots, manifest, real-bytes prefetch progress,
  failed-fetch degradation, Full comparison), zero console errors.
- Docs landed in the ship commit: SCROLL-REGISTRY gains the
  wormhole scroll `1.1.1/1.1.8/1.1.1` (next free is now N = 9);
  FEATURE-STATUS gains the five demo34 rows and supersession notes
  on the demo29 cylinder and demo31 warp rows.

## Ship record — go-live gate 1 of 2: EE 1034

**This batch is go-live gate 1 of 2: EE 1034** (Will, 2026-11-27
01:14 CST). Nova Fox does not go live until this batch has shipped
and is playable; the Gumroad publish sequence re-sequences behind
it; the EE 1037 batch (demo35) is gate 2.

- **Stamp:** NF_SHIP_EE:1046, exactly once in game3.js (the 1037
  token replaced in both trees; verified count 1, old stamp 0).
- **Commit:** `c2d1e20` on exo (wbic16/nova-fox), stacked directly
  on the loop's c876a5f without absorbing builds/demo33;
  ls-remote verified: exo = c2d1e20a8c3f159ff3371228ae078a57d6dc1a9e.
  Contents: builds/demo34 + engine/integration + docs
  (SCROLL-REGISTRY, FEATURE-STATUS). Pre-existing nf-repo dirt
  (demo21 modification, demo28/demo35 untracked) untouched.
- **Artifacts (final stamped build):**
  - Full `index.html`: 7,179,146 by build count (7,181,068 bytes
    on disk), sha256 `4382393487dfdea5f5d9e675d9cd290066294e9280df7a9bb6c3f299f5f1d0fd`
  - Lite `lite.html`: 1,687,567 by build count (1,688,448 bytes on
    disk), sha256 `7b4f00e761173bc26aeefe96d6aeb9a4d0be08868396b58c913c9c787438e3bf`
  - `assets/1046/`: 37 files + sha256 manifest.json
- **Gates on the final stamped tree:** unit 551/551 post-stamp;
  Jenkins nova-fox-e2e-demo34-probe **#4 SUCCESS (34/34)**;
  nova-fox-e2e-demo34 **#2: 79 passed / 8 failed, failure names
  identical to the demo26–32 baseline set**;
  nova-fox-e2e-demo34-lite **#2 SUCCESS (16/16)**.
- **Staging (awsbox `~/fox-phext-launch/site/`, two-artifact
  layout, sha256 verified at both ends):** Lite as `index.html`
  (7b4f00e7… STAGED-VERIFIED), Full as `nova-fox-full.html`
  (43823934… STAGED-VERIFIED), `assets/1046/` — 38/38 files
  sha256-verified on awsbox. Nothing installed into the webroot;
  install remains Will's step, as with demo32.

### Per-item live-playable evidence (the gate's standard)

1. **Wormholes** — probe #4: opening Ashfall crafts a standing
   tunnel at once (shared record); the fox WALKS the bore and
   crosses; the tunnel stands after the crossing, serves the walk
   home, serves a re-open at the same mouth with no re-craft, an
   abort leaves him home uncrossed, and a third walk crosses again.
2. **Item purpose** — probe #4: the sword's pickup card states what
   it is for and how it is used, composed from the live bindings;
   the board's field guide names the weapons and what credits buy.
3. **Monsters** — probe #4: a fresh touch cannot land inside its
   telegraph; a dwelt touch lands for exactly 2; a struck thing
   holds at hp 1 and its pack-mate shares the aggro; battle-in and
   battle-out cues both counted, the state standing between them.
4. **Coins** — probe #4: the purse stands in the HUD from boot
   naming flux and credits; a mint is seen as it happens (floater +
   purse increment); a paid standing renders "Generator № 7 · paid
   in full"; one click on the purse opens the ladder shop.
5. **Flight** — probe #4: a free fox is refused in words naming
   both unlock paths; a paid fox rises on held jump, hovers on
   release, falls when toggled off; under inverted gravity he
   rises away from the vault (world-y falls) exactly as ruled.

## Per-item verdicts

1. **Wormholes — DONE.** The warp is removed whole; the tunnel is
   back as world geometry: a crafted bore of real blocks, lined
   from the two realms it joins, permanent and shared under the
   ruled replacement discipline. Named limit, unchanged from the
   design record: the bore is straight and axis-aligned — curved
   bores would be non-block fakery.
2. **Item purpose — DONE.** Every ownable item explains itself at
   pickup (blurb + use from live bindings), in the board's field
   guide, and in the HUD's naming of the weapon in hand.
3. **Monsters — DONE.** hp 2, pack aggro, intercept pursuit,
   stalker closers, diagonal/wall-slide pathing, a 0.35 s telegraph
   before contact damage, one-step recoil — and battle mode is
   heard (in-cue, out-cue, drone) from the existing sfx kit. The
   cute interactions were not touched.
4. **Coins — DONE, diagnosis-first.** The mechanic existed but was
   invisible: ~3 min to first flux, ~6 min to first credit, the
   only balance a fragment of the carrying line, paid status
   changing nothing on screen. Now the purse stands in normal
   play, minting is seen as it happens, paid standing is on
   screen, and spending is one click away. Rates untouched.
5. **Flight — DONE.** Gated exactly as ruled (paid OR
   dragon-killed; the dragon flag is wired and correctly unset —
   Beat 2 sets it). Remappable (default H), probed under both
   gravities, refusal names both paths.

**Batch verdict: SHIPPED-STAGED at EE 1046 (commit c2d1e20),
go-live gate 1 of 2 cleared on the builder side.** What remains
is Will's: install the staged build, play it, and the gate's
playable standard is his call to confirm. The Gumroad publish
sequence stays re-sequenced behind this gate and gate 2 (the
EE 1037 batch, demo35), per the 01:14 ruling.
