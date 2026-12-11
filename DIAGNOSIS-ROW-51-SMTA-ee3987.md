# DIAGNOSIS — ROW-51-SMTA (EE 3987): ExoSand XS-2 sand skill, row 51, Sm + Ta

## Census finding (PACKET-3, demo333 numbering)
Row 51 | ExoSand XS-2 (grains / sand skill) | Si ✓ · So ✓ · To ✓ · Sm ✗ · Ta ✗ · Ti ✓ | NOT.
- Si: the set: sand→glass override + remesh (trySandSet).
- So: uiSound("fold") on the set's success path (M5b row 51).
- To: m4Touch(51) on a placed SANDSTONE (tryPlace).
- Ti: (thin, baseline-credited) melt warmth on the thermal field / flux-scaled melt length (m5MeltDuration).
- PACKET-3 notes (Row 51, WRINKLE a): no M6 call names the sand skill; trySandSet fires no m6VoxelBurst; the only shape verb near the row is tryPlace's generic m6VoxelBurst("place"), which fires for every placed block and belongs to row 111's placement site, so it is INDIRECT. Sm is likewise only row 111's scentBlockGlow at the same placement (S-EARTH for sandstone), so also INDIRECT.

## Already-complete check (EE 3987, live demo369 tree at exo f7cfb28)
Not complete: no `ROW51`/`row51` mechanism in game3.js or test3.mjs (grep
count 0 for both, verified at prep and at baseline), and trySandSet carried
no scent-class or shape assignment. Port proceeded.

## Design choices, grounded in the tree's own machinery
- Sm class source: the set's own product. world.js XS-3 names it: the
  molten surface becomes GLASS (trySandSet stands BLOCK.GLASS overrides,
  one per set cell). GROK-1B's block table names that stuff:
  scentClassForBlock("GLASS") = S-COLD (world.js SCENT_BLOCK_CLASS:
  GLASS: "S-COLD"). So the set floater resolves that class; the hex
  comes from SCENT_CLASSES[cls].hex (anchor #c8d4e0), state-marked
  classes refused, never a hand-written hex, no new table row added.
  The input's class (SANDSTONE = S-EARTH) was rejected as the Sm
  source: that is exactly the placement scent the census refused as
  row 111's, and the set does not announce sand — it announces glass.
- Ta verb: FILL, and only FILL. A floater shows a count — the B-1 /
  Row 49 floater precedent ("a floater shows a count, it does not
  turn") — and the count fills its shape. The shape is the credit
  recipe, the measure token's codified shape: shapeRecipe("credit",
  {twelfths}) through the M6 resolver → family ANGULAR, primitive
  shield-hex, appendages [facet-ring], fill = twelfths / 12, with
  twelfths keyed to the set's own quantity: the number of cells that
  set into glass (r.set.length, the very count the shipped setVoice
  already sounds), capped at the glyph's 12 segments. TURN rejected
  (a value shown on a token), NOTCH (stale/owed — the ee-pill),
  SPLIT (broken/spent — the set is the opposite of a break), SHRINK
  (consumed/eaten — the muffin). No sixth verb.
- Rendered path: the shipped floater renderer itself, via a pending
  seam in the B-1/Row 49 idiom. trySandSet keys the frame on the line
  BEFORE its set floater call — setNextFloaterShape51(row51SetShapeFrame(
  { cells: r.set.length })) — and the floater call that follows is new
  with this item (the set site carried no floater; its shipped answer
  is the damagePopup line, which stands byte-for-byte below). The
  renderer consumes the pending frame for that one floater: text
  colour built from the frame's hex, underline via the shipped
  UI-accent rule, and a coinfloat-glyph span drawn by m6FloaterGlyph
  (the B-1 drawing path) at the floater's head, tinted with the class
  hex, filled to the frame's fillPct. The frame is recorded in
  lastFloaterShape51, on the element's dataset, and exposed by the
  sandSetShape51 play hook. Every other floater (pending frame null)
  renders exactly as before, and the B-1 and Row 49 seams beside the
  new one stand intact.
- Harness guard: both wiring lines in trySandSet are typeof-guarded
  (the Row 84 idiom: `typeof row84StruckScent === "function"`), because
  PIN-MELT-3 executes trySandSet's source in the melt-pins harness
  scope, which carries no floater seam. The guard keeps that standing
  pin passing unmodified; in play both functions are defined and the
  lines fire. This is named here, not a re-pin: no standing pin's text
  or assertion changed.
- Placement: the pure block stands inside the Q4/M6 region after
  ROW49SMTA-END. It makes no resolver/sound calls the Q4 boundary
  guard bars — it only reads the scent block table and shapeRecipe.
  The wiring stands with trySandSet and the floater renderer, the
  sites it rides.

## Scope held
Sm + Ta only. Si (applySet, the glass overrides, the remesh, the centre
powerup), So (the Row 105 setVoice and the M5b fold tick), To
(m4Touch(51) at tryPlace) and Ti (m5MeltDuration / the thermal field)
stand as shipped — the shipped set lines byte-identical, pinned by
PIN-R51-G. world.js untouched (the P10 byte-pin stands); the flux spend
and SET_FLUX_COST untouched; no economy or glass number moved; the fill
is a rendering measure only.

## Named re-pins
None. All standing guards pass unmodified on the final ported tree
(4306 passed / 0 failed ×2). The first ported run failed exactly one
standing pin, PIN-MELT-3, because the unguarded wiring lines were
reached by its harness scope; the typeof guard above fixed the
mechanism, not the pin.

## Cosmetic note
The renderer's consume line carries the Row 49 and B-1 trailing
comments after the Row 51 comment (the splice anchored on the shared
code prefix, as in the Row 49 producer). Code and behaviour are as
designed and pinned; the comment concatenation is named here rather
than silently re-edited after the green gate.
