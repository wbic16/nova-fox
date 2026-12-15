# DIAGNOSIS — Row 72 Sm+Ta+Ti (EE 4765, producer: claude-rock-mountain, Opus seat)

## Census of record (immersion-census-ee3080, PACKET-4, demo333)
Row 72, "Variants trim to 2 anchors", scored **NOT**, missing Sm, Ta and Ti. Three legs already stand:
- **Si ✓:** variants-registry.json holds exactly 2 pins, shown in the drop-down.
- **So/To ✓:** the shared `#variant-go` press (uiSound era shade + `m4bTouch(67)`, with the M4B record naming rows [67, 70, 72]).

None of these is rebuilt or re-labelled here, and all are guard-pinned (PIN-R72-G). They are not part of this unit.

## Record check (EE 4765)
- **CADENCE.md:** I checked `cadence/CADENCE.md`. Line 309 records "Variants trim, F-GAME-113 (demo161→demo162)", shipped-staged EE 1705; that is the trim itself (Si). The F-GAME-113 entries and the "Historic-variants registry regen" entry record the drop-down, the registry, its regeneration and the trim itself (Si) plus the Q3/M4B press (So/To). **No landing for Sm, Ta or Ti.**
- **Base:** `ROW72|row72|variantsTrim72` had 0 hits in the base game3.js and page3.html.
- **Siblings:** ROW-67-SMTATI (`ee4762-row67-smtati`, ed6a941) and ROW-70-SMTATI (`ee4763-row70-smtati`, 7c7c739) are on origin and are not in this base. I read Row 70's DIAGNOSIS from its branch so as not to collide:
  - Row 70 keys to the registry's **reach** (from epoch 0 to the oldest pin): a ROUND NOTCH pill under the head, worn in S-STONE via `ba2PartClass` of the newest pin.
  - Row 67 keys to the **choice**: an ANGULAR FILL square under the delta, worn in S-EARTH.
  - Neither is re-implemented, and neither's subject is read: Row 72 never reads `#variant-pick`, and this is pinned.
- **Base and branch:** origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517), fetched at start and unmoved. Branch `ee4765-row72-smtati` is cut from it.

## The trim's sites — LOCATED (read, not changed)
- **regen-variants.py:43:** `LISTED_EES = ["1405", "1659"]`. This is the trim: "only the registry and the page's embedded PINS are trimmed to these two anchors"; the manifest keeps all pins. The go-ahead was given at EE ~1697.
- **variants-registry.json:** `pins` holds exactly 1659 "Every Realm Its Sun" and 1405 "The Workshop Opens", newest first.
- **page3.html:20:** the NF-VARIANT-HOST script's `var PINS = [...]` (the registry's 7-field projection) becomes `window.NF_VARIANT_HOST.pins`. The script fills `#variant-pick` inside `#variants` (:1244) on the splash.
- **game3.js:**
  - `ba2PartClass` (:4699) is the shipped BA-2 build-age class route.
  - The Q3 `#variant-go` press listener (:28220) is So/To, which is shared and only read.
- world.js, page3.html, variants-registry.json and regen-variants.py are not edited. The guard pins the pin set on all three surfaces.

## Per-leg evidence (all three keyed to the trim: exactly two anchors, as #variants carries them)

| Leg | Mechanism (file + symbol) | Player path that invokes it |
|---|---|---|
| **Sm (NEW)** | game3.js `row72ScentClass(pins, shipEE)` in the ROW72SMTATI pure block (:7839–:7923). `row72Anchors` (:7878) accepts **exactly two** pins, matching `ROW72_ANCHORS = 2`, the trim. Each anchor's class comes from the shipped build-age route `ba2PartClass(SHIP_EE − its EE)` (BA-2 / Row 14). The trim's class **stands only when the two anchors agree**, meaning they lie in one stratum; otherwise there is none. Any other pin count gives none. The class is never hand-mapped: no class literal appears in the block (pinned). On the base the ages are 2858 and 3112, both ≥ 1000, so the class is **S-STONE**. State-marked classes are refused, the hex comes only from SCENT_CLASSES, and the accent comes via `scentUiAccent` at the cap. The census noted #variants had no class mark, so **the mark is part of this leg's diff**: `#variants-trim72` (`row72Mark`, :28252), appended at the foot of `#variants`. It stands while the trim stands. | Load the game. The splash shows "Earlier Nova Foxes", and at the foot of the box, under "play this one", a 12-cell track in S-STONE walks in. No choice is needed. |
| **Ta (NEW)** | `row72Frame` (:7907) resolves `shapeRecipe("block")` to **ANGULAR**, cube ("hold, guard, measure": the anchors hold the set). The verb is **FILL**, via the credit resolver. **The quantity is the trim's own bracket**, `row72Bracket` (:7894): the gap between the two anchor EEs (1659 − 1405 = **254**) in twelfths of the span the trim keeps watch over (SHIP_EE − oldest anchor = **3112**), rounded up so a real bracket is never empty. That gives **1/12** on the base. The bracket's cell is filled at the left, the anchored end. The remaining 11 cells are the stretch the trim left unpinned and are outlined only. (Checks: a 3000/1405 pair would fill 7/12; any non-pair draws nothing.) | The same track: one solid cell at the left (the two anchors, close together), then eleven hollow cells running to today. |
| **Ti (NEW)** | `row72Stage` (:7899) is the track's own clock, **`ROW72_STAGE_MS` = 150 ms**. `row72StepTrim` (:28281), called from **animate()** (:30823, beside `travelLineStep`), runs only while `#variants` is in view (`offsetParent !== null`). It reveals **one cell per tick** from today (right) back to the oldest anchor (left), so **the anchored bracket arrives last**, after 12 ticks (1.8 s). It then holds without banking time. When #variants leaves view the clock stops, the track is hidden, and it restages from empty on return. This is not the static drop-down and not the per-pin era shade. | On the splash, the track draws in from the right over about 1.8 s and the solid anchor cell lands last. Leave the splash and come back, and it walks in again. |

Readable in play: `NOVA_FOX3.variantsTrim72()` (:32270) returns the last frame: anchors, gap, span, class, accent, family, verb, twelfths, revealed, cells and holding.

## Design choices and rejected alternatives
1. **Sm route.** The trim *is* two kept builds. The shipped way to class a build is BA-2's build-age route, and requiring the two anchors to agree makes the class the trim's, not one pin's.
   - **Shared with Row 70:** Row 70 independently reached S-STONE through the same route, because it is the same two builds. Colour must not lie.
   - **REJECTED:** S-STONE by hand ("anchor = stone"), which is a hand mapping.
   - **REJECTED:** S-ROT. The dark register is reserved for future decay, and nothing here is rotting.
2. **Ta quantity.** The brief names the gap between the two anchors in twelfths of the span. It is small (1/12) because the two anchors are close together; that is the honest reading, and it grows if the anchors ever spread apart.
   - **REJECTED:** the share of the span after the newest anchor, (SHIP − 1659)/(SHIP − 1405) = 11/12, because it equals Row 67's era depth for EE 1659.
   - **REJECTED:** Row 70's reach, (SHIP − 1405)/SHIP.
   - **REJECTED:** the kept/archived pin ratio. The full manifest lives on aletheia-core (`~/nf-variants/manifest.json`), is not in the game at runtime, and the hub is down. **That quantity is NOT-LOCATED in-game**; search: `grep -n "manifest\|fragments" game3.js page3.html` gave no runtime source.
3. **Ti reveal direction** is from today back to the anchors, so the trim's anchors land last, as the walk back reaches them.

## Named deviations and risks
- **Depth moves with SHIP_EE:** the span grows with every ship stamp, so the bracket stays 1/12 until the span shrinks below 3048 epochs. The class stays S-STONE while both anchors are ≥ 1000 epochs old.
- **Baselines not obtained:** demo368 and the older siblings (demo306/316/320/324/326/329/330/331/345/356/363) are not in this clone's builds/, and the hub (aletheia-core) is down, so PIN-R72-B is in the baseline-absent failure set. (Row 70's seat reported those baselines present on its node, so the consumer's node may differ.) **Fail-on-base evidence instead:** I ran the pins against pristine origin/exo 448a64f's `game3.js`, `world.js`, `page3.html`, `variants-registry.json` and `regen-variants.py`, extracted with `git show`. PIN-R72-0..4 FAIL by name and PIN-R72-G PASSES.
- **Play verification:** not run on the MCP play server in this unit, because it was not reachable from this seat; browser automation is barred. **Stub-DOM smoke instead:** the real pure block, runtime, `ba2PartClass`, Q4 shapeRecipe and world.js scent tables ran against a fake `#variants`, with frames every 16 ms:
  - 0 ms: track shown, no cells.
  - 304 ms: 1 hollow cell at the right.
  - 912 ms: 5 cells.
  - 1824 ms: 11 cells.
  - Then the solid anchor cell lands at the left and holds.
  - Hidden: display none. Shown again: restaged from 1 cell.
- I did not encounter a platform permission prompt.

## Unit suite (builds/demo369; same node layout for both runs)
- **Pristine** (origin/exo 448a64f, recorded first in this unit with the edits stashed): **4542 passed / 94 failed**. All 94 belong to the baseline-absent set on this node.
- **This tree:** run 1 **4548 / 95**, run 2 **4548 / 95**, with an identical failure set.
- **Delta:** +6 passes (PIN-R72-0..4, G) and +1 fail (PIN-R72-B, baseline absent). Otherwise identical to pristine; I diffed the FAIL lines.
- **Checks:**
  - `node --check` is clean on game3.js, test3.mjs and row72smtati-pins.mjs.
  - NF_SHIP_EE appears exactly once, still reading `NF_SHIP_EE:4517`; no stamp minted.
  - Loader rebuilt with `build3.py --lite`, so the lite.html LOADER hash record is regenerated; assets/4517 stays ignored.
