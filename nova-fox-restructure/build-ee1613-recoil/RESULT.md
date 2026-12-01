# F-GAME-96 — monster recoil + per-hit aggression — producer RESULT (EE 1613)

- **Item:** F-GAME-96 — Will: "include monster recoil when struck - they also get more aggressive per hit". Fixture F-GAME-96 in ACCEPTANCE-FIXTURES.md is the contract; design entry in DEV-LOOP-LOG (EE 1613 DESIGN, written before code).
- **Tree:** builds/demo130 on aletheia-core (~/nf-repo), copied from builds/demo126 (the EE 1603 ship tree; demo127/128/129 taken by the queued F-GAME-93/94/95 producers).
- **Branch / commit:** ee1613-recoil-aggression @ b3de164924ffb2a2ffdb7d52ae04f4f491a8bb38 — pushed, ls-remote verified. exo untouched (e0d4a6702e30dc715cc02b3fa868ee9129982868, ls-remote confirmed after push). No staging, no NF_SHIP_EE stamp (the tree carries the inherited NF_SHIP_EE:1603 token exactly once, as demo126 does).
- **Delta base:** demo126 @ e0d4a67 (exo head at dispatch, verified by fetch).
- **Footprint:** world.js + test3.mjs (+ build-regenerated _built_module3.mjs, index.html). game3.js NOT touched — both fox-strike paths already pass the striker's cell to strikeMonster. File lists of demo126 vs demo130 identical.

## Mechanism (as designed)

- **Recoil:** on a landed strike only (strikeMonster, past the brace/glance return, monster surviving), `_monsterStrikeRecoil(m, strikerCell)` kicks velocity away from the striker's cell via `_monsterStepBack` (new defaulted impulse parameter; the game3.js contact caller is unchanged). STRIKE_RECOIL_IMPULSE = 2.0 cells/tick, guardian x STRIKE_RECOIL_BOSS_FACTOR 0.5. The impulse writes no position — displacement is integrated by the shipped F-GAME-51 `_monsterMove`, so its constraint pass clamps every recoil step: F-GAME-44 fox-cell bubble, `_monsterPassable` ground-jump <= 3 (no walls/ledges), guardian confined to the Hall interior. Killing blow displaces nothing; the wisp is exempt (never engages/integrates; keeps its shipped recoilTicks flinch).
- **Aggression dials (named):** m.hitsTaken per landed strike; level = min(hitsTaken, AGGRESSION_MAX_HITS = 4) — the cap. (1) Accel rate: monsterAccelFor x (1 + 0.25 x level), x2.0 at cap. (2) Strike cadence: monsterActionInterval(kind, stage, hitsTaken) = max(3, base - stage - level); _fightTick passes m.hitsTaken. Read-back: monsterAggression(m) -> {hits, level, accelFactor, intervalCut}.
- **Dials refused (named):** engage range (would extend pursuit against F-GAME-42) and grudge persistence (already full AGGRO_TICKS refresh per landed hit).
- **Reset:** _disengage zeroes hitsTaken; guardian resets when its wheel sleeps stalk -> guard; death ends the fight (fresh spawns start at 0).
- **F-GAME-42 scoping (named):** escalation lives entirely inside the engaged fight — no engage/disengage/re-engage constant changes, no desired-velocity change; the range break still calls _disengage even while aggro burns, and that now also zeroes the escalation. Running away makes the fox safe exactly as ruled.
- **Ceilings:** no dial raises a desired velocity; _monsterMove's desired clamp and _monsterStepBack's post-kick clamp keep |v| <= 1.939275 (normal) / 3.16875 (hardcore) at every hit count — pinned at cap and past cap, both modes.
- **Untouched:** F-GAME-95's strikeFlinchTicks mechanism (not present in this base; nothing of its design is pre-empted — recoil adds physics state beside recoilTicks in the same strikeMonster landed path), all F-GAME-44 gates, guardian steering/state machine/rush (F-GAME-76 ground), ATTACK_ANIM_SCALE.

## Test evidence (hub-side, aletheia-core, evidence class: unit + build, read-back from the tree)

- Baseline (demo130 as copied, pre-edit): `node test3.mjs` 2121 passed, 0 failed.
- Final (committed tree, re-run after build): **2138 passed, 0 failed** (2121 + 17 new f96 pins): constants/ceilings; landed strike kicks velocity in the blow's direction with zero position write at the strike instant; next-tick displacement > 0.3 cells away; post-tick speed under ceiling; glance displaces nothing and counts no hit; accel + metric rise per hit (husk 0.5 -> 0.625 -> 0.75); cadence pure pins (floor 3, cap) + fight-clock scheduling (104 vs 102); accel cap x2.0 at/past 4 hits; |v| <= NORMAL ceiling at hitsTaken 99 across kick + 6 hunt ticks; hardcore kick reads the HARDCORE ceiling; hard-range disengage resets escalation; fleeing fox breaks pursuit within DISENGAGE_TICKS at full escalation and resets; recoil into a staged >3 ground jump never crosses (stays on passable ground); guardian impulse halved (1.0) and Hall-wall clamp holds over 6 driven integrations; wisp takes no impulse.
- `node --check` clean: world.js, game3.js, test3.mjs.
- `python3 build3.py` full build succeeds hub-side: index.html (Full) 6,490,174 bytes, narration 38 beats embedded, music 12 loops; _monsterStrikeRecoil present in _built_module3.mjs and index.html; NF_SHIP_EE:1603 exactly once (inherited token, unstamped by the producer).
- E2E is the consumer's Jenkins gate, not run here (standing rule).
- Played-path verdict is Will's on a carrying build — status BUILT-AWAITING-PLAYED-PATH.
