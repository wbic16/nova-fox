# DIAGNOSIS — ROW-43-SMTA (EE 3968): F-GAME-85 water cue, row 43, Sm + Ta

## Census finding (PACKET-3, demo333 numbering)
Row 43 | F-GAME-85 water cue | Si ✓ · So ✓ · To ✓ · Sm ✗ · Ta ✗ · Ti ✓ | NOT.
- Si: toast BEAT-wash at the river-entry latch (riverEntryStep).
- So: playBeat("BEAT-wash") (narration).
- To: m4Touch(66)/m4Touch(102) fired by row 43's own latch (thin, credited).
- Ti: washCueWade on WADE_PULSE_MS=960 re-fires the ripple while wading.
- Sm ✗ (packet note): "Ship 22 (WATER) added S-WATER and a water halo. That is the
  WATER feature's scent source (spillover), not the cue's leg. The cue itself
  wears no class."
- Ta ✗: never assigned; nothing in the cue changes shape. The cue's strength
  (washCueTick cooling) was data-only — read only by the washCue debug accessor.

## Already-complete check (EE 3968, live demo369 tree at exo bda0f64)
Not complete: no `ROW43`/`row43` mechanism in game3.js or test3.mjs (grep count 0
for both, verified at branch prep and at baseline). Port proceeded.

## Design choices, grounded in the tree's own machinery
- Sm class source: GROK-1B names NO surface row for water or river —
  `scentSurfaceClass("water")` and `scentSurfaceClass("river")` both answer null
  in world.js, and no new surface row is added (the Row 47 discipline:
  SCENT_SURFACE_CLASS stays six). The vocabulary's block table names the stuff
  itself: SCENT_BLOCK_CLASS.WATER = S-WATER — "a named material, not a voxel id —
  the sea and the river" — and stepWaterLife's own source (waterScentAt) answers
  S-WATER for exactly this water. So the cue resolves
  `scentClassForBlock("WATER")` = S-WATER, hex from `SCENT_CLASSES[cls].hex`
  (anchor #6888e8), state-marked classes refused, never a hand-written hex.
  Sm and To agree on what the thing is: the entry touch already sounds the
  water material (M9) at this same latch.
- Ta verb: FILL, and only FILL. GROK-1C's FILL is a measure (the credit's
  twelfths), and the cue's own measure already exists — its strength, the M2
  carrier the census found data-only: set to 1 by washCueEnter and by each wade
  pulse, stepped down on every 120 ms thermalTick by washCueTick. The frame
  keys `shapeRecipe("credit", {twelfths})` to that strength (twelfths =
  round(strength × 12) clamped 0–12) → family ANGULAR, fill fraction, segment
  count; the ripple ring at the fox's feet draws thetaLength = fill × 2π and
  widens by rippleScale = 0.7 + 0.8 × fill. TURN rejected (a ripple has no
  facing); SHRINK (consumed/eaten), NOTCH (stale/owed), SPLIT (broken/spent)
  are not wash states. No sixth verb.
- Rendered path: one ripple ring mesh (THREE.RingGeometry) on the river at the
  fox's feet. `row43WashFire()` at the entry edge (the line after washCueEnter,
  beside the shipped beat/toast/touches) builds it in the frame's class colour
  and places it on the water plane (waterSurfaceY + 1, the waterContactNow
  plane convention); `row43StepWashRipple(now)` in stepWater (beside
  stepWaterLife) re-fires it when the cue's pulse count advances (the wade
  cadence), rebuilds its arc when filledSegments moves, fades opacity at
  0.6 × strength, and hides it when the cue has cooled out. The frame is
  recorded in washShape43 and on the ring's userData (scentClass, shapeFamily,
  shapeVerb, silhouetteKey, filledSegments) — readable in play, the
  Row 33/66/102 recording idiom.
- Placement: the pure block stands inside the Q4/M6 region after ROW102-END
  (the Row 33/66/102 placement). It makes no resolver/sound-player calls the
  Q4 boundary guard bars — it only reads the scent table and shapeRecipe.
  The wiring stands with stepWater, the frame step it rides.

## Scope held
Sm + Ta only. Si (the toast), So (the beat), To (the latch's touches and the
wade pulse's m4Touch(66) — lines byte-identical) and Ti (the wade cadence and
the cooling tick — mechanisms untouched; the ring only displays the strength
they already carry) stand as shipped. world.js untouched (the P10 byte-pin
stands); no economy number moved; stepWaterLife untouched.

## Named re-pins
None. All standing guards pass unmodified on the ported tree.
