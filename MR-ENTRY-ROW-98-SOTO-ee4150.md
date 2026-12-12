# MR-ENTRY — Row 98 So+To (EE 4150, producer)

Branch `ee4150-row98-soto` — ONE commit, 9 files (the Row D-2 file set mirrored): builds/demo369/game3.js, builds/demo369/test3.mjs, builds/demo369/row98soto-pins.mjs, builds/demo369/_built_module3.mjs, builds/demo369/index.html, builds/demo369/lite.html, row98soto-pins.mjs (branch root), MR-ENTRY-ROW-98-SOTO-ee4150.md, DIAGNOSIS-ROW-98-SOTO-ee4150.md. Base: origin/exo c011de82e1eaa45969aa726c868ae4244fe82a60 (NF_SHIP_EE:4147). Producer only: not merged, not stamped, not staged/deployed.

## What lands
- **So (NEW):** the shipped held-hum envelope A10 (M4's DERIVED E-HOLD) on the galaxies' own material — `playRow98Voice(kit, "so")` = kit.impactSound(M8, "A10", 0.3), counted in sfx.stats.galaxyHolds98 — fired by row98DriftStep at each twelfth-of-a-turn edge of the drift (floor(degrees/30) advancing; one per 300 s of drift): the turn's held note as the sky completes each twelfth of its circle. The grain carrier's So was likewise A10 at its field's onset edge (playGrainVoice).
- **To (NEW):** the shipped step envelope A8 (E-STEP) on the same material — `playRow98Voice(kit, "to")` = kit.impactSound(M8, "A8", 0.2), counted galaxySteps98 — fired at each whole-degree edge (floor(degrees) advancing; one step per 10 s of drift): the turning sky takes one step.
- **Material (both legs):** `row98GalaxyMaterial()` = `materialForBlockName("CRYSTAL")` = M8 glimmer — starstuff through the shipped Q2 block table; M8's pitch comes only from the realm musical table inside impactRecipe. No new material, class, envelope or table row; no hand pitch, no hand hex.
- **Frame + step:** pure `row98DriftFrame(tSeconds)` reads degrees from galaxyDriftAngle itself (degree / twelfth / material; garbage → null). Runtime `row98DriftStep(now)` stands on the line after the two shipped rotation lines in the frame loop; its first read only records the standing state (the M4b row 9 precedent — a page load is not a degree turned); the frame is recorded in row98DriftLast and exposed by the galaxy98 play hook beside hitD2.
- **Placement:** the ROW98SOTO block stands in the carrier region (after GRAIN-CARRIER-END, before stepGrains — the playGrainVoice home), NOT in the Q4 region: the first ported run failed exactly the P9/P12 Q4 guards (a Q4 block may carry no material field and call no Q2 resolver), and the block was moved byte-identical at first TEST; one fix cycle, recorded in DIAGNOSIS.
- **Scope:** So+To only. Si/Sm/Ta/Ti mechanisms untouched (the two rotation lines, the galaxyTint colour, the spiral glow discs, the drift rate stand byte-identical in behaviour, guard-pinned by PIN-R98-G). M4_ROWS[98] seam:null stands byte-identical — never forced; world.js untouched.

## Pins
PIN-R98-0..4 (legs), PIN-R98-G (guard: shipped drift legs stand + the M4 null record unedited), PIN-R98-B/BG (fail-on-baseline vs demo368: legs FAIL by name, guard PASS). +8 pins over baseline.

## Consumer notes
- Merge FF from c011de8 if exo has not moved. Unit gate expect baseline+8 (4512/0). Rule 18: strict six-channel re-score of Row 98 in the ship entry — So NEW + To NEW as above; Si/Sm/Ta/Ti re-verify standing at their shipped seams. Expected headline 76/129 → 77/129 if both legs hold strict. Named reading risk (DIAGNOSIS deviation 1): So's twelfth edge fires once per 300 s of session drift — the re-score should judge the mechanism at its edge, as the census judged code paths.
- Known cosmetic class (prior rows): the galaxy98 hook line may carry the earlier rows' hook comments after its own — comment-only, no code effect.
