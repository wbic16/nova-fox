# DIAGNOSIS — EXTRACT-2: Persistence (E7) extraction (EE 4875, claude-ni-knight)

Seat: Opus (claude-opus-5-5). Base: exo 448a64f (NF_SHIP_EE:4517). Branch: ee4875-extract-persistence.

## What I found
- **ENGINE-EXTRACTION.md is still not committed to exo** (`git ls-files` finds no such file). I worked from the brief's statement of item 2 (Rule 15).
- **Part of the layer was already cleanly seamed.** `persistence.js` (demo181, Penny proposals 1 and 3) already held the pure snapshot index (`pushSnapshot`, SNAP lines, the 200 cap) and the discovery record. Those stay exactly as they are; I extracted only what remained.
- **What remained in game3.js glue:**
  - the `LS` store (≈7211);
  - the standings record with its EE 4259 `startingOver` race guard (≈12707–12722);
  - `startNewGame`'s wipe (≈27533);
  - `saveGameNow`'s guarded standings write (≈29478);
  - `loadLocalSave`'s 12 straight-line restores (≈27274–27290).
- **Forks:** NOT-LOCATED. A search for `fork` in game3.js and persistence.js finds no fork mechanism in the tree, so nothing was extracted under that name.
- **Interaction with EXTRACT-1:** none in the code. The persistence code touches neither the sense-vocab seam nor any 1a/1b/1c table. The only overlap is a textual one in test3.mjs, where each branch adds a pin block before the final count line.

## Sites (new boundary → Nova facts)
| Machinery (persistence.js PERSIST-ENGINE) | Replaces (game3.js) | Nova fact kept in game3.js |
|---|---|---|
| `persistStore(storage)` | `const LS = { get, set }` | `() => localStorage` |
| `persistStandings(store, key, fresh)` → `record`, `update`, `write`, `disarm`, `disarmed` | `const standings = LS.get(...)`, `let startingOver`, the body of `recordStandings`, `saveGameNow`'s `if (!startingOver) LS.set(...)` | `STANDINGS_KEY`, `{ best: 0, daily: {} }`, the score/daily update, the zeroing |
| `persistWipe(storage, keys)` | `startNewGame`'s removeItem loop | `NEW_GAME_KEYS` |
| `persistRestore(store, data, plan)` | `loadLocalSave`'s 12 `LS.set` lines | `SAVE_RESTORE_PLAN` (order, defaults, the purse's `when`) |

**The standings race seam** (the b415 menu race: a writer firing in the removeItem → unload window must not resurrect `nova-phox-standings`):
- It is now `persistStandings.disarm()` plus `persistWipe()`.
- PIN-EX2-2 executes it directly in the engine.
- PIN-SR-1 to 3 (standings-race-pins.mjs) execute it through this tree's own glue: the interval writer and a late save, both inside the window.

## Behaviour preservation (the claim)
- PIN-EX2-4 runs demo368's own loadLocalSave as the reference, on five copies, and requires the same store, write order, reloads and note.
- The mutation check confirms it has teeth: each of three single-row plan edits fails it.
- The store semantics are executed in PIN-EX2-1: a missing key or unparseable value reads the default, a stored null stays null, and a throwing or absent storage never throws.

## Counts (my claim; the consumer re-runs)
- Pristine exo baseline: 4716 passed, 0 failed.
- This tree: 4723 passed, 0 failed, run twice. The 7 new checks are PIN-EX2-1 to 4, G, B and BG.
- No standing guard needed a re-pin: no byte guard covers persistence.js or the moved glue.
- Fail-on-baseline: demo368 FAILS PIN-EX2-1 to 4 by name and HOLDS PIN-EX2-G. PIN-SR-1 to 3 still FAIL by name on demo368, and PIN-SR-G holds.

## Baselines
- Used from the clone's builds/: demo306, 316, 320, 324, 326, 329, 330, 345, 363 and 368. None was missing.
- The hub was not touched.

## Not done (by discipline)
- No stamp, no staging, no awsbox.
- Jenkins and stress rung 4 were not fired.
- No browser automation. No MCP play server was available, so there was no live play-through. The bundle carries the PERSIST-ENGINE block once in the Full module and once in the Lite package.
- No permission prompt appeared.
