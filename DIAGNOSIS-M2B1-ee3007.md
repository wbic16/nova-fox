# DIAGNOSIS — M2 batch 1 (rows 118 / 95 / 43 / 37) — EE 3007

Producer seat: **Sonnet 5.5** (claude-orchid-flow; the brief expected an Opus seat — console reports Sonnet; noted by name, built anyway).
Tree: `builds/demo325` (copy of `builds/demo320` via copy-tree.sh). Branch `ee3007-m2-batch1`. Base: exo `7e9d2a7` (= 80250d3 "demo320 stamp-comment" + the wave-2 inputs commit that added the designs; fetched at start).
Design of record: `nova-fox-restructure/immersion-gate-program-ee2816/DESIGN-M2-TIME-ee2972.md` (§2.12, §2.9, §2.6, §2.5; pins §3). Built as written. Grok's review of the designs had not landed in anything I could see; nothing reconciled.
**Every carrier below is DERIVED** (design §6): extrapolations from the audit's credited idioms, correctable by Will at the played verdict. M2's job is the Ti leg only; no row's other legs were touched.

## Where the work ran (environment note, not a design matter)
The brief names `~/nf-repo` and the standing approval names aletheia-core. This node is `orchid-flow` and had no `~/nf-repo`. I asked; the answer was "clone here and build". Cloned `git@github.com:wbic16/nova-fox.git` (branch exo) to `~/nf-repo`. Producer-only: nothing staged, stamped, merged; awsbox untouched. No browser automation. No platform permission prompt appeared (none to name).
`build3.py --lite` had to be run once in the new tree to regenerate the git-ignored `assets/2992/` the unit suite reads (rule 6 — the copy leaves snapshot dirs behind by design). It reproduces the tracked built files from source.

## Baseline
Pristine demo325 (== demo320 + regenerated assets/2992): **3926 passed / 0 failed**.

## Row 118 — the melt flows at a rate (design §2.12, PIN-M2-118-1)
Mechanism: `meltFlowFor(storedFlux)` (world.js, pure) = `MELT_FLOW_BASE (0.25) * (1 + min(floor(t/MELT_FLUX_STEP), MELT_FLUX_BONUS_MAX))` blocks of depth per 120 ms thermalTick — 0.25 / 0.5 / 0.75 at flux <50 / 50-99 / >=100 (the shipped step table, so "more flux melts faster" tracks the cap's own steps). The shipped cap `meltDeltaCap` is untouched and remains the cap. `meltFlowOpen` / `meltFlowTick` are the pure flow state; `stepMeltFlow` (game3.js) is ONE step inside the existing `stepThermal` gate.
Interpretation I had to make (the design does not say what "while the press stands" means for a key *tap*): the press yields the FIRST block at once (`MELT_FLOW_FIRST = 1`) — so the press's own feedback (voice, popup, teaching, "will not flow" refusal) stays instant — and the rest of the depth, up to the shipped cap, accrues at `meltFlowFor` per tick, anchored at the pressed cell; death, transit or a realm change cancels it. A cap-2 melt at no stored flux therefore takes 4 ticks (~480 ms) to finish; at flux 100 a cap-4 melt takes 5 ticks.
Existing pins touched (RE-PINNED, named): `P6 F-GAME-142` counted `meltCols, cap)` twice in `trySandMelt`; the press's own `applyMelt` now passes `MELT_FLOW_FIRST`, so the count is 1 plus the new `meltCols, MELT_FLOW_FIRST)` — the cap still goes to `meltWouldFlow` and the flow. The melt-pins.mjs scope doubles gained the flow names so the real `trySandMelt`/`stepThermal` bodies still run against them (PIN-MELT-1/2/9).
**Design-faithfulness flag:** the design's PIN-M2-118-1 says "melt depth accrued per thermalTick equals meltFlowFor(flux)" — true of the accrued depth from the press's first block; the first block itself is not on the tick.

## Row 95 — the death band holds, then releases (design §2.9, PIN-M2-95-1)
Mechanism: `DEATH_BAND_TICKS = 6`, `deathBandHolds`, `deathBandStep`, `deathBandNote` (world.js, pure). The hold is set in `_fightTick` where the lunge / spit that WILL LAND is emitted (`ev.damage > 0`), and counts down on the same fight clock, one line directly after `recoilTicks--`, before any kind branch. `monstersNear` carries `deathBandTicks` so the state surface can read it.
Both spatial gates (D1 rear hemisphere, D2 landing re-check) in `stepFightEvents` are **untouched** — `stepFightEvents` contains no band word, and PIN-M2-95-3 runs the tree's real `stepFightEvents` body against an independent statement of the EE 1998 gates over 6,000+ sampled landings (bearing x distance x yaw x action x kind x cell offset x dy): identical verdicts.
Interpretation: I first put the note inside the view's D1 branch; five existing pin harnesses run `stepFightEvents` against a fixed parameter list (a new global reference there threw in each), and the design says the countdown lives "in world.js beside the tick countdowns" and "joins the tick-driven fight clock", so the hold moved to where the fight clock emits the event. "Inside the band" is therefore the clock's own judgement (in range and arc, damage > 0), not the view's rear-hemisphere region: the hold has a lifetime the clock reads; it gates nothing (byte-identical verdicts is the pinned requirement).
**Honest limit:** nothing consumes the hold yet. It is a state with a lifetime on the fight clock and on the state surface; no sound, visual or verdict reads it (those are other rows' legs).

## Row 43 — the river keeps cueing while you wade (design §2.6, PIN-M2-43-1)
Mechanism: `wadePulseAt(enteredAt, now)` (pulse index on `WADE_PULSE_MS = 960` = 8 thermalTicks), `newWashCue` / `washCueEnter` / `washCueWade` / `washCueLeave` / `washCueTick` (world.js). The entry latch (`riverEntryStep`, its toast and the row-66/102 touches) is byte-unchanged and stays the FIRST cue. While the fox stands in the channel, each new cadence index re-fires the row-66 water touch (`m4Touch(66, {})` — the same contact as the entry); the cue's STRENGTH is set to 1 by a pulse and steps down on every `stepThermal` tick by exactly `THERMAL_COOL_PER_TICK`, so it ebbs between pulses and cools to 0 (~20 ticks) after exit. No pin and no step cites the toast duration. `washCue()` on the state surface reads it.
**Honest limit:** the re-fired touch uses the table's fixed force (0.4), so the *sound* does not follow the cooling strength; nothing renders the strength yet. The cooling is real state on the real tick, readable and pinned, but its Si/To consumer is another leg's.

## Row 37 — the stroke lives, then fades (design §2.5, PIN-M2-37-1)
Mechanism (game3.js): every gathered point carries `t` (capture time) at all four gather sites; `strokeAgeAt(points, now)`, `strokeTrailOpacity(age)` (linear, 1 at capture, 0 at `STROKE_FADE_MS = 1800`, twice the damagePopup law's 0.9 s so a hand-speed circle stays whole while drawn), `strokeDurationMs`. `stepStrokeTrail(now)` is one step in the frame: one 2D overlay canvas (`#stroke-trail`, pointer-events none, created on first use) draws the live stroke and, after release (`strokeRelease`, both mouse and touch paths), the fading ghost. The classifier **receives the duration** as its second argument (`arguments[1]`, stored as `gesture._ms`); I kept `function classifyStroke(pts) {` textually so the existing seam-fix pins that extract it by signature stand untouched.
The seam-fix corner walk is **byte-unchanged** — PIN-M2-37-2 pins its sha256 (identical to demo320's), and PIN-M2-37-3 pins verdicts (triangle/diamond from every start vertex, circle, too-small, open) identical at durations 0 / 480 / 1e6.
**Honest limits:** (a) no verdict reads the duration — it rides with the stroke ("an event in time") as the design words it; (b) the trail overlay is the one new visible surface in the batch and is UNSEEN — no browser on the producer rung; its drawing code is verified by syntax and by the pure helpers' pins only.

## Pins (PIN-M2-*, in `builds/demo325/m2-pins.mjs`, run inside test3.mjs and standalone)
29 checks: 118 x 8, 95 x 8 (incl. a real-`Subspace` fight-clock pin and the 6,000-landing gate-identity pin), 43 x 6, 37 x 7. Against the pristine demo320 tree: 26 of the 29 FAIL (the 3 that pass are the byte-identity GUARD pins that must hold on baseline by construction). Each carrier section is checked for the no-dependency rule (no `lightPhaseFor` / `phasedLightFor` / L6 reference), write discipline (no record/outbox/storage/emit), and a DERIVED mark.

## Re-pins (every pre-existing pin I changed, all named in the pin text)
1. `P6 F-GAME-142` (match count of `meltCols, cap)` 2 -> 1, plus the `MELT_FLOW_FIRST` call) — row 118.
2. `P10 F-GAME-143` and `P9 EE2448 worldgen` — world.js sha256 `2380a051…b80b9` -> `d85ceef5…bc3b`; both titles carry the EE 3007 named-changer list (the precedent every world.js-changing ship has followed).
3. `melt-pins.mjs` scope doubles (+`meltFlowOpen`, `MELT_FLOW_FIRST`, `xsMeltFlow`, `stepMeltFlow`, `washCueTick`, `xsWashCue`).

## Not done / blocked by name
Jenkins e2e and stress rung 4: **BLOCKED** at producer level — consumer runs the gate. Played verdicts (design §5 falsifier): none — unit pins are producer-medium evidence only. Rows 9, 26, 27, 114, 90, 35, 75, 161, 101: not in this batch. No row's carrier was dropped as unbuildable.
