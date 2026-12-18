# DIAGNOSIS — Row 84 Sm (EE 4728, producer, claude-ni-knight) — PRESENCE FIX: the struck Bouncer's halo is row 84's own

Seat: Opus (console reports claude-opus-5-5). Brief: ~/wake-brief.md, ROW 84 — F-GAME-122 the Bouncer can be attacked, Sm, with Will's EE 4728 addendum: "docs only is not a fucking option". The return carries a game-source diff that strengthens the leg's player-visible presence.

## Starting state
- **The leg exists.** Row 84's Sm leg shipped live at EE 3896 (`cadence/CADENCE.md:807`, "shipped-live; row 84 FULLY PRESENT"; commit `31015dd`, EE 4068). At a landed strike on the Bouncer, `row84StruckScent` (fired from `m5LandedStrikeRows`) arms the flash, and `row84StepHalo` (in `syncBouncer`) draws an additive S-METAL #ffa726 halo at the struck body: GROK-1B tier 0.75, 450 ms, SHRINK frame.
- **But it was not reading as its own.** Row 55's generic struck halo (`row55StruckStrike` / `row55StepHalo`, EE 3996) fires at every landed strike on every kind, including the Bouncer. It uses the same class (the kind's own, S-METAL), tier 0.6 and 700 ms, and a wider steady disk. So every landed Bouncer strike drew two additive brass sprites on one body at once:
  1. **Over the cap:** the brightness stacked past GROK-1B's halo cap, SCENT_HALO_CAP 0.85. Measured with the real scentHaloK: 0.85 at 2 blocks, 1.012 at 3 blocks, 1.30 at 5, and 1.35 at 8+. Brightness tells the player how much smell there is, so a doubled halo overstates it.
  2. **Masked shrink:** Row 55's wider, non-shrinking disk covered Row 84's own SHRINK (the flash's Ta/Ti read), so Row 84's flash was not distinguishable at its own event.

## The change (smallest real diff)
**Site: `builds/demo369/game3.js`, `row84StepHalo(m, mesh, now)` (ROW84-RUNTIME block), after the row's own halo is drawn.**
- `if (u.row55Halo) u.row55Halo.visible = false;` — while Row 84's flash is live on the struck Bouncer, Row 55's halo on that body yields.
  - Row 55's step runs first in each frame (the halo block in `syncMonsterMeshes`) and `syncBouncer` runs after, so the yield is this one line. **Row 55's code is untouched.**
  - Once Row 84's 450 ms flash is spent, Row 55's own 700 ms flash shows its tail as before.
  - Every other kind is unaffected, because `row84StepHalo` only runs for the Bouncer.
- `row84StruckLast` records the drawn state: id, kind, class, hex, k, age, SHRINK frame and the yield.
- New play hook `NOVA_FOX3.struck84()` beside `chirp83`. Row 84 was the only one of rows 82/83/85/88 with no in-play read, so the MCP play server and the consumer's e2e can now observe the leg directly.
- **No new class, colour, timing, light or sound.** The S-DANGER heat is untouched (PIN-R84-G stands), and the halo cap, tier and window are unchanged.

## Player path
Attack the Bouncer and land a strike. The struck body flashes one brass S-METAL halo: Row 84's own, shrinking as it fades over 450 ms beside the red hit-heat. It is no longer a doubled, over-bright brass blob. For the last 250 ms of Row 55's window its own fade is visible. `NOVA_FOX3.struck84()` returns the halo as drawn.

## Pins — builds/demo369/row84yield-pins.mjs (+ root copy), wired into test3.mjs
- **PIN-R84Y-0:** the yield line and the hook are in place.
- **PIN-R84Y-1:** runs the real `row84StepHalo` (fake THREE) on a Bouncer whose Row 55 halo is lit. At rest it is untouched. At the strike and mid-flash Row 84 shows and Row 55 hides, and the record is correct. After the flash Row 55's tail is back.
- **PIN-R84Y-2:** the brass drawn at the strike stays ≤ 0.85 at every distance from 0.5 to 16 blocks, and the pre-fix stacked sum is shown to exceed it.
- **PIN-R84Y-G (guard):** bouncer = S-METAL #ffa726, cap 0.85, S-DANGER is a state class.
- **PIN-R84Y-B / BG:** pristine demo368 fails 0–2 by name and passes G.

## Tests
- Pristine baseline (exo 448a64f, unmodified): **4716 passed, 0 failed**.
- This tree: **4722 passed, 0 failed, ×2**. All existing Row 84 pins (PIN-R84-0..5/G/B/BG, PIN-R84T-*) and every Row 55 pin pass unchanged.
- `node --check` is clean on game3.js, test3.mjs, row84yield-pins.mjs and _built_module3.mjs.
- `build3.py --lite` rc=0. The lite.html LOADER hash record is regenerated (game source changed).
- NF_SHIP_EE:4517 appears exactly once in each of game3.js / index.html / lite.html and is not re-stamped.

## Environment notes
- The hub is down, so nothing was pulled from it. The local baselines demo306/316/320/324/326/329/330/345/363/368 are all present. demo417 was not obtained.
- There was no MCP play server, so there was no live play-through; the fake-THREE runtime pins exercise the draw path instead. No permission or survey prompt appeared.
- This branch also carries my earlier docs-only commit (3b2d25b), which these docs supersede. The branch head is the diff.
