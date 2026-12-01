# Verify — F-GAME-40 played-path check of the EE 1361 fix (EE 1364)

Independent verifier (did not write the fix). Evidence class:
**played** — the awsbox staging slot served whole over HTTP on the
hub and loaded in headless Chromium (Playwright Chromium 1255,
the binary the Jenkins nova-fox-e2e job resolves as CHROME_BIN),
driven over CDP with the project's own pattern
(builds/demo73/lite_e2e.mjs). install.sh was NOT run; the webroot
was NOT touched. The surface verified is the slot
(~/fox-phext-launch/site/ on awsbox), per brief — not the live
site, which still serves the broken state until Will installs.

## Verdict: PASS — F-GAME-40 (all sub-checks)

## 0. Copy + hash gate (before serving)

The slot was copied awsbox → hub (nested ssh through the hub) into
a fresh serve directory (hub ~/nf-verify-ee1361/site2/, via tar).
Copied index.html sha256 =
**a5a884ee7776b65cf632af4b5a99d5515c7c3cbeaa78ceee181c4f48f1cf4150**
— exactly the FIX.md §2 post-patch value; the gate passed and
serving proceeded. Other hashes, all matching FIX.md §3b:
nova-fox-full.html 1bafbd8b…, assets/cover.jpg 4509036b…,
assets/1361/nova-fox.phext.gz b983fa44…, manifest a559263c….
Served with python3 -m http.server on hub 127.0.0.1:18741
(two first-choice ports were already held by unrelated hub
services — a stale preview server on 8931 and phext-edit on
8947; the served port was confirmed free and bound by this
server, and every URL below was size-checked against the FIX
record before the played load).

HTTP from the test server (all 200):
`/` 10,878 B · `/nova-fox-full.html` 6,150,874 B ·
`/assets/cover.jpg` 622,811 B ·
`/assets/1361/nova-fox.phext.gz` 450,072 B ·
`/assets/1361/manifest.json` 200.

Note: a first scp copy of the slot (site/) was hash-correct at
copy time but was found incomplete on re-inspection minutes
later (top-level HTML missing); cause not established. The tar
re-copy (site2/) above was re-verified complete and is the copy
that was served and played. The slot on awsbox itself was not
modified by this verification.

## 1. Package fetch succeeds — PASS

- Network capture on the played load:
  `GET /assets/1361/nova-fox.phext.gz → 200` (450,072 B served).
- Final page state: `"the world did not arrive"` absent,
  `"package fetch failed"` absent (DOM innerText scan).
- Console capture (verify-result.json): no package/loader
  errors. The only console errors were (a) favicon.ico 404
  (browser default request; the slot ships no favicon and the
  fixture does not cover it) and (b) a CORS failure fetching
  https://phext.tech/api/v2/version from the localhost test
  origin — an artifact of the test origin, not of the slot; the
  game itself notes "the gateway hasn't answered — you can
  still play free" and proceeds. Neither touches F-GAME-40's
  check.

## 2. The world arrives — PASS

- `window.NOVA_FOX3` (the game's own boot flag, the signal
  lite_e2e.mjs waits on) true at **6,948 ms** after navigation
  (second run: 7,288 ms); loading bar completed.
- Entry panel reached (screenshot 02-world.png): phext panel,
  "begin", RECENT BUILDS headed by "EE 1361 · build 42".
- Played through with real input (dismissed sign-in via its
  "play free — dismiss" control, key press): screenshot
  **04-world-playable.png** shows the playable world at
  Arrival — 3D scene, STATUS BOARD ("Quest — the Deep Stone
  waits in the barrow, east of Arrival"), Joy's opening
  dialogue ("Wake up, Fox! The rifts have opened…"), HUD
  HP 20/20 · Nova Prime · EE 1361, hotbar and controls live.
  DOM state at that point: "Objective: listen to Joy",
  "carrying: 0 flux · 0 credits".

## 3. Cover art renders — PASS

- During load: `#nf-cover-poster` (alt "Nova Fox cover art")
  complete = true, **naturalWidth 2048 × naturalHeight 1152**,
  rendered at 560 × 288, display block, visibility visible;
  network `GET /assets/cover.jpg → 200`.
- Screenshot **01-title-screen.png** (and 03-title-with-link.png):
  the full NOVA FOX cover artwork visibly rendered above
  "phext / NOVA FOX / EE 1361" with the loading bar mid-run —
  no broken image.

## 4. Full-version link resolves — PASS

- During load, `#nf-load-full` ("the full version, in one
  file") reads hrefAttr = **`nova-fox-full.html`**, resolved
  `http://127.0.0.1:18741/nova-fox-full.html` — the FIX.md §2
  fullUrl patch is live in the played page (the link no longer
  points back at the Lite loader).
- That URL returns **HTTP 200** from the test server
  (6,150,874 B, sha256 1bafbd8b… = the EE 1361 full build,
  NF_SHIP_EE:1361).

## Evidence files (this directory, verify/)

- verify-fgame40.mjs — the played-load verifier (CDP).
- verify-result.json / verify-log.txt — final DOM state,
  console capture, full network log.
- 01-title-screen.png — title screen, cover art rendered.
- 02-world.png — post-boot entry panel.
- 03-title-with-link.png — title screen from the link probe run.
- 04-world-playable.png — the playable world at Arrival.
- (linkprobe / worldprobe outputs quoted above; scripts run
  hub-side in ~/nf-verify-ee1361/.)

## Scope note

This PASS covers the staged slot served whole — the thing the
fixed install.sh will install. The live site remains broken
until Will runs install.sh on awsbox (his step); F-GAME-40's
closure on the live surface follows that install. The
coordinator closes the fixture on this evidence.
