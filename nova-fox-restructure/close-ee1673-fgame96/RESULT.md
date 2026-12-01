# CLOSE EE 1673 — F-GAME-96 monster recoil + per-hit aggression (shipped EE 1630, demo141) — RESULT

## Verdict: ALL-MATCH

No mismatches. All verification groups match the EE 1630 ship record, with expected supersessions / lineage notes (hub exo and awsbox staging now carry EE 1665; webroot still EE 1654; stamp/land not ancestors of origin/exo due to the EE 1634 ION CANNON fresh-repo import — none are mismatches).

- **Verification EE (hub-side): EE 1673** — computed on aletheia-core at 2026-11-30 03:06:06 CST (unix 1796029566; EE = floor((1796029566−1795327200)/420)+1 = 1673).
- Evidence class: **read-back**. Evidence: `verify.out`, `verify2.out`, `hub-verify.sh`, `hub-verify2.sh`, `run-verify.sh` in this directory. Read-only throughout: no edits to any repo, no commits, no pushes, no Jenkins triggers, no staging, no stamping, no awsbox writes.

## 1. Hub exo — MATCH
- `git fetch origin` exit 0 in ~/nf-repo on aletheia-core.
- origin/exo == ls-remote exo == **e28448347aebe8a37f5e6b790ada04bc7ffe8dc4** ("demo156: stamp NF_SHIP_EE:1665") — expected current head (EE 1665 stamp supersession, expected).
- ~/nf-repo tracked-dirty: **0** (only untracked entries: builds/demo28/, demo74/, demo75/, demo76/, and a stray hub-verify script).

## 2. REBASE-NEEDED — MATCH
- Per-file `grep -c 'REBASE-NEEDED'` across top-level *.md in ~/nf-repo (BUILD-QUEUE.md, JOY-BANTER-DRAFT-EMISE.md, JOY-BANTER.md, MR-ENTRY.md, README.md — all 0): **REBASE_TOTAL: 0**.

## 3. EE 1630 ship record anchors — MATCH (stamp reachable; lineage note)
- Stamp **a55d61ded7c84684d0b7b9b61b50f88fdd43c9b4**: `git cat-file -t` = commit in ~/nf-repo; subject "demo141: stamp NF_SHIP_EE:1630"; **parent is exactly land commit 305a03746832548448a74232aa25ab5dd927b4a9** (stamp_parent_equals_land: YES).
- Land **305a03746832548448a74232aa25ab5dd927b4a9**: `git cat-file -t` = commit; subject names the EE 1628 consumer land stacking F-GAME-93 + F-GAME-94 + **F-GAME-96 recoil + per-hit aggression from ee1626-fgame96-rebase 531f79a (delta vs demo137: world.js, test3.mjs)** + F-GAME-97 + Modularization Step 1.
- **~/nf-ship-ee1630 HEAD is exactly a55d61ded7c84684d0b7b9b61b50f88fdd43c9b4** (verified YES).
- **Lineage note (not a mismatch):** neither stamp nor land is an ancestor of origin/exo in the fresh repo (`merge-base --is-ancestor` exit 1 for both) — the fresh exo lineage runs through the EE 1634 ION CANNON import (eb4345e → c443d5c → …). The pre-import objects are nevertheless present in the shared object store of ~/nf-repo.

## 4. demo141 at stamp commit a55d61d (via git show) — MATCH
- index.html sha256: **39a3e32d8744eb8853d24d9d68722ac72cae08cfcd79078f9ada0595501e726b** — exact match (6,525,186 B).
- lite.html sha256: **5ac9be44ba0d60c2767309c8827d91848250d03431b4e04ac3425551949fe892** — exact match (10,870 B).
- NF_SHIP_EE:1630 exactly **1×** in each of index.html, lite.html, game3.js; no other NF_SHIP_EE value in those three files.

## 5. F-GAME-96 markers in demo141 — MATCH
- Occurrence counts (`grep -o 'F-GAME-96'`): **game3.js ×0, page3.html ×0, test3.mjs ×1, world.js ×11, index.html ×11, lite.html ×0** — consistent with the land record's F96 delta footprint (world.js, test3.mjs only; index.html is the assembled world.js).
- test3.mjs ×1 is the pin-block header comment at line 9148: "// F-GAME-96 (EE 1613): strike recoil + per-hit aggression."
- world.js F96 lines: 394 header (Will: "include monster recoil when struck…"), 431 aggression spool, 673 cadence shortening, 2693 recoil impulse, 2794 hitsTaken reset on fight end, 2897 monster field line, 3009 hitsTaken increment on landed strike, 3018 recoil impulse comment, 3087/3089 monsterActionInterval cadence reads hitsTaken, 3180 guardian reset.
- **Test pins: exactly 17.** Naming note: the pins are named with the `f96:` prefix (the block's own convention), not the literal string `F-GAME-96` — a literal-string search for check names containing "F-GAME-96" returns 0, which is a naming-convention artifact, not a missing pin; the block headed by the F-GAME-96 comment contains exactly the expected 17 pins:
  1. f96: recoil/aggression constants stand and the ruled ceilings are unchanged
  2. f96: a landed strike kicks the velocity away from the blow and writes no position at the strike instant (impulse, not teleport)
  3. f96: the recoil displaces the body measurably away from the blow on the next tick
  4. f96: speed after the recoil tick stays under the active ceiling
  5. f96: a glance displaces nothing and counts no hit
  6. f96: aggression rises per landed hit — the accel dial and the metric both move
  7. f96: strike cadence shortens per hit taken, floored at 3, capped at AGGRESSION_MAX_HITS
  8. f96: accel escalation caps at AGGRESSION_MAX_HITS (x2.0) and never past it
  9. f96: an escalated thing's next action is scheduled sooner (the cadence in the fight clock)
  10. f96: speed never exceeds the NORMAL ceiling at/past the aggression cap (kick + hunt ticks)
  11. f96: in hardcore the kick reads the HARDCORE ceiling (2.0 lands whole, under 3.16875)
  12. f96: the hard-range disengage breaks the fight and resets the escalation to zero
  13. f96: fleeing past the engage radius breaks pursuit within DISENGAGE_TICKS at full escalation, and the escalation resets
  14. f96: recoil into a >3 ground jump clamps — the thing never crosses and stays on passable ground
  15. f96: the guardian's recoil impulse is halved (the rooted boss) and its hit counts
  16. f96: guardian recoil clamps at the Hall wall — the body stays inside the Hall interior
  17. f96: the training wisp takes no recoil impulse (it waits where it was set)
- Specific markers (demo141, per file):
  - world.js: hitsTaken ×14, monsterAggression ×1, monsterAccelFor ×3, monsterActionInterval ×4, AGGRESSION_MAX_HITS ×5, RECOIL ×11, recoil ×21, strikeFlinchTicks ×7
  - test3.mjs: hitsTaken ×19, monsterAggression ×4, monsterAccelFor ×17, monsterActionInterval ×36, AGGRESSION_MAX_HITS ×7, RECOIL ×13, recoil ×53, strikeFlinchTicks ×19
  - game3.js: hitsTaken ×0, monsterAggression ×0, monsterAccelFor ×0, monsterActionInterval ×0, AGGRESSION_MAX_HITS ×0, RECOIL ×1, recoil ×15, strikeFlinchTicks ×2
  - page3.html: all ×0
  - index.html (assembled): hitsTaken ×14, monsterAggression ×1, monsterAccelFor ×3, monsterActionInterval ×4, AGGRESSION_MAX_HITS ×5, RECOIL ×12, recoil ×36, strikeFlinchTicks ×9
  - lite.html: all ×0
- **strikeFlinchTicks co-presence — MATCH:** world.js line 2897 (the monster field line) carries both on one line: `guardTicks: 0, recoilTicks: 0, hurtSeq: 0, strikeFlinchTicks: 0, hitsTaken: 0,` with the F-GAME-95/F-GAME-96 comment — exactly 1 such co-presence line in world.js (0 in game3.js/test3.mjs/page3.html, as expected; the field lives in world.js).
- Ship arithmetic confirmed: **2279 = 2205 + 13 (F93) + 18 (F94) + 17 (F96) + 26 (F97) + 0 (modularization)**.

## 6. Feature persistence in current head demo156 (origin/exo) — MATCH
- Same F-GAME-96 occurrence counts as demo141: game3.js ×0, page3.html ×0, test3.mjs ×1, world.js ×11, index.html ×11, lite.html ×0 — and **all 17 `f96:` check names present unchanged** in demo156 test3.mjs (identical list, verified in verify2.out).
- Specific markers in demo156 match demo141 per file (world.js and test3.mjs identical counts; game3.js identical), with one transparent exception outside the F96 surface: lowercase `recoil` in page3.html ×0→×1 and assembled index.html ×36→×37 from later (non-F96) work — F96 counts, pins, and all named F96 markers are unchanged.
- demo156 files carry NF_SHIP_EE:1665 ×1 (index.html, lite.html, game3.js).

## 7. Awsbox via hub route, read-only — MATCH (EE 1665 supersession expected)
Staging slot ~/fox-phext-launch/site/ carries EE 1665:
- Full (nova-fox-full.html) sha256: **f6286104d31f35d9dee29f78aa5e4526144d7b96f8f83fa625e774a5903a1d2a** — exact expected match; slot index sha256 9af3c06b7b24dc44e78cca3452610a69ef49cfb8f97bb09483e617785c90e5b9; index and full each NF_SHIP_EE:1665 ×1.
- assets/1665 present with **56 files**.
- install.sh sha256: **dffa932a0cc3b0a616d971a709b051a81bbe5fa1c86198871d617607a082d1e9** — exact expected match.

Webroot /sites/web/fox.phext.io — still installed EE 1654:
- Full sha256 **aa8a6a152dbb952a073ab4eb09c17b83f160533262ffdf1826a4a6f0fa9b8fdb** — exact expected match; index sha256 dba8cbcf0820ec9e00b519dff1a66df7520f30c6dd87b702fdec6898e642b4cc; index and full each NF_SHIP_EE:1654 ×1; **no variants/ in webroot**.

## 8. Jenkins nova-fox-e2e, read-only via hub builders token — MATCH
- Token read hub-side from /root/ldap-credentials.txt via sudo -n; length **34** only reported, token never printed.
- lastBuild **#134, result SUCCESS, building false**; lastCompletedBuild #134; lastSuccessfulBuild #134; **nextBuildNumber 135**; **queue count 0**.

## 9. Carried gate counts (from the EE 1630 ship record, NOT re-run)
- Unit: **2279 passed / 0 failed**.
- Jenkins nova-fox-e2e **#127 SUCCESS, 265 passed / 0 failed**.
