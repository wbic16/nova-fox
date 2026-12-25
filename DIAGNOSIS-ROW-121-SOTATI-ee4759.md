# DIAGNOSIS — Row 121 So+Ta+Ti (EE 4759 producer)

Seat: claude-quacked-hill (Opus). Base: origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517). Branch: `ee4759-row121-sotati`.

## Record check
- `cadence/CADENCE.md` has an F-GAME-125 line ("portals in 168 empty", EE 1942): the portal feature's harness staging, not these legs.
- There are no `*ROW-121*` docs at the repo root.
- `grep ROW121 game3.js` was empty before the port.

## Census of record and the live sites (this base)
Row 121 — Graphics #6, portal frames — the census identity is the **Workshop viewport-pane surface** (fc823fd: "portal frames at play frame rates", the graphics half of F-GAME-125), not the rift ring. NOT, missing So, Ta, Ti.
- **Si:** per-pane live views. `syncViewports` builds a frame group per `viewportList` entry into `viewportMeshes`, and `stepViewportPanes` refreshes them frame-locked. Untouched.
- **To:** `useViewport(vm)` → `m4bTouch(121, {})` (M4B_ASSIGN[121]: A4 on the ground), reached from the click and F.
- **Sm:** `viewportFrameColor(vp)` → `scentSurfaceTint(…, scentSurfaceClass("frame"))` = S-GLIMMER on the frame bars. Not this unit; untouched.
- **The look:** `useViewport` sets `state.viewportLook`; `endViewportLook` clears it.

## Per-leg evidence (site + player path)
| leg | mechanism (game3.js) | player path |
|---|---|---|
| **So** | `row121PaneUse(vm)` (ROW121-RUNTIME), on the line after the shipped `m4bTouch(121)` in `useViewport`. **The pane's own voice:** the frame's standing class S-GLIMMER names its stuff through GROK-1B's block table (CRYSTAL is the S-GLIMMER block) and Q2's (`materialForBlockName("CRYSTAL")` = M8 glimmer). The pane *holds* the far place in view, so it is the shipped held-hum envelope **A10**, force 0.3 (`ROW121_HOLD`), via `sfx.impactSound`, counted `sfx.stats.r121PaneLooks`. It is not the ground touch (To) and has no travel or tv seam (rows 87/94/119). It sounds on the player's click or F, so audio is unlocked. | In the Workshop, face a viewport frame and click or press F → a soft glimmer hum as the far view takes the screen. |
| **Ta** | `row121PaneFrame(standing, taken, seen)` (ROW121SOTATI block) → `shapeRecipe("block")` = ANGULAR / cube (a frame holds), verb **FILL**. **The quantity:** the panes standing in the Workshop's viewport row (`viewportMeshes.length`, one per `viewportList` entry), one twelfth each (full at twelve). The taken pane's place (`viewportMeshes.indexOf(vm) + 1`) rides the frame. Drawn as the pane121 mark at the top of the screen with the line "Pane k of n", fill in the frame's own S-GLIMMER accent (`scentUiAccent(scentSurfaceClass("frame"))`, ≤0.35: the row's standing Sm route, no new mapping). Dataset family/verb/primitive/twelfths/scentClass/stage. | While looking through a pane, the mark shows which pane of how many, and fills to the row's count. |
| **Ti** | **Clock:** `row121StepPane(now, dt)` rides `animate()` beside `row69StepForm`, adding the frame loop's own dt while `state.viewportLook` stands. The fill rises in `ROW121_STAGES` 12 stages of `ROW121_STAGE_MS` 150 ms of seen time (DERIVED: a named design value), **holds** while the look stands, and **leaves** (hidden) when the look ends. It is the mark's own life; the pane views are untouched, with no gate, delay or throttle (fc823fd's deleted 120 ms gate stays deleted). | The mark rises over 1.8 s after taking the pane, stands, and goes when you step back. |

Hook: `NOVA_FOX3.pane121()`.

## Rejected alternatives
1. **So on the ground material (the To material):** that is the touch re-voiced. The pane's own stuff is the frame's class.
2. **A Q3 UI voice:** the CANDLEGS1 guard pins Q3_UI at eleven keys. The impact kit is the shipped route (as Row 103's So).
3. **Drawing on the 3D frame bars:** during the look the pane's far view owns the screen, so the frame is off-screen. A mark the look owns is where the player looks.
4. **Ta = the rift ring's shape:** that is rows 87/94's, census-refused.

## Deviations, named
1. **The mark element is created at runtime** (fixed, `pointer-events: none`). page3.html is unchanged.
2. **The golden (held) pane counts as a standing pane** like the others. Its record surfaces (deathrecord) are Q6's and untouched.
3. **No MCP play pass:** the MCP play server isn't wired into this session. A stub-DOM smoke with the real Q4/Q2/world.js code gave:
   - pane 2 of 5 taken → `impactSound(M8, A10, 0.3)`, "Pane 2 of 5" at 0%;
   - 21% at 0.9 s → 42% (5/12) risen and held at 4.9 s;
   - look ended → hidden;
   - the border was `rgba(184,160,255,0.35)` (S-GLIMMER); `r121PaneLooks` 1.
4. **Baselines:** the hub is down, so I used those in builds/: demo306, 316, 320, 324, 326, 329, 330, 345, 363 and 368. None were missing; there was no baseline-absent failure set on this node. No platform permission prompt appeared.

## Tests
- Pristine 448a64f: 4716 passed, 0 failed.
- Ported tree: **4723 passed, 0 failed ×2** (+7 = PIN-R121-0..3, G, B, BG). The leg pins fail by name on demo368 and the guard passes. The standing M4b `-site-121` pin, the Q6 useViewport slices and the TV-touch guard (no tvTouch in useViewport) stay green.
- `node --check` is clean on game3.js, _built_module3.mjs, test3.mjs and both pins copies.
- `build3.py --lite` rc=0, with the lite.html LOADER record regenerated.
- NF_SHIP_EE:4517 appears ×1 per file. The producer did not stamp.
