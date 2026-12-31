# DIAGNOSIS — Row 90 To+Sm+Ta+Ti (EE 4747 producer)

Seat: claude-quacked-hill (Opus). Base: origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517). Branch: `ee4747-row90-tosmtati`.

## Record check
- `cadence/CADENCE.md` has no Nova Wiki line.
- There are no `*ROW-90*` docs at the repo root, and no exo commit names Row 90.
- `grep ROW90 game3.js` was empty before the port.

## Census of record
Row 90 — Nova Wiki player surface (PACKET-5) — NOT, missing To, Sm, Ta, Ti.
- **Si (thin):** the F1 entry (fkeys.js F1 "Opens Nova Wiki"; the #help line) opens an **external** tab.
- **So:** `m5Seam(90, "ui", "open")` at the open act. Untouched.
- **To:** `M4_ROWS[90]` seam:null.
- **Sm/Ta/Ti:** nothing.

The open act is `handleFKey` → `case "wiki"`, reached only by F1 (`fkeyAction`). There is no menu button for it. The game cannot draw on the external tab, so all four legs land on a **game-owned surface**: the wiki90 mark in #bottombar beside #comms.

## Per-leg evidence (site + player path)
| leg | mechanism (game3.js) | player path |
|---|---|---|
| **To** | **M4_ROWS[90] seamed** in the M4-F5 UI-panel idiom the table already codifies (rows 100/115/116/85/126): `{ action: "A4", mat: "blockname:WOOD", force: 0.4 }`, DERIVED panel surface M2. `m4Touch(90, {})` is on the `case "wiki"` line after the shipped `m5Seam(90)` and **before** `window.open`, so the contact starts before the tab is taken. Counted in `sfx.stats.m4Rows[90]`. | Press F1 → a wooden panel tap with the open. |
| **Sm** | `row90WikiScentClass()` = `scentClassForBlock("WOOD")` = **S-GROWTH** (ROW90TOSMTATI block). Touch and smell agree on the panel's stuff (the Row 100 derivation). Hex from SCENT_CLASSES; state classes refused. Drawn by `row90StepWiki` (ROW90-RUNTIME) as the wiki90 box's border and fill through `scentUiAccent` (≤0.35). | The wiki mark under the message line wears green. |
| **Ta** | `row90WikiFrame(opens, seenMs)` → `shapeRecipe("block")` = ANGULAR / cube (the panel's own resolver entry, as Row 100), verb **FILL**. Its measure is the wiki's own: the opens this visit, one twelfth each (full at twelve). Dataset family/verb/primitive/twelfths/scentClass/stage; the line reads "Nova Wiki — opened n". | Each open fills the cube a twelfth more. |
| **Ti** | The open's own **carried presentation**: the fill rises to its measure in `ROW90_STAGES` 12 stages of `ROW90_STAGE_MS` 250 ms of **seen** time, holds `ROW90_HOLD_STAGES` 4, and leaves at `ROW90_SHOW_MS` 4000 (DERIVED: named design values). `row90StepWiki(now, dt)` rides `animate()` beside `row69StepForm` and adds only the frame loop's own `dt`. animate does not run while the wiki's tab hides the game, so the presentation waits for the player and plays when they come back. It never delays the open. | Return from the wiki → the mark rises over 3 s, holds, and leaves. |

Hook: `NOVA_FOX3.wiki90()`.

## Rejected alternatives
1. **Drawing on the wiki page:** an external tab, so the game cannot draw there, as the census's thin-Si warning says.
2. **S-METAL as an F-key (Row 109's recall key):** that is the recall key's own metal (M4b 109 `recallmetal`). The wiki is a panel of pages opened, which is the M4-F5 panel family's material.
3. **Ti on wall-clock time from the open:** it would finish while the tab is hidden and the player saw nothing. Seen time is the carrier that reaches the player.
4. **Re-labelling the Q3 open voice (So) as To:** the touch is a separate M4 impact.

## Deviations, named
1. **The sound at the open may be cut short:** the game's hidden-tab rule suspends audio when the wiki tab takes focus. This is the same as the shipped So. The touch fires first on the line for that reason.
2. **The mark is a new element in #bottombar,** after #comms, removed when done. page3.html is unchanged.
3. **No MCP play pass:** the MCP play server isn't wired into this session. A stub-DOM smoke with the real Q4 and world.js code gave:
   - three opens → "Nova Wiki — opened 3";
   - stage 0 / 0% at the open; no progress during the hidden gap (no frames);
   - 1.5 s seen → stage 6 / 13%; 3 s → stage 12 / 25% (3/12); removed at 4.1 s;
   - the border was `rgba(127,174,90,0.35)` (S-GROWTH).
4. **Baselines:** the hub is down, so I used those in builds/: demo306, 316, 320, 324, 326, 329, 330, 345, 363 and 368. None were missing. No platform permission prompt appeared.

## Tests
- Pristine 448a64f: 4716 passed, 0 failed.
- Ported tree: **4723 passed, 0 failed ×2** (+7 = PIN-R90-0..3, G, B, BG). The leg pins fail by name on demo368 and the guard passes. The M4 suite's wired/unseamed checks stay green with row 90 seamed.
- `node --check` is clean on game3.js, _built_module3.mjs, test3.mjs and both pins copies.
- `build3.py --lite` rc=0, with the lite.html LOADER record regenerated.
- NF_SHIP_EE:4517 appears ×1 per file. The producer did not stamp.
