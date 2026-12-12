# MR ENTRY: M-RELEASE, m releases the mouse (EE 3051). Producer: claude-halycon-vector

- **Feedback (Will, played EE 3046, verbatim):** "bringing up the realm list with m should release the mouse". Rule 12: the feedback is the authorization.
- **Standing approval (Will Bickford, verbatim):** "Go ahead: build and test nova-fox repo content on aletheia-core." The build ran in the on-node clone `~/nf-repo` on halycon-vector.
- **Seat model:** Opus 5.5 (`claude-opus-5-5`), so no Sonnet note.
- **Tree:** `builds/demo337`, a copy of `builds/demo326` (the newest tree on exo). demo326 is untouched.
- **Branch / base:** `ee3051-m-release`, based on origin/exo `2e05ec3e` ("stamp demo326 NF_SHIP_EE:3052 (CAND-LEGS-1 ship)"), the exo head at merge-ready.
- **Commit:** see the foot of this file.

## Earlier-queued MRs (merge-ready = exo head + earlier-queued deltas, in log order)

Five producer branches are pushed with MR entries but not landed on exo:

| Branch | Tree |
|---|---|
| `ee3044-scent-spaced` | demo329 |
| `ee3044-water` | demo327 |
| `ee3044-whistler-rework` | demo328 |
| `ee3049-guardian-dormancy` | demo330 |
| `ee3050-active-sleep` | demo331 |

- The dev-loop log on exo gives no composition order for them. The guardian-dormancy MR records the same gap.
- So, like them, this item is **based on the exo head only** and does not compose their deltas. The consumer composes in log order.
- **Overlap check (done):** none of the five changes any line that touches:
  - `toggleRealms`
  - the `pointerlockchange` handler or its Esc-menu condition
  - the realms binding or the `KeyM` cases

  I diffed each branch's game3.js against its own base tree.
- **Expected conflicts:**
  - the `test3.mjs` tail (appended pin blocks): resolve by intent and keep every block;
  - the `cdp_test3.mjs` tail before "no page console errors";
  - the generated `index.html` / `_built_module3.mjs` / `lite.html`: regenerate with `build3.py --lite`.

## Rule 15 flag: "CX5-2" does not name a capture behavior on exo

- **What the brief asks:** that closing the list "re-captures pointer lock per the shipped CX5-2 behavior".
- **What CX5-2 is on exo:** *The Threat Presents* (EXE+1 R2 Gameplay #2, demo277→278, `cadence/cadence-data.md`; game3.js "CX5-2 (EE 2404 …)", the startle window and the present beat). It has no pointer-lock behavior.
- **The shipped capture items:**
  - F-GAME-123 (auto-capture on motion);
  - **Gameplay #3 "mouse auto-capture cut leg"** (EE 2416, demo279→280, the round item right after CX5-2);
  - F-GAME-132 / F-GAME-133.
- **The shipped explicit return-to-play re-capture** is the Esc menu's back-to-the-world row: `$("menu-close")` → `closeMenu(); lockPointer();`.
- **My reading (one reading, named).** Closing the realm list re-captures through that same shipped primitive, `lockPointer()`, with no new capture flow, and only when the list's own open released a lock. F-GAME-123 / Gameplay #3 auto-capture stands unchanged beside it:
  - the realms panel was already in `autoCaptureUiOpen()`, so nothing auto-captures while the list is up;
  - after the close, motion-driven capture works as shipped.
- **If Will meant Gameplay #3's motion-only return** ("re-attempt capture with NO click" on renewed movement), the change is to delete the one `lockPointer()` line in the close branch. PIN-MREL-2's "closing re-captures" would then become "closing allows auto-capture to resume".

## The change (game3.js, three edits)

1. **`toggleRealms`, open edge** (the panel's transition only).
   - If the pointer is locked, the list hands it back: `realmsUnlock = true; document.exitPointerLock();`.
   - This mirrors the board (F-GAME-98, `toggleBoard`: "showing it hands the pointer back").
   - `realmsReleasedLock` remembers whether this open released a lock.
2. **`toggleRealms`, close edge** (transition only). If this list's open released a lock, the close calls `lockPointer()` (the shipped re-capture). A list opened while the mouse was already free never captures on close.
3. **`pointerlockchange` handler.**
   - It consumes `realmsUnlock` beside the shipped `autoCap.autoUnlock` / `intentCap.intentUnlock` flags (same one-shot idiom).
   - It adds `!realmsReleased` to the Esc-menu condition, so the list's own release is not answered with the menu.
   - **A genuine Esc is unaffected**: the flag is set only immediately before the list's own `exitPointerLock()`.

**No other key's behavior changes:**
- `BINDING_ACTIONS`, every `BIND.*` default, the keydown handler and the F-key bar are byte-identical (PIN-MREL-3 proves it by reverting the three edits and comparing with demo326's game3.js).
- `fkeys.js` is identical.

## Other routes that open the realm list (the brief's question)

The release lives in `toggleRealms`, so it applies on **every** route. DERIVED extension, one reading:

| Route | Release applies? |
|---|---|
| **m / the rebindable `realms` binding** (default KeyM) | This item. |
| **Tab** (the keydown switch's `case "KeyM": case "Tab"`) | Yes. It is the same list, worked with the same mouse; a keyboard open under the lock is the same situation as m. |
| **F-key bar slot `realms`** (`fireVerb`) | Yes. Same reasoning: it can be fired by its F-key under the lock. |
| **`#btn-realms` click** and the **Esc menu's "Map of realms" row** | In practice it is a no-op. Under the lock a click lands on the canvas, not on a HUD button, and the Esc menu is only up after an unlock. Opening these ways finds the pointer already free, so nothing is released and the close does not capture. |
| **Closing by a row click** (choosing a portal: `toggleRealms(false)` then `openRift`) | It counts as the list's close. If m's open released the lock, choosing a portal re-captures. The player is returning to the world. |

## Pins

**Unit section** (`mrel-pins.mjs`, run from `test3.mjs`; nothing is added to demo326):
- **PIN-MREL-1u:** the real `toggleRealms`, extracted and run against lock mocks. m opens the list and releases a held lock: `exitPointerLock` once, the suppression flag raised first, and a repeated open releases nothing.
- **PIN-MREL-2u:** close (m again, or a row's `toggleRealms(false)`) re-captures through `lockPointer()` exactly once, and only when the open released. A free-mouse open never captures.
- **PIN-MREL-2s:** the handler consumes the flag between the shipped flags and the Esc-menu answer.
- **PIN-MREL-3 (GUARD):** with the three edits reverted, game3.js is byte-identical to demo326, and fkeys.js is identical.
- **PIN-MREL-3b (GUARD):** the realms binding is still KeyM by default, and every route still reaches `toggleRealms`.
- **PIN-MREL-4:** the section is green in-tree (all five above pass).
- **PIN-MREL-B (fail-on-baseline):** pristine demo326 FAILS 1u, 2u and 2s by name and PASSES both GUARDs.

**Played path** (`cdp_test3.mjs`, before the final console-errors check):
- **PIN-MREL-1 (played):** with the lock held, a real CDP m press through the page's own keydown handler opens the list. `document.pointerLockElement` is null, `exitPointerLock` is asked once, and no Esc menu appears.
- **PIN-MREL-2 (played):** a second real m press closes the list. The canvas holds the lock again (`requestPointerLock` asked once, `autoCaptureState().locked` true), and no menu appears.
- **PIN-MREL-2 (played, guard):** the leg leaves the list closed and the harness fully restored.
- **PIN-MREL-2 (played, guard):** the override is retired only while it stands unlocked, so the list stays up and no Esc menu appears.
- **PIN-MREL-2 / PIN-MREL-1 / PIN-MREL-2 (played, real lock):** with no override at all:
  - the list's close takes a **real** pointer lock through `lockPointer()`;
  - a real m press makes the browser release it (`document.pointerLockElement` really null, no menu);
  - a second m press makes the browser grant it back to the canvas.
- **About headless locks:** the harness's EE 1951 note says headless Chromium never grants a lock. Playwright chromium-1248 headless **does** grant one to this key-activated request. A Chromium that grants none records the real legs as NOT RUN, never as passes.
- **The override legs:** the first two legs use the `aaHold` method (a `pointerLockElement` override + the `pointerlockchange` event) with counted exit/request calls. They stand on their own for any browser.
- **Harness lessons (two local runs failed, both the harness's own fault, fixed):**
  1. A guard expected the lock to be null after a close that rightly re-captured.
  2. Retiring the override while it said "locked" was an unlock that the game rightly answered with the Esc menu.

  Neither was a game defect.

## Test evidence

| Run | Result |
|---|---|
| Unit baseline: pristine demo326 (exo, as shipped; git-ignored package regenerated with `build3.py --lite`; committed files verified unchanged by `git status`) | **4001 passed, 0 failed** |
| demo337, run 1 | **4008 passed, 0 failed** |
| demo337, run 2 | **4008 passed, 0 failed** |
| Local e2e (`cdp_test3.mjs`, NF_CHROME = Playwright chromium-1248; **not** the Jenkins gate) | **334 passed, 0 failed, 0 not run**, including all six PIN-MREL played legs |

- The +7 unit checks are 1u, 2u, 2s, 3, 3b, 4 and B.
- **`node --check`** is clean on game3.js, test3.mjs, mrel-pins.mjs and cdp_test3.mjs.
- **`NF_SHIP_EE:3052`** appears once in game3.js, inherited and **not stamped**.

## Delta footprint (demo337 vs demo326)
- **`game3.js` +25 / −1:** the toggleRealms block, and the handler flag lines + condition. The one changed line is the Esc-menu condition.
- **`test3.mjs` +19 / −0:** the PIN-MREL runner.
- **`mrel-pins.mjs`:** new.
- **`cdp_test3.mjs` +75 / −0:** the played legs (override + real lock).
- **Regenerated by `build3.py --lite`:** `index.html`, `_built_module3.mjs`, and `lite.html` (its `LOADER` line only: package size and sha).
- **Unchanged:** `world.js`, `page3.html` and `fkeys.js`.
- **Not committed:** no `assets/3052/` path (GATE-RULES rule 6).

## Blocked by name (producer level)
- **Jenkins e2e:** consumer gate, not run.
- **Stress rung 4:** consumer gate, not run.
- **No staging, no stamp, no awsbox.**
- **Platform permission prompts:** none were encountered.

---
**Commit:** build commit `d19a52c` on `ee3051-m-release` (parent: exo `2e05ec3`). This footer is a follow-up commit.
