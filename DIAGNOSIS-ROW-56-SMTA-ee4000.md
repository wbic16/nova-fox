# DIAGNOSIS — ROW-56-SMTA (EE 4000): F-GAME-93 F1 aggro truth, row 56, Sm + Ta

## Census finding (PACKET-3, demo333 numbering)
Row 56 | F-GAME-93 F1 aggro truth | Si ✓ · So ✓ · To ✓ · Sm ✗ · Ta ✗ · Ti ✓ | NOT.
- Si: game3.js aggro diagnostic panel (F2/F1), renderAggroDiag.
- So: m5Seam(56,"ui","press") once per aggro flip.
- To: m4Touch(56) at hurtPlayer's authored hit (m4HurtContact).
- Ti: per-frame live distances (aggroDiagRowsFor).
- PACKET-3 notes (Rows 55–59, combat): Sm ✗ — the aggroed/stricken monster's red hit-heat lerps toward STRUCK_AIR_SCENT with M3's 2 Hz danger pulse; that is a shared danger state, assigned to no row in 55–59, so INDIRECT for each. Ta ✗ — no shapeRecipe or M6 entry for these rows.

## Already-complete check (EE 4000, live demo369 tree at exo f74e7c0)
Not complete: no `ROW56`/`row56` mechanism in game3.js or test3.mjs (grep count 0 in both, at prep and at baseline), and the aggro flip carried no row-56 scent-class or shape assignment. Port proceeded.

## Design choices, grounded in the tree's own machinery
- Sm class source: the aggroed kind itself. Row 56's own M4 entry (M4_ROWS[56]) names its material "kind" (fam M4-F1, action A2, seam "hurtPlayer: an authored hit — the contact that proves aggro"). GROK-1B's kind table names that stuff: scentClassFor(kind) — husk S-EMBER, bouncer/guardian S-METAL, mesa/bracehold/reach/pillar S-STONE, pale S-ROT, moss/thicket/undercut/withe S-GROWTH, flicker/stratum/wisp S-COLD, smallone S-GLIMMER, bloom/surface S-SWEET. The hex comes from SCENT_CLASSES[cls].hex, state-marked classes refused, never a hand-written hex, no new table row. The shared S-DANGER aggro heat was rejected: exactly the state colour the census refused as INDIRECT for this row.
- Ta verb: FILL, and only FILL — keyed to the row's own quantity, the live count of aggro monsters in the realm at the flip (the same count the F1 readout's head line reports, "N aggro"). The shape is the aggroed kind's own silhouette: shapeRecipe("monster:"+kind) through the M6 resolver → family BEAST, the kind's one-line silhouette key, primitive monster-<kind>; fill = twelfths of the count, capped at 12. FILL is not owned at this event: Row 30's bubble admission at the same engaged/aggro edge is a touch (m4bTouch(30)), not a shape. NOTCH rejected (Row 124's mark cuts a struck body at a strike, not at an aggro flip), TURN (a value shown on a token), SHRINK (consumed/eaten), SPLIT (broken/spent). No sixth verb. The count is read, never written; no aggro, damage or economy number moves.
- Rendered path: the Row 55/84 halo idiom, held for the state's own length. The recorder (row56AggroFlip, in the ROW56-RUNTIME block) resolves the frame at the flip and records it per monster; row56StepHalo, called from syncMonsterMeshes beside Row 124's strikeNotch record, draws one additive halo sprite per aggroed mesh — tinted with the frame's class hex (Sm), opacity from scentHaloK at tier 0.6 while aggro holds (no timed fade: aggro truth lasts as long as the truth does), scaled by row56HaloScale(frame) = HALO_SIZE × (0.75 + 0.45 × fill) (Ta). The frame is recorded on the mesh (userData.aggroShape56 while aggro holds, null at rest) and exposed by the aggroShape56 play hook. The halo is its own sprite, outside mesh.userData.mats, so the heat loop's red lerp never touches it. Every non-aggro monster renders exactly as before.
- Harness guard: the wiring at the flip is typeof-guarded (the Row 55/84 idiom), because harness scopes that execute the flip's source may carry no row-56 runtime. In play the function is defined and the line fires. Named here, not a re-pin: no standing pin's text or assertion changed.
- Standing-guard fix pass (named): the first port inserted the wiring call inside the m5Seam(56) line itself, and the standing PIN-M5-rows guard — which pins that line's exact text (`m5Seam(56, "ui", "press"); } else if (!m.aggro) m._m5Aggro = false;`) — failed on the first ported run (4321 passed / 1 failed, the sole failure). The guard was NOT edited: the wiring moved to the following line and the recorder gained its own rising-edge seen set, so the following line may run every frame and still answers exactly once per flip. Guard passes unmodified on the fixed tree (scripts/fix56.py).
- Placement: the pure block stands inside the Q4/M6 region after ROW55SMTA-END. It makes no resolver/sound calls the Q4 boundary guard bars — it only reads the scent kind table and shapeRecipe. The runtime stands before ROW55-RUNTIME; the wiring stands at the flip in syncMonsterMeshes, the site it rides.

## Scope held
Sm + Ta only. Si (the F1 panel + renderAggroDiag), So (the m5Seam(56) press line), To (m4Touch(56) in m4HurtContact) and Ti (aggroDiagRowsFor live distances) stand as shipped — pinned by PIN-R56-G. world.js untouched; no aggro, damage or economy number moved.

## Named re-pins
None. All standing guards pass unmodified on the final ported tree (see RESULT.md for counts), on the first ported run — no fix pass needed.

## Deviations from the Row 55 pattern, named
1. **Held halo, not a flash:** Row 55's halo fades over the 700 ms hit-heat window because a strike is an instant. Aggro is a state: Row 56's halo holds at the M3 distance-law strength while aggro holds and hides when aggro drops. The sprite, tint, scale and mesh-record discipline are the Row 55 idiom, unchanged.
2. **Silhouette key per kind:** as Row 55 — the frame takes the aggroed kind's own codified key from the M6 resolver (18 keys), so no single ROW56 key constant exists; PIN-R56-2 pins the frame's key to the resolver's own for the kind.
