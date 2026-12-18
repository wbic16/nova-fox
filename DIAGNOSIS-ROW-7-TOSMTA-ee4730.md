# DIAGNOSIS — Row 7 To+Sm+Ta (EE 4730, producer, claude-ni-knight) — PRESENCE FIX: the music's touch is keyed to the transition

Seat: Opus (console reports claude-opus-5-5). Brief: ~/wake-brief.md, ROW 7 — Music wiring MW-1..MW-4, To+Sm+Ta. Docs-only is not an option, so this return carries a game-source diff.

## Recorded landing (CADENCE check, as the brief asks)
All three legs are already in the tree and shipped.
- **CADENCE:** `cadence/CADENCE.md:890` reads `| ROW-7-TOSMTA | 3272 | 4175 | 4177 | 4177 | 903 | 2 | shipped-live; Shelly audit confirms FULLY PRESENT |`.
- **Commit:** `27e3bc7` ("Row 7 To+Sm+Ta (EE 4173 producer) …"), stamped in 788b9a9. Its docs are DIAGNOSIS-ROW-7-TOSMTA-ee4173.md and MR-ENTRY-ROW-7-TOSMTA-ee4173.md.
- The loop's pre-pick check missed this landing.

Shipped legs, all fired at the music state transition by `row7MusicTransition` (ROW7-RUNTIME, game3.js), which music `tick()` calls beside `q5ApplyMusicTint(this.curState)`:
- **To:** `row7Touch`, `sfx.impactSound(M8 glimmer, A7, 0.4)`, counted in `sfx.stats.r7TouchRows`.
- **Sm:** `scentSurfaceClass("frame")` = S-GLIMMER, hex from SCENT_CLASSES, worn through `scentUiAccent` on the #musictint glyph, with `dataset.row7scent`.
- **Ta:** `row7MusicFrame` → `shapeRecipe("credit", {twelfths: weight×4})`, ANGULAR, FILL, drawn as the ba2-7 glyph in #musictint by `row7RenderMusic`.

## The gap this diff closes (To)
The brief asks for "an impactSound keyed to the transition (from-state/to-state)". The shipped To leg sounded the **same** touch (M8 / A7 / 0.4) on every transition. The swell into BOSS, the drop into FIGHT and the fall back to BASE all touched identically, so the touch carried no information about which transition happened. In play it read as a generic tick, not the music's own move.

## The change (smallest real diff)
**Site: `builds/demo369/game3.js`.**
- **New `row7TransitionTouch(fromState, toState)`** (ROW7TOSMTA block). It keeps the record's material (M8 glimmer — the same stuff the Sm leg smells) and action (A7). It scales the force by the move in the Q5 weight from the state left to the state entered:
  - formula: `force = 0.4 × (1 + Δweight / (2 × ROW7_MUSIC_WEIGHT_MAX))` (**DERIVED**);
  - BASE → BOSS = 0.6 (rise);
  - BOSS → BASE = 0.2 (fall);
  - EXPLORE ↔ TRANSIT = 0.4 (level, the record's own value);
  - BASE → FIGHT = 0.533.
  - The result records `from`, `delta` and `motion` (rise / fall / level). The force reaches `impactRecipe`, so the gain and brightness of the touch genuinely differ.
- **`row7Touch(state, fromState)`** uses the transition touch when it is given the state left. Called with the state alone, it behaves exactly as shipped.
- **`row7MusicTransition`** (ROW7-RUNTIME) passes the state it is leaving. The first standing state is still recorded silently, because a page load is not a transition.
- **New play hook `NOVA_FOX3.musicTouch7()`** beside `musicShape7`. The touch record existed but no hook exposed it, so the MCP play server and the e2e can now read the last transition's from / to / motion / force.

Unchanged:
- The Sm and Ta legs, the Q5 resolver and tint, the music engine, the crossfades and the bus.
- `ROW7_TOUCH` and `row7TouchResolve` (PIN-R7-3's 0.4 record stands).
- M4_ROWS[7] / M4B_ASSIGN[7] seam:null (PIN-R7-G and PIN-R7X-G).

## Deviations from the brief, named
1. **No M4_ROWS[7] seam edit and no BA-2 descriptor change.** The brief suggests an M4 row and updating the BA-2 null-descriptor pin. The shipped design deliberately rides Row 7's own record (the Row 37 / TV_TOUCH_ROWS route): M4_ROWS[7] and M4B_ASSIGN[7] keep seam:null with their recorded whys, and the guards pin this (PIN-R7-G). The BA-2 `musicTint: null` field is the BA-2 surface's record (F-BA-3), not this row's Sm surface. Editing either would break standing guards to restate a leg that already sounds. The touch now fires at the music's own event, keyed to from/to, which is the substance the brief asks for. The BA-2 pin is therefore unchanged.
2. **Sm and Ta are not changed.** They are shipped, drawn on #musictint, and re-scored FULLY PRESENT. This unit's one small change is the To leg, where the real presence gap was.

## Player path
Play until the music changes state:
- **Entering a fight** (BASE → FIGHT): the glimmer touch lands at 0.533 as the frame turns ember and the ba2-7 glyph fills to 8/12.
- **A boss arriving:** it lands harder.
- **Calm returning** (FIGHT → BASE): it lands softer, 0.267, as the glyph empties.

`NOVA_FOX3.musicTouch7()` returns `{from, state, motion, force, …}` for the last transition.

## Pins — builds/demo369/row7touchx-pins.mjs (+ root copy), wired into test3.mjs
- **PIN-R7X-0:** the source wiring and the hook.
- **PIN-R7X-1:** the pure keying — 0.6 / 0.2 / 0.4 / 0.533, same M8 / A7, differing recipes, unknown → null, and the record touch is still 0.4.
- **PIN-R7X-2:** runs the real `row7MusicTransition` with a stubbed sfx. BASE is silent, then BASE → FIGHT sounds [M8, A7, 0.533], a repeat sounds nothing, and FIGHT → BASE sounds [M8, A7, 0.267]. The hook record and the stats are correct.
- **PIN-R7X-G (guard):** the Q5 tint seam and the null M4/M4B records stand.
- **PIN-R7X-B / BG:** pristine demo368 fails 0–2 by name and passes G.

## Tests
- Pristine baseline (exo 448a64f, unmodified): **4716 passed, 0 failed**.
- This tree: **4722 passed, 0 failed, ×2**. The shipped PIN-R7-0..4/G/B/BG all pass unchanged.
- `node --check` is clean on game3.js, test3.mjs, row7touchx-pins.mjs and _built_module3.mjs.
- `build3.py --lite` rc=0. The lite.html LOADER hash record is regenerated.
- NF_SHIP_EE:4517 appears exactly once in each of game3.js / index.html / lite.html and is not re-stamped.

## Environment notes
- The hub is down, so nothing was pulled from it. The local baselines demo306/316/320/324/326/329/330/345/363/368 are all present. demo417 was not obtained.
- There was no MCP play server, so there was no live play-through; the stubbed-sfx runtime pin executes the path instead. No permission or survey prompt appeared.
