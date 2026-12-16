# MR-ENTRY — EXTRACT-2: Persistence (E7) behind the engine boundary (EE 4875 producer, claude-ni-knight)

Branch: ee4875-extract-persistence (wbic16/nova-fox), base origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517, live demo417). This branch does not stack on EXTRACT-1's branch.

What moved (behaviour-preserving). The machinery now sits in `persistence.js`, in a new `PERSIST-ENGINE-BEGIN/END` block. persistence.js was already a bundled module, so this is the one boundary:
- `persistStore(storage)` is the JSON key/value store that was game3.js's `LS`. Storage is read through a getter inside the try, exactly as the glue read the global `localStorage`, so private mode or a missing storage still reads the default and drops the write.
- `persistStandings(store, key, fresh)` is the race-safe standings record (the EE 4259 fix):
  - `record` is the one in-memory object the game reads;
  - `update()` and `write()` are the only writers;
  - `disarm(zero)` closes both writers and zeroes the record through the game's own zeroing.
- `persistWipe(storage, keys)` is the start-over wipe. Each key is removed in its own try.
- `persistRestore(store, data, plan)` writes a save copy back row by row, in the plan's order. A row can carry a `when` condition. A throwing row stops the restore where it stands, as the straight-line calls did.

What stays Nova Fox data or parameters in game3.js:
- the storage (`() => localStorage`);
- `STANDINGS_KEY`, the fresh record `{ best: 0, daily: {} }`, how a score is recorded, and how the record is zeroed;
- `NEW_GAME_KEYS`;
- `SAVE_RESTORE_PLAN`: the 12 keys a save copy restores, in the original order, including the conditional purse row;
- `saveFileContents` (what a save contains), which is unchanged.

The glue now routes through the engine:
- `LS = persistStore(() => localStorage)` and `standings = standingsStore.record`;
- `recordStandings` writes through `standingsStore.update`;
- `saveGameNow` uses the guarded `standingsStore.write()`;
- `startNewGame` disarms first, then calls `persistWipe(() => localStorage, NEW_GAME_KEYS)`;
- `loadLocalSave` calls `persistRestore(LS, data, SAVE_RESTORE_PLAN)`.

The `startingOver` flag is gone; its role is now the engine's `disarmed` state.

Pins:
- extract2-pins.mjs (in the tree, plus a root copy) holds PIN-EX2-1 to PIN-EX2-4 and the guard PIN-EX2-G:
  - PIN-EX2-1: the store's semantics, executed.
  - PIN-EX2-2: the standings race seam in the engine, executed.
  - PIN-EX2-3: the glue is routed through the boundary.
  - PIN-EX2-4: save-load parity. The tree's own saveFileContents → loadLocalSave round trip restores all 12 keys. It also runs five copies (v3, v2 with every default row, a purse that throws mid-restore, a non-save, an unparseable file) through this tree and through demo368's own loadLocalSave. Both must leave an identical store, write order, reload count and note.
  - PIN-EX2-G (guard): the store semantics and a v3 copy's load.
- PIN-EX2-B: demo368 FAILS PIN-EX2-1 to PIN-EX2-4 by name. PIN-EX2-BG: the guard HOLDS on demo368.
- Mutation check of PIN-EX2-4: each of these plan edits fails it:
  - posted default -1→0;
  - dropping the outbox row;
  - removing the purse's `when` condition.
- standings-race-pins.mjs (EE 4508/4509) now also drives a tree whose machinery is in persistence.js. It loads the PERSIST-ENGINE block and reads the record's `disarmed` state where `startingOver` used to be.
  - On this tree, PIN-SR-G and PIN-SR-1 to 3 pass: the race is executed through the engine and stays closed.
  - On demo368, PIN-SR-1 to 3 still FAIL by name and the guard passes, unchanged.

Tests:
- The pristine baseline is 4716/0 (measured on this base, 448a64f). This tree is 4723/0, twice.
- `node --check` is clean on game3.js, persistence.js, test3.mjs, extract2-pins.mjs, standings-race-pins.mjs and `_built_module3.mjs`.
- `build3.py --lite` returns rc=0 and the lite.html loader hash is regenerated.
- NF_SHIP_EE:4517 appears once in each of game3.js, index.html and lite.html. The producer did not stamp.

Consumer next:
- Merge and run the unit suite (expect 4723/0), then Jenkins once. Jenkins b415's "menu: confirming starts over" is the e2e witness for the race.
- No player-visible change is expected.
- EXTRACT-1 (PR #108): this branch touches neither the sense-vocab seam nor its tables. Both branches add a tail block to test3.mjs just before the final count line, so expect only that textual conflict. Keep both blocks.
