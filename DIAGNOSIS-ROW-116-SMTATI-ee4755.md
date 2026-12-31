# DIAGNOSIS — Row 116 Sm+Ta+Ti (EE 4755 producer)

Seat: claude-quacked-hill (Opus). Base: origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517). Branch: `ee4755-row116-smtati`.

## Record check
- `cadence/CADENCE.md` line "F-GAME-140 (demo259→demo260) … shipped-staged EE 2309" is the fold itself (Si), not these legs.
- There are no `*ROW-116*` docs at the repo root.
- `grep ROW116 game3.js` was empty before the port.

## Census of record and the live sites (this base)
Row 116 — F-GAME-140, the menu row is not busy (PACKET-6) — NOT, missing Sm, Ta, Ti.
- **Si:** `menufold.js` `MENU_PRIMARY` (btn-menu / board / realms / guide) and `MENU_MORE` (dial / keys / sound / extras / log / console / speedrun), with the `#bottomright` markup in page3.html.
- **So:** `toggleMenu` (game3.js) `sfx.uiSound(show ? "open" : "close")`.
- **To:** `m4Touch(116, {})` on the next line. `M4_ROWS[116]` is `A4 / blockname:WOOD / 0.4`, "toggleMenu: the Esc menu's open/close contact (DERIVED)".

**The census wrinkle, answered:** the shipped To is on the menu's open/close, not the fold. The "more" fold click already carries **Row 100's** own glyph (btn-moremenu). So **every leg of this unit fires at `toggleMenu`'s open act**, the Esc menu the player opens, and draws in that menu.

## Per-leg evidence (site + player path; the act that fires each)
| leg | mechanism (game3.js) | act / player path |
|---|---|---|
| **Sm** | `row116ScentClass()` (ROW116SMTATI block) = `scentClassForBlock("WOOD")` = **S-GROWTH**. It is **keyed to the material the menu's touch already carries** (M4_ROWS[116] `blockname:WOOD`) and routed through the shipped GROK-1B block table, not a hand mapping. Hex from SCENT_CLASSES; state classes refused. Drawn by `row116StepMenu` as the menu116 box's border and fill through `scentUiAccent` (≤0.35). | **toggleMenu open** (Esc or the menu button) → under the "Menu" heading, a green box. |
| **Ta** | `row116MenuFrame(standing, total, seen)` → `shapeRecipe("block")` = ANGULAR / cube, verb **FILL**. **The quantity:** of the menu row's eleven doors (`MENU_PRIMARY` + `MENU_MORE`), how many stand rendered (`getClientRects().length > 0`) when the menu opens, in twelfths. That gives 4/11 → 4/12 with the fold closed, 11 → 12/12 with "more" open, and 1 → 1/12 on a phone (F-GAME-130 hides the rest). `row116MenuOpen` counts it in the open branch after `openPanel("menu")`. The line reads "Menu row: n of 11 doors standing". | Same act: a row that is not busy fills little. Open "more", then reopen the menu, and it fills. |
| **Ti** | **Clock:** `row116StepMenu(now, dt)` rides `animate()` beside `row69StepForm` and adds the frame loop's own dt while `#menu` stands open. The fill rises to its measure in `ROW116_STAGES` 12 stages of `ROW116_STAGE_MS` 150 ms of seen time (DERIVED: a named design value), **holds** while the menu stands, and **leaves** (removed) when the menu closes. | While the menu is open, the box fills stage by stage over 1.8 s, then stands. Closing the menu takes it away. |

Hook: `NOVA_FOX3.menu116()`.

## Rejected alternatives
1. **Keying to the "more" fold click:** that is Row 100's surface and glyph, a neighbour.
2. **Ta = MENU_MORE share unfolded:** that is close to Row 100's own measure (its fold's staged verbs). The whole row's standing doors is F-GAME-140's own subject: how busy the row is.
3. **A CSS transition for Ti:** the brief refuses a transition alone. The clock is an animate()-stepped presentation.

## Deviations, named
1. **The doors are counted at the open,** not live, so the measure is the row as it stood when the menu was opened. Folding "more" while the menu is up is read at the next open.
2. **The mark is inserted under the panel's `<h2>`** at runtime and removed at close. page3.html and menufold.js are unchanged.
3. **No MCP play pass:** the MCP play server isn't wired into this session. A stub-DOM smoke with the real menufold.js, Q4 and world.js code gave:
   - open folded → "Menu row: 4 of 11 doors standing", 0% → 17% at 0.9 s → 33% (4/12) held at 6.9 s;
   - closed → mark removed;
   - reopen with "more" unfolded → 11 of 11, 100%;
   - the mark sat directly after the heading.
4. **Baselines:** the hub is down, so I used those in builds/: demo306, 316, 320, 324, 326, 329, 330, 345, 363 and 368. None were missing; there was no baseline-absent failure set on this node. No platform permission prompt appeared.

## Tests
- Pristine 448a64f: 4716 passed, 0 failed.
- Ported tree: **4723 passed, 0 failed ×2** (+7 = PIN-R116-0..3, G, B, BG). The leg pins fail by name on demo368 and the guard passes.
- `node --check` is clean on game3.js, _built_module3.mjs, test3.mjs and both pins copies.
- `build3.py --lite` rc=0, with the lite.html LOADER record regenerated.
- NF_SHIP_EE:4517 appears ×1 per file. The producer did not stamp.
