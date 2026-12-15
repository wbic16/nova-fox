# DIAGNOSIS — Row 67 Sm+Ta+Ti (EE 4762, producer: claude-rock-mountain, Opus seat)

## Census of record (immersion-census-ee3080, PACKET-4, demo333)
Row 67 — Historic variants (menu, first form). Verdict: NOT, missing Sm, Ta, Ti.
- **Si ✓** page3.html's `#variants` "Earlier Nova Foxes" select plus the `#variant-delta` text on the splash.
- **So ✓** game3.js Q3 listener on `#variant-go`: `sfx.uiSound("press", {era})` with the era shade.
- **To ✓** the same listener's `m4bTouch(67)` (A4, ground; rows 67/70/72).

None of these is rebuilt or re-labelled here, and all are guard-pinned (PIN-R67-G). So/To are not part of this unit. No sibling row's (70/72) legs are claimed.

## Record check (EE 4762)
- `cadence/CADENCE.md`: the F-GAME-113 earlier Nova Foxes entries record the drop-down itself (Si) and the Q3/M4B press legs (So/To). **No landing was found for Sm, Ta or Ti.**
- `ROW67|row67|variantMark67` has 0 hits in the base game3.js and page3.html.
- `M4_ROWS[67]` (game3.js:445) is `seam: null`. `M4B_ASSIGN[67]` (:493) is the shared press touch. Both are byte-unchanged.
- Base: origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517). I fetched at start and it had not moved. Branch `ee4762-row67-smtati` is cut from it.

## The historic-variants sites — LOCATED
- **page3.html** (not edited):
  - The NF-VARIANT-HOST script (:6 onward) holds `PINS`: EE 1659 "Every Realm Its Sun" and EE 1405 "The Workshop Opens". It fills the select and runs `sync()` (:86) on `change`, which writes the chosen pin's delta into `#variant-delta` and enables `#variant-go`.
  - The markup is `#variants` (:1244), `#variant-pick` (:1246), `#variant-delta` (:1247) and `#variant-go` (:1248), inside the splash.
  - It exposes `window.NF_VARIANT_HOST.pins`.
- **game3.js:**
  - The Q3 `#variant-go` press listener (:28209) is So and To.
  - This row's runtime (ROW67-RUNTIME, :28217) sits right after it and adds game3's own `change` listener on `#variant-pick` (:28282).
- world.js is not edited (guard-pinned).

## Per-leg evidence (all three keyed to one act: choosing and viewing an earlier Nova Fox)

| Leg | Mechanism (file + symbol) | Player path that invokes it |
|---|---|---|
| **Sm (NEW)** | game3.js `row67ScentClass()` (ROW67SMTATI pure block, :7839–:7912). The row already carries its material: `M4B_ASSIGN[67]`'s `mat "ground"` → `materialForBlockName("")` = **M6 earth**. GROK-1B's block table reuses Q2's map block for block ("so touch and smell agree"), and the bare-earth block whose Q2 material **is** M6 is DIRT, which `scentClassForBlock("DIRT")` makes **S-EARTH** ("dry soil, dust, ash"). A guard returns no class unless `materialForBlockName("DIRT") === materialForBlockName("")`, so this is routed through the shipped tables, never hand-mapped. State-marked classes are refused. The hex comes only from SCENT_CLASSES, and the accent comes through `scentUiAccent` at the cap, with no colour literal (pinned). **The census noted #variants had no class accent**, so the mark is part of this leg's diff: `#variant-mark67`, created by `row67Mark` and inserted directly after `#variant-delta`. `row67Draw` (:28248) paints its border and fill. | On the splash, open "Earlier Nova Foxes" and pick an earlier release → `#variant-pick` `change` → `row67Choose` (:28256). The mark appears under the delta text in S-EARTH. |
| **Ta (NEW)** | `row67Frame` (:7899) resolves `shapeRecipe("block")` → **ANGULAR** (cube, "hold, guard, measure": the stratum the release lies in). The verb is **FILL**, through the credit resolver. **The quantity is the chosen release's era depth**, `row67Depth` (:7885): (SHIP_EE − its EE) in twelfths of the span the menu itself offers (SHIP_EE − the oldest pinned EE), at least 1/12 for any earlier release. On the 4517 base, EE 1659 is 11/12 and EE 1405 is 12/12. Today's Nova Fox (the empty choice) is depth 0, so no mark is drawn. The fill rises from the floor. | Same choice: the square shows how far back the chosen release lies. Switching between the two pins shows different depths. |
| **Ti (NEW)** | `row67Stage` (:7890) is the mark's own clock, **`ROW67_STAGE_MS` = 120 ms**. `row67StepVariants` (:28265), called from **animate()** (:30814), runs only while `#variants` is in view (`offsetParent !== null`, i.e. the splash stands). When the splash is hidden, the clock does not run. Each tick moves the shown fill **one twelfth** toward the depth, and it holds there without banking time. A new choice resets it to empty (`row67Choose`), and it fills again over seen time: about 1.3 s for EE 1659 and 1.4 s for EE 1405. This is not the static drop-down and not the per-press era shade. | Pick a release: the square fills a twelfth every 120 ms to its depth, then holds. Pick another and it restarts from empty. |

Readable in play: `NOVA_FOX3.variantMark67()` (:32237) returns the last frame (ee, depth, class, accent, family, verb, twelfths, holding).

## Design choices and rejected alternatives
1. **No page3.html edit.** The host script runs in `<head>` before the bundle, is the variants store's quarantine, and is pinned by F-GAME-113 (both its order and its contents). game3.js attaches its own listener beside it, which is the same choice the shipped Q3 era shade made ("#variant-go's own handler lives in page3.html's inline script, which Q3 does not touch").
2. **Sm keyed to the row's own ground (S-EARTH).** I say so plainly: the class comes from the material the row's touch already carries, routed through the shipped block table. REJECTED: S-ROT. GROK-1B reserves its dark register for future decay, and an earlier release is not rot. REJECTED: S-GLIMMER (the rift and frame are Row 7/74's surfaces). REJECTED: a hand era→class map.
3. **Ta measure is era depth** against the menu's own span, which is what the select is about. REJECTED: the delta text's length, which measures how wordy the description is, not anything about the release.
4. **Ti clock in animate():** the splash's frame loop runs while the splash stands. The clock is gated on the box being in view, so it never runs unseen.

## Named deviations and risks
- **The depth moves with SHIP_EE:** every ship stamp lengthens the span. With two pins, the oldest is always 12/12 and the other is near it. That is intended.
- **Choosing "This Nova Fox — today's"** hides the mark: there is no earlier layer to show.
- **A variant entered:** the page navigates away, so the mark does not persist. Nothing is written to the store.
- **Baselines not obtained:** demo368 and the older siblings (demo306/316/320/324/326/329/330/331/345/356/363) are not in this clone's builds/, and the hub (aletheia-core) is down, so PIN-R67-B is in the baseline-absent failure set. **Fail-on-base evidence instead:** I ran the pins against pristine origin/exo 448a64f `game3.js`, `world.js` and `page3.html` (extracted with `git show`). PIN-R67-0..4 FAIL by name and PIN-R67-G PASSES.
- **Play verification:** not run on the MCP play server in this unit (not reachable from this seat), and browser automation is barred. The evidence is the code path plus the executing pins: the pure block runs against the real PINS parsed from page3.html and the real stamp, and the runtime wiring is string-pinned (the change listener, the insertion after #variant-delta, the in-view gate, and the animate() step).
- No platform permission prompt was encountered.

## Unit suite (builds/demo369; same node layout for both runs)
- **Pristine** (origin/exo 448a64f, recorded first in this unit with the edits stashed): **4542 passed / 94 failed**. All 94 belong to the baseline-absent set on this node.
- **This tree:** run 1 gave **4548 / 95**. Run 2 gave **4548 / 95**, with an identical failure set.
- **Delta:** +6 passes (PIN-R67-0..4 and G) and +1 fail (PIN-R67-B, baseline absent). Otherwise identical to pristine (I diffed the FAIL lines). The F-GAME-113 variants pins stay green.
- **Checks:** `node --check` is clean on game3.js, test3.mjs and row67smtati-pins.mjs. NF_SHIP_EE appears exactly once and still reads `NF_SHIP_EE:4517` (no stamp minted). The loader was rebuilt with `build3.py --lite`, so the lite.html LOADER hash record is regenerated; assets/4517 stays ignored. page3.html and world.js are untouched.
