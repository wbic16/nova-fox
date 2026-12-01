# CLOSE EE 1674 — F-GAME-97 threat presentation — facing, stance, approach dynamics (shipped EE 1630, demo141) — RESULT

## Verdict: ALL-MATCH

No mismatches. All verification groups match the EE 1630 ship record, with expected supersessions / lineage notes (hub exo and awsbox staging now carry EE 1665; webroot still EE 1654; stamp/land not ancestors of origin/exo due to the EE 1634 ION CANNON fresh-repo import — none are mismatches).

- **Verification EE (hub-side): EE 1674** — computed on aletheia-core at 2026-11-30 03:13:06 CST (unix 1796029986; EE = floor((1796029986−1795327200)/420)+1 = 1674).
- Evidence class: **read-back**. Evidence: `verify.out`, `verify2.out`, `hub-verify.sh`, `hub-verify2.sh`, `run-verify.sh` in this directory. Read-only throughout: no edits to any repo, no commits, no pushes, no Jenkins triggers, no staging, no stamping, no awsbox writes.

## 1. Hub exo — MATCH
- `git fetch origin` exit 0 in ~/nf-repo on aletheia-core.
- origin/exo == ls-remote exo == **e28448347aebe8a37f5e6b790ada04bc7ffe8dc4** ("demo156: stamp NF_SHIP_EE:1665") — expected current head (EE 1665 stamp supersession, expected).
- ~/nf-repo tracked-dirty: **0** (only untracked entries: builds/demo28/, demo74/, demo75/, demo76/, and a stray hub-verify script).

## 2. REBASE-NEEDED — MATCH
- Per-file `grep -c 'REBASE-NEEDED'` across top-level *.md in ~/nf-repo (BUILD-QUEUE.md, JOY-BANTER-DRAFT-EMISE.md, JOY-BANTER.md, MR-ENTRY.md, README.md — all 0): **REBASE_TOTAL: 0**.

## 3. EE 1630 ship record anchors — MATCH (stamp reachable; lineage note)
- Stamp **a55d61ded7c84684d0b7b9b61b50f88fdd43c9b4**: `git cat-file -t` = commit in ~/nf-repo; subject "demo141: stamp NF_SHIP_EE:1630"; **parent is exactly land commit 305a03746832548448a74232aa25ab5dd927b4a9** (stamp_parent_equals_land: YES).
- Land **305a03746832548448a74232aa25ab5dd927b4a9**: `git cat-file -t` = commit; subject names the EE 1628 consumer land stacking F-GAME-93 + F-GAME-94 + F-GAME-96 + **F-GAME-97 threat presentation from ee1627-fgame97-rebase c1edee1 (delta vs demo139: world.js, game3.js, test3.mjs)** + Modularization Step 1.
- **~/nf-ship-ee1630 HEAD is exactly a55d61ded7c84684d0b7b9b61b50f88fdd43c9b4** (verified YES).
- **Lineage note (not a mismatch):** neither stamp nor land is an ancestor of origin/exo in the fresh repo (`merge-base --is-ancestor` exit 1 for both) — the fresh exo lineage runs through the EE 1634 ION CANNON import (eb4345e → c443d5c → …). The pre-import objects are nevertheless present in the shared object store of ~/nf-repo.

## 4. demo141 at stamp commit a55d61d (via git show) — MATCH
- index.html sha256: **39a3e32d8744eb8853d24d9d68722ac72cae08cfcd79078f9ada0595501e726b** — exact match (6,525,186 B).
- lite.html sha256: **5ac9be44ba0d60c2767309c8827d91848250d03431b4e04ac3425551949fe892** — exact match (10,870 B).
- NF_SHIP_EE:1630 exactly **1×** in each of index.html, lite.html, game3.js; no other NF_SHIP_EE value in those three files.

## 5. F-GAME-97 markers in demo141 — MATCH
- Occurrence counts (`grep -o 'F-GAME-97'`): **game3.js ×2, page3.html ×0, test3.mjs ×6, world.js ×12, index.html ×14, lite.html ×0** — consistent with the land/rebase record's F97 delta footprint (world.js, game3.js, test3.mjs only; index.html is the assembled world.js+game3.js; test3.mjs ×6 = 4 stalker re-pin check names + the block header at line 13620 + the console.log header at 13631).
- game3.js F97 lines: 5551 cuteMotion engaged gate ("an ENGAGED thing never charms either… the face-away defect in the view"), 5776 "F-GAME-97 STANCE: an engaged thing stands to fight — leaned".
- world.js F97 lines include: 623 stance+approach constants header, 643 approach dynamics / committed line, facing pass, commit/stalkPause field lines and disengage resets (full lines in verify.out).
- **Test pins: exactly 26.** Naming convention: the pins are named with the `f97` prefix — sub-prefixed `f97 facing:`, `f97 stance:`, `f97 approach:`, plus two plain `f97:` reset/spawn pins (verify2.out: RAWCHECK count 26 in the block window 13620–13853, parsed names 26). A literal-string search for check names containing "F-GAME-97" returns 0 and a bare `f97:` prefix search returns only the 2 un-sub-prefixed pins — both are naming-convention artifacts, not missing pins; the block headed by the F-GAME-97 header contains exactly the expected 26 pins:
  1. f97 facing: a chasing monster's facing error settles to <=15 deg within the stated window (80 deg off, 4 ticks at the 25 deg cap)
  2. f97 facing: single-turn discipline — the heading never turns faster than the F-GAME-41 cap in any tick
  3. f97 facing: against a strafing fox (bearing rate 10 deg/tick, under the cap) the error stays <=15 deg after settle
  4. f97 facing: a monster holding at range still turns to face the fox (facing pass, no hunt) — error <=15 deg in 5 ticks
  5. f97 facing: facing is presentation, not pursuit — the holding monster did not move
  6. f97 facing: a bursting flicker's facing turns toward the fox, not its captured target (error falls at the cap)
  7. f97 facing: the flicker's burst movement is unchanged — it still travels toward the captured target
  8. f97 facing: the guardian's held telegraph does not turn its heading (rush/spit inputs are shipped behaviour)
  9. f97 facing (source): cuteMotion stands down for engaged as well as aggroed monsters
  10. f97 stance: a never-engaged monster's stance is the shipped rest pose (inactive, every term zero)
  11. f97 stance: on engage the stance takes the named terms (lean 0.18, crouch 0.12, shift 0.14)
  12. f97 stance: the stance exits on disengage — inactive inside the hysteresis window even while the aggro flag still burns
  13. f97 stance: the Whistler's stance is active at zero — stillness is its menace, no menace-motion added
  14. f97 stance: the guardian stands at half terms (the rooted factor)
  15. f97 stance: the wisp never takes the stance
  16. f97 stance (source): syncMonsterMeshes poses the mesh from the predicate — lean adds, crouch multiplies, shift along the heading
  17. f97 approach: a stalker entering the [5,8] band takes its pause (flag set, 3 ticks counted from the entry tick)
  18. f97 approach: the pause plants the body — no closing displacement across the pause, and the count is spent
  19. f97 approach: the pause is once per engagement and the close resumes after it (the monster presses in)
  20. f97 approach: a hunter in the same band never pauses — it keeps closing
  21. f97 approach: the committed line holds its aim cell while the fox strafes +-1 cell (no jitter-chasing)
  22. f97 approach: the line re-captures when the fox has moved >= COMMIT_RECAPTURE_CELLS from the captured cell
  23. f97 approach: on the committed closing line the velocity's direction is within 10 deg of the line to the fox
  24. f97 approach: |v| never exceeds the ruled ceilings across pause/commit/chase — normal 1.939275, hardcore 3.16875
  25. f97: on disengage the whole presentation resets — no commit, no pause state, no stance, latch cleared
  26. f97: a fresh spawn carries shipped presentation state (no heading, no commit, no pause, rest stance)
- Specific markers (demo141, per file):
  - game3.js: stance97 ×7, leanRad ×1, stance ×54, facing ×15, heading ×22, approach ×17, stalker ×0, commit ×5, cuteMotion ×2, crouch ×2
  - page3.html: stance97 ×0, leanRad ×0, stance ×2, facing ×0, heading ×1, approach ×0, stalker ×0, commit ×0, cuteMotion ×0, crouch ×0
  - test3.mjs: stance97 ×4, leanRad ×6, stance ×61, facing ×49, heading ×78, approach ×25, stalker ×51, commit ×26, cuteMotion ×5, crouch ×8
  - world.js: stance97 ×0, leanRad ×3, stance ×46, facing ×20, heading ×53, approach ×5, stalker ×25, commit ×28, cuteMotion ×0, crouch ×3
  - index.html (assembled): stance97 ×7, leanRad ×4, stance ×671, facing ×41, heading ×82, approach ×28, stalker ×25, commit ×35, cuteMotion ×2, crouch ×5
  - lite.html: all ×0
  - The stance predicate is `monsterThreatStance(m)` (game3.js line 5788: `const stance97 = monsterThreatStance(m);`).
- **Composition point — MATCH (per EE 1626–1627 rebase record):** in demo141 game3.js, F-GAME-95's `mesh.rotation.z = sfPose.tilt` is at line **5775**, and the F97 stance block's `mesh.rotation.z -= stance97.leanRad` is at line **5790** — tilt assignment FIRST, stance lean AFTER (tilt_before_lean: True), so flinch tilt and stance lean ADD as designed.
- Ship arithmetic confirmed: **2279 = 2205 + 13 (F93) + 18 (F94) + 17 (F96) + 26 (F97) + 0 (modularization)**.

## 6. Feature persistence in current head demo156 (origin/exo) — MATCH
- Same F-GAME-97 occurrence counts as demo141: game3.js ×2, page3.html ×0, test3.mjs ×6, world.js ×12, index.html ×14, lite.html ×0 — and **all 26 `f97` check names present unchanged** in demo156 test3.mjs (identical first-26 list in the F97 block at header line 13629, verified in verify2.out).
- Composition point persists: demo156 game3.js tilt at line 5866, lean at line 5881, tilt_before_lean: True.
- Specific markers in demo156 match demo141 per file (game3.js identical on every marker; world.js/test3.mjs/index.html identical on stance97/leanRad/stance/approach/commit/cuteMotion/crouch), with small transparent exceptions outside the F97 surface from later work: test3.mjs facing ×49→×50, heading ×78→×80; world.js heading ×53→×54; index.html heading ×82→×83, stalker ×25→×26; page3.html stalker ×0→×1 — F97 counts, pins, stance97/leanRad, and the composition are unchanged.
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
