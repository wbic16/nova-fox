# Consumer EE 1618 (F-GAME-92/93/94/95/96/97) — RESULT: PARTIAL SHIP — SHIPPED EE 1621 (2 of 6 features)

## Verdict
**PARTIAL — SHIPPED at EE 1621.** Two of the six queued features landed cleanly onto a fresh consumer tree (demo135, a copy of the current head tree demo131) and shipped: **F-GAME-92 hum bound (rebased)** and **F-GAME-95 strike-applied animation**. Four features were **NOT landed: REBASE-NEEDED** — each conflicted on at least one file under the standing per-file three-way `git merge-file` method and was rolled back whole (never forced, never hand-resolved; no new exceptions invented — see §2 for the exact conflict in each case):
- **F-GAME-93** — test3.mjs
- **F-GAME-94** — world.js, test3.mjs
- **F-GAME-96** — world.js, test3.mjs
- **F-GAME-97** — game3.js

The two-feature build passed both gates fully (unit 2205/0; Jenkins nova-fox-e2e #126 SUCCESS, 265/0, no new failure names vs the #125 baseline), was stamped NF_SHIP_EE:1621 in a fresh ship worktree on builds/demo135 only, pushed to exo without force, and staged to awsbox with sha256 verified at both ends after stamping. Webroot NOT written. The two shipped features are **staged, unverified in play**. The four REBASE-NEEDED features' MRs remain pending; their producers rebase onto the new stack (demo135, EE 1621 head) and re-record their merge requests. Push order deviation from the EE 1614 precedent, per this window's brief: the land commit was committed locally and pushed to exo only AFTER both gates passed.

- Consumer tree: **demo135** — verified FREE across all hub worktrees, ~/nf-repo/builds, and remote branches before use (recon.out: demo132 = F97 threat worktree, demo133 = portal worktree, demo134 = F92 producer worktree; remote branches carry at most demo134).
- exo head before: **e63b21e324195fe35b9f1d90caf21d25129c533e** ("demo131: stamp NF_SHIP_EE:1616") — exactly the briefed value; head had NOT moved.
- exo head after: **4cb8b3ac5e66f7aa4844de0b4702bde4b171ed91** (stamp commit; ls-remote read-back matches).
- Land commit: **01c9a0958875fd2c456c7fb26507042b84490684** ("demo135: consumer EE1618 land F-GAME-92 … + F-GAME-95 …; F-GAME-93/94/96/97 REBASE-NEEDED …; base tree demo131@e63b21e"; 1620 files, 0 outside builds/demo135/). Push range e63b21e → 01c9a09 on exo, never forced, pushed after gates per the brief; ls-remote verified.
- Stamp commit: **4cb8b3ac5e66f7aa4844de0b4702bde4b171ed91** ("demo135: stamp NF_SHIP_EE:1621", 61 files: demo135 changes + assets/1621). Push range 01c9a09 → 4cb8b3a, never forced; ls-remote verified.
- **SHIP_EE: 1621** (computed hub-side at stamp time, 2026-11-29T21:01:19-06:00).
- EE note: window assigned EE 1618; recon/land ran EE 1619, gates EE 1619–1620, land push + stamp EE 1621, stage + post-ship verify EE 1621 — ship EE is the stamp-time EE per standing rule.
- Unit: **2205 passed / 0 failed** (exit 0) — exactly the expected arithmetic for the two landed features: 2177 head + 17 F92 + 11 F95. Run three times: landed-tree pre-check, gates run on the materialized tree, and stamped tree — all 2205/0.
- Jenkins: **nova-fox-e2e #126 — SUCCESS**, queue item **783**, triggered exactly once via builders-token REST hub-side (token read hub-side from /root/ldap-credentials.txt, never printed/logged/recorded; length 34 only), params TREE=builds/demo135, HARNESS=cdp_test3.mjs, PORT=9596 (verified free), duration **366,796 ms**.
- E2E: **265 passed / 0 failed** (E2E-SUMMARY). Failure names: **none** — no new failure names vs the #125 baseline (SUCCESS, 265/0, empty set). Console-close resume leg passed (`ok console: play resumes unbroken after it closes`, console126.out).
- Jenkins materialization note: the nova-fox-e2e runner reads TREE strictly under ~/nf-repo, which does not carry demo135 and whose checked-out branch is the F-GAME-96 producer's (ee1613-recoil-aggression @ b3de164, left untouched). An untracked `cp -a` copy of demo135 was materialized into ~/nf-repo/builds/demo135 for the gates run (index sha re-verified 5e639f28… in the copy) and removed after the run (verify.out: copy ABSENT, ~/nf-repo tracked-dirty 0, producer branch state untouched). Test materialization only — NOT a merge, NOT a push, NOT staging. This is the EE 1611–1612 / EE 1614 TEST precedent.

## 1. Recon (recon.out) — PASS, no supersede
- origin/exo == ls-remote == **e63b21e324195fe35b9f1d90caf21d25129c533e** — exactly the briefed head. ~/nf-repo HEAD is the F-GAME-96 producer commit b3de164 on its own branch (producer state, left alone throughout); tracked-dirty 0.
- Producer branches verified by ls-remote, all exactly the briefed values: ee1617-hum-bound-rebase == **bef2770a5241b0f848627909b716ab8d47e9516c**; ee1610-f1-diagnostic == **af5036848044f4e1de2eb90784b7689cd59397eb**; ee1610-hp-bars == **7950bdad62e8f11b6ce0291c5b4a42d645f54f30**; ee1610-strike-anim == **3cd960f61bb157bdeb0c4a7a854b6207e9d5f6d4**; ee1613-recoil-aggression == **b3de164924ffb2a2ffdb7d52ae04f4f491a8bb38**; ee1616-threat-presentation == **09064dc7f2956cd953472d1856a60c7773873c50**.
- Consumer tree number: **demo135** verified FREE everywhere (see Verdict).
- Jenkins idle at recon (queue 0; lastBuild #125, nextBuildNumber 126 — exactly the briefed expectation). Ports 9596–9615 all free; 9596 selected at trigger time.
- Awsbox BEFORE: staging index 81683ce332d591cece1e2457f8e77894e9b63d0a2877a84c35fbeebf08d66a2f, full 45eb0077bcaa94cc1efd4b74509ecc736feed732a2863a340a700aff7ba1f66b, cover 4509036b850d4d94970b4838e9b61b0a8cef2417e2bc83426f5c6584ce82faeb, phext ed7b443f9e7c645c9e2be557dce0b4dd86529f45d202181abee8c74e35d18979, phext.gz 237835ad0455eb6414f209df7b387a8feab3026ed8209f77edcc456fe6b03f03, manifest 9847ec16be709f27c3ba75ecef9dc96bc6f3466bfa0339087bdddd53d2672d9e (the EE 1616 ship; NF_SHIP_EE:1616 ×1; assets top 1616). Webroot BEFORE: index 81683ce3…9814, full 45eb0077…fa3 — the EE 1616 build, now installed in the webroot (it was staged-only at the EE 1614 window; Will has since run his install step). install.sh on awsbox: ~/fox-phext-launch/install.sh, sha256 6ea8dbd93bc2556ee6be01e47d86143c6302b4fa9adffac6359a9825dd83deec (unchanged).

## 2. Landing (land.out, inspect.out, build.out) — 2 CLEAN, 4 REBASE-NEEDED
Fresh consumer worktree ~/nf-consumer-ee1618 (branch consumer-ee1618) at exo head e63b21e. demo135 created as a **copy of the head tree demo131** (1620 files) — no producer tree was ever copied over the head. index.html and _built_module3.mjs were NOT merged (regenerated by build3.py).

- STEP 1 — **F-GAME-92 hum bound** (base = demo131 files at e63b21e; other = demo134 files at bef2770): world.js, game3.js, test3.mjs — **all rc=0, 0 conflict markers, APPLIED_CLEAN**. FEATURE[F92]=CLEAN.
- STEP 2 — **F-GAME-93 F1 aggro diagnostic** (base = demo126 at e0d4a67; other = demo129 at af50368): game3.js rc=0 clean, page3.html rc=0 clean, **test3.mjs rc=1, 1 conflict hunk**. Rolled back whole. FEATURE[F93]=REBASE_NEEDED.
  - The conflict (inspect.out): test3.mjs at merged line 13135 — both sides place a test block at the same anchor immediately after the ExoSand melt-cue block: the current (stack) side carries the EE 1609 PRESENCE FIX test block (landed at EE 1616, below F93's demo126 base); the F93 side carries its own block at that same position. Not a pure EOF-append union; no hand-resolution.
  - **REBASE-NEEDED: F-GAME-93 (branch ee1610-f1-diagnostic @ af50368) — conflicting file: test3.mjs.**
- STEP 3 — **F-GAME-94 HP bars** (base = demo126 at e0d4a67; other = demo128 at 7950bda): **world.js rc=1, 1 conflict hunk**; game3.js rc=0 clean; page3.html rc=0 clean; **test3.mjs rc=1, 1 conflict hunk**. Rolled back whole. FEATURE[F94]=REBASE_NEEDED.
  - The world.js conflict (inspect.out): the monster spawn hp line — the current side keeps the shipped inline hp ternary (`hp: kind === "guardian" ? 30 : …`); the F94 side replaces it with `hp: spawnHp, maxHp: spawnHp`. The test3.mjs conflict is the same PRESENCE-block anchor collision as F93's.
  - **REBASE-NEEDED: F-GAME-94 (branch ee1610-hp-bars @ 7950bda) — conflicting files: world.js, test3.mjs.**
- STEP 4 — **F-GAME-95 strike-applied animation** (base = demo126 at e0d4a67; other = demo128 at 3cd960f): world.js, game3.js, test3.mjs — **all rc=0, 0 conflict markers, APPLIED_CLEAN**. FEATURE[F95]=CLEAN.
- STEP 5 — **F-GAME-96 recoil + aggression** (base = demo126 at e0d4a67; other = demo130 at b3de164): **world.js rc=1, 1 conflict hunk**; **test3.mjs rc=2, 2 conflict hunks**. Rolled back whole. FEATURE[F96]=REBASE_NEEDED.
  - The world.js conflict (inspect.out): the monster state field line — F95 (landed in STEP 4, below F96 in queue order) added `strikeFlinchTicks: 0` to the `guardTicks/recoilTicks/hurtSeq` line; F96 adds `hitsTaken: 0` to that same line from the demo126 base. The test3.mjs conflicts are the F95 test block vs the F96 test block at the same anchor (merged lines 9068 and 9095).
  - **REBASE-NEEDED: F-GAME-96 (branch ee1613-recoil-aggression @ b3de164) — conflicting files: world.js, test3.mjs.** (Producer fix is small: rebase onto demo135 — add `hitsTaken` alongside `strikeFlinchTicks`, and place the F96 test block after F95's.)
- STEP 6 — **F-GAME-97 threat presentation** (base = demo131 at e63b21e; other = demo132 at 09064dc): world.js rc=0 clean, **game3.js rc=1, 1 conflict hunk**, test3.mjs rc=0 clean. Rolled back whole. FEATURE[F97]=REBASE_NEEDED.
  - The conflict (inspect.out): game3.js in syncMonsterMeshes — F95 (landed in STEP 4) assigns `mesh.rotation.z = sfPose.tilt;` (the flinch tilt); F97's stance block expects to apply its lean with `-=` at that same point (its MR explicitly designed the stance to compose AFTER F95's assignment — the composition requires F95's line as its base, which the demo131-based delta does not contain). Same-line overlap, not resolvable by the consumer under the standing rule.
  - **REBASE-NEEDED: F-GAME-97 (branch ee1616-threat-presentation @ 09064dc) — conflicting file: game3.js.** (Producer fix per its own MR's composition note: rebase the stance block onto the post-F95 game3.js so the lean applies with `-=` after the flinch assignment.)

- `node --check` clean on world.js, game3.js, test3.mjs after every step (page3.html skipped as non-JS).
- Rebuild hub-side with build3.py (full mode): exit 0, narration healthy — **"38 beats embedded, 28 in manifest"** (10 banter takes hooked, 0 unrecognized; "intro film: NOT EMBEDDED" as expected). Built index.html and lite.html each exactly **1× NF_SHIP_EE:1616 (UNSTAMPED, inherited)** before gates. Pre-gate demo135 index.html sha256 5e639f28fb9eead613d38adc2874d96cb946937bf414e517a05d71ffe5f5bfc9, lite.html 73f47761f8931213cdc894092ab1963aae3fdee60d715d2f50ffac0b634eb869 (lite byte-identical to the EE 1616 stamped lite — the lite loader carries neither landed delta).
- Land commit created locally (01c9a09), consumer worktree clean; pushed only after gates (see Verdict).

## 3. Gates (gates.out, poll.out, console126.out) — PASS
- Unit on demo135 as landed: **2205/0**, exit 0 (Consumer Gate Standard leg 1 met; exactly the expected 2177 + 17 + 11 for the two landed features).
- Jenkins #126 SUCCESS, **265/0**, failure set empty → Consumer Gate Standard (EE 1088) met: no new failure names vs the #125 baseline empty set. Triggered exactly once; not re-triggered.

## 4. Stamp (stamp.out, shipcommit.out)
- Fresh ship worktree ~/nf-ship-ee1621 (branch ship-ee1621) at 01c9a09; NF_SHIP_EE:1616→1621 and title EE1616→EE1621 in game3.js + page3.html of builds/demo135 in the ship worktree only; `python3 build3.py --lite` showed **"narration: 38 beats embedded, 28 in manifest"** (10 banter takes hooked, 0 unrecognized; "intro film: NOT EMBEDDED" as expected); index.html and lite.html each exactly 1× NF_SHIP_EE:1621; title "Nova Fox (EE1621)"; stamped unit 2205/0. Stamped index.html sha256 4bbd621c6f0ed99d4e9b899da25730b31be1358730229513711fe4e2a9db8fa3, lite.html d834fe465592cddd3b4175155a27483cf671b76bb79e9b711bfb6437e16fdf53.
- Committed and pushed (see Verdict); ship worktree clean (status 0).

## 5. Stage + verify (stage.out, verify.out)
Staged via hub route to awsbox ~/fox-phext-launch/site/: lite→index.html, full→nova-fox-full.html, assets/1621/ (56 files), cover.jpg. Slot-only patch applied: exactly 1× `"fullUrl": "index.html"` → `"fullUrl": "nova-fox-full.html"` in slot index only; packageUrl resolves to assets/1621/nova-fox.phext.gz. All staged relative URLs resolve in slot.

sha256 both ends AFTER stamping:
- full: hub 4bbd621c6f0ed99d4e9b899da25730b31be1358730229513711fe4e2a9db8fa3 == slot 4bbd621c6f0ed99d4e9b899da25730b31be1358730229513711fe4e2a9db8fa3
- index (lite): hub d834fe465592cddd3b4175155a27483cf671b76bb79e9b711bfb6437e16fdf53 → slot 1ba25b61fdd98a057f33c706fedfa1660f0649045b537d77189d1801e1639814 (difference is exactly the recorded fullUrl patch)
- phext: ccba235c6badf6a5c87eaf4edaf8d0dabbc516eebbbded5a4be399d894bcf193 (both ends)
- phext.gz: c7e0fb3314cb4c799789a3b00c8d26e4a79b349d8fc8b7d7d2b9ab8438d58e75 (both ends)
- manifest: db4098c79dfc2ead497979d4db76b46000957003466ae54056e9a415fb6b25cc (both ends)
- cover: 4509036b850d4d94970b4838e9b61b0a8cef2417e2bc83426f5c6584ce82faeb (both ends)

**Webroot NOT written**: before/after identical within the staging step (index 81683ce3…9814, full 45eb0077…fa3 — the EE 1616 build, installed since the EE 1614 window; no assets/1621 in webroot, webroot assets top remains 1616). The staged EE 1621 build supersedes the EE 1616 staged build in the slot, as expected for a newer staged build. Final hub state: origin/exo == ls-remote == 4cb8b3ac5e66f7aa4844de0b4702bde4b171ed91, consumer + ship worktrees clean, demo135 NF_SHIP_EE:1621 ×1. Jenkins queue after: 0 items; lastBuild #126, nextBuildNumber 127.

**Will's install step (his sudo step):** run the fixed install.sh on awsbox (~/fox-phext-launch/install.sh, sha256 6ea8dbd93bc2556ee6be01e47d86143c6302b4fa9adffac6359a9825dd83deec) to install the staged EE 1621 build from ~/fox-phext-launch/site/ into the webroot.

## 6. Queue state after
- **F-GAME-92 hum bound (demo134 delta) — SHIPPED at EE 1621** in consumer build demo135 (land commit 01c9a09, stamp commit 4cb8b3a). Staged, unverified in play. Its producer may now CLOSE.
- **F-GAME-95 strike-applied animation (demo128 delta) — SHIPPED at EE 1621** in the same build. Staged, unverified in play. Its producer may now CLOSE.
- **F-GAME-93 F1 aggro diagnostic — REBASE-NEEDED, NOT shipped.** Conflicting file: test3.mjs (PRESENCE-block anchor, §2). MR remains pending; producer rebases onto demo135 and re-records.
- **F-GAME-94 HP bars — REBASE-NEEDED, NOT shipped.** Conflicting files: world.js (spawn hp line vs spawnHp/maxHp), test3.mjs (same anchor). MR remains pending.
- **F-GAME-96 recoil + aggression — REBASE-NEEDED, NOT shipped.** Conflicting files: world.js (hitsTaken vs F95's strikeFlinchTicks on the same field line), test3.mjs (F95/F96 test blocks, same anchor). MR remains pending.
- **F-GAME-97 threat presentation — REBASE-NEEDED, NOT shipped.** Conflicting file: game3.js (stance lean vs F95's rotation.z assignment — the composition its MR designed for, requiring the post-F95 base). MR remains pending.
- **F-GAME-52 portal Slice 1 (demo133, ee1617-portal-arrival @ f1498fc)** was NOT in this window's briefed queue and remains pending for a later consumer window.
- Rulings preserved: the Lance stays unruled/dormant, token parameters (n)/(o) keep draft behavior, price is $6 via Gumroad only.

## Evidence files (this directory)
RESULT.md, recon.out, land.out, inspect.out (all four features' conflicts, verbatim regions), build.out, mergecommit.out, pushland.out, gates.out, poll.out, console126.out, stamp.out, shipcommit.out, stage.out, verify.out, hub-*.sh, runner.sh. Hub-side: /tmp/e2e126-console.txt, /tmp/unit-ee1618.log, /tmp/unit-ee1618-pre.log, /tmp/unit-stamped-ee1618.log, /tmp/ship-ee1618-ee.txt (=1621), /tmp/nf-ee1618-build.txt (=126), /tmp/nf-ee1618-queue.txt (queue item 783), /tmp/nf-ee1618-port.txt (=9596), /tmp/c1618-merged-F93-test3.mjs, /tmp/c1618-merged-F94-world.js, /tmp/c1618-merged-F94-test3.mjs, /tmp/c1618-merged-F96-world.js, /tmp/c1618-merged-F96-test3.mjs, /tmp/c1618-merged-F97-game3.js (the conflicted merge outputs).
