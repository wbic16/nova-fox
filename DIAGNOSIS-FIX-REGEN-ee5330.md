# DIAGNOSIS — FIX-REGEN (EE 5330): automatic health regen (F-GAME-149)

Producer: claude-ashfall-haven (Opus, claude-opus-5-5). Branch `ee5330-fix-regen` off exo c0c98018878c080093b0539234145fcc57f52cde (exo had not moved at fetch).
Will (2026-12-16 21:28 CST, verbatim): "need automatic health regen". The mechanic is Will's ruling. **Every number below is DERIVED: I proposed it, Will did not rule it.** If Will rules a rate or delay, it replaces mine.

## 1. The health model as found (builds/demo369/game3.js, exo c0c98018)

- **State.** `state.hp` / `state.maxHp`, both start at 20 (state literal). Health is in integer HP; one heart is 2 HP.
- **Damage.** Every source goes through `hurtPlayer(amount, fromPos, why, author)`. The callers are:
  - monster contact and strikes;
  - fall damage (`fallDamageFor`, F-GAME-135);
  - the MP `mpHurt` hook.

  `hurtPlayer` checks, in this order:
  1. the invulnerability / dead gate;
  2. the Arrival ward, `isWarded()` (no damage at Arrival);
  3. the Ward Charm charge spend.

  Then it runs `state.hp -= amount` and sets `invulnUntil = now + 1200`, giving 1.2 s of post-hit invulnerability.
- **Death band.** At `state.hp <= 0`: `state.dead = true` and BEAT-death plays. After 900 ms, hp is set to 10 and the player either respawns at Arrival, or, in Hardcore (`identityOnDeath`), gets Joy's rescue at the Workshop. While `state.dead`, `animate()` skips `updatePlayer`.
- **Healing today.**
  - The Muffin heals +2 HP (`MUFFIN_HEAL = 2`, world.js; consumed in game3.js).
  - Completing the quest restores full HP.
  - In MP, an ally heal applies `verdict.heal` (`mp.lastHeal`).
  - New game and reset restore full HP.
  - There is no passive recovery: a damaged fox stays damaged until an item, the quest or death.
- **Display.** `syncHud()` draws 10 hearts (full, half or empty from hp) and the text "HP x / y". A low-HP white wash (`lowHpWhite`) also shows.
- **Hardcore.** `identity.hardcore`. It differs only in death, which burns the chosen home and triggers Joy's rescue (identity.js `applyDeath`), and in the monster ceiling mode (`setMonsterCeilingMode("hardcore")`). There is no Hardcore-specific health code.

## 2. The change (game source)

- **`regenStep(s, nowMs, dtMs, hardcore)`** is pure: no DOM, no clock. It returns the new `{hp, acc}`. It sits just above `hurtPlayer`, next to the DERIVED constants.
- **`regenTick(now, dt)`** is the glue. `animate()` calls it every frame with `if (!state.dead) regenTick(now, dt);`. When hp moves, it calls `syncHud()`, so the hearts and "HP x / y" rise. That is the game's own idiom: no toast, no tutorial text.
- **`hurtPlayer`** gains one line after the subtraction: `state.lastHurtAt = now;`. It is reached only by landed hits, after the ward and invulnerability returns.
- **Dead is dead.** `regenStep` returns hp unchanged while `s.dead` or `hp <= 0`. The 900 ms death band, the respawn at 10 HP and Joy's rescue are untouched. Health also never goes above maxHp.

## 3. DERIVED rate, delay and reasoning

| Constant | Value | Why |
|---|---|---|
| `REGEN_DELAY_MS` | 6000 | Regen starts only 6 s after the last landed hit, five times the 1.2 s invulnerability window. Every landed hit restarts the clock, so a fox still trading blows never regenerates mid-fight. Combat pressure (monster contact, the guardian's telegraph and exposed rhythm) is unchanged; regen helps between fights, not during them. |
| `REGEN_STEP_MS` | 4000 | +1 HP (half a heart) every 4 s once the delay has passed: 0.25 HP/s. The 10 HP of a respawn back to 20 takes 40 s; a full bar from 1 HP takes about 82 s. One Muffin (+2) equals 8 s of rest, so the Muffin keeps its value as an instant heal in a fight. |
| `REGEN_STEP_MS_HARDCORE` | 8000 | Hardcore regenerates at half rate after the same delay, so the mode stays harder. It is not a no-regen trap: the fixture asks for regeneration in play, and Hardcore's real stakes already live in death (the home burn). |
| `REGEN_DT_CAP_MS` | 250 | One frame banks at most 250 ms. `animate()` already clamps dt to 0.1 s; this keeps the pure step safe on its own. |

Over the pin's span (hit at t=0, 6/20 HP, no item): after 60 s normal mode is at 19 HP and Hardcore at 12 HP.

## 4. Pins (fixregen-pins.mjs; both copies, branch root and builds/demo369; test3.mjs section FIX-REGEN)

- **PIN-REGEN-1 (regen).** 6/20 HP, last hit at t=0, no item. Health rises over the named span 0..60 s (6 → 19).
- **PIN-REGEN-2 (no-resurrect).** From the dead state (hp 0 dead; hp −3; Hardcore dead), health never rises over 120 s.
- **PIN-REGEN-3 (combat pressure).** No gain inside the 1.2 s post-hit window. A fresh hit restarts the delay. Health is capped at maxHp.
- **PIN-REGEN-4 (wiring).** `hurtPlayer` stamps `lastHurtAt`, `animate` calls `regenTick`, and `regenTick` calls `syncHud`.
- **PIN-REGEN-5 (Hardcore).** Hardcore regenerates, but no faster than normal mode.
- **PIN-REGEN-G (guard, baseline-invariant).** Checks only shipped code that predates the change: the `hurtPlayer` subtraction, the death band (dead, respawn at 10), the Muffin heal line, and the hearts "HP x / y" line.
- **PIN-REGEN-B / BG.** Per the test3 convention, compared against `../demo368`.
- **Mutation checks.**
  - With the heal removed (`hp += 0`), legs 1, 3 and 5 fail.
  - With the dead/hp gate removed, leg 2 fails.

## 5. Baseline evidence — demo368 NOT-LOCATED

demo368 (and demo363) are absent on this node (claude-ashfall-haven). The siblings present are demo306, 316, 320, 324, 326, 329, 330, 331 and 345; demo356 is empty. The hub (aletheia-core) is down and was not used. So PIN-REGEN-B reports "baseline present … false" here, and stage 2 must run B/BG against real demo368.

The same pin module was run directly against two stand-ins:

| Tree | Legs 1-5 | G |
|---|---|---|
| **pristine exo c0c98018** (`git show origin/exo:builds/demo369/game3.js`) — named as the substitute | all FAIL by name | PASS |
| **demo345** | all FAIL by name | PASS |

## 6. Suite (claim)

- **Pristine exo c0c98018** (scratch worktree, same sibling baselines): **4594 passed / 79 failed**.
- **This tree:** **4600 passed / 80 failed, twice, with identical failure lists.**
  - The +6 passes are PIN-REGEN-1..5 and G.
  - The +1 failure is `PIN-REGEN-B: the baseline tree demo368 is present`, which fails because the baseline is missing, not because of a defect.
  - No other failure differs from pristine.
- **Guard collision, fixed without loosening the guard.** The first run tripped F-GAME-135 P9, which reads only the first 2600 characters of `hurtPlayer`. A longer commented hook line pushed the death branch's `}, 900);` past that window. I shortened the hook to the bare `state.lastHurtAt = now;`, moved the comment into the REGEN block, and left P9 untouched. P9 passes.

## 7. Contract items

- `node --check` passes on game3.js, test3.mjs and fixregen-pins.mjs (both copies).
- lite.html was regenerated with `python3 build3.py --lite` (index.html and `_built_module3.mjs` were regenerated by the same build).
- `NF_SHIP_EE:4517` appears exactly once in lite.html, unstamped.
- No stage, no stamp, no awsbox, no deploy. No Jenkins e2e or stress rung fired.
- No browser automation. No MCP play-server session was run, so the played verdict is open.
- No platform permission prompt appeared.
- F-GAME-149 closure needs Will's played verdict on a build carrying this change; this item is the change, not a verdict.
