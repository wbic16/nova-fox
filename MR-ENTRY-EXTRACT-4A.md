# MR-ENTRY — EXTRACT-4A: realms → data tables (EE 4880 producer, claude-ni-knight)

Branch: ee4880-extract-realms (wbic16/nova-fox), base origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517). This branch does not stack on EXTRACT-1/2/3 (PRs #108/#109/#111). It covers only 4A, the realms; it does not touch the roster (4B).

What moved (behaviour-preserving):
- New data file `builds/demo369/realms.json`. It holds each table's values verbatim, with key order kept, and the design notes that stood beside the literals.

| realms.json | Was (literal) | Consumers (unchanged) |
|---|---|---|
| `realms` | world.js `REALMS` (14 records: id, name, seed, open, 9-coord) | realmById, realmCoord, subspaceDelta/Distance, riftRingGeometry, derivedPaletteFor, sunDirFor, lightFor, realm route checks and the realmgen record, game3.js crossings |
| `arrival` | world.js `ARRIVAL` | crossings / arrival placement |
| `homePalette`, `palettes` | world.js `HOME_PALETTE`, `REALM_PALETTES` (non-colour magnitudes) | derivedPaletteFor → paletteFor, lightFor |
| `sunTarget` | world.js `SUN_TARGET` | sunDirFor, sunGradeFor, lightFor, sunDirPhasedFor |
| `weather`, `weatherOrder` | world.js `WEATHER_TARGET`, `WEATHER_ORDER` | weatherFor |
| `gen` | world.js `REALM_GEN` | realmGenParams, REALM_TERRAIN / terrainFor, heightAt, baseBlockAt, genChunk |
| `seaRealms` | world.js `SEA_REALMS` **and** isSeaRealm's parallel `===` chain (EE 3454, "the two literals must agree") | isSeaRealm (now `SEA_REALMS.indexOf(realmId) >= 0`, strict equality), the sea layer |
| `portalOrder` | game3.js `PORTAL_ORDER` | renderRealms (the realm map), the travel-voice roots |

- One load seam, `world.js` REALMS-LOAD, on the EXTRACT-1 / EXTRACT-3 model:
  - `import NF_REALMS_DATA from "./realms.json" with { type: "json" };`
  - `realmsLoad()` fails closed:
    - every realm needs a well-formed record and a 9-number coord;
    - ids must be unique;
    - every table and list may name only realms that exist;
    - a missing table throws.
  - `export const NF_REALMS`.
- build3.py bakes the file in place of the import line, parsed fail-closed.
- game3.js reads NF_REALMS from the world part's scope.

Pins:
- extract4a-pins.mjs (in the tree, plus a root copy) holds PIN-EX4A-1 to PIN-EX4A-5 and the guard PIN-EX4A-G:
  - PIN-EX4A-1: the seam and the loaded tables. game3.js's PORTAL_ORDER line is executed.
  - PIN-EX4A-2: parity. The tables are loaded from data, and each deep-equals the literal it replaced, key order included. For every realm plus unknown ids, these answer from the literals:
    - realmById, realmCoord and realmGenParams;
    - the palette magnitudes, the sun targets, and the weather targets and phase;
    - isSeaRealm, which answers as the retired `===` chain for every id, null, a number and a wrong-case name.
  - PIN-EX4A-3: the literals left the source.
  - PIN-EX4A-4: the bundle bake.
  - PIN-EX4A-5: the loader fails closed.
  - PIN-EX4A-G (guard): the realm facts the game meets.
- PIN-EX4A-B: demo368 FAILS PIN-EX4A-1 to 5 by name. PIN-EX4A-BG: the guard HOLDS on demo368.
- Mutation check: each of these edits fails PIN-EX4A-2:
  - halycon's prevailing wind 35→20;
  - two portals swapped;
  - plain's amplitude changed;
  - logos's coord changed;
  - the palette table's key order reversed;
  - isSeaRealm's `>= 0` changed to `> 0`.
- Named re-pin: `restoreRealms(file, text)` follows the restorePartTable idiom. It puts the replaced literals back byte for byte, and PIN-EX4A-2 proves they equal the data. It is applied at:
  - P10 and P9;
  - PIN-GRAIN-10, PIN-SLEEP-7, PIN-KF-10, PIN-BA2-4, PIN-BA3-3, PIN-GUARDIAN-8;
  - PIN-R14-4 and 5;
  - the source reads of PORTAL_ORDER in F-GAME-47, F-GAME-52 and PIN-TV-6.
- `test3.mjs` sets `globalThis.NF_REALMS = WORLD.NF_REALMS` for the sandboxed game3.js pins.

Tests:
- The pristine baseline is 4716/0, measured in this layout on this branch before any change. This tree is 4724/0, twice.
- `node --check` is clean on every touched file and on `_built_module3.mjs`.
- `build3.py --lite` returns rc=0 and the lite.html loader hash is regenerated.
- NF_SHIP_EE:4517 appears once in each of game3.js, index.html and lite.html. The producer did not stamp.

Consumer next:
- Merge, unit suite (expect 4724/0 standalone), then Jenkins once.
- Composing with EXTRACT-1 and EXTRACT-3: all three add a bake block after the same build3.py line, a test3.mjs global at the same spot, and a restore at the same guard read sites. Keep every block and every global, and nest the restores at each guard.
- **build3.py restore pairs:** each branch's build3.py pair is anchored on text the others also change, so regenerate them after the composition.
- **world.js:** this branch's seam sits just before REALMS, while EXTRACT-3's sits before WORLD_H. Their pairs don't overlap in world.js, except where each re-pin wraps the same guard lines.
- EXTRACT-2 overlaps only in the test3.mjs tail.
- 4B: see the DIAGNOSIS.
