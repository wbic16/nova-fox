# MR-ENTRY — Row 5 Sm+Ta (EE 4769, producer)

Branch `ee4769-row5-smta`, one commit, 9 files:
- builds/demo369/game3.js
- builds/demo369/test3.mjs
- builds/demo369/row5smta-pins.mjs
- builds/demo369/_built_module3.mjs
- builds/demo369/index.html
- builds/demo369/lite.html
- row5smta-pins.mjs (branch root)
- MR-ENTRY-ROW-5-SMTA-ee4769.md
- DIAGNOSIS-ROW-5-SMTA-ee4769.md

Base: origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517). Producer only: not merged, stamped, staged or deployed. Parented on exo without Row 5's So branch (`ee4767-row5-so`, PR #104) and without the To seat's wg8 branch. Neither is touched.

## What lands (the wg9 gummy bears' own mark)
- **The mark:** a flat ring at each gummy bear's feet, hung on the bear's own mesh group, so it bobs and turns with the bear. `syncGummyMeshes` calls `row5GummyMark(mesh, g)` for every live bear in view.
- **Sm (NEW):** the bear's own candy colour, `GUMMY_CANDY_HEX` (0xff8fb3). The literal is now named, and `buildGummyMesh` draws from the same constant, so its look is byte-equivalent. The colour is read against GROK-1B's own hue column: hue 341° → nearest resting band **S-SWEET** (326–336°, "honey, flower, fruit"). State overlays are never chosen and a grey gives no class. The kind table has no "gummy" entry, so no block or kind class is re-used. The colour is drawn as the SCENT_CLASSES hex at the 0.35 cap, as a faint full ring with the filled arc in front of it.
- **Ta (NEW):** `shapeRecipe("gummy")` → **ROUND** (bear-cub-block), verb **FILL** in the credit resolver's twelfths.
  - **Quantity:** the bear's own wander from home, max(|gx−hx|, |gy−hy|), in twelfths of `_gummyTick`'s 6-cell leash.
  - **Readings:** home 0, one cell 2/12, three cells half, the leash 12/12. An amble-away push past the leash is capped at 12.
  - **When it redraws:** the arc is rebuilt only when the twelfths change, so it fills as the bear wanders off or is chased and empties as it drifts home.
  - **In play:** readable through the `gummyMark5` hook.

## Pins
PIN-R5SMTA-0..3 are the legs. PIN-R5SMTA-G is the guard: gummy records, the leash and amble-away, bob and interpolation, the candy's accent2 lean, the muffin's S-SWEET pad and SHRINK stages, and GUMMY_REALMS. PIN-R5SMTA-B/BG are the fail-on-baseline pair. That is +7 pins.

## Consumer notes
- **Unit counts on this node:** pristine 4542/94 → this tree 4547/95, on both runs, with an identical failure set. The only new failure is PIN-R5SMTA-B: demo368 is absent and the hub is down.
- **Fail-on-base:** checked directly against 448a64f. Legs 0–3 FAIL by name and G PASSES.
- **Merge with PR #104 (Row 5 So):** both put their pure block before ROW104TOTA-BEGIN and their hook after `touchFormVoice69`. Expect a trivial adjacent-line rebase, then regenerate the loader hash. The test3.mjs tail is shared.
- Not play-verified on the MCP play server in this unit.
