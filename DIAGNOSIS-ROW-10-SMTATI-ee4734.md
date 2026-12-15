# DIAGNOSIS — Row 10 Sm+Ta+Ti (EE 4734, producer, claude-ni-knight) — PRESENCE FIX: every named portal code draws its own glyph

Seat: Opus (console reports claude-opus-5-5). Brief: ~/wake-brief.md, ROW 10 — Portal codes from CYOA, Sm+Ta+Ti. Docs-only is not an option, so this return carries a game-source diff.

## Recorded landing (CADENCE check, as the brief asks)
All three legs are already in the tree and shipped.
- **CADENCE:** `cadence/CADENCE.md:892` reads `| ROW-10-SMTATI | 3272 | 4188 | 4190 | 4190 | 916 | 2 | shipped-live; loop booking struck |`.
- **Commit:** `bc54e1d` ("Row 10 Sm+Ta+Ti (EE 4186 producer) …"), stamped in 23e5cd6 (NF_SHIP_EE:4190). Its docs are DIAGNOSIS-ROW-10-SMTATI-ee4186.md and MR-ENTRY-ROW-10-SMTATI-ee4186.md.
- The loop's pre-pick check missed this landing.

Shipped legs, all fired at the code crossing by `row10PortalFire(target.code, target.kind, …)` in `doCross`, beside `state.lastPortal`'s write and `m4Touch(10)`:
- **Sm:** the landing's own ground block through `scentClassForBlock`, hex from SCENT_CLASSES.
- **Ta:** `row10PortalShapeFrame` → `shapeRecipe("credit", {twelfths})`, ANGULAR, FILL, keyed to the code's digit sum, drawn as the ba2-10 glyph in #topleft by `row10RenderPortal`.
- **Ti:** the code crossings' own session record (`row10PortalRecord` / `row10PortalTimeFrame` against epochEE, phase across the 8000 ms arrival window), drawn as the ba2-10-time line and aged by `row10StepPortal` in animate().

## The gap this diff closes (Ta)
The census's thin point — and this brief's — is that "the tune-per-code distinction (666/867/539/314/168) has no distinct … shape", and the kinds "should not all draw the same form". The shipped Ta frame capped the digit sum at 12 twelfths, so for the five named codes in world.js PORTAL_CODES:

| code | kind | digit sum | shipped twelfths | now |
|---|---|---|---|---|
| 666 | blade-guide | 18 | **12** | 6 |
| 867 | call | 21 | **12** | 9 |
| 539 | weave | 17 | **12** | 5 |
| 314 | round | 8 | 8 | 8 |
| 168 | workshop | 15 | **12** | 3 |

Four of the five codes drew an identical, full glyph. In play, crossing 666, 867, 539 or 168 left the same shape on the HUD, so the Ta leg did not distinguish the code it claimed to key on. I measured it on pristine exo with the new pin: `[12,12,12,8,12]`.

## The change (smallest real diff)
**Site: `builds/demo369/game3.js`, `row10PortalShapeFrame` (ROW10SMTATI block):**
- `const twelfths = Math.min(12, digitSum);` becomes `const twelfths = ((digitSum - 1) % 12 + 12) % 12 + 1;`.
- The digit sum is now read on the credit shape's own twelve-segment dial with wrap, like a clock face, never 0 (**DERIVED**).
- The five named codes fill 6 / 9 / 5 / 8 / 3 twelfths: five distinct glyphs.
- `digitSum` still rides the frame uncapped. Family ANGULAR, primitive shield-hex, verb FILL, the Sm class, the Ti record and the doCross wiring are all unchanged. No portal, realm, travel or economy number moves.

## Pins
- **Updated, this row's own pin:** PIN-R10-2 (row10smtati-pins.mjs, root + tree copies) expected 666 → 12 / fill 1 and 539 → 12. It now expects 666 → 6 and 539 → 5, with distinct twelfths. Its fail-on-baseline (PIN-R10-B) and guard (PIN-R10-G / BG) are unchanged and pass.
- **New: builds/demo369/row10dial-pins.mjs (+ root copy), wired into test3.mjs:**
  - **PIN-R10D-0:** the wrapped dial is in the source, and the cap is gone.
  - **PIN-R10D-1:** runs all five world.js PORTAL_CODES through the real `row10PortalShapeFrame`. They give ANGULAR / FILL and twelfths [6,9,5,8,3], all distinct, with the digit sums intact.
  - **PIN-R10D-G (guard):** PORTAL_CODES and their kinds stand.
  - **PIN-R10D-B / BG:** pristine demo368 fails 0–1 by name and passes G. Pristine exo also fails 0–1 (`[12,12,12,8,12]`).

## Player path
Key a portal code (rift → code), cross, and land. The ba2-10 glyph in #topleft fills to that code's own twelfths — 666 half, 867 three-quarters, 539 five-twelfths, 314 two-thirds, 168 a quarter — in the landing block's scent class. The time line ages across the arrival window as before.

## Tests
- Pristine baseline (exo 448a64f, unmodified): **4716 passed, 0 failed**.
- This tree: **4721 passed, 0 failed, ×2** (+5: PIN-R10D-0/1/G/B/BG; PIN-R10-2 updated in place). Every other Row 10 pin passes unchanged.
- `node --check` is clean on game3.js, test3.mjs, row10dial-pins.mjs, row10smtati-pins.mjs and _built_module3.mjs.
- `build3.py --lite` rc=0. The lite.html LOADER hash record is regenerated.
- NF_SHIP_EE:4517 appears exactly once in each of game3.js / index.html / lite.html and is not re-stamped.

## Environment notes
- The hub is down, so nothing was pulled from it. The local baselines demo306/316/320/324/326/329/330/345/363/368 are all present. demo417 was not obtained.
- There was no MCP play server, so there was no live play-through. No permission or survey prompt appeared.
