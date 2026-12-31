# MR-ENTRY — Row 120 To+Sm+Ta (EE 4758, producer)

Branch `ee4758-row120-tosmta` holds one commit touching 9 files:
- builds/demo369/game3.js
- builds/demo369/test3.mjs
- builds/demo369/row120tosmta-pins.mjs
- builds/demo369/_built_module3.mjs
- builds/demo369/index.html
- builds/demo369/lite.html
- row120tosmta-pins.mjs (branch root)
- MR-ENTRY-ROW-120-TOSMTA-ee4758.md
- DIAGNOSIS-ROW-120-TOSMTA-ee4758.md

Base: origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517). Producer only: not merged, stamped, staged or deployed. Independent of the other open row branches; all are cut from the same base.

## What lands (the music answering a game event)
- **The event:** `music._doAudible`, at the audible swap (`prev !== want`). For FIGHT and BOSS this lands on the outgoing track's bar line, the shipped `planBarSwap` downbeat. For TRANSIT and EXPLORE it is the crossfade's start. The call is typeof-guarded, the Row 7 idiom. music.js is not edited.
- **Each state answers its own subject:**
  - BOSS: the guardian.
  - FIGHT: the aggro monster, read by battleStep's own 12-block predicate.
  - TRANSIT: the tunnel's bore and the ground underfoot.
  - EXPLORE: the ground walked.
  - BASE answers no event, so it gets no legs and the mark leaves.
- **To (NEW):** the row's own record, `ROW120_TOUCH`. A foe is struck on its body (`materialForKind`) with A4. Walked ground is struck (`materialForBlockName`) with A8. Force is 0.35, played through `sfx.impactSound` and counted in `sfx.stats.r120Touches`. M4_ROWS[120] and M4B_ASSIGN[120] stay seam:null.
- **Sm (NEW):** the subject's GROK-1B class:
  - the guardian is S-METAL;
  - a foe uses `scentClassFor(kind)`;
  - the tunnel uses `scentSurfaceClass("bore")` = S-GLIMMER;
  - exploration uses `scentClassForBlock(ground)`.

  It is drawn through `scentUiAccent` at the 0.35 cap on the music's event mark in `#musictint`'s lower-right corner. Row 7's glyph stays in the lower-left.
- **Ta (NEW):** a foe is BEAST (`shapeRecipe("monster:"+kind)`, drawn hunched). Walked ground is ANGULAR (`shapeRecipe("block")`, drawn square). The verb is FILL through the credit resolver: one twelfth for each bar this state's music has played (`music.gridForSlot(state).barIndex`), capped at 12. `row120StepMusic` runs in `animate()`, updates the fill, and removes the mark when the state stops playing. Readable in play through the `musicEvent120` hook.

## Pins
- PIN-R120-0..4: the legs, including all four event subjects.
- PIN-R120-G: the guard.
- PIN-R120-B / PIN-R120-BG: fail-on-baseline vs demo368.

That is 8 new pins.

## Consumer notes
- Unit counts on this node: pristine 4542/94 → this tree 4548/95 on both runs, with an identical failure set. The only new failure is PIN-R120-B, which fails because demo368 is absent (the hub is down). With demo368 present, expect pristine + 8 passes and no new failures. The music-harness pins that lift `_doAudible` stay green.
- Fail-on-base was verified directly against 448a64f's game3.js: legs 0–4 FAIL by name and G PASSES.
- Shared insertion points with the other open rows: the pure block after ROW103SOTO-END, the play hook after `musicShape7`, the animate() line after `row85StepCapture`, and the end of test3.mjs. Expect a trivial textual rebase, then regenerate the loader hash.
- Not play-verified on the MCP play server in this unit.
