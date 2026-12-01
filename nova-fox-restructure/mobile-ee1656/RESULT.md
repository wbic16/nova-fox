# F-GAME-119 — "mobile sucks" — full pass record (EE 1656–1663)

**Fixture:** F-GAME-119 in `~/workspace/nova-fox-restructure/ACCEPTANCE-FIXTURES.md`.
**Numbering note:** briefed as F-GAME-115; that number was already taken (telemetry, filed EE 1652) when this pass ran, so the mobile fixture took the next free number, **F-GAME-119**. Recorded in the fixture itself.
**Will's words (EE ~1664 as handed down):** "mobile sucks" — played on the EE 1654 build (demo153), fox.phext.io, Android Chrome.
**Primary evidence:** [will-screenshot-ee1654.png](evidence/will-screenshot-ee1654.png) (sha256 ef3ee631…f220) — "Nova Prime" title over the HP hearts, "HP 20/20" half-hidden, EE 1654 chip colliding with the title, the desktop WASD/mouse hint wall rendered across the touch screen, board + Menu text cut at both edges, touch verbs crowded at the right margin, numbered pads clipped at the bottom.

## 1. Diagnosis (EE 1656–1658) — [DIAGNOSIS.md](DIAGNOSIS.md)

demo153 booted in headless Chromium at 390×844 and 360×800 (touch emulation, Android UA, extras ON to match Will's state). The before-shots reproduce his screenshot defect-for-defect. Mechanisms, all in `page3.html` (built verbatim into index.html):

- **D1 — top-strip collision.** Three independent `position: fixed` clusters share the top: `#topleft` measures w=294 (right edge 308); screen-centered `#topcenter` is only capped at `max-width:44vw` in the ≤680px block, so it wraps in place (x=109–281 at 390) over the hearts; `#ee-line` lands on hearts 7–10; `#objective` strikes through `#realmname`.
- **D2 — desktop key wall on touch.** `#help` is static HTML whose only gate is the extras toggle. No pointer/touch condition touches it; measured 362×203 at 390, fragmented under `#guide`/`#bottomright`.
- **D3 — Menu.** `#menu` + settings at `width:56vw`, untouched by the phone block; `.menuitem .st` squeezed into ~70px → rows up to 97px, labels wrapping 3–4 lines.
- **D4 — Board.** `#board` 72vw fits as a box but carries **49px internal horizontal overflow** (fixed-width inputs: `#eco-key` 230px, `#hand-name` 130px + `#hand-amt` 70px, chooser buttons cut at the edge).
- **D5 — touch grid + bottom pile-up.** `#touchbtns` 182×308px (47–51% of screen width), z-6 over the HUD, covering `#topright` and `#guide`; three bottom clusters stack on independent offsets.
- **D6 — touch works, touch exit fails.** Stick/verbs/jump all function, but the Menu's "back to the world (Esc)" row sits **below the fold** (y=853 at 390×844) — a touch player cannot leave the menu.

## 2. Build (EE 1659–1662) — producer branch, merge-ready

- **Branch:** `ee1656-mobile-presentation` @ `199063fed86f7370bd44726ebdfa336f0651a2e5` (pushed, ls-remote verified, never forced). **Tree:** `builds/demo155`, rebased onto demo154 (the EE 1659 consumer land) before push.
- **Delta (file-by-file):** `page3.html` — 63 diff lines, all inside the ≤680px block plus one coarse-pointer gate beside the existing touchui rule: top cluster restacked (compact 48px portrait row, one-line hearts; `#topcenter` on its own full-width strip at top:84px, `#realm-big` one line at 20px beside the EE chip; `#topright` below the strip, 20vh cap + internal scroll) · `#help { display:none !important }` under `(pointer: coarse)` and `body.touch`, regardless of extras · Menu + settings panels at 94vw/88dvh (the stylesheet's own `#realms`/`#gdial` idiom), `.st` wraps under labels, rows min-height 44px, Menu exit row `position: sticky; bottom: 0` · `#board` 94vw/86dvh, `.btnrow`s wrap, inputs fluid · `#guide` capped 12vh + scroll, `#bottomright` a single scrolling row, `#touchbtns` shrunk to a 4-wide grid of 44px buttons, `#stick` 96px. `test3.mjs` — 47 diff lines, 12 new pins. `index.html`/`lite.html` — build3.py products. **`game3.js` byte-identical to demo154 (diff 0)** — D6 was purely the row's position; no JS change.
- **Unit:** demo154 baseline **2363/0** → demo155 **2375/0** (delta exactly the 12 new pins; every pre-existing desktop layout assertion passes unchanged; base desktop rules — 56vw menu, 72vw board — stand).
- **MR:** recorded in DEV-LOOP-LOG.md (EE 1659–1662 entry). Nothing staged, stamped, or sent to awsbox — the consumer's window takes it.

## 3. Verification — producer, then independent (EE 1662–1663)

Producer played pass (touch emulation, extras ON, both viewports): every measured HUD overlap 0 px²; board overflow 0px; menu rows 44–61px; exit row on-screen; touch sequence — stick drag moved the fox 10.8/11.1 units, jump tap rose, menu opened **and closed by tapping its own back row** (D6 closed).

**Independent verification (non-producer, fresh driver `verify-119.mjs`, own run of the suite): unit 2375/0 reproduced exactly; game3.js `cmp`-identical (sha256 24ddacf6… both trees); all four fixture legs HELD with the verifier's own measurements** — 17/17 bounding-box intersection areas = 0 px² at both viewports; `#help` computed `display:none` with extras ON at both; board scrollWidth == clientWidth (365/336), max row overflow 0; menu rows [44, 61, 61, 61, 44, 61, 44, 44, 44, 46, 44, 44]px; exit-row bottom 768 ≤ 844 (390) and 737 ≤ 800 (360), tapped closed at both; stick displacement 11.1/12.1 units; jump rose in every run. Discrepancies vs producer claims: none material (run-timing variation only). Verifier transparency note: its first run was vacuous (extras click missed in the phone bottom row; discarded, re-run via the button's own handler with `extrasState() === true` confirmed) — the deciding run's geometry matches the producer's box-for-box.

### Side-by-side (390×844; the 360×800 set sits beside these in evidence/)

| Surface | Before (demo153) | After (demo155, producer) | After (independent) |
|---|---|---|---|
| HUD | [before-hud-390.png](evidence/before-hud-390.png) | [after-hud-390.png](evidence/after-hud-390.png) | [verify-hud-390.png](evidence/verify-hud-390.png) |
| Menu | [before-menu-390.png](evidence/before-menu-390.png) | [after-menu-390.png](evidence/after-menu-390.png) | [verify-menu-390.png](evidence/verify-menu-390.png) |
| Board | [before-board-390.png](evidence/before-board-390.png) | [after-board-390.png](evidence/after-board-390.png) | [verify-board-390.png](evidence/verify-board-390.png) |

Geometry dumps: `geom-*.json` (before), `after-report-{390,360}.json` (producer), `verify-report-{390,360}.json` (independent) — all in [evidence/](evidence/).

## 4. Honest notes

- The branch's commit message reads "EE1656-1666"; the end overshoots (work landed EE 1659–1662). Correcting it would need a force push (banned); the DEV-LOOP-LOG entry carries the accurate EEs.
- Named remainder (from the diagnosis sketch, accepted in the build): `#topright`'s quest text scrolls inside its 20vh cap — lower lines are a scroll away, not overlapped.
- Coordinator's own read of verify-hud-390.png: the four fixture legs hold as measured; residual visual crowding remains between the guide/objective text lines and the in-world status-board sign at Arrival — scene-layer text over the 3D world, outside F-GAME-119's four legs (HUD clusters, panels, touch), named here rather than smoothed over.

## 5. State

F-GAME-119 stands **BUILT + independently verified in the medium**, merge-ready for the consumer window. It closes only on Will's played verdict on an installed carrying build.
