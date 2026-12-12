# MR ENTRY — STANDINGS FIX (b415 menu race) — EE 4259, 2026-12-12

Producer branch: `ee4259-standings-fix`, base `origin/exo` 0870f112f919c68e9430546202acecb872367e9d (pinfix2 FF).
Scope: `builds/demo369/game3.js` (game-side fix), its rebuilt outputs (`_built_module3.mjs`, `index.html`, `lite.html` — rebuilt with `python3 build3.py --lite`, built diff mirrors the source edit exactly, NF_SHIP_EE:4213 unchanged), and the harness rider in `builds/demo369/cdp_test3.mjs`. No other files.

## Diagnosis cite

EE 4257–4258 diagnosis (`diag-menu-b415-ee4256/RESULT.md`, esp. §5): Jenkins b415's `menu: confirming starts over` failure is a latent pre-existing race, not a regression and not a pinfix2 effect. `startNewGame()` (game3.js:26832 at 0870f11) removes the 14 NEW_GAME_KEYS then `location.reload()`, but the old document's standings writers can fire in the removeItem → unload window and resurrect `nova-phox-standings` with the old in-memory pinned best. Writers: `recordStandings()` (12029; callers: daily-claim 19220, `syncHud()` 25186, and the anonymous 5 s interval at 30242 `setInterval(() => { ecoTick(); recordStandings(); syncHud(); }, 5000)` — handle NOT stored, so it cannot be cleared by handle) and `saveGameNow()`'s direct LS.set (28623). Once resurrected, the fresh boot loads and keeps re-writing the pin — the failure is stable for the run, intermittent across runs (pass b413, pass b414, fail b415).

## The exact fix (mechanism chosen, and why)

Flag + zeroing together — the smallest change that provably closes the window for every writer, including the anonymous interval (which cannot be cleared by handle, and whose callback reaches standings only through `recordStandings()`/`syncHud()` → `recordStandings()`):

- A module-level `let startingOver = false;` beside `standings`, with `recordStandings()` returning immediately when it is set. This alone makes any in-window `recordStandings()`/`syncHud()` call a no-op.
- `startNewGame()` sets `startingOver = true;` FIRST, then zeroes the in-memory record (`standings.best = 0; standings.daily = {};`) BEFORE the removeItem loop — so even a writer that somehow bypassed the flag would land harmless zeroed values, never the pinned best.
- `saveGameNow()`'s direct standings write is guarded with the same flag (`if (!startingOver) LS.set(...)`) — a one-token change, no sprawl. `loadLocalSave` is untouched (a file-load path; nothing in the wipe window invokes it, and a new game is not in progress there).

## Rider (harness)

In `builds/demo369/cdp_test3.mjs` ONLY, the confirming menu check now captures `menuDiag3` (post-reboot parsed `lsBest` and `saveJson().name`) and passes a detail string in the diag1/diag2 style: `rebooted=${rebooted} lsBest=${menuDiag3.lsBest} name=${menuDiag3.name} pin=${menuPin}`. The check's condition is unchanged (same three conjuncts, same values). No other harness behavior changed; the flute section is NOT touched in this branch.

## Composition note — flute fix is separate

The merge-ready flute fix `ee4255-harness-flute-fix @ 0e3739fbee30ff0c99bb52667428925862e2c301` is a SEPARATE branch based on the same exo 0870f11. It also edits `builds/demo369/cdp_test3.mjs`, but on a different section (the flute leg, ~line 1639) than this branch's rider (the menu block, ~line 4251). The consumer must compose BOTH branches; neither contains the other.

## Verification

- `node --check` clean on game3.js, cdp_test3.mjs, and the rebuilt `_built_module3.mjs`.
- Standalone race check (static ordering on the real game3.js + mocked-localStorage logic simulation mirroring the patched functions): ALL PASS — flag set and best zeroed before removeItem; pre-wipe recordStandings writes the pin (premise); after the wipe the key is absent and an in-window recordStandings does NOT resurrect it. Evidence class: static + logic simulation, not an in-browser run.
- Unit suite (`node test3.mjs` from the `builds/demo369` layout, all 10 baselines + demo369 present as siblings): 4664 passed, 0 failed — exactly the count at exo 0870f11. No unit pins added, adjusted, or re-pinned.
- No Jenkins fire, no stamp, no deploy, no Gumroad, no wiki in this producer item.

## Jenkins authorization warning

Do NOT blind-refire on unchanged code was the diagnosis warning — this branch changes the code. A new Jenkins refire for Row 75 still needs a NEW authorization (the EE 4230 single refire was consumed by b415); this producer item does not carry one and did not fire Jenkins.
