# DIAGNOSIS — ROW-49-SMTA (EE 3980): Dopamine D1 score floater, row 49, Sm + Ta

## Census finding (PACKET-3, demo333 numbering)
Row 49 | Dopamine D1 — score floater | Si ✓ · So ✓ · Sm ✗ · Ta ✗ · To ✓ · Ti ✓ | NOT.
- Si: game3.js coinFloater(scoreFloatD1) at the score line in syncHud.
- So: uiSound("press") beside it (M5b row 49).
- To: m4Touch(49) under the same floater condition.
- Ti: the floater's rise/fade (the renderer's 2.1 s life).

## Already-complete check (EE 3980, live demo369 tree at exo f723dc5)
Not complete: no `ROW49`/`row49` mechanism in game3.js or test3.mjs (grep
count 0 for both, verified at prep and at baseline), and the D1 floater
call carried no class argument. Port proceeded.

## Design choices, grounded in the tree's own machinery
- Sm class source: the row's own M4 entry (M4_ROWS[49]) names the
  floater's material — mat blockname:CRYSTAL, action A7, force 0.4,
  seam "syncHud: the score floater's rise (DERIVED: glimmer, as the
  collect tick)". GROK-1B's block table names that stuff:
  scentClassForBlock("CRYSTAL") = S-GLIMMER (world.js SCENT_BLOCK_CLASS:
  CRYSTAL: "S-GLIMMER"). So the floater resolves that class; the hex
  comes from SCENT_CLASSES[cls].hex (anchor #b8a0ff), state-marked
  classes refused, never a hand-written hex, no new table row added.
  Sm and To agree on what the thing is: the touch at this same seam
  already sounds the crystal material.
- Ta verb: FILL, and only FILL. A floater shows a count — the B-1
  floater precedent (ROWB1: "a floater shows a count, it does not
  turn") — and the count fills its shape. The shape is the credit
  recipe, the score token's own codified shape: shapeRecipe("credit",
  {twelfths}) through the M6 resolver → family ANGULAR, primitive
  shield-hex, appendages [facet-ring], fill = twelfths / 12, with
  twelfths keyed to the floater's own quantity: the gain it announces
  (scoreNowD1 − scoreFloaterPrev, the very rise the floater text
  shows), capped at the glyph's 12 segments. TURN rejected (B-1's
  ruling for floaters), NOTCH (stale/owed — the ee-pill), SPLIT
  (broken/spent — the ward), SHRINK (consumed/eaten — the muffin).
  No sixth verb.
- Rendered path: the shipped floater renderer itself, via a pending
  seam in the B-1 idiom. syncHud keys the frame on the line BEFORE
  its shipped D1 call — `setNextFloaterShape49(row49ScoreShapeFrame(
  { gain: scoreNowD1 - scoreFloaterPrev }))` under the same
  scoreFloatD1 condition — because the shipped lines are pinned
  byte-for-byte (PIN-M5B-49 requires the floater call and the press
  tick on adjacent lines; the D1 pins require the call's exact form).
  The renderer consumes the pending frame for that one floater:
  text colour built from the frame's hex, underline via the shipped
  UI-accent rule, and a coinfloat-glyph span drawn by m6FloaterGlyph
  (the B-1 drawing path) at the floater's head, tinted with the class
  hex, filled to the frame's fillPct. The frame is recorded in
  lastFloaterShape49 and on the element's dataset. Every other
  floater (pending frame null) renders exactly as before, and the
  B-1 seam beside the new one is byte-identical.
- Placement: the pure block stands inside the Q4/M6 region after
  ROW45SMTA-END (the Row 45 placement). It makes no resolver/sound
  calls the Q4 boundary guard bars — it only reads the scent block
  table and shapeRecipe. The wiring stands with syncHud and the
  floater renderer, the sites it rides.

## Scope held
Sm + Ta only. Si (the floater call and its text), So (the press tick),
To (m4Touch(49)) and Ti (the 2.1 s rise/fade life) stand as shipped —
byte-identical, pinned by PIN-R49-G. world.js untouched (the P10
byte-pin stands); scoreFloaterText and totalScore untouched; no
economy or score number moved; the fill is a rendering measure only.

## Named re-pins
None. All standing guards pass unmodified on the final ported tree
(4298 passed / 0 failed ×2, first ported run included).
