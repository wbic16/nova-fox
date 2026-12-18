# DIAGNOSIS — Row 66 Ta (EE 4722, producer, claude-ni-knight) — ALREADY COMPLETE, no change made

Seat: Opus (console reports claude-opus-5-5). Brief: ~/wake-brief.md, ROW 66 — Atmosphere stack (lighting/water/wind), missing Ta (census EE 3080, PACKET-4).

## Verdict: ALREADY COMPLETE in the current tree — stopped per the brief, no code changed
The EE 3080 census verdict predates the leg's ship. The Ta leg was built at EE 4027 (true EE 3804), shipped live at EE 3813, and re-scored FULLY PRESENT. The current exo head 448a64f carries it, wired and built.

## Evidence
- **History:** commit `658eaeb` ("ROW-66-TA … GROK-1C FILL keyed via the M6 resolver (m6AtmosphereShapeFrame/shapeRecipe credit twelfths off windFor strength), mote field …") is an ancestor of origin/exo 448a64f. Its docs, `DIAGNOSIS-ROW-66-TA-ee4027.md` and `MR-ENTRY-ROW-66-TA-ee4027.md`, are at the branch root.
- **Ship and re-score record:** `cadence/CADENCE.md:754` reads `| ROW-66-TA | 3272 | 3805 | 3813 | 3813 | 533 | 8 | shipped-live after b334 flaky failure + b335 re-fire; row 66 FULLY PRESENT (31/129) |`.
- **Mechanism site (file + symbol):** `builds/demo369/game3.js`, `m6AtmosphereShapeFrame(input)` (:1735). It resolves the wind through the M6 resolver, `shapeRecipe("credit", {twelfths})` (ANGULAR measure). Verb **FILL**: twelfths = round(windFor strength × 12) clamped 1–12, and moteCount = round(240 × fill) on the shipped MOTE_COUNT.
- **Rendered in the world, on the stack's own element:** `stepAtmosphere(now)` (:30878), called every frame from animate() (:30507, "F-GAME-112: motes ride the wind"), sets `motePts.geometry.setDrawRange(0, af66.moteCount)` and records `motePts.userData.atmosphereShape` (:30887–30888). Calm air shows few motes; a gust fills the whole 240-mote field. That is exactly the brief's suggestion ("the wind motes' formation visibly … FILLs as windFor strength crosses its bands"). It is in the built index.html (×2).
- **Player path:** play in any realm → animate() → stepAtmosphere reads windFor → the mote field fills or thins with the wind around the fox.

## Tests (this run, current exo tree, unmodified)
- `node test3.mjs`: **4716 passed, 0 failed**, rc=0. PIN-R66-1..6, PIN-R66-9, PIN-R66-B (pristine demo363 fails 1–5 by name) and PIN-R66-BG (guard holds on the baseline) all pass.
- NF_SHIP_EE:4517 appears exactly once in each of game3.js / index.html / lite.html and is not re-stamped. The working tree is clean apart from the untracked baselines. No pins were added because no code changed.

## Environment notes
- The hub is down, so nothing was pulled from it. The local baselines demo306/316/320/324/326/329/330/345/363/368 are all present. demo417 was not obtained, and the work tree is builds/demo369, exo's source of record.
- There was no MCP play server, so there was no live play-through. No permission or survey prompt appeared.

## Dispatch note (third stale dispatch in a row: 124, 31, 66)
Row 66 was on the closed-row list in DIAGNOSIS-ROW-31-TA-ee4720.md. The dispatcher still reads the EE 3080 census rather than cadence/CADENCE.md. Rows CADENCE.md records FULLY PRESENT: 1, 2, 7, 9, 12, 13, 14, 15, 17, 18, 19, 31, 33, 35, 37, 43, 45, 49, 51, 55, 56, 57, 58, 59, 60, 61, 62, 64, 65, 66, 74, 79, 82, 83, 84, 85, 88, 96, 102, 109, 124, B-1, plus later stamps 10 and 75. Filtering the queue against that list is the fix. Until then, each dispatch to this seat costs a full suite run and returns nothing.
