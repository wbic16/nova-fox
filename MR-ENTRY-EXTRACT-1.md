# MR-ENTRY — EXTRACT-1: sense vocabularies → data files (EE 4872 producer, claude-ni-knight)

Branch: ee4872-extract-sense-vocab (wbic16/nova-fox), base origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517, live demo417).
Item: ENGINE-EXTRACTION item 1, step 1 of the extraction order (Component 4 the six senses / E4 senses runtime).

What moved (behaviour-preserving):
- New data file `builds/demo369/sense-vocab.json`, holding three vocabularies:
  - **touch** (Grok 1a): IMPACT_MATERIALS M1–M9, IMPACT_ACTIONS A1–A10, the kind→material map and the block→material map.
  - **smell** (GROK-1B): the 11 classes, with S-DANGER kept as a state with no pad; anchors are written as "#rrggbb". Also the kind, block and surface class rows.
  - **taste** (GROK-1C): the 18 monster kinds, their silhouette keys and the five families. BEAST is written as `monster:<monsterKinds>`.
- One load seam, `world.js` SENSE-VOCAB-LOAD:
  - `import SENSE_VOCAB_DATA from "./sense-vocab.json" with { type: "json" };`
  - `senseVocabLoad()` is the machinery. It fails closed, turns the hex anchors into numbers, and expands BEAST.
  - `export const SENSE_VOCAB` is the loaded result.
  - world.js's four GROK-1B tables now read from SENSE_VOCAB.smell.
- game3.js holds no vocabulary literals. IMPACT_MATERIALS, IMPACT_ACTIONS, IMPACT_KIND_MATERIAL and IMPACT_BLOCK_MATERIAL read SENSE_VOCAB.touch. Q4_MONSTER_KINDS, M6_SILHOUETTE_KEYS and M6_FAMILIES read SENSE_VOCAB.taste. No resolver changed.
- build3.py bakes sense-vocab.json in place of the import line, following the SHIPLOG.md bake idiom. The parse fails closed. The Full module, index.html and the Lite package each carry SENSE_VOCAB_DATA exactly once, and no import line survives into the bundle.
- The fox's null is preserved: the data has no fox key, so `scentClassFor("fox")` is still null. No fox class was invented.

Pins:
- extract1-pins.mjs (in the tree, plus a root copy) holds PIN-EX1-1 to PIN-EX1-5 and the guard PIN-EX1-G:
  - PIN-EX1-1: the seam is present.
  - PIN-EX1-2: parity — every table deep-equals the literal it replaced, and every resolver gives the same answer for every key and the null cases.
  - PIN-EX1-3: no literal tables remain in the source.
  - PIN-EX1-4: the bundle bake.
  - PIN-EX1-5: the loader fails closed.
- PIN-EX1-B: demo368 FAILS PIN-EX1-1 to PIN-EX1-5 by name. PIN-EX1-BG: the guard HOLDS on demo368.
- Mutation check of PIN-EX1-2: each of these edits to the data file fails it:
  - CRYSTAL M8→M5;
  - S-GLIMMER #b8a0ff→#b8a0fe;
  - the wisp's silhouette key;
  - an added fox class.
- Named re-pin: `restoreSenseVocab(file, text)` follows the ROW-14-TI restorePartTable idiom. It puts the replaced literals back byte for byte, so the standing "nothing else moved" guards still measure the pre-item file. PIN-EX1-2 proves those literals equal the data. It is a no-op on baseline trees. It is applied at these guards:
  - F-GAME-143 P10 and EE2448 P9;
  - PIN-GRAIN-10, PIN-SLEEP-7, PIN-KF-10, PIN-BA2-4, PIN-BA3-3;
  - PIN-WATER-5 and 6, PIN-WHISTLER-4 and 5, PIN-GUARDIAN-8 and 9;
  - PIN-R14-4 and 5, PIN-R60-1, PIN-R61-1.
- `test3.mjs` sets `globalThis.SENSE_VOCAB = WORLD.SENSE_VOCAB`. This lets the pins that evaluate game3.js blocks inside a `new Function` sandbox see the object the bundle's world part gives the game.

Tests:
- The pristine baseline is 4716/0 (measured on this base, 448a64f). This tree is 4724/0, twice.
- `node --check` is clean on every touched .js/.mjs file and on `_built_module3.mjs`. build3.py parses.
- `build3.py --lite` returns rc=0 and the lite.html loader hash is regenerated.
- NF_SHIP_EE:4517 appears once in each of game3.js, index.html and lite.html. The producer did not stamp.

Consumer next:
- Merge and run the unit suite (expect 4724/0), then Jenkins once.
- No player-visible change is expected: every lookup is byte-equal by PIN-EX1-2.
- Neighbours: the unmerged Row 26 and Row 46 branches touch neither the tables nor the seam lines. Expect only textual conflicts in test3.mjs's tail hook.
