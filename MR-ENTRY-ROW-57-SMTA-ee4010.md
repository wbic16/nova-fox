# MR-ENTRY — ROW-57-SMTA (EE 4010): F-GAME-94 monsters wear their hits, Sm + Ta legs

- Branch: `ee4010-row57-smta` (wbic16/nova-fox), producer branch, merge-ready for ONE consumer ship. Not merged to exo by the producer.
- Base: origin/exo `637c26b2d315f5567dcd289da8f74fc1f4a6cff5` (live NF_SHIP_EE:4008; working tree builds/demo369).
- Census: Row 57 (PACKET-3, demo333 numbering) NOT, missing Sm and Ta. Si/So/To/Ti present as shipped and untouched.

## What lands
- **Sm (smell→colour):** at a landed hit the only colour answer was the shared S-DANGER hit-heat (a state, shared by aggro and every hit), refused as INDIRECT for rows 55–59. The row's own M4 entry names its material "kind": the fighting thing itself. The kind table resolves that stuff: `row57HpScentClass(kind)` = `scentClassFor(kind)` (husk S-EMBER, bouncer/guardian S-METAL, wisp S-COLD, smallone S-GLIMMER), and `row57HpHex()` returns `SCENT_CLASSES[cls].hex` (anchors #ffa726 / #ff5a00), state-marked classes refused, never a hand-written hex. The leg rides the row's own surface — the HP bar itself: `syncHpBarSprite` resolves the frame at every sync and `drawHpBarSprite` draws the bar's fill in the frame's class tint (both draw paths, the plain bar and the recovery two-row bar), falling back to the shipped `MONSTER_HP_BAR.fillColor` only when no frame resolves (an unclassed kind). world.js untouched; the shipped cyan constant and the HUD boss bar stand as shipped.
- **Ta (taste→shape):** the HP bar's fill was a measure, but it was not drawn through the M6 fill grammar (census). Now `row57HpShapeFrame({kind, hp, maxHp})` resolves `shapeRecipe("monster:"+kind)` through the M6 resolver — family BEAST, the kind's own silhouette key, primitive monster-<kind> — verb FILL, keyed to the row's own quantity: the monster's HP fraction (hp/maxHp, the very fraction monsterHpBar reports), twelfths = round(frac × 12) clamped 1..12 (a dead monster answers null — its bar is gone). The frame's FILL measure rides the bar's redraw key, so the bar redraws through the fill grammar as hp falls; the frame is recorded on the bar record (`rec.hpShape57`) and on the bar sprite's own userData (`sprite.userData.hpShape57`), exposed by the `hpShape57` play hook, and clears with the bar itself. NOTCH was rejected: Row 124's mark cuts a struck body at a strike; this row's surface is the bar, not a cut. TURN (a value shown on a token), SHRINK (consumed/eaten), SPLIT (broken/spent) rejected; no sixth verb. hp/maxHp are read, never written; no HP, damage or economy number moves.
- **Placement:** pure block inside the Q4/M6 region after ROW56SMTA-END; the frame reader stands directly before drawHpBarSprite in the bar's own neighbourhood; the tint and record stand inside syncHpBarSprite / drawHpBarSprite, the row's own shipped surface. See DIAGNOSIS.

## Tests
- Baseline (pristine demo369 at base, pre-edit): **4322 passed, 0 failed**.
- Ported final tree: **4330 passed, 0 failed ×2** (+8: PIN-R57-0..4/G/B/BG).
- Fail-on-baseline (demo368): PIN-R57-0..4 FAIL by name, PIN-R57-G GUARD PASS (standalone pins and in-suite B/BG agree). demo368 read-only, untouched.
- `node --check` clean (game3.js, test3.mjs, row57smta-pins.mjs, _built_module3.mjs); `python3 build3.py --lite` rc=0.
- NF_SHIP_EE:4008 exactly once in each of game3.js, index.html, lite.html, _built_module3.mjs — unstamped by the producer.
- No re-pins: every standing guard passes unmodified on the final tree, including the F-GAME-94 source pins (the bar still renders from monsterHpBar; MONSTER_HP_BAR.fillColor stands in world.js, untouched).

## Consumer notes
- Ship as one consumer item; Rule 18: carry Row 57's strict six-channel re-score in the ship entry (expected FULLY PRESENT if both legs hold strict).
- Not played at producer level; Jenkins e2e is the consumer's played/read gate.
