# DIAGNOSIS — ROW-45-SMTA (EE 3973): F-GAME-83 attack animation half size, row 45, Sm + Ta

## Census finding (PACKET-3, demo333 numbering)
Row 45 | F-GAME-83 attack animation half size | Si ✓ · So ✓ · Sm ✗ · Ta ✗ · To ✓ · Ti ✓ | NOT.
- Si: held sword at 0.55×ATTACK_ANIM_SCALE; swoosh arc at half size.
- So: sfx.noise "the swing itself" beside showSwing (m5Seam(45,"own")).
- To: m4Touch(45) in m4StrikeContact (landed swing).
- Ti: the swingT sweep (lift/rotation/opacity over the 0.26 s clock).
- Sm ✗ / Ta ✗ (packet note): "The held sword is buildSwordInto. Q4's 'sword'
  recipe is codified at the table level but shapeRecipe("sword") is never
  called at the swing (data-only). The swing changes size and nothing more."

## Already-complete check (EE 3973, live demo369 tree at exo 1de52a5)
Not complete: no `ROW45`/`row45` mechanism in game3.js or test3.mjs (grep
count 0 for both, verified at prep and at baseline), and no
`shapeRecipe("sword")` call anywhere in game3.js/world.js. Port proceeded.

## Design choices, grounded in the tree's own machinery
- Sm class source: GROK-1B names NO surface row for "sword" —
  `scentSurfaceClass("sword")` answers null in world.js, and no new surface
  row is added (the Row 43/47 discipline: SCENT_SURFACE_CLASS stays six).
  The vocabulary names metal itself: the metal purse surfaces resolve
  S-METAL (`scentSurfaceClass("coin")` = `scentSurfaceClass("credit")` =
  S-METAL, "coin/credit are the metal purse" — world.js's own words), and
  the sword is metal gear: Q2's collect line sounds its tick as M4 metal
  ("metal gear M4", game3.js). So the swing resolves
  `scentSurfaceClass("coin")` = S-METAL, hex from `SCENT_CLASSES[cls].hex`
  (anchor #ffa726), state-marked classes refused, never a hand-written hex.
  Sm and To agree on what the thing is: the landed swing's touch already
  sounds at this same seam.
- Ta verb: TURN, and only TURN. The swing IS a turn — the swoosh arc's
  shipped sweep rotates it from −0.7 through +1.2 rad as swingT runs the
  0.26 s clock, and the frame's turn is that sweep read from the clock.
  The shape the turn carries is the sword's own codified recipe:
  `shapeRecipe("sword", {swingT})` through the M6 resolver → family
  POINTED (GROK-1C: "harm, reach, speed"), primitive blade-guard-grip,
  appendages [guard, grip]; its proportions are drawn at the swing's own
  half-size scale — ATTACK_ANIM_SCALE × (0.8 + swingT × 0.5), × 1.35 when
  charged — the shipped swoosh scale expression, factored through the
  frame (the caller supplies the anim scale in force, keeping the pure
  block free of view constants). FILL rejected (a measure shown on a
  token; the swing holds no measure); SHRINK (consumed/eaten); NOTCH
  (the cut a blow leaves — row 124's mark, on the struck body, not the
  swing); SPLIT (broken/spent). No sixth verb.
- Rendered path: the shipped swoosh arc itself (the swing's Si site).
  `row45SwingFire()` at showSwing (the line after its shipped
  m5Seam(45)) reads the frame at swingT = 0 and sets the arc's colour
  from the frame's hex; `row45StepSwingArc()` in the swing frame loop
  (inside the swingT < 1 sweep, after the shipped if/else) re-reads the
  frame every frame and draws rotation.z = frame.turn, scale =
  frame.arcScale (× the shipped lance 1.5 when the lance is in hand),
  opacity = frame.opacity, colour re-set from frame.hex. When the sword
  is in hand the shipped sword view stands in for the arc (as shipped);
  the step then records the frame and sets the colour only — it never
  overrides the sword branch's own rotation/scale lines. The frame is
  recorded in swingShape45 and on the arc's userData (scentClass,
  shapeFamily, shapeVerb, silhouetteKey, primitive) — readable in play,
  the Row 43 recording idiom.
- Placement: the pure block stands inside the Q4/M6 region after
  ROW43SMTA-END (the Row 43 placement). It makes no resolver/sound-player
  calls the Q4 boundary guard bars — it only reads the scent table and
  shapeRecipe. The wiring stands with showSwing and the swing frame
  loop, the sites it rides.

## Scope held
Sm + Ta only. Si (held sword scale, swoosh geometry — lines byte-identical,
pinned by PIN-R45-G), So (m5Seam(45,"own") and the swing noise — untouched),
To (m4StrikeContact's m4Touch(45) — byte-identical) and Ti (the 0.26 s
swingT clock — mechanism untouched; the frame only displays what the sweep
already carries) stand as shipped. world.js untouched (the P10 byte-pin
stands); no economy number moved; buildSwordInto untouched.

## Named re-pins
None. All standing guards pass unmodified on the final ported tree.
First ported run: 4289 passed / 1 failed — P12 Q4 (GUARD, boundaries)
tripped because the pure block's header comment spelled the shipped
swing noise with its player call form, which the guard bars from Q4
blocks (the Row 37 lesson, in comment form). The comment was reworded
(fix45.sh); no leg code changed; final tree 4290/0 ×2.
