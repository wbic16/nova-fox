# MR-ENTRY — Row 72 Sm+Ta+Ti (EE 4765, producer)

Branch `ee4765-row72-smtati`, one commit, 9 files:
- builds/demo369/game3.js
- builds/demo369/test3.mjs
- builds/demo369/row72smtati-pins.mjs
- builds/demo369/_built_module3.mjs
- builds/demo369/index.html
- builds/demo369/lite.html
- row72smtati-pins.mjs (branch root)
- MR-ENTRY-ROW-72-SMTATI-ee4765.md
- DIAGNOSIS-ROW-72-SMTATI-ee4765.md

Base: origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517). Producer only: not merged, stamped, staged or deployed. Parented on exo **without** the sibling branches ee4762-row67-smtati (Row 67) and ee4763-row70-smtati (Row 70); neither mark is re-implemented.

## What lands (the trim: the registry cut to exactly its two anchors)
- **The surface:** a twelve-cell span track, `#variants-trim72`, appended at the foot of the splash's `#variants`, below "play this one". It reads `window.NF_VARIANT_HOST.pins` (the trim as page3.html emits it) and `SHIP_EE`, and never reads `#variant-pick` (Row 67's subject). page3.html, variants-registry.json and regen-variants.py are unchanged; the pin set is the feature. The shared `#variant-go` press (So/To, rows 67/70/72) is only read.
- **Sm (NEW):** each anchor's class comes from the shipped build-age route `ba2PartClass(SHIP_EE − its EE)`. The trim's class stands only when the two anchors agree (one stratum) and only for exactly two pins. On the base both are ≥ 1000 epochs old, so it is **S-STONE**, drawn via `scentUiAccent` at the cap.
- **Ta (NEW):** `shapeRecipe("block")` → **ANGULAR**, verb **FILL** via the credit resolver. The measure is the trim's bracket: the gap between the two anchors (1659 − 1405 = 254) in twelfths of the span from the oldest anchor to this build (3112), rounded up, which is **1/12**. The filled cell sits at the track's left (the anchored end); the cells for the unpinned rest of the span stay outlined.
- **Ti (NEW):** `ROW72_STAGE_MS` = 150 ms, ticked by `row72StepTrim` in `animate()` while `#variants` is in view. The track is revealed one cell per tick from today (right) back to the oldest anchor (left), with the anchored bracket arriving last, after 1.8 s. It then holds, and restages from empty whenever the splash leaves view and returns. Readable in play: `variantsTrim72`.

## Pins
PIN-R72-0..4 are the legs; they use the real PINS parsed from page3.html, and Sm runs the real `ba2PartClass`. PIN-R72-G is the guard: LISTED_EES, the registry, the emitted PINS and the press legs are unchanged. PIN-R72-B/BG are fail-on-baseline. That is +8 pins.

## Consumer notes
- **Unit counts on this node:** pristine 4542/94 → this tree 4548/95 on both runs, with an identical failure set. The only new failure is PIN-R72-B (demo368 absent; the hub is down). With demo368 present, expect pristine + 8 passes and no new failures.
- **Fail-on-base:** checked against 448a64f directly. Legs 0–4 FAIL by name and G PASSES.
- **Merge with Row 67/70:**
  - Row 72's pure block sits just **before** ROW104TOTA-BEGIN (Row 67's sits just after ROW103SOTO-END), so both blocks sit between ROW103SOTO-END and ROW104TOTA-BEGIN, as each branch's pin requires.
  - The runtime sits before the feedback-door section, the animate() line after `travelLineStep()`, and the hook after `gridTime75`. All are chosen away from the siblings' insertion points.
  - The test3.mjs tail is shared. Expect a trivial rebase, then regenerate the loader hash.
- **On #variants after all three land:**
  - Row 70's pill sits under the head.
  - Row 67's square sits under the delta text, when a release is chosen.
  - Row 72's track sits at the foot of the box.
  - Row 70 and Row 72 both wear S-STONE, through the same shipped build-age route, because both key to the same two old builds. Colour must not lie.
- Not play-verified on the MCP play server in this unit. A stub-DOM smoke of the runtime is recorded in the diagnosis.
