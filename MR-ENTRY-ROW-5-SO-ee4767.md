# MR-ENTRY — Row 5 So (EE 4767, producer)

Branch `ee4767-row5-so`, one commit, 9 files:
- builds/demo369/game3.js
- builds/demo369/test3.mjs
- builds/demo369/row5so-pins.mjs
- builds/demo369/_built_module3.mjs
- builds/demo369/index.html
- builds/demo369/lite.html
- row5so-pins.mjs (branch root)
- MR-ENTRY-ROW-5-SO-ee4767.md
- DIAGNOSIS-ROW-5-SO-ee4767.md

Base: origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517). Producer only: not merged, stamped, staged or deployed. Parented on exo without Row 101's branch (`ee4764-row101-sotota`), whose mechanism is not duplicated.

## What lands (the wg7 region voice)
- **Same seam as Row 101:** wg7's coordinate palette and the realm palette are the **same seam** in this tree. `paletteFor(realm)` = `derivedPaletteFor` of the realm's rift coordinate, applied by `applyRealmPalette`; there is no in-realm coordinate palette. Row 101 voices that seam's key change, using the accent (coordinate triplet T1) hue as its pitch.
- **This leg keys to what Row 101 does not read:** the coordinate's **lower triplets**, T2 (c3..c5 → accent2 / hemiGround, the ground register) and T3 (c6..c8 → sun / hemiSky, the sky register). They group the realms into four coordinate **regions**:
  - nova / willow / trust
  - ashfall / ni-knight / logos
  - elven / orchid / halycon / delta
  - plain
- **So (NEW):** `row5StepRegion` in animate() sounds once when the **present** fox (past the splash, alive, not in transit) crosses into a different region.
  - **The sound:** a triangle ground note (hemiGround's twelve-step wheel position over WHISTLE_BASE_HZ/8), then a triangle sky note 180 ms later (sun's over WHISTLE_BASE_HZ/2).
  - **Pitch rule:** each wheel position is the hue in twelfths, or the lightness in twelfths for a grey. The four regions get four distinct voices: 98/622, 98/554, 123/494 and 98/698 Hz.
  - **When it is silent:** a realm change inside a region (nova → trust, ashfall → logos), where Row 101's dyad still sounds. The first region seen at load is recorded silently. The Workshop (workshopPalette, the ruled exception) is never a region.
  - Counted in `sfx.stats.wg7Regions5`. Readable in play through the `wg7Region5` hook. `applyRealmPalette` is untouched.

## Pins
- PIN-R5-0..3: the legs.
- PIN-R5-G: the guard (wg7 derivation, palette application, gummy amble/bob, M4_ROWS[5]).
- PIN-R5-B/BG: fail-on-baseline.

That is +7 pins.

## Consumer notes
- **Unit counts on this node:** pristine 4542/94 → this tree 4547/95 (×2, identical). The only new failure is PIN-R5-B, because demo368 is absent and the hub is down.
- **Fail-on-base:** checked directly against 448a64f. Legs 0–3 FAIL by name and G PASSES.
- **Merge with Row 101:** no textual overlap is expected. Row 5 does not touch `applyRealmPalette`. Its insertion points are: the pure block before ROW104TOTA-BEGIN, the runtime before the feedback-door section, the animate() line after `doorStep()`, and the hook after `touchFormVoice69`. The test3.mjs tail is shared, so regenerate the loader hash after rebase.
- **Layering:** on a region crossing, the player hears Row 101's palette dyad (sine) and this region voice (triangle, two registers lower and higher) together. A same-region realm change carries Row 101's alone.
- Not play-verified on the MCP play server in this unit.
