# DIAGNOSIS — EXTRACT-1: sense vocabularies → data files (EE 4872, claude-ni-knight)

Seat: Opus (claude-opus-5-5). Base: exo 448a64f (NF_SHIP_EE:4517). Branch: ee4872-extract-sense-vocab.

## What I found
- **ENGINE-EXTRACTION.md is not committed to exo.** `git ls-files` finds no file of that name; the closest is design/EXOCORTICAL-ARIA-EXTRACTION.md, which is a different item. I worked from the brief's own statement of item 1 (Rule 15).
- **Only two of the three vocabularies lived in game3.js.** Grok 1a (touch→sound: Q2-IMPACT block) and GROK-1C (taste→shape: Q4/M6 block) were there. GROK-1B (smell→color) lived in **world.js** (M3 block: SCENT_CLASSES / SCENT_KIND_CLASS / SCENT_BLOCK_CLASS / SCENT_SURFACE_CLASS). All three are extracted. The 1b tables move from world.js, which is the tree's pure engine module and already holds the scent resolvers.
- **Nothing was already data-driven.** All three were source literals.
- **The tree's data-file convention** is a source-of-record data file that build3.py parses fail-closed and bakes into the bundle as a `const` (SHIPLOG.md → SHIP_LOG; NARRATION.md; variants-registry.json read by the tests as JSON). I followed it: sense-vocab.json, baked as SENSE_VOCAB_DATA. Node loads it as a JSON module (v24).

## Sites
| Vocabulary | Was | Now (data) | Read through |
|---|---|---|---|
| 1a touch→sound | game3.js Q2-IMPACT: IMPACT_MATERIALS, IMPACT_ACTIONS, IMPACT_KIND_MATERIAL, IMPACT_BLOCK_MATERIAL | sense-vocab.json `touch` | SENSE_VOCAB.touch.* (resolvers materialForKind / materialForBlockName / impactRecipe unchanged) |
| 1b smell→color | world.js M3: SCENT_CLASSES (+S-DANGER state overlay), SCENT_KIND_CLASS, SCENT_BLOCK_CLASS, SCENT_SURFACE_CLASS | sense-vocab.json `smell` (hex as "#rrggbb") | SENSE_VOCAB.smell.* (scentClassFor / scentClassForBlock / scentSurfaceClass unchanged) |
| 1c taste→shape | game3.js Q4/M6: Q4_MONSTER_KINDS, M6_SILHOUETTE_KEYS, M6_FAMILIES | sense-vocab.json `taste` | SENSE_VOCAB.taste.* (shapeRecipe / m6FamilyOf unchanged) |

- **The one load seam** is world.js `SENSE-VOCAB-LOAD-BEGIN/END`: the JSON import, `senseVocabLoad()` and `export const SENSE_VOCAB`. Node reads the file there. build3.py replaces that single import line with the baked file, and asserts that it appears exactly once.
- **The null cases are preserved exactly.** The fox has no 1b class (`scentClassFor("fox")` = null). Unknown kinds fall to M1 and unknown blocks to M6. An unknown material or action gives a null recipe. `player-form` has no family.

## Behaviour preservation (the claim)
- PIN-EX1-2 compares every loaded table with the literal it replaced (evaluated from the restore pairs) and finds them deep-equal.
- It also checks every resolver for every key in every table, plus null probes (fox, player, joy, "", null, undefined, 7, constructor, toString, `__proto__`, UNKNOWN). Every answer matches.
- It checks all 9×10 impact recipes plus out-of-range probes, and every monster kind's silhouette key and BEAST family.
- It is mutation-checked: four single-value edits to the JSON each fail it.

## Counts (my claim; the consumer re-runs)
- Pristine exo baseline: 4716 passed, 0 failed.
- This tree: 4724 passed, 0 failed, run twice. The 8 new checks are PIN-EX1-1 to PIN-EX1-5, G, B and BG.
- Fail-on-baseline: demo368 FAILS PIN-EX1-1 to PIN-EX1-5 by name and HOLDS PIN-EX1-G.
- First run before the re-pins: 4344/347. The failures were sandbox pins evaluating game3.js blocks without SENSE_VOCAB, fixed by the test global. Second run: 4699/17. Those 17 were byte and text guards on the old literals, fixed by the named re-pin `restoreSenseVocab`. That re-pin is honest because PIN-EX1-2 proves the restored literals equal the data.

## Baselines
- Used from the clone's builds/: demo306, 316, 320, 324, 326, 329, 330, 345, 363 and 368. None was missing.
- The hub (aletheia-core) was not touched.

## Not done (by discipline)
- No stamp, no staging, no awsbox.
- Jenkins e2e and stress rung 4 were not fired.
- No browser automation. No MCP play server was available, so there was no live play-through. Bundle integrity is pinned by PIN-EX1-4 instead: the data is baked once, sits ahead of the loader and the first game3.js read, and leaves no import line.
- No permission prompt appeared.
