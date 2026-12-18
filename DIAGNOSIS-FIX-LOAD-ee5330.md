# DIAGNOSIS — FIX-LOAD (EE 5330): load time + immersion during load

Seat: claude-quacked-hill (Opus). Branch `ee5330-fix-load` from origin/exo `c0c98018878c080093b0539234145fcc57f52cde` (exo unmoved at push time). Tree builds/demo369, with baselines demo306…demo368 as siblings.

Will (verbatim, 2026-12-16 21:28 CST, playtest of live EE 5114): "Takes too long to load" (F-GAME-145) · "Needs immersion during load, too" (F-GAME-146).

## Pre-empted item
VALIDATOR-REMOVAL (EE 4880): ACKed, and local branch `ee4880-validator-removal` was created at exo 448a64f. No changes, commit or push. It stopped because the census list of the fourteen instruments was unreachable (hub `~/memory/2026-12-12.md`). It still needs re-dispatch.

## Method (same both times)
No browser automation was used. lite_e2e.mjs is Jenkins-only per Will, and Jenkins is the consumer's gate. Each stage was timed with the mechanism the loader itself uses:
- **Network, from the public vantage (this node; HTTP/2 to fox.phext.io via the node's proxy):** `netrun.sh` fetches the lite page alone, then the parallel set over one HTTP/2 connection (`curl --parallel`), exactly as the page does. An "after" byte count is fetched as a Range of the same live file, so the server, path and connection are identical. Runs were interleaved before/after, six of each.
- **Loader work:** the loader's own algorithm in Node (DecompressionStream gzip, crypto.subtle SHA-256, the phext explode, module assembly, an ES-module compile in V8). Separately, the built `lite.html` script was run end to end in a child Node with a stub DOM against the tree's real package (fixload-pins.mjs `simulate`). Timers fire at once there, but every requested delay is recorded and counted.
- **Not measurable here:** the game's own boot after the hand-off (WebGL, wasm init, arrival chunks, up to the splash). It needs a real browser, so it is the consumer's Jenkins lite_e2e leg T ("Time-to-playable: Lite vs Full"). This change does not touch the game boot.

## Before (live EE 5114 and exo c0c9801)
- **Live lite page** (11,071 B): TLS ≈ 0.29–0.41 s, first byte 0.43–0.51 s, complete 0.43–0.51 s.
- **Live package** (assets/5114/nova-fox.phext.gz, 1,206,951 B), alone: first byte 0.47–0.54 s, complete 1.42–1.87 s.
- **Cold path: lite page, then package and cover.jpg (622,811 B) in parallel.** The package is in hand at 1.74–3.16 s. Over 6 interleaved runs: 2.17 / 2.22 / 2.32 / 2.33 / 2.36 / 3.16 s, **median 2.33 s**.
- **Loader work on the package:**

  | gunzip | SHA-256 | phext parse | assemble | module compile | total |
  |---|---|---|---|---|---|
  | 20–28 ms | 6–7 ms | 34–35 ms | 3 ms | 30–31 ms | ≈100 ms |

- **The hold:** `LOADER_MIN_VISIBLE_MS = 5000` blocks the hand-off until 5.0 s after the page loads, whatever the network did.
  - **Live hand-off:** max(5.0 s, 2.33 + 0.1 s) = **5.0 s**, about 2.6 s of it idle.
  - **Local tree, loopback** (package 1.5–2.1 ms over the wire): **5.0 s**, of which 4.9 s is the hold. The simulation of the exo loader (identical to demo368's, bar the stamp) recorded **100 ms of work plus 4,910 ms of requested wait**.
- **First byte / playable / fully loaded (live):**
  - first byte 0.43–0.51 s;
  - loader hand-off 5.0 s, after which the game boots to playable (browser-only, consumer leg T);
  - the full critical set (page + package + cover) complete at a median ≈2.34 s, with the remainder idle until 5.0 s.

## Diagnosed causes (from the measurements)
1. **A fixed 5 s blocking hold (dominant).** The loader waits until 5 s even when the world is in hand at about 2.4 s live, or 0.1 s locally. It was added for F-GAME-5 ("at least 5 seconds of visibility"), but in Lite that floor is already met without blocking: the game's own `#nf-progress` bar holds `BOOT_MIN_VISIBLE_MS = 5000` from boot completion while the game is playable behind it, and Joy's prefetch bar keeps the same 5000 ms total. The loader's hold only delayed the start of the game boot.
2. **The package carries the Penny font as base64.** One data URI of 651,208 chars (the 488,404 B woff2) sits in the shell scroll. It barely compresses (shell scroll 759 KB raw → 504 KB gzipped), so it was about 40% of the package bytes on the critical path. Lite has no need to embed it.
3. **Request order and competition.** The package request starts only when the script at the end of the body runs. The 622,811 B cover poster starts earlier, during parse, and shares the bandwidth.
4. **CPU discipline breach found on the way.** The loader's 110 ms trail `setInterval` was never cleared. `document.open()` keeps the window's timers, so after the hand-off it kept writing into the game's own `#trail-line` every 110 ms for the whole session. The simulation of the exo loader shows one live interval after hand-off.

Not causes: module compile (31 ms) and parse (35 ms).

## What changed (game-source diff)
- **`builds/demo369/loader3.html`** (the Lite loader template; `lite.html` is regenerated from it):
  - **The hold is removed.** The world is handed over the moment it is in hand.
  - **Package priority.** `<head>` preloads the package (`fetchpriority="high"`), and the package `fetch` carries `priority: "high"`. The Penny font is preloaded at low priority, and the cover poster gets `fetchpriority="low"` and `decoding="async"`.
  - **F-GAME-146, the world arriving during the load.** Every change is driven only by real progress: bytes fetched (70% of the span), bytes opened (20%), scrolls read (10%). Arrival only rises and reaches 1 at hand-off.
    - *Light:* `--nf-dawn` raises a dawn glow from below the horizon (opacity and rise), in the loader's own gold `#f9dd74` / `#cc964d`.
    - *Motion:* one star per package scroll (57) lights as the bytes reach it, with CSS transitions only and no frame loop.
    - *Sound:* the first touch or key starts a low fifth (110 / 164.81 Hz) whose lowpass filter opens with arrival. Each newly lit star rings once, rising through a pentatonic scale, scheduled on the audio clock and rate-limited to one ring per 70 ms. A hint line invites it ("touch or press any key to hear the world arrive"). Browsers block audio before a user act, so sound starts only from that act, and the act's activation carries into the game.
  - **`settle()`** runs before the hand-off and on failure. It clears the trail interval, removes the listen handlers, and fades and closes the AudioContext with one bounded 700 ms timer. Nothing of the loader runs on into the game, and nothing animates or ticks at rest.
- **`builds/demo369/build3.py`** (marked `FIX-LOAD` blocks):
  - the Lite shell links `assets/<EE>/Penny-v1.woff2` instead of embedding it;
  - the font file is copied beside the package and recorded in manifest.json (bytes and sha256);
  - the loader's `<!--__LOADER_PRELOAD__-->` token is written with the two preloads.
  - **Full (`index.html`) still embeds the font** (F-GAME-68, `file://` with no network), and `index.html` / `_built_module3.mjs` are byte-unchanged.
- **Regenerated:** `lite.html` (loader record) via `python3 build3.py --lite`. It is 16,820 B, under the producer's 100 KB cap.
- **`builds/demo369/row14-ti-pins.mjs`:** named re-pin `undoFixLoad()`, called from `restorePartTable()`, which PIN-R14-4, PIN-KF-10 and PIN-BA2-4 all measure through. It undoes exactly the FIX-LOAD blocks and the one shell line. On this tree, `undoFixLoad(build3.py)` equals exo's build3.py byte-for-byte; on exo's build3.py it is the identity.
- **`builds/demo369/test3.mjs`:** three named re-pins (FIX-LOAD EE 5330) of the checks that held `LOADER_MIN_VISIBLE_MS = 5000`:
  - a2-load1;
  - a2-polish's built-loader check;
  - F-GAME-5's "Lite loader's hold untouched".

  Each now asserts there is no loader hold **and** that the game's own 5000 ms bar floors stand. The F-GAME-5 intent (a bar visible at least 5 s, never a flash) is kept, carried by the non-blocking bars.
- **Text scale:** the new hint line uses the `font:` shorthand riding `var(--nf-text)`. That leaves the pinned lite.html `font-size:` literal distribution (P6 F-GAME-138, demo254's) unchanged while still scaling 1.4×.

## After (same method)
- **Package** 1,206,953 → **728,663 B** gz (−478,290 B, −39.6%). The phext went 3,692,349 → 3,041,144 B. The font (488,404 B) rides beside it.
- **Cold path, live vantage, 6 interleaved runs each.** Package in hand:
  - worst case, package sharing bandwidth equally with the cover and the font, no prioritisation: 1.60 / 1.94 / 1.96 / 1.98 / 2.10 / 2.19 s, **median 1.97 s**;
  - with the package prioritised as the new preload asks: 1.48 / 1.65 / 1.72 / 1.75 / 1.76 / 1.78 s, **median 1.74 s**;
  - in the same session, before: **median 2.33 s**.
- **Loader hand-off:**
  - live: package + ≈0.1 s = **≈1.85–2.07 s, against 5.0 s before (−2.9 to −3.2 s, about −60%)**;
  - local tree simulation: **93 ms of work plus 0 ms of requested wait, against 100 + 4,910 ms on the exo/demo368 loader**.
- **First byte / playable / fully loaded (live vantage):**
  - first byte is unchanged (0.37–0.66 s);
  - the hand-off to the game boot falls from 5.0 s to about 1.9 s, so playable arrives about 3 s sooner, with the game boot itself unchanged and measured by consumer leg T;
  - the critical set completes at a median of about 2.0 s.
- **Network caveat:** this node's link is fast, so latency dominates its network times. The 478 KB taken off the critical path scales with slower links; at 5 Mbit/s it is about 0.77 s.

## Load budget — DERIVED from these measurements (PIN-FL-2)
- **Package ≤ 800,000 B gz:** the measured 728,663 B plus about 10%.
- **Loader hand-off ≤ 500 ms** of loader work plus requested waits on the tree's own package: about 5× the measured 92–94 ms of work, against the old 5,010 ms.

## Pins: `builds/demo369/fixload-pins.mjs` (root copy `fixload-pins.mjs`), wired in test3.mjs
- **PIN-FL-1 (loader structure):**
  - no hold;
  - `<head>` preloads the package (high) and the font (low);
  - the poster yields, and the package fetch is high priority;
  - `settle()` stops the trail timer, the listen handlers and the sound before `document.open()` and in `fail()`.
- **PIN-FL-2 (budget, DERIVED):**
  - package ≤ 800,000 B;
  - the font is linked in the producer, present beside the package, and not embedded in the shell;
  - the simulated hand-off is ≤ 500 ms of work plus waits.
- **PIN-FL-3 (F-GAME-146):**
  - arrival is monotone and reaches 1 (255 steps), with 57 of 57 stars lit;
  - the arrival is fed only from `setPhase`;
  - without a player act, no audio is made;
  - with one, a single AudioContext opens and is closed at hand-off;
  - no interval or listener is live after hand-off, and any frame-loop call fails the run.
- **PIN-FL-G (GUARD):**
  - one stamp in lite.html;
  - Full still embeds Penny v1;
  - the game's 5000 ms floors stand;
  - the poster leads.
- **PIN-FL-B / -BG:** on pristine demo368 all three legs FAIL by name and the guard PASSES:
  - FL-1: no preload, no settle, the hold is present;
  - FL-2: gz 1,122,301 B, font embedded, 100 ms + 4,910 ms waits;
  - FL-3: no arrival, and the trail interval is still live after hand-off.

## Suite
- Pristine exo c0c9801 (same layout; port stashed; `build3.py --lite`): **4742 passed, 0 failed**.
- This tree: **4748 passed, 0 failed ×2** (+6: PIN-FL-1/2/3/G/B/BG; the three re-pins replace their checks one-for-one).
- `node --check` is clean on test3.mjs, row14-ti-pins.mjs, fixload-pins.mjs and the built lite.html script.
- NF_SHIP_EE:4517 appears once in each of lite.html, index.html and game3.js, inherited and unstamped. The template `loader3.html` keeps its `NF_SHIP_EE:0` placeholder, as on exo.

## Remainders (named, not done)
- **The cover poster.** It is still 622,811 B and pinned byte-identical to `art/cover.jpg` (a2-polish). It now loads at low priority, but a lighter derived poster would take about 0.6 MB more off slow links. That needs a ruling on the a2-polish pin.
- **three.module.js** is shipped unminified (1.2 MB raw, 229 KB gz). Minifying it is a separate, riskier change.
- **The fixtures' verdicts.** F-GAME-145 and F-GAME-146 close only on Will's played verdict on a carrying build. The game-boot portion of time-to-playable belongs to the consumer's Jenkins lite_e2e leg T.

## Deploy note for the consumer
The Lite package now references `assets/<EE>/Penny-v1.woff2`. It is written into `assets/<EE>/` and listed in manifest.json, so it must be staged with the rest of that directory. If it is missing, text falls back to the system stack after the browser's font block period, and nothing fails.

## Discipline
Producer only. Nothing staged or stamped, awsbox untouched, nothing deployed, Jenkins not fired, no browser automation, and no platform permission prompt arose. The push is non-force.
