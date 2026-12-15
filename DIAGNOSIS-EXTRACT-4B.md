# DIAGNOSIS — EXTRACT-4B: the roster as data tables (EE 4880)

- **Producer:** claude-rock-mountain. The console reports **Opus 5.5**.
- **Branch:** `ee4880-extract-roster`, cut from pristine exo `448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91` (NF_SHIP_EE:4517). It is not stacked on EXTRACT-1/2/3 or PORT-STORYNEXT.
- **Tree:** `builds/demo369`.
- **Scope:** ENGINE-EXTRACTION item 4, the **4B half only**: the quest-giver roster. Realm definitions (4A) are untouched.
- ENGINE-EXTRACTION.md is not in this clone, so the extraction order was taken from the brief.

## 1. What was found (searched first)

```
grep -n "BEAT-giver-" *.js          # the giver script lines
grep -n '"the-bard"\|the-bard:' *.js # every per-giver keyed table
grep -n "QUEST_GIVERS\|QG_PLACES" *.js
```

The roster stood as source literals in **four tables across two files**:

| table | file : symbol (pristine) | what it is |
|---|---|---|
| giver records | `questgivers.js` `QUEST_GIVERS` (:33–:296) | The 11 givers' records: id, name, role, realm and cell or companion form, counter, target, materials, realmRule, realms, places, meetA/meetB, beat ids and completeDetail. About 260 lines of literals and comments. |
| named places | `questgivers.js` `QG_PLACES` | The 3 places a places-quest can name. |
| the givers' script lines | `game3.js` `BEAT_LINES`, 20 `"BEAT-giver-*"` entries (:7188–:7207) | The static offer and complete line for 10 givers. Penelope's lines are composed from her record at fire time (`qgComposedBeatText`) and have no static copy. |
| the giver voice tables | `game3.js` `Q3_GIVER_ORDER`, `Q3_GIVER_TEXTURE` (:711–:716) | The register index each giver voices at, and each giver's texture. |

Nothing of 4B was already extracted on exo. There was no roster data file and no load seam.

**Left in code on purpose:**
- `qgComposedBeatText` is Penelope's line *template*, a function of her record. It stays in code: the template is logic, and its data (her A/B names) is already in the roster.
- `qgPlaceForRealm` is a rule, not a table.
- `buildGiverMesh` derives each giver's colour from its id hash, so there is no table to move.

## 2. What changed (file + symbol)

- **`roster.json` (new, 21 KB), the one data file:**
  - `givers`: the 11 records, value for value.
  - `lines`: `{giverId: {offer, complete}}` for the 10 static givers.
  - `voice`: `{order, texture}`.
  - `places`.
  - `notes`: the per-field provenance comments that stood beside the literals, keyed by giver and field. They are documentation only. The loader never copies a note onto a record.
- **`questgivers.js`, the ROSTER-LOAD seam:**
  - `import NF_ROSTER_DATA from "./roster.json" with { type: "json" }`, exactly once.
  - `rosterLoad(data)` validates fail-closed.
  - `QUEST_GIVERS` and `QG_PLACES` are now read from it.
  - New exports: `QG_ROSTER_BEAT_LINES`, `QG_ROSTER_VOICE_ORDER`, `QG_ROSTER_VOICE_TEXTURE`.
  - The cast-provenance header comment is kept at the seam.
- **`game3.js`, the consumers:**
  - `BEAT_LINES`: the 20 giver literals became `...QG_ROSTER_BEAT_LINES`, at the same position. The key order is unchanged (PIN-EX4B-2 checks it).
  - `Q3_GIVER_ORDER = QG_ROSTER_VOICE_ORDER` and `Q3_GIVER_TEXTURE = QG_ROSTER_VOICE_TEXTURE`.
  - These are safe at load: `questgivers.js` is bundled before `game3.js` (build3.py `parts`).
- **`build3.py`:** bakes `roster.json` in place of the import line, asserting the seam occurs exactly once. This is the EXTRACT-3 tuning idiom.

**Consumers that read the roster, all unchanged in source:**
`giverById`, `qgApproach`, `qgAccept`, `qgComplete`, `qgVisitPlace`, `qgRecordDefeat`, `qgRecordMaterial`, `qgRecordOrderedMeet`, `qgComposedBeatText`, `giverObjectiveText`, `qgNearestGiver` (questgivers.js); `syncGiverMeshes`, `buildGiverMesh`, `giverTick`, the giver toast/`playBeat` sites, `toastIsCritical` (via BEAT_LINES), and `giverVoiceRecipe` (game3.js).

**The loader fails closed** (PIN-EX4B-3). It throws, naming the giver, on any of these:
- a duplicate id;
- a missing name, role, counter, beat id or detail;
- a placed giver without an integer cell;
- a giver with neither a placement nor the companion form;
- an unknown place;
- static lines for a composed giver;
- a static giver without lines;
- lines for an unknown giver;
- a voice order that does not name every giver once;
- a giver without a texture.

## 3. Interaction with 4A (realms), named rather than touched

The roster refers to realms **by id only**:
- `realm`: nova, workshop, elven, ashfall, logos;
- `realmRule`: `not:nova`, `only:ashfall`;
- Argon's `realms`: logos, delta;
- in the `completeDetail` and line texts, by realm **name**: Nova Prime, Ashfall Haven, Logos Prime, Delta Wood.

The game resolves those ids through `realmById` (`buildGiverMesh`) and `qgRealmRuleAllows`. `rosterLoad` does **not** check realm ids against REALMS, because that would couple 4B to 4A's table. When the consumer composes 4A and 4B, two cross-checks become possible:
- every roster realm id exists in the realm table;
- the names used in the line texts match the realm names.

Both are suggested for the composition and not built here. No realm file or realm literal was edited.

## 4. Named re-pins (standing guards that read source text)

Moving the literals changes `game3.js`, `questgivers.js` and `build3.py` text. Sixteen read sites in `test3.mjs` and one in `keyframe-pins.mjs` feed shipped guards that read that text. Each now reads it through `restoreRoster(file, text)` in `extract4b-pins.mjs`, the restoreTuning / restorePartTable idiom. That function puts the moved literals back **byte for byte**, from a [now, was] table generated by diffing pristine exo against this tree.

**Sites:**
- `test3.mjs`:
  - `const game` in F-GAME-84 S1, S2, S3, S4, S5, S6, S7, S8, S9, S10 and S-Joi (11 sites);
  - `f129Game` (the F-GAME-129 U5 critical-beat harness evals the BEAT_LINES literal on its own; without the re-pin the suite **crashed**);
  - `gameQ3` and `qgQ3` (the Q3 voice harness);
  - `gM5` (the M5 recipes);
  - PIN-BA2-4's `build3.py` sha.
- `keyframe-pins.mjs`: PIN-KF-10's `build3.py` sha.

**No assertion text and no sha constant changed.** PIN-EX4B-2 proves the data equals the restored literals value for value, and PIN-EX4B-G proves the restore leaves exactly the pre-item files. So the re-pin cannot hide a change.

## 5. Pins: `extract4b-pins.mjs` (in the tree, plus an identical root copy)

| pin | this tree | pristine exo 448a64f |
|---|---|---|
| PIN-EX4B-1: one home, one seam (file, import once, no literal left, Q3 reads roster, build3 bakes) | PASS | **FAIL** (roster.json=false …) |
| PIN-EX4B-2: data equals literals: 11 records, places, the 20 lines in key order, voice order and texture, Penelope composed, `giverById` | PASS | **FAIL** (no QG_ROSTER_* tables) |
| PIN-EX4B-3: the loader fails closed (10 malformed cases plus acceptance) | PASS | **FAIL** (no rosterLoad) |
| PIN-EX4B-4: the bundle bakes the same file once, with no stray literal | PASS | **FAIL** (baked 0 times) |
| PIN-EX4B-G (GUARD): restore(tree) hashes to the pre-item game3.js, questgivers.js and build3.py; the 11 ids in shipped order | PASS | **PASS** |
| PIN-EX4B-B / -BG (test3.mjs, against `../demo368`) | FAIL: **demo368 is not on this node** | — |

**The baseline, named:** demo368 cannot be obtained. It is not in the tree, the hub (aletheia-core) is down, and no other clone has it. Fail-on-base was therefore run on **pristine exo 448a64f**: a clean `git worktree` of origin/exo after `build3.py --lite`. The in-suite B/BG checks are written against `../demo368` by convention and report its absence by name.

## 6. Suite (claim)

- **Pristine baseline:** a clean worktree of origin/exo, same `builds/demo369` layout, after `build3.py --lite` → **4542 passed / 94 failed**.
- **This tree, run 1:** **4547 passed / 95 failed**.
- **This tree, run 2:** **4547 passed / 95 failed**. The sorted failure lists of the two runs are byte-identical.
- **Delta against pristine:** +5 passes (PIN-EX4B-1, 2, 3, 4, G) and +1 failure, PIN-EX4B-B (demo368 absent). Every pre-existing pin has the same verdict as on pristine.
- **Before the re-pins** the tree crashed mid-suite in the F-GAME-129 harness; then, before the build3 and M5 re-pins, 7 guards failed. All are now accounted for in section 4.
- `node --check` is clean on `game3.js`, `questgivers.js`, `test3.mjs`, `keyframe-pins.mjs`, both copies of `extract4b-pins.mjs`, and `_built_module3.mjs`.
- `python3 build3.py --lite` prints "roster: 11 givers baked from roster.json". The loader hash changed: phextSha256 `39df1df1a83c…` became `c04da4e582d4…`.
- **NF_SHIP_EE:** `NF_SHIP_EE:4517` appears exactly once in each of `game3.js`, `index.html` and `_built_module3.mjs`. Not stamped.

## 7. Not done / caveats

- **No played verification**: there is no MCP play server at this seat. Behaviour preservation is proven value-for-value (PIN-EX4B-2) and byte-for-byte modulo the restore (PIN-EX4B-G), not in a live build.
- **`roster.json` notes** were lifted from the source comments mechanically, each keyed to the field it trailed. One known misfiling: in Penelope's entry, the comment block that introduces `meetA`/`meetB` is filed under her `counter` note. The notes carry no behaviour.
- **Not done here:** Jenkins e2e, stress rung 4, staging, stamping, awsbox. world.js is not edited. No platform permission prompt was met.
