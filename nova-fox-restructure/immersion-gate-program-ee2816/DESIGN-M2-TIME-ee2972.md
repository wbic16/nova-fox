# DESIGN-M2-TIME-ee2972 — M2 TIME-Completion Pass (Total-Immersion move M2)

**Item name (Rule 14):** DESIGN-M2-TIME-ee2972 — the M2 TIME-completion design.
**Status:** DESIGN, EE 2972. Nothing built, staged, stamped, or shipped by this pass.
**Program of record:** `RESULT.md` + `AMENDMENT-EE2817.md` (this folder).
**TIME evidence of record:** `../presence-rescore-ee2635/TIME-AUDIT.md` (EE 2759).
**Gate:** Will, EE 2816 — all shipped features FULLY PRESENT, six channels
(Si sight→visuals · So sound→as-is · To touch→sound · Sm smell→color ·
Ta taste→shape · Ti TIME), strict reading. Current live standing per the
dispatching brief: 43/129 FULLY PRESENT (demo316).
**Standing approval carried:** Will, 2026-12-02, verbatim: "Go ahead: build
and test nova-fox repo content on aletheia-core."

## §0 The M2 pool — extracted exactly, not re-scored

The pool is the 13 rows `RESULT.md` §2.1 books to the M2 move ("M2 → rows
9, 26, 27, 35, 37, 43, 75, 90, 95, 101, 114, 118, 161"), confirmed unchanged
by `AMENDMENT-EE2817.md` §4.1 ("M2 → 9, 26, 27, 35, 37, 43, 75, 90, 95, 101,
114, 118, 161 (+13)"). Every one of the 13 is Ti CONFIRMED MISSING in the
EE 2759 TIME audit (56 CONFIRMED MISSING of 101 audited; these 13 are the
shipped, Group A members of that set — the rest of the 26 gap Ti gaps are
Group B rows, out of this move). Each row below also still misses other
channels; those legs ride M3/M4/M5/M6 as the program's stack sequences them.
**M2's job per row is the Ti leg only** — a real temporal mechanism in the
row's own substance, in the shipped code's idiom (a pure helper + a frame-loop
or tick step; never a cosmetic shimmer, never a generic toast timer, never a
test-harness wait — the audit refused exactly those three, rows 43/35/21).

| # | Row | Feature | Audit verdict basis (EE 2759) |
|---|-----|---------|-------------------------------|
| 1 | 9 | Flight gate (grant = license) | Pure predicate at keypress; nothing moves or expires |
| 2 | 26 | Player identity (F-GAME-45) | One-shot issuance; record "never changes and never moves" |
| 3 | 27 | F-GAME-60 Hall boss exits | Static geometry / one-shot placement |
| 4 | 35 | crossHomeToNova timeout follow-up | Only a test-harness wait exists; refused as the game's mechanism |
| 5 | 37 | classifyStroke seam fix | Pure geometric classifier, run once at mouseup |
| 6 | 43 | F-GAME-85 water cue | Entry-edge latch, one-shot toast; generic toast duration not credited |
| 7 | 75 | F-GAME-119 landscape + viewport grid | Responsive layout rules only; no time mechanism |
| 8 | 90 | Nova Wiki player surface | A link (`window.open(WIKI_URL)`); the wiki is outside the tree |
| 9 | 95 | Death-band mechanism fix | Two spatial gates evaluated when a fight event lands |
| 10 | 101 | Graphics #1 — realm palettes | Palette/sun static per realm; "Color never moves" (pinned) |
| 11 | 114 | F-GAME-138 text 40% larger | Single static factor TEXT_SCALE = 1.4 |
| 12 | 118 | F-GAME-142 stored flux speeds the melt | Instantaneous press; a depth cap, no flow rate, tick, or duration |
| 13 | 161 | Worldgen — large-scale caves and mountains | Pure generation, memoised; nothing moves, cycles, or decays |

## §1 L6 accounting (in flight in parallel — branch `ee2972-l6-nocturnal`)

L6 (The Breathing Day, lighting-ee2819 DESIGN §L6) is a pure function of the
Exocortical Epoch clock: `lightPhaseFor(ee)`, cycle `c = EE mod 4`, phased
realm light record, re-derived at realm entry and EE rollover only.

- **Row 101 is completed outright by a shipped L6** — the palette record *is*
  what phases, so the feature gains a temporal mechanism in its own substance
  (L6 design, "Gap help", verbatim substance). M2 builds nothing for row 101
  if L6 lands; §2.10 carries only a no-dependency fallback sketch.
- **Rows 75 and 161 are fed by L6, creditable on the DERIVED reading** — the
  closing re-score decides. Their rendered substance is lit by the phased
  record and re-shaded by L1's phased faces. Feeding is not completing:
  §2.7 / §2.13 design independent carriers for both, so neither row's M2
  build waits on L6.
- **Net: pool 13 → 10** once L6 ships and the re-score credits 75/161
  (11 if it refuses one). The other 10 rows (9, 26, 27, 35, 37, 43, 90, 95,
  114, 118) are untouched by L6 — the L6 design says so itself ("a sky cycle
  carries no rates").
- **No-dependency rule (binding on every M2 build):** no carrier below calls
  `lightPhaseFor` / `phasedLightFor`, reads L6 state, or branches on L6's
  presence. Where a row *can* ride the phase if it exists, that ride is named
  OPTIONAL INTEGRATION and is a pure multiplier/read at one named seam,
  removable without changing the carrier's pins' baseline behaviour at
  phase-neutral inputs.

## §2 Per-row carriers

Idiom key (all shipped, all cited by the audit as credited mechanisms on
other rows): the 120 ms `thermalTick` cooling field (world.js, rows 51/104);
the 5 s `ecoTick` / 20 s backend poll (game3.js:17879–17880, rows 1/6/13);
`formStep` frame-index advance (forms.js `frameIndexAt`, row 2); hit-heat's
700 ms linear decay and `aggroTicks` countdown (rows 57/95-family); the
round-robin `stepViewportPanes` refresh (rows 18/31); `pulseRift`'s
`sin(now/240)` breathing ring (row 121 identity (a)); damagePopup's 0.9 s
decaying tell (row 96). Every carrier is a pure helper (world.js / economy.js
/ the row's own module) + one step wired into an existing loop. **All carrier
designs in §2 are DERIVED** — extrapolations from the audit's credited idioms
to rows the audit found empty; each is marked and correctable by Will.

### §2.1 Row 9 — Flight gate: the grant ripens, the license is kept warm — DERIVED
- **Carrier (cadence + expiry):** the grant stops being an instant predicate.
  On grant, `flightUnlocked` gains a ripening window: a pure helper
  `flightRipenAt(grantEE, nowEE)` in economy.js returns a 0→1 readiness over
  a fixed number of EE steps from the grant (the license "arrives" over time,
  the way the idea door's tellings advance on the 20 s poll), and flight is
  available only at readiness 1. Thereafter the license is *kept*: the
  existing 5 s `ecoTick` re-reads the grant (the ecoTick seam already measures
  elapsed wall time and mints nothing past 30 s idle) and a lapsed session
  (no ecoTick contact past the shipped idle cap) drops readiness back through
  the same helper — the gate now has a past, a duration, and an expiry path.
- **Hot files:** economy.js (grant record + `flightRipenAt`), game3.js
  (`toggleFlight` seam, ecoTick seam), test3.mjs (pins).
- **Optional L6 ride:** none.

### §2.2 Row 26 — Player identity: the record ages — DERIVED
- **Carrier (cycle + accrual):** the ID still never changes and never moves
  (the audit's quoted record stands) — what gains time is its *keeping*. The
  identity surface gains an age read from the issuance stamp the code already
  writes (`currentEE(nowMs)` at issuance, identity.js:256-267): a pure
  `identityAgeFor(issuedEE, nowEE)` helper, and the account surface re-reads
  it on the existing 20 s backend sync retry seam (`maybeIssueIdentity`'s
  poll, game3.js:3957) so the displayed age advances while the player plays.
  The seal on the surface cycles: its frame index advances by the shipped
  `frameIndexAt(parsed, t)` law (forms.js:743) — the same law that carries
  row 2's Ti credit — so the identity card is a living record of elapsed
  time, not a stamped card.
- **Hot files:** identity.js (age helper, seal frame data), game3.js
  (account-surface render seam, backend-sync seam), test3.mjs.
- **Optional L6 ride:** none.

### §2.3 Row 27 — F-GAME-60 Hall boss exits: the way out announces itself in sequence — DERIVED
- **Carrier (cadence):** the shaft's per-level foothold bricks and the exit
  ring gain a staggered ascent pulse: a pure `exitPulsePhase(level, tick)`
  helper in world.js phases each level's brick by `(tickCount + level) mod N`
  — the `_gummyTick` cadence law ((tickCount+id)%4, row 5's credit) applied
  to the exit geometry — so a lit step climbs the shaft in sequence, one
  level per beat, and the grounded exit ring breathes on the shipped
  `pulseRift` law (scale = 1 + 0.045·sin(now/240)). The geometry is byte-for-
  byte where the fix put it; only its presentation now moves, in a sequence
  that teaches the climb's direction.
- **Hot files:** world.js (pulse helper beside the shaft spiral,
  world.js:6440-6470), game3.js (Hall rift grounding / exit mesh sync seam,
  game3.js:11210-11240), test3.mjs.
- **Optional L6 ride:** none.

### §2.4 Row 35 — crossHomeToNova timeout follow-up: the crossing itself retries on a clock — DERIVED
- **Carrier (decay + retry cadence, in-game — the audit's refusal is the
  spec):** the follow-up moves out of the harness and into the travel system.
  A failed or timed-out home crossing arms an in-game crossing state
  (`crossingRetryAt`) in game3.js's travel seam: the travelline's approach
  progress (world.js:4918 `approachProgress`, row 74's credit) decays back
  toward the origin cell over ticks instead of vanishing, and the retry fires
  on a gated cadence in the frame loop — the auto-capture retry law
  (1300 ms cooldown / 500 ms retry, rows 85/107) applied to the crossing
  verb. The player watches the crossing fail *slowly* and be re-attempted;
  the harness wait is deleted as the row's evidence.
- **Hot files:** game3.js (travel/crossing seam, transit step), world.js
  (approach-progress decay helper), test3.mjs.
- **Optional L6 ride:** none.

### §2.5 Row 37 — classifyStroke seam fix: the stroke lives, then fades — DERIVED
- **Carrier (decay):** points are already gathered as the hand moves; the fix
  gives the gathered stroke a lifetime. Each point carries its capture time;
  a pure `strokeAgeAt(points, now)` helper in game3.js drives a trail that
  renders while the hand moves and decays after release on the damagePopup
  law (fade/rise over a fixed window, row 96's credit), and the classifier —
  still the shipped pure geometric walk, seam fix untouched — additionally
  receives the stroke's duration, so a stroke is an event *in* time whose
  closing segment the seam fix judges, not a timeless polygon.
- **Hot files:** game3.js (classifyStroke seam, game3.js:16162; stroke
  gather/render seams 16106-16230), test3.mjs.
- **Optional L6 ride:** none.

### §2.6 Row 43 — F-GAME-85 water cue: the river keeps cueing while you wade — DERIVED
- **Carrier (cadence + cooling):** the entry latch stays as the *first* cue;
  the row's mechanism becomes the wading state. `riverEntryStep`
  (world.js:1966-1972) gains a wade pulse: while the fox stands in the river,
  a pure `wadePulseAt(enteredAt, now)` helper re-fires the cue's ripple on a
  fixed cadence (the thermal field's 120 ms tick family governs its decay
  between pulses), and on exit the cue cools — its strength steps down per
  thermalTick exactly as melt warmth cools by THERMAL_COOL_PER_TICK — instead
  of ending with the toast. The generic 4000 ms toast duration is not the
  mechanism and no pin cites it.
- **Hot files:** world.js (riverEntryStep, thermal tick seam), game3.js
  (cue render seam, game3.js:2787-2792 / 9078-9093), test3.mjs.
- **Optional L6 ride:** none.

### §2.7 Row 75 — F-GAME-119 landscape + viewport grid: the grid refreshes in turn — DERIVED
- **Carrier (round-robin cadence, L6-independent):** the layout rules stay;
  the grid's *content* gains the Workshop panes' own law. Viewport-grid cells
  refresh round-robin, nearest first, one cell per frame step — the shipped
  `stepViewportPanes` cadence (game3.js:11812-11832, rows 18/31's credit)
  generalised to the 119 grid — so the landscape the grid frames is re-judged
  cell by cell over time and a change in any cell lands within one full
  sweep. A pure `gridSweepIndex(frame, cellCount)` helper in game3.js makes
  the sweep a state function, not a CSS behaviour.
- **Hot files:** game3.js (viewport/grid seams; page3.html F-GAME-119 blocks
  read-only for seam location), page3.html (grid cell hooks only if the
  build's diagnosis proves them absent), test3.mjs.
- **Optional L6 ride:** YES — if `phasedLightFor` exists, the grid's cells
  re-render on EE rollover with the phased record (one extra sweep trigger
  at the rollover seam). The sweep cadence above passes all pins with the
  phase system absent.

### §2.8 Row 90 — Nova Wiki player surface: the in-game index is alive — DERIVED
- **Carrier (poll cadence):** the surface stops being only a link. The
  in-game wiki index (the F1/menu surface that today only opens WIKI_URL)
  re-reads its entries on the game's standing 20 s backend poll
  (game3.js:17879, the idea door / roadmap panel law, rows 1/B-8's credit):
  an entry that changed since the last poll carries a freshness marker that
  decays over the following polls (the hit-heat linear-decay law), so the
  surface the player reads *from inside the game* advances over time. The
  external wiki itself is untouched and unbuilt here; the carrier lives
  entirely in the in-game surface, which is the row's shipped scope.
- **Hot files:** game3.js (wiki menu/F1 seam, backend poll seam), fkeys.js
  (WIKI_URL row read-only unless the diagnosis names it), test3.mjs.
- **Optional L6 ride:** none.

### §2.9 Row 95 — Death-band mechanism fix: the band holds, then releases — DERIVED
- **Carrier (countdown):** the two spatial gates stay exactly as fixed; what
  they gate gains a duration. When a fight event lands inside the band, a
  pure `deathBandTicks` countdown in world.js (the `aggroTicks` /
  RECOIL_TICKS law, world.js:3316/4275) holds the band's state for a fixed
  tick count and releases it as the count runs out — the rear-hemisphere
  gate's verdict is therefore a state with a lifetime the fight clock can
  read, not an instantaneous predicate re-derived per event. The tick-driven
  fight clock that produces the events is *joined* by this countdown, which
  is the part the audit found missing ("the gates are spatial predicates;
  the tick-driven fight clock … is not part of this fix").
- **Hot files:** world.js (death-band seam, beside the tick countdowns),
  game3.js (EE 1998 death-band fix site, game3.js:9472-9500), test3.mjs.
- **Optional L6 ride:** none.

### §2.10 Row 101 — Graphics #1 realm palettes: L6 completes it; fallback only — DERIVED (fallback)
- **Primary:** NO M2 BUILD. A shipped L6 completes this row outright (§1).
  M2's only act is to name row 101 L6-COMPLETED in the closing re-score
  packet once L6's ship record exists.
- **Fallback (only if L6 is cancelled, never merely delayed):** a realm-entry
  cross-fade — `applyRealmPalette` lerps the incoming realm's record from
  the outgoing realm's over a fixed tick count (the halo lerp law,
  game3.js:8092-8102) — designed here so the row is never orphaned, and
  explicitly NOT built while L6 is in flight.
- **Hot files (fallback only):** game3.js (applyRealmPalette,
  game3.js:5525-5600), world.js (palette record, read-only), test3.mjs.

### §2.11 Row 114 — F-GAME-138 text 40% larger: the scale settles — DERIVED
- **Carrier (timed transition):** TEXT_SCALE stays 1.4 — the *arriving* gains
  time. A pure `textScaleSettleAt(changedAt, now)` helper in textscale.js
  eases the applied factor from its previous value to 1.4 over a fixed
  window (the formStep dt-advance law) whenever a text surface opens or the
  factor is (re)applied, driven from the frame loop; at rest the factor is
  exactly 1.4 and the helper is constant — no perpetual motion, a transition
  with a start, a duration, and an end the pins can name.
- **Hot files:** textscale.js (the factor + settle helper), game3.js
  (frame-loop application seam), test3.mjs.
- **Optional L6 ride:** none.

### §2.12 Row 118 — F-GAME-142 stored flux speeds the melt: the melt flows at a rate — DERIVED
- **Carrier (rate on the thermal tick):** the name becomes true. The shipped
  depth cap (+1 block per 50 stored flux, saturating +2) is KEPT as the cap;
  `applyMelt` stops being an instantaneous press: a pure
  `meltFlowFor(storedFlux)` helper in world.js returns a per-tick melt rate,
  and the existing 120 ms `thermalTick` accrues melt depth at that rate
  toward the cap while the press stands — more stored flux literally melts
  faster, measurably, per tick. The thermal field's cooling (credited to
  XS-1/XS-2, rows 51/104) is not re-claimed; the *inflow* rate is this row's
  own mechanism.
- **Hot files:** world.js (meltDeltaCap seam world.js:2246-2257, applyMelt
  2379-2425, thermalTick), game3.js (trySandMelt seam, game3.js:9974-10010),
  test3.mjs.
- **Optional L6 ride:** none.

### §2.13 Row 161 — Worldgen caves and mountains: the high places weather, the deep places drip — DERIVED
- **Carrier (tick cycle, L6-independent):** generation stays pure and
  memoised (`mountainLiftAt` / `caveBlockAt` untouched — "never stored"
  is not this row's fight; that was row 65's, ruled separately). The
  *rendered* terrain gains a temporal layer keyed to the shipped tick
  count: cave cells drip on a staggered cadence (the (tickCount+id)%N law,
  the drip's phase a pure function of cell address + tick), and mountain
  faces carry a scour cycle — a slow brightness phase on `sin(tick/period)`
  in the gummy-bob law (sin(now/520), row 5's credit) — both computed in a
  pure `terrainPhaseAt(address, tick)` helper in world.js at the heightAt /
  genChunk read seam, adding no stored state.
- **Hot files:** world.js (terrain phase helper; mountain/cave field seams
  world.js:1700-1960 read-only), game3.js (chunk/mesh sync seam), test3.mjs.
- **Optional L6 ride:** YES — if `phasedLightFor` exists, the phased record
  multiplies the terrain layer's amplitude at night (glowFactor family);
  pins pass at phase-neutral amplitude with L6 absent.

## §3 Pre-registered pins (house style — state assertions, fail-on-baseline)

Baseline = the build tree's pristine copy before the M2 change; the seat
records the tree's own unit baseline. One pin family per row; each pin is a
state assertion on the pure helper + a source-adjacency assertion on the
wiring seam. Jenkins e2e + stress rung 4 BLOCKED by name at producer level
on every M2 build (consumer runs the gate); no browser automation.

- **PIN-M2-9-1:** `flightRipenAt(grant, grant) == 0`, readiness == 1 at the
  named ripening horizon, flight refused below 1; baseline: no such helper.
- **PIN-M2-26-1:** `identityAgeFor(e, e) == 0` and strictly increasing in
  nowEE; the issued ID string is byte-identical at every age (the record's
  stillness KEPT); seal frame index advances under `frameIndexAt`.
- **PIN-M2-27-1:** `exitPulsePhase(level, tick)` cycles with period N and
  phases two adjacent levels differently at the same tick; exit ring scale
  follows the pulseRift law at sampled `now`.
- **PIN-M2-35-1:** a timed-out crossing's progress decays monotonically per
  tick and the retry timestamp honours the 1300/500 gates; baseline: no
  in-game crossing-retry state exists.
- **PIN-M2-37-1:** trail opacity is a decreasing function of point age and
  reaches 0 at the named window; the classifier receives the stroke duration
  and the seam-fix corner walk is byte-unchanged.
- **PIN-M2-43-1:** while wading, cue pulses fire at the named cadence (two
  pulses in two cadence windows); after exit, cue strength steps down per
  thermalTick and reaches 0; no pin cites the toast duration.
- **PIN-M2-75-1:** `gridSweepIndex` visits every cell exactly once per sweep
  and the sweep period equals cellCount steps; pins pass with no L6 symbols
  present in the tree.
- **PIN-M2-90-1:** a changed entry's freshness marker is 1 at the poll that
  observes it and decays linearly to 0 over the named poll count; unchanged
  entries never carry the marker.
- **PIN-M2-95-1:** the band state holds for exactly the named tick count
  after a qualifying event and releases on the next tick; both spatial gates'
  verdicts on sampled geometry are identical to baseline.
- **PIN-M2-101-1 (fallback only, unbuilt while L6 flies):** palette lerp
  reaches the target record exactly at the named tick and equals it after.
- **PIN-M2-114-1:** settle factor == previous value at t0, == 1.4 exactly at
  and after the window, monotonic between; TEXT_SCALE constant unchanged.
- **PIN-M2-118-1:** melt depth accrued per thermalTick equals
  `meltFlowFor(flux)` at two named flux values (higher flux → strictly
  higher rate) and never exceeds the shipped cap at any tick.
- **PIN-M2-161-1:** `terrainPhaseAt` is pure (same inputs → same outputs,
  no stored state mutated), its drip phase differs for two adjacent cave
  addresses at the same tick, and `mountainLiftAt`/`caveBlockAt` outputs are
  byte-identical to baseline on sampled addresses.

## §4 Sequence inside M2, and what M2 does not do

Build order inside the move (cheapest carrier first): 118 (rate on an
existing tick) → 95 (countdown beside existing countdowns) → 43 (thermal
family) → 37 (decay law) → 27 (cadence law) → 114 (settle law) → 9 (ecoTick
family) → 26 (poll family) → 90 (poll family) → 35 (travel seam) → 75
(sweep) → 161 (terrain layer) → 101 (no build; L6). Rows may split into
2–3 build items by family (tick-family / poll-family / render-family) at
the coordinator's hand; the pins above are per-row regardless of batching.
M2 does not touch: Group B's ruled carriers (W-1 Whistler, W-5 portals,
W-6 grains, W-7 surfaces — DESIGN-BA-SURFACES-ee2972), rows 22/69/86, or
any row's non-Ti legs.

## §5 Falsifier

**Claim (UNVERIFIED until played):** on the carrying build, each of the 10
built rows (13 minus 101-L6 minus the two L6-fed rows if the re-score
credits them there) shows its own temporal behaviour in the played path —
the license ripening, the identity ageing, the exit pulse climbing, the
crossing decaying and retrying, the stroke fading, the river re-cueing,
the grid sweeping, the wiki marker decaying, the band holding and
releasing, the text settling, the melt flowing faster with more flux, the
caves dripping. **Falsifier:** any row whose played behaviour is a static
presentation, a generic toast/timer borrowed from another feature, or a
mechanism that stops when watched from a second client at the same EE —
that row's M2 completion is FALSE in the claims register before any fix.
Unit pins are producer-medium evidence only.

## §6 DERIVED marks

Every carrier in §2 is DERIVED (marked per row): the audit and the program
name the gaps and the credited idioms; the specific mechanisms are this
design's extrapolations from those idioms, correctable by Will at any
played verdict. The pool extraction (§0), the L6 accounting (§1), and the
pin style (§3) are record, not derivation.
