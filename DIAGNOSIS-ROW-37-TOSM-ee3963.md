# DIAGNOSIS — ROW-37-TOSM (EE 3963): classifyStroke seam fix, row 37, To + Sm

## Census finding (PACKET-2, demo333 numbering)
Row 37 | classifyStroke seam fix | Si ✓ · So ✓ · Sm ✗ · To ✗ · Ta ✓ · Ti ✓ | NOT.
- To ✗: "There is no m4Touch(37) record (M4_ROWS[37] is `seam: null`)."
- Sm ✗: "The trail draws in a fixed `rgba(174,230,255,a)`, with no scent class."
- Standing legs: Si the #stroke-trail overlay; So M5b's press at resolve
  (an unrecognised stroke stays silent); Ta the classifier's corner walk;
  Ti ship 20's fade law (strokeTrailOpacity over STROKE_FADE_MS, frame loop).

## Already-complete check (EE 3963, live demo369 tree at exo 572c38f)
Not complete: no `ROW37`/`row37` mechanism in game3.js or test3.mjs
(grep count 0 for the mechanism; the fixed trail literal stood at
game3.js:20910 pre-port and M4_ROWS[37] still records seam:null). Port proceeded.

## Design choices, grounded in the tree's own machinery
- Sm class source: `scentSurfaceClass("rift")` (world.js GROK-1B
  SCENT_SURFACE_CLASS) = S-GLIMMER, hex from `SCENT_CLASSES[cls].hex` —
  the rift is "small bright magic" in the vocabulary's own words, and
  the stroke is the rift-drawing act (triangle → bridge rift, circle →
  portal home). No new surface row is added (SCENT_SURFACE_CLASS stays
  six, the Row 47 discipline); no hand-written hex; the fixed pale-blue
  literal is gone from game3.js entirely. The shipped per-point fade
  alpha rides the class colour unchanged in form.
- To material source: M4_ROWS[37]'s recorded why stands — a drawn
  stroke has no material source among the shipped resolvers (no kind,
  block or surface at the stroke), so the record is NOT rewritten.
  This row takes the TV_TOUCH_ROWS precedent (rows 87/94): a table of
  its own in the shipped impact vocabulary. Material DERIVED and
  named: M8 "glimmer", the shipped impact material for bright magic —
  the same stuff the Sm leg smells (touch and smell agree on what a
  thing is, the Row 51 read) — action A7 "pickup", force 0.4 (the
  glimmer seams' own force: rows 47/49). Site: resolveGestureShape,
  the one function every classified stroke reaches on both draw paths
  (mouse mouseup and touch touchend), beside the row's So press.
  Unclassified strokes never reach it and stay silent; garbage shapes
  resolve null (the whiff rule).
- Placement deviation, named: the ROW37TOSM block stands with the
  gesture section it wires (after TRAVEL-VOCAB-END, before the stroke
  fade law), NOT inside the Q4/M6 region like Rows 33/84/96. Reason:
  the Q4 boundary guard P12 Q4 bars Q2/Q3 resolver calls (`impactRecipe(`)
  and sfx calls from the Q4 blocks, and this row's To leg is exactly an
  impactRecipe call — the first ported run failed P12 Q4 (and
  PIN-M5B-37, whose 400-char window the long wiring comment overflowed)
  at 4272/2; the block moved out and the wiring line shortened, after
  which all guards pass unmodified. The TV_TOUCH_ROWS precedent
  likewise stands outside Q4.

## Scope held
To + Sm only. Si (the overlay), So (the M5b press, still the first act
of resolveGestureShape), Ta (classifyStroke byte-untouched) and Ti
(the fade law's form: 1 at capture → 0 at STROKE_FADE_MS = 1800)
mechanisms untouched except the two named wiring reads above;
M4_ROWS untouched; world.js untouched; no economy number moved.

## Named re-pins
None. P12 Q4, PIN-M5B-37 and every other guard pass unmodified on the
final tree. Porting fixes: two, both recorded above (block placement
out of Q4; wiring comment shortened for PIN-M5B-37's window) plus one
pins-harness fix (the standalone pins extract impactRecipe with
world.js's WHISTLE_SEMITONES / whistleNoteHz supplied, its own
dependencies — no game code affected).
