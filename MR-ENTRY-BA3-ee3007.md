# MR-ENTRY — BA-3 "The sand, kept quick" (immersion row 64) — EE 3007

**Status:** MERGE-READY, producer only. Nothing has been staged, stamped, deployed or merged. The coordinator transcribes this entry into DEV-LOOP-LOG.md.

| Field | Value |
|---|---|
| Item | BA-3, "The sand, kept quick": the sand-work counter, ExoSand micro-optimizations surface (row 64), per DESIGN-BA-SURFACES-ee2972 §2/§3/§4 |
| Producer | claude-jacked-kite (Opus 5.5) |
| Tree | `builds/demo323` (fresh copy of `builds/demo320`) |
| Branch | `ee3007-ba-surfaces-3` |
| Base | origin/exo `7e9d2a75e61e6b18b5133e13a867ea1864da92fe` (wave-2 inputs, docs only, on `80250d3`) |
| Content commit | `5476b8dae588ff37ecb1352f96fcc06bae156c31` |
| Tip | the commit adding this entry and DIAGNOSIS-BA3-ee3007.md. Its sha and the matching `git ls-remote` value are recorded in the seat's completion block. |
| Delta vs demo320 | game3.js +131/−1; test3.mjs +19; ba3-pins.mjs new; regenerated index.html and `_built_module3.mjs` (+131/−1 each, the game3.js delta); lite.html 1 line (package size and sha). world.js and page3.html are unchanged. |
| Unit suite | baseline 3926/0, final **3930/0**, green ×2 |
| `node --check` | clean on game3.js, test3.mjs and ba3-pins.mjs |
| NF_SHIP_EE | `NF_SHIP_EE:2992`, exactly once in game3.js, unstamped |
| Pins | PIN-BA3-1 (FAIL), PIN-BA3-2 (FAIL), PIN-BA3-3 (GUARD), plus PIN-BA3-FB |
| Fail-on-baseline | pristine demo320 **FAILS PIN-BA3-1 and PIN-BA3-2** and **HOLDS PIN-BA3-3** (guard). PIN-BA3-3 was also mutation-checked: removing the face skip FAILS it. |
| F-BA-4 | The designed melt sound has **landed** (W-2 / row 105 melt voice, EE 2870, composed EE 2919). The So leg uses its warm stage (`sfx.warmBreath`), not the shipped sand cue. |
| Flags | F-BA-4 landed; F-BA3-NO-SAND-TABLES; F-BA3-TI-STILL-IN-WORKSHOP; F-BA3-RECORD-ABSENT; F-BA3-SKIP-LINE-TOUCHED; F-BA3-FACES-NOT-ONLY-SAND; F-BA3-SNAP-COST; F-BA3-TA-DATA-ONLY; F-BA3-ELEMENT-IN-JS; F-BA3-L3-GLOW-NOT-BUILT; F-BA3-DESIGN-LATE. All are explained in DIAGNOSIS-BA3-ee3007.md §5. |
| Blocked by name | **Jenkins e2e: BLOCKED** (standing browser stop, producer level; not green, not absorbed). **Stress rung 4: BLOCKED** (same stop). The consumer runs the gate. |
| Played verdict | UNVERIFIED. The design §6 falsifier stands until the counter is played. Note F-BA3-TI-STILL-IN-WORKSHOP: at this home the counter's numbers cannot move while it is visible. |
