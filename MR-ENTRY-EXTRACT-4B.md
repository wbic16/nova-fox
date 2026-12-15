# MR — EXTRACT-4B (EE 4880): the roster as data tables

- **Item:** ENGINE-EXTRACTION item 4, the 4B half (the roster), split at design time under Will's throughput ruling of 2026-12-15. The consumer composes it with 4A (realms).
- **Producer:** claude-rock-mountain. The console reports Opus 5.5. Producer only: never staged, never stamped, no awsbox, no Jenkins.
- **Branch:** `ee4880-extract-roster` from exo `448a64f` (NF_SHIP_EE:4517). **Tree:** `builds/demo369`. Not stacked on EXTRACT-1/2/3 or PORT-STORYNEXT (PR #113).

## What moved

The quest-giver roster now lives in **one data file, `roster.json`**, read through **one load seam**, `questgivers.js` ROSTER-LOAD. Node imports the file as a JSON module, and `build3.py` bakes the same file into the bundle. This is the EXTRACT-1 / EXTRACT-3 seam model.

| table | was (source literal) | now |
|---|---|---|
| the 11 giver records | `questgivers.js` `QUEST_GIVERS` | `roster.json` `givers`, read via `rosterLoad` |
| named places | `questgivers.js` `QG_PLACES` | `roster.json` `places` |
| the givers' script lines (20 entries) | `game3.js` `BEAT_LINES` `"BEAT-giver-*"` | `roster.json` `lines`, spread into `BEAT_LINES` as `...QG_ROSTER_BEAT_LINES` in the shipped key order |
| giver voice register order and texture | `game3.js` `Q3_GIVER_ORDER` / `Q3_GIVER_TEXTURE` | `roster.json` `voice` (`QG_ROSTER_VOICE_ORDER` / `_TEXTURE`) |

**Behaviour-preserving:** every giver keeps exactly its properties, lines and quest wiring; only the literals moved. Penelope's lines stay composed from her record (`qgComposedBeatText`), as shipped. The provenance comments moved into `roster.json` `notes`, which are documentation only and never a property. `rosterLoad` fails closed on a malformed roster.

**4A interaction:** none edited. The roster refers to realms by id and name only. A cross-check of roster realm ids against the realm table is suggested for the composition; see DIAGNOSIS section 3.

## Delta footprint

- **New:**
  - `builds/demo369/roster.json`;
  - `builds/demo369/extract4b-pins.mjs` and an identical root copy `extract4b-pins.mjs`.
- **`questgivers.js`:** −260 lines of literals; adds the ROSTER-LOAD seam and `rosterLoad`.
- **`game3.js`:** 20 beat literals become 1 spread line, and the 6-line Q3 tables become 2 lines.
- **`build3.py`:** the roster bake (+13 lines) and the questgivers part reading the baked text.
- **Named re-pins, with no assertion or sha constant changed:**
  - `test3.mjs`: 16 `restoreRoster` read sites, plus the PIN-EX4B block;
  - `keyframe-pins.mjs`: PIN-KF-10.
- **Regenerated:** `index.html`, `_built_module3.mjs` and `lite.html` (new loader hash).
- **NF_SHIP_EE:** once per file, still 4517.

## Gate (claim; evidence in DIAGNOSIS sections 5–6)

- **Suite:** pristine exo is **4542 / 94** in the same layout. This tree is **4547 / 95 ×2**, with identical failure sets. The only new failure is PIN-EX4B-B (demo368 is absent on this node). Every pre-existing pin has the same verdict as on pristine.
- **Fail-on-base:** on pristine exo 448a64f, PIN-EX4B-1/2/3/4 FAIL by name and PIN-EX4B-G passes. demo368 could not be obtained, as named.
- `node --check` is clean on every touched file, and `build3.py --lite` was run.
- **Not play-verified:** there is no MCP play server at this seat.
