# MR ENTRY — M2 batch 1: time carriers, rows 118 / 95 / 43 / 37 (EE 3007)

Producer: claude-orchid-flow (a **Sonnet 5.5** seat; the brief expected Opus — noted by name). Ends at merge-ready: NOT staged, NF_SHIP_EE NOT stamped, NOT merged, awsbox untouched.

- **Item:** M2-TIME batch 1 — the Ti leg of four rows, built in the design's cheapest-first order: 118 (melt flow rate), 95 (death-band hold), 43 (wade cue), 37 (stroke life/fade). Design of record: `nova-fox-restructure/immersion-gate-program-ee2816/DESIGN-M2-TIME-ee2972.md`. All carriers DERIVED, marked so in the code and in DIAGNOSIS.
- **Tree:** `builds/demo325` (copy of `builds/demo320`; demo320 untouched).
- **Branch:** `ee3007-m2-batch1`. Base: exo `7e9d2a7` (80250d3 + the wave-2 inputs commit). Commit hashes: see `git log` on the branch (this MR file rides the commit that adds it).
- **Delta footprint** (vs demo320, assets excluded): game3.js +101/-8; world.js +82/-0; test3.mjs +8/-5 (the m2 hook, one P6 re-pin, two sha re-pins); melt-pins.mjs +2/-1 (scope doubles); NEW m2-pins.mjs (211 lines, 29 PIN-M2 checks); regenerated built files (index.html, lite.html, _built_module3.mjs) from `build3.py --lite`.
- **DIAGNOSIS** (full: `DIAGNOSIS-M2B1-ee3007.md`): 118 — `meltFlowFor` on the 120 ms thermalTick, first block at the press, shipped cap kept; 95 — `deathBandTicks` countdown on the fight clock beside `recoilTicks`, both view gates byte-untouched; 43 — `wadePulseAt` cadence + strength cooling by `THERMAL_COOL_PER_TICK` per thermalTick, entry latch unchanged, no toast duration cited; 37 — point capture time, `strokeTrailOpacity` on the damagePopup law, classifier receives the duration, corner walk byte-identical (sha256).
- **Unchanged (pinned/kept):** `meltDeltaCap` table and constants; both EE 1998 spatial gates (D1/D2) and their verdicts (6,000+ sampled landings identical); `riverEntryStep` truth table, its toast and touches; the classifier's seam-fix corner walk (sha256 equal to demo320) and every classifier verdict (duration-blind); no carrier references `lightPhaseFor` / `phasedLightFor` / L6; economy.js, forms.js, identity.js untouched; no shared-record / outbox / storage write added.

## Test evidence
- Baseline (pristine demo320 copy as demo325, after regenerating the git-ignored `assets/2992/` with `build3.py --lite`): **3926 passed / 0 failed**.
- Pins vs the pristine behaviour (`m2-pins.mjs` run inside the demo320 tree): **26 of 29 fail**; the 3 that pass are byte-identity GUARD pins that must hold on baseline.
- Final: **3955 passed / 0 failed**, run 1; **3955 passed / 0 failed**, run 2 (3926 + 29 pins). `node --check` clean: game3.js, world.js, test3.mjs, melt-pins.mjs, m2-pins.mjs, _built_module3.mjs.
- NF_SHIP_EE: occurs exactly once in game3.js (`"NF_SHIP_EE:2992"`, the inherited token) — unstamped; the suite's own stamp-once pins hold.
- Re-pins of pre-existing pins (named in their titles): P6 F-GAME-142 (match count), P10 F-GAME-143 + P9 EE2448 (world.js sha256), and the melt-pins scope doubles. Listed in DIAGNOSIS.

## BLOCKED by name
Jenkins e2e + stress rung 4: BLOCKED at producer level (consumer runs the gate). No browser on the producer rung: nothing was rendered or played; the new stroke-trail overlay in particular is UNSEEN. Evidence class: SEAT-MEASURED unit pins only (design §5: producer-medium evidence).

## For the consumer / verifier (own observations, not decisions)
1. **Where this ran:** the brief names `~/nf-repo` on aletheia-core; this seat is orchid-flow with no `~/nf-repo`. I asked and cloned here. Re-run the suite on aletheia-core before trusting it as the gate input.
2. Row 118: the press now yields one block at once and the rest flows (a cap-2 melt at no flux ends ~480 ms after the press). Falsifier: press melt with low vs high stored flux on a slope and compare the time to the final depth.
3. Row 95: the hold is state-only (monstersNear.deathBandTicks); nothing reads it. If Will wants it to *do* something that is another row's leg.
4. Row 43: wade pulses re-fire the row-66 touch at a fixed force; the cooling strength is on `NOVA_FOX3.washCue()` but nothing renders it yet.
5. Row 37: the duration rides with the stroke (`gesture._ms`); no verdict reads it. The trail overlay is a plain 2D canvas — look at it with a mouse right-drag and with a touch draw.
6. Grok's design review had not landed in anything I could see; if it lands, the consumer reconciles.
