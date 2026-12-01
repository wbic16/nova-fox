# F-GAME-93 — F1 aggro diagnostic — producer RESULT (EE 1612)

- Fixture: F-GAME-93 (Will, EE 1610: "Include a diagnostic I can access by pressing F1 to display distance to active agro monsters.")
- Tree: **demo129** (copy of head tree demo126)
- Branch: `ee1610-f1-diagnostic`
- Commit: `af5036848044f4e1de2eb90784b7689cd59397eb` (ls-remote verified; exo untouched at e0d4a67)
- Delta base: exo head `e0d4a6702e30dc715cc02b3fa868ee9129982868` (fetched first; head had not moved)
- Worktree (hub, aletheia-core): `~/nf-f1diag-ee1610`

## Recon conclusions

- **Surface chosen: a plain DOM overlay in the page3.html/game3.js idiom (`#aggrodiag`, hudpanel dress), NOT the in-game test console.** The console (Backquote toggle, `nfCon` in game3.js; legs in cdp_test3.mjs) is a typed-command surface: while open, its capture-phase handlers swallow every keystroke out of the game and its output is a static print. The fixture needs a one-key toggle during play and a readout that refreshes live as things move. The overlay follows the `#nfconsole`/`#readout` precedent (hudpanel, monospace, not-in-fiction). `NOVA_FOX3.aggroDiag()` / `toggleAggroDiag()` expose the same rows to probes, in the state-export idiom.
- **F1 was free.** No binding in BIND (the remappable store), no note row (NUMBER_KEYS/LETTER_KEYS), no other keydown handler uses `"F1"` (the only prior "F1" text in game3.js was the unrelated F-1/F-2 contract naming). The build reserves it (`r.F1 = "is the aggro diagnostic key"` in RESERVED_BIND_CODES) so no remapped verb can take it, and the game keydown `preventDefault()`s it so the browser help default never fires.
- **Aggro model:** the game's own predicate, used by `battleStep` (game3.js) and the world tick (world.js `_fightTick` gating): a monster is actively aggro iff `m.engaged || m.aggro`, alive, in the fox's current realm. Strike sets `aggro=true, aggroTicks=AGGRO_TICKS` (+ pack share); engagement latches inside the engage radius and clears on the F-GAME-33 disengage. The guardian/boss rides the same flags (its fight ticks only while engaged||aggro), so it is included, with its `boss.state` named on its row.
- **Distance:** horizontal distance in **blocks** — the game's world units (1 cell = 2 blocks; `monsterWorldPos(m)` reads `(px ?? gx)*2+1 (+0.5)`) — from `state.pos` to `monsterWorldPos(m)`. Horizontal because the fight layer itself is 2D (stepFightEvents resolves on cell distance, with a separate height tolerance); blocks is the unit named in the readout header and on every row.

## Build

- `page3.html`: `#aggrodiag` overlay (hidden, hudpanel + monospace CSS in the nfconsole dress), `#aggrodiag-body`; help line gains "F1 the aggro diagnostic (distance to each aggro monster, in blocks)".
- `game3.js`: `aggroDiagRowsFor(monsters, realmId, foxPos, posOf)` (pure, dependency-injected — the pin-extraction idiom), `aggroDiagRows()` (live wrapper over `sub.monsters`/`state`/`monsterWorldPos`), `aggroDiagText()` (empty state: `no monsters aggro`; otherwise a count header + one `name #id -- D.D blocks` line per monster, nearest first, boss state appended), `renderAggroDiag()` (display none while off; re-renders text while on), `toggleAggroDiag(force)`. Refresh rides the frame loop beside `battleStep(now)`. F1 handled in the main keydown before binding capture; the console capture handler explicitly passes F1 through. `NOVA_FOX3.aggroDiag` / `toggleAggroDiag` handles added.
- `test3.mjs`: 13 new F-GAME-93 pins (below).

## Test evidence

- Baseline on the unmodified demo129 copy: **2121 passed / 0 failed** (matches the briefed demo126 lineage count).
- Final: **2134 passed / 0 failed** — +13 new pins, all green:
  - Behavioural (the game's own `aggroDiagRowsFor`/`aggroDiagText` extracted and run on a staged set): listed set equals the aggro set (idle, other-realm and dead excluded; staged expectation [guardian, surface, flicker]); displayed distances match computed positions under the monsterWorldPos formula; nearest-first sort + boss state named; moving the fox changes displayed distances (live, not a snapshot); empty set when nothing is aggro + plain empty text; readout text names monster, id, distance in blocks.
  - Source/wiring (stated as such): F1 toggle with preventDefault before binding capture; F1 reserved against remapping; quoted `"F1"` occurs only at its two diagnostic sites; frame refresh beside battleStep + nothing rendered while off; console capture handler never swallows F1; overlay present hidden in page3.html + help line; NOVA_FOX3 handles present.
- `node --check` clean on game3.js and test3.mjs.
- Full build: `python3 build3.py` succeeds — `index.html (Full): 6485854 bytes (module 6418828 bytes)`; built index.html verified to contain the diagnostic (aggrodiag ×7, aggroDiag ×11). NF_SHIP_EE unchanged at 1603 (no stamp by the producer).

## Delta footprint (vs copied head tree demo126)

Exactly 5 files differ, all inside `builds/demo129/`: `game3.js`, `page3.html`, `test3.mjs` (source) + `index.html`, `_built_module3.mjs` (build3.py outputs regenerated from those sources). The commit adds only `builds/demo129/`; demo126 and every other tree untouched. Nothing staged, awsbox untouched, exo not pushed.

## Deviations / notes (named plainly)

- **Tree number:** demo127 was THE MOSS (as briefed); demo128 was free at first scan but was claimed by a parallel producer (`~/nf-hpbars-ee1610`, the F-GAME-94 line) before my worktree was created — my setup check caught the collision and I took the next free number, **demo129**, re-verified free across all hub worktrees, the repo builds/ dir and remote branches at creation time.
- **TOUCH_UI:** I initially added `#aggrodiag` to the TOUCH_UI exemption string; that broke the pre-existing pin `touch: TOUCH_UI exempts the console and the panels of its class` (it matches the literal string). I reverted it: the diagnostic is a buttonless readout, and HUD text is deliberately not touch-exempt in this codebase (the TOUCH_UI comment keeps the drag surface the whole screen, HUD text included). No pin was edited to accommodate the change.
- **First pin run** showed 3 failures in my own new pins (staged-distance arithmetic in the pin, a moved-fox coordinate in the pin, and a quoted-`"F1"` occurrence count in the pin — the reserve site is the `r.F1` property form). All three were pin-expectation errors, corrected against the staged geometry/source; the implementation did not change. Final run is fully green, stated above.
- Hub was heavily contended during this build (load average ~68–86, ~10 concurrent test3 processes from parallel producers); unit runs took minutes instead of seconds. No result above rests on a partial run — every count quoted is from a completed run's final tally.

## MR text (for the coordinator to append to DEV-LOOP-LOG.md)

```
### MR — F-GAME-93: F1 aggro diagnostic (EE 1610, producer, chat line)
- Item: F-GAME-93 — Will (EE 1610): "Include a diagnostic I can access by
  pressing F1 to display distance to active agro monsters."
- Tree: demo129 (copy of demo126). Branch: ee1610-f1-diagnostic.
  Commit: af5036848044f4e1de2eb90784b7689cd59397eb (pushed, ls-remote
  verified; exo untouched at e0d4a67).
- Delta base: e0d4a6702e30dc715cc02b3fa868ee9129982868 (exo head, EE 1603
  stamp; fetched first, unmoved).
- Footprint (vs demo126): 5 files, all in builds/demo129/ — game3.js,
  page3.html, test3.mjs + build outputs index.html, _built_module3.mjs.
- What: F1 toggles a plain hudpanel readout (#aggrodiag) listing every
  monster the game believes is aggro on the fox — alive, this realm,
  engaged||aggro (the battleStep/world-tick predicate; the guardian/boss
  included, boss state named) — each with its live horizontal distance
  in blocks (game units, 1 cell = 2 blocks) from monsterWorldPos,
  nearest first, refreshed on the frame beside battleStep. F1 again
  hides it; nothing shows while off; empty state reads "no monsters
  aggro". Chosen surface: DOM overlay in the page idiom, not the test
  console (a typed-command surface that swallows keystrokes while open
  and prints statically). F1 was bound to nothing; it is now reserved
  against remapping, its browser help default is preventDefaulted, and
  the console capture handler passes it through. NOVA_FOX3.aggroDiag /
  toggleAggroDiag expose it to probes.
- Tests: baseline 2121 passed / 0 failed -> final 2134 passed / 0 failed
  (+13 F-GAME-93 pins: aggro-set equality, distance correctness, live
  update, empty state, toggle/reserve/no-interference wiring). node
  --check clean. Full build3.py build succeeds (index.html 6,485,854
  bytes; diagnostic verified present in the built artifact).
  NF_SHIP_EE unchanged (1603); nothing staged.
- Bar: Will's played verdict on a carrying build.
```
