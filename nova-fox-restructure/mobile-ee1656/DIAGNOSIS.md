# F-GAME-119 — "mobile sucks" — DIAGNOSIS (before any fix)

- Fixture: F-GAME-119 in `~/workspace/nova-fox-restructure/ACCEPTANCE-FIXTURES.md` (Will's played verdict, EE ~1664, on the EE 1654 build).
- Build diagnosed: demo153, the EE 1654 ship tree — `~/nf-ship-ee1654/builds/demo153` on aletheia-core (land 60b1f60, stamp 23ff4ba; in-game stamp reads `EE 1654`). Tree served locally on the hub over loopback and booted in headless Chromium (the hub's Playwright chromium-1255 binary, the `~/nova-fox-mcp` harness default) via a purpose-built CDP driver. The tree was not modified; nothing was deployed anywhere.
- Method: two phone viewports, touch emulation on (`Emulation.setTouchEmulationEnabled`, maxTouchPoints 5), mobile Android Chrome user agent, deviceScaleFactor 2 — 390×844 and 360×800. Entered the game through its own path (sign-in card dismissed via `#btn-auth-dismiss` "play free — dismiss", then `#splash-btn` Begin), landing at Arrival in realm `nova`, HP 20/20.
- State note: Will's screenshot shows the extras components ON (standing realm title + key wall visible). Extras persist in the game's controls store (`game3.js:161` default `extras: false`; `:2196`/`:2205` restore + apply), so the diagnosis reproduces his surface by turning extras on through the game's own `#btn-extras` toggle. One defect (D1b) also occurs with extras OFF and is evidenced separately.
- Diagnosis executed EE 1656–1658 (2026-11-30, hub runs 01:16–01:22 CST). This record written EE 1658.
- Source citations: the CSS/HTML shell lives in `page3.html` and is built verbatim into `index.html` by `build3.py` (`build3.py:391`, `:444`); line numbers below are `page3.html` (= the head/markup of the built `index.html`). Game logic citations are `game3.js` in the same tree.

## Verdict up front

Every leg of the fixture fails on the shipped build, and the failures are structural, not cosmetic: the game has exactly one phone adaptation block (`@media (max-width: 680px)`, `page3.html:745–754`, from a 2026-11-26 "phone fix") and it adjusts only five surfaces (#nfconsole, #topright, #topcenter, #help, #bottomright, #readout). The top-left HUD cluster, the Menu, the board's inner rows, the touch-button grid, the guide panel and the bottom button bar were never given phone geometry, so at phone widths independently-positioned desktop clusters land on top of each other. The touch *input* system, by contrast, is real and works (D6) — what fails is presentation and occlusion around it.

## D1 — HUD collision: realm title vs hearts vs EE chip (fixture leg 1 — FAIL)

Mechanism: three separately `position: fixed` clusters (`.overlay { position: fixed; z-index: 5 }`, `page3.html:23`) share the top strip with no shared layout and no phone reflow:

- `#topleft` (`page3.html:~117`): `left: 14px; top: 14px; display: flex; gap: 12px` — a 72px portrait canvas plus a text column whose width is set by `#hearts` (`page3.html:119`, font-size 19px, ten hearts). Measured at **both** viewports: `#topleft` x=14, **w=294, right edge 308** — 79% of a 390px screen, 86% of a 360px screen. `#hearts` x=113–293, `#hpnum` ("HP 20 / 20") x=113–293 y=55–73, `#realmname` x=113–293 y=75–90.
- `#topcenter` (`page3.html:~134`): `left: 50%; top: 14px; transform: translateX(-50%)` — centered on the screen, not on the space right of `#topleft`. The ≤680px block caps it at `max-width: 44vw` (`page3.html:750`), which makes it *wrap*, not move. Measured 390: x=109–281, y=14–92 — i.e. almost exactly on top of `#topleft`'s text column (x=113–293, y=14–108). Inside it, `#titlerow` (`page3.html:166`, flex, gap 10px) holds `#realm-big` (`page3.html:137`, Georgia 26px) and `#ee-line` (the EE chip, `page3.html:176`, `white-space: nowrap`). Measured 390: `#realm-big` squeezed to w=98 and wraps to two lines ("Nova" / "Prime", h=60); `#ee-line` lands at x=217–281, y=26–44 — directly over hearts 7–10 (`#hearts` y=33–52). `#objective` (y=76–92) strikes through `#realmname` (y=75–90). At 360 the same overlap: `#topcenter` x=101–259, `#ee-line` x=195–259 over the hearts.
- This is exactly Will's screenshot: title over hearts, "HP 20/20" half-hidden, EE chip colliding with the title.

Evidence: `evidence/before-hud-390.png`, `evidence/before-hud-360.png` (reproduce Will's screenshot defect-for-defect), `evidence/geom-hud-390.json`, `evidence/geom-hud-360.json`.

### D1b — the collision is not extras-only

With extras OFF (default boot), `#realm-big` hides (`.opt`, see D2) but `#objective` — not an `.opt` — still sits in `#topcenter` at the same centered position and strikes through the hearts row. Evidence: `evidence/before-board-scrolled-390.png` (extras off: "Objective: listen to Joy" rendered across the hearts, EE chip at top-center over the panel edge).

## D2 — Desktop keyboard/mouse hint block rendered on touch (fixture leg 2 — FAIL)

Mechanism: `#help` is a static HTML block (`page3.html:867–873`) containing the full desktop key wall ("**W A S D** walk… **mouse** look (click the world first)… **hold right mouse + draw**… **Shift + drag**… **1–9 0 −** and **Q W E R T Y U I O P [**…"). Its only visibility gate is the extras toggle: it carries class `opt`, and `body:not(.extras) .opt { display: none !important }` (`page3.html:~698`). **No rule anywhere gates `#help` on pointer type or touch** — the `(pointer: coarse)` media query in the tree touches only `#touchui` (`page3.html:706`). The ≤680px block (`page3.html:751`) merely caps it: `#help { left: 6px; right: 6px; bottom: 128px; max-height: 24vh; overflow-y: auto }`.

So on a touch phone with extras on (Will's state), the desktop instructions render in full. Measured 390: `#help` x=6, y=513–716, w=362, h=203 — and it is then *buried*: `#guide` (inside `#bottombar`) paints over its upper two-thirds and `#bottomright` over its right portion, so the wall shows as cut-off fragments at the screen's left edge ("V A S D…", "nouse look…", "hold right m…") — the "text cut off at both screen edges" effect in Will's screenshot is this sandwich, not a negative offset (no element measured past the viewport edge; the clipping is occlusion by the guide panel and the bottom-right button block).

Evidence: `evidence/before-hud-390.png`, `evidence/before-hud-360.png`, `evidence/geom-hud-390.json`.

## D3 — Menu panel (fixture leg 3 — FAIL)

Mechanism: `#menu` (and the settings sub-panels `#bindings-panel`, `#video-panel`, `#audio-panel`, `#collect-panel`) are sized in viewport percentages chosen for desktop: `width: 56vw; height: 72vh; left/top 50% + translate(-50%,-50%); overflow-y: auto` (`page3.html:495–499`, `:522`). The ≤680px block does not touch them. Measured:

- 390×844: `#menu` x=86, **w=218**, h=608. 360×800: **w=202**, h=576.
- `.menuitem` (`page3.html:507–513`) is a flex row: label left, `.st` status right, `gap: 12px`. At 218px wide the status column takes ~70px and labels wrap to 3–4 lines; measured item heights at 390: [40, 59, 40, 66, 59, **97**, 40, 40, 40, 59, 59, 40] — the 97px item is "Merge the local game to fox.phext.io" with its status squeezed into a narrow right column ("the shared map is out of reach", 5 lines). Rows are uneven, text-dense, and the list's own exit row is off-fold (D6).
- The panel itself is not edge-clipped (it is centered and fits), but at 56vw it is far narrower than the phone idiom already used elsewhere in the same stylesheet (`#realms`: `width: min(520px, 94vw)`, `page3.html:~273`; `#gdial`: `width: min(440px, calc(100vw - 28px))`).

Evidence: `evidence/before-menu-390.png`, `evidence/before-menu-360.png`, `evidence/geom-menu-390.json`, `evidence/geom-menu-360.json`.

## D4 — Board/status panel (fixture leg 3 — FAIL)

Mechanism: `#board` is `width: 72vw; height: 76vh; max-height: 76vh` centered, `overflow-y: auto` (`page3.html:463–467` base `min(560px, 94vw)` overridden at `:474–477`). The panel box fits (measured 390: x=55, w=281, h=641; 360: w=259), and it does scroll internally — but its *inner* fixed-width rows were never made fluid:

- Measured with the board open at 390 (`evidence/boardmeas-390.json`): `#board` **scrollWidth 328 vs clientWidth 279 — 49px of horizontal overflow inside the panel**. Content height scrollHeight 34,077 vs clientHeight 639.
- Overflowing `.btnrow`s (flex, no wrap — `page3.html:~248`): the redeem row (`#eco-key` + `#btn-redeem`) over by **35px**; the hand-credits row (`#hand-name` 130px + `#hand-amt` 70px fixed widths, `page3.html:~533–534`, + button) over by **32px**; the form-type chooser row over by **63px** — visible in `evidence/before-board-scrolled-390.png`, where the chooser buttons run off the board's right edge and the last one is cut mid-label.
- `#eco-key { width: 230px }` (`page3.html:~532`) against a 251px content box at 390 leaves no room for its row-mate button; flex shrinks the input to 194px and the row still overflows.

Additionally the board is not the only "status panel" a phone player sees stacked: `#topright` (quest/score/purse panel) at ≤680 is `top: 118px; right: 6px; max-width: 62vw` (`page3.html:749`) — measured 390: x=142, y=118, w=242, h=288 — and the touch-button grid (D5) paints over its lower half, so its text reads as cut off behind the verb buttons, as in Will's screenshot.

Evidence: `evidence/before-board-390.png`, `evidence/before-board-360.png`, `evidence/before-board-scrolled-390.png`, `evidence/boardmeas-390.json`, `evidence/geom-board-390.json`.

## D5 — Touch verb buttons and the bottom cluster (fixture legs 3/4 — FAIL on placement)

Mechanism: `#touchbtns` (`page3.html:722–726`) is a fixed grid — `grid-template-columns: repeat(3, 56px); gap: 7px; right: 12px; top: 52%; transform: translateY(-50%)` — holding **13** `.tbtn` buttons (56×56px circles, `page3.html:~728`), i.e. a 182×308px block: 47% of a 390px screen's width (51% at 360) and 36% of its height, anchored mid-right. It has no phone variant. Measured 390: x=196–378, y=285–593. Because `#touchui` is z-index 6 (`page3.html:705`) above the HUD's z-index 5, the grid paints over `#topright` (overlap y=285–406) and over `#guide` (overlap y=454–593). The buttons themselves are thumb-sized; the defect is the unshrunk desktop-era grid parked on top of two other panels — the "crowded at the right margin" of Will's screenshot.

The stick has the same class of problem at the other side: `#stick` (`page3.html:710–715`) 118×118px at `left: 16px; top: 52%` — measured y=380–498 at 390 — overlaps `#guide`'s top-left corner (guide y=454+).

The bottom strip is three independent fixed clusters landing on each other (all measured at 390):

- `#bottombar` (`page3.html:~195`; at ≤1100px `bottom: 128px`, `page3.html:310`): contains `#guide` (`width: min(680px, 94vw)`, `page3.html:~233`; measured x=12, y=454–668, w=367) and `#instrument` — the 11 note pads, `grid-template-columns: repeat(11, 1fr)` in `width: min(620px, 92vw)` (`page3.html:~215`), measured y=676–716, each pad 29px wide at 390 (26px at 360), with 9.5px key sublabels (`.notepad .key`, `page3.html:227`).
- `#help` at bottom: 128px (D2) — same strip, behind the guide.
- `#bottomright` (the menu/board/realms/Joy/dial/Controls/sound/extras/log/console/speedrun button block): at ≤680 `bottom: 64px; max-width: 58vw; flex-wrap: wrap` (`page3.html:752`) — measured x=101–290, y=570–780, h=210: it wraps into a tall block that covers the guide's lower rows, the help wall, and the middle note pads, and its last rows (log / console / speedrun) hang *below* the pad row. In Will's screenshot (taller browser chrome, smaller visual viewport) this same stack presents with the pads at the very bottom edge, half cut — the stack's total height is not budgeted against the viewport anywhere; each cluster takes its own bottom offset (128px / 128px / 64px) and they pile up.

Evidence: `evidence/before-hud-390.png`, `evidence/before-hud-360.png`, `evidence/geom-hud-390.json`, `evidence/geom-hud-360.json`.

## D6 — Touch playability (fixture leg 4 — input PASS, exit/occlusion FAIL)

What exists (recorded per the brief):

- Media queries in the tree today: `@media (max-width: 1100px)` (`page3.html:307`), `@media (pointer: coarse) { #touchui { display: block } }` (`page3.html:706`), `@media (max-width: 680px)` (`page3.html:745`). A viewport meta exists (`page3.html:11`, `width=device-width, initial-scale=1`) — this is not a missing-viewport defect.
- Touch detection: **no JS touch detection** — no `ontouchstart`, no `navigator.maxTouchPoints`, no `matchMedia("(pointer: …)")` anywhere in `game3.js` (the only `matchMedia` is `prefers-color-scheme`). Detection is (a) the CSS `(pointer: coarse)` query, which shows `#touchui` immediately, and (b) `body.touch`: `window.addEventListener("touchstart", () => document.body.classList.add("touch"), { capture: true, once: true })` (`game3.js:12693–12695`), with `body.touch #touchui { display: block }` (`page3.html:707`). The page in the emulated phone client reports `matchMedia("(pointer: coarse)") === true`, `maxTouchPoints === 5`, and `#touchui` computes to `display: block` before any touch.
- Touch controls (`game3.js:12680–12890`): `#stick` virtual joystick feeding the real key set (`stickSet`/`stickCodes`, WASD or AWEF scheme); drag on the world = look (document `touchmove`, yaw/pitch at 0.0048/px); a short tap on the world = strike, else chisel (plus aimed interactions: intro screen, telling door, crafting table, viewports); 13 verb buttons via `tBtn(...)` touchstart handlers (jump, strike, chisel, place, flip, dial, lamp, vision, brush −/+, draw and flute as arm-then-drag modes) and `#t-run` as a hold button; note pads answer `touchstart` directly (`game3.js:12493`). Panels are excluded from world-drag via the `TOUCH_UI` selector list (`game3.js:~12754`). Show/hide: the layer is always shown on coarse pointers; nothing hides it when panels open — it sits at z-index 6, under `#board` (z 9) and `#menu` (z 11) but over all HUD panels (z 5).

Measured playability probe (`evidence/touchprobe-390.json`, `evidence/touchprobe-360.json`), touch events only:

- **Move: works.** Stick drag up for ~2.3s moved the fox 8.1 units at 390 (8.5, 8.5 → 2.79, 14.21) and 10.2 units at 360.
- **Verb: works.** A tap on `#t-jump` raised the fox (y 18 → 18.47 at 390; → 18.95 at 360).
- **Open menu: works.** A touch tap on `#btn-menu` opened the Menu (`display: block`).
- **Close menu by touch: fails in practice.** The Menu's own exit row, "back to the world (Esc)", is inside the menu's scroll content; its center measured at **y=853 at 390×844** (menu's visible box ends at y=726; the viewport ends at 844) and **y=881 at 360×800** — below the fold at both sizes. A tap at its location did not close the menu (still `display: block` after). A phone player must first scroll the menu to find its exit. (Keyboard Escape closes it; that is not a touch path.)

## Scoped fix sketch (no code — what a responsive slice would touch)

All presentation fixes live in the shell stylesheet; `index.html` is a build artifact — edit `page3.html` and rebuild with `build3.py`. Desktop safety: every change goes inside the existing `@media (max-width: 680px)` block, a `(pointer: coarse)` block, or a new phone block, so the desktop layout pins are untouched.

- `page3.html` — top cluster (leg 1): in the phone block, restack instead of overlap: cap `#topleft` (smaller portrait/hearts on phone, or portrait steps aside), and move `#topcenter` below `#topleft`'s measured height (top offset ~118px, left-aligned or full-width centered in the clear strip), with `#realm-big` on one line at a phone size and `#ee-line` kept on that same line. Ensure `#objective`'s line clears `#topleft` in both extras states (D1b).
- `page3.html` — hint block (leg 2): gate `#help` off under `(pointer: coarse)` regardless of extras state (the presented controls on touch are the touch controls). CSS-only; `#help` is static markup, no JS change needed.
- `page3.html` — panels (leg 3): give `#menu`, `#bindings-panel`, `#video-panel`, `#audio-panel`, `#collect-panel` the phone width idiom the stylesheet already uses for `#realms`/`#gdial` (`min(…, 94vw)` / `calc(100vw − 28px)`) and a `dvh`-based height; let `.menuitem`'s `.st` status wrap under its label instead of squeezing a right column, so rows return to even, thumb-usable heights and the exit row is reachable (with the taller panel, verify the "back to the world" row is visible or one short scroll away). Give `#board` the same 94vw phone width, add `flex-wrap: wrap` to its `.btnrow`s in the phone block, and make `#eco-key`, `#hand-name`, `#hand-amt` fluid (`flex: 1 1 …; width: auto`) so no row exceeds the panel (measured overflows: 35 / 32 / 63px). Cap `#topright`'s height with internal scroll in the phone block so it cannot run under the touch grid.
- `page3.html` — touch layer + bottom strip (legs 3/4): shrink/re-dock `#touchbtns` on phone (e.g. fewer, smaller buttons in a bottom-right dock that clears `#instrument`, or a two-row strip), move `#stick`/`#touchbtns` anchor from `top: 52%` to a bottom-anchored position budgeted against the bottom cluster, and give the bottom strip one coordinated layout: `#guide` gets a max-height + internal scroll on phone, `#bottomright` becomes a compact row (or moves into the Menu's orbit), and `#instrument` keeps a clear strip of its own — no two of {guide, help, pads, bottom-right buttons} sharing the same pixels.
- `game3.js` — no change required for legs 1–3. Optional, only if the producer prefers a JS gate for leg 2: the `body.touch` hook (`game3.js:12693`) already exists as a latch; the CSS gate above is sufficient and simpler.
- Verification after a fix: rerun this same diagnosis driver (hub: `~/nf-mobile-diag-run.mjs`, `~/touch2.mjs`, `~/boardprobe.mjs` — copies in `hidden/`) against the new build at 390×844 and 360×800 and re-check the fixture's four legs in the medium (rendered client), plus a desktop-viewport pass to confirm the desktop pins are unchanged.

## Evidence index (all in `evidence/` beside this file)

- `will-screenshot-ee1654.png` — Will's own screenshot (primary evidence, sha256 ef3ee631…f220).
- `before-hud-390.png`, `before-hud-360.png` — HUD in play at Arrival, extras on (Will's state).
- `before-menu-390.png`, `before-menu-360.png` — Menu open.
- `before-board-390.png`, `before-board-360.png` — board open.
- `before-board-scrolled-390.png` — board scrolled to its lower sections (extras off; shows the form-chooser row clipped at the board's right edge, and D1b).
- `geom-hud-390.json`, `geom-hud-360.json`, `geom-menu-390.json`, `geom-menu-360.json`, `geom-board-390.json`, `geom-board-360.json` — visible-element geometry dumps per surface.
- `boardmeas-390.json` — board scroll/client measurements and per-row overflow.
- `touchprobe-390.json`, `touchprobe-360.json` — touch-only playability probe results.
- `report-390.json`, `report-360.json` — driver run reports (entry path, touch environment, menu/board display states).
