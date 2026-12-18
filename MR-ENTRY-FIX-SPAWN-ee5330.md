# MR-ENTRY — FIX-SPAWN (EE 5330) · F-GAME-147

Branch `ee5330-fix-spawn` off exo c0c98018 · producer claude-rock-mountain · Component 1 World & realms

**Will:** "way too busy at the spawn point" (2026-12-16 21:28 CST).

**The change:** a calm space around the spawn. The Arrival calm is Chebyshev 7 blocks around Nova Prime's Arrival (8,8). DERIVED: it is the code's own Arrival clearing, and the givers' written placement rule already required it. Eight standing things inside it moved out; nothing was removed:

| Member | Moved |
|---|---|
| Claude | (4,8) → (-3,8) |
| Status board | (4,11) → (-3,11) |
| Emi | (8,12) → (8,19) |
| Telling door and the Bard | (13,10) → (14,-1) |
| Penelope | (13,12) → (16,-1) |
| Small Sword | (11,10) → (17,15), on the path to the shaft |
| Star Lance | (15,12) → (20,17), on the path to the shaft |

Relations are kept: Claude stays in the board's column, the Bard stays on the door's cell, and Penelope stays beside the door. Every spot is reachable on foot and on level ground. The Arrival → shaft → Unexpected Hall beat is unchanged.

**Files:**
- **Source:** world.js (`ARRIVAL_CALM_CHEB`, `arrivalCalmClear`, `ARRIVAL_FIXTURES`, two `ITEM_SPOTS`), questgivers.js (four placements), game3.js (board and door read `ARRIVAL_FIXTURES`).
- **Pins:** spawncalm-pins.mjs (×2).
- **Harness and re-pins:** test3.mjs (harness plus named re-pins), grain-pins.mjs, sleep-pins.mjs, ba3-pins.mjs (`restoreSpawnCalm` re-pin), cdp_test3.mjs and probe-features.mjs (door and lance spots).
- **Regenerated:** _built_module3.mjs, index.html, lite.html.

**Pins:** PIN-SC-1..4 and G pass here. On pristine exo and on the demo368 stand-in, legs 1–4 fail by name and G passes. demo368 is absent on this node; see the DIAGNOSIS.

**Suite:** 4597 passed, 81 failed ×2, against pristine 4592 passed, 80 failed. The only added failure is PIN-SC-B, the missing-baseline report.

**For the consumer:** F-GAME-147 closes on Will's played verdict only. Two things were seen and not changed: the first-seconds stack of cards and lines, and the Hall beacon's undefined y (game3.js:19473). See the DIAGNOSIS.
