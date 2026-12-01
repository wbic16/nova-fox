# CLOSE EE 1702 — read-back verification of EE 1702 ship (The Captain, guardian redesign, F-GAME-90 slice 2, monster stream, demo160)

**Verdict: ALL-MATCH.** Evidence class: read-back (hub-side on aletheia-core via fleet-ssh, awsbox via hub route; read-only — no tree edited, nothing staged/stamped/pushed/committed, no Jenkins trigger). Verified at EE 1703 (hub clock Mon 2026-11-30 06:34 CST, EE_NOW=1703 in both verify runs).

Ship record verified: ~/workspace/nova-fox-restructure/consumer-ee1701-captain/RESULT.md
Raw evidence: verify.out (hub-verify.sh), verify2.out (hub-verify2.sh — Captain-marker location + cover location follow-up).

## Git / exo (~/nf-repo on hub)
- origin/exo == ls-remote exo == **db9dbb07873d583ca00f0e2902de683d29b43ae6** (stamp, "demo160: stamp NF_SHIP_EE:1702") — YES. Exo has NOT moved past the stamp: 0 commits after stamp. (The ee1697-variants-trim branch exists separately at 5d6547409ddf2220857e398781233a6fa51e301d via ls-remote — a branch, not a head move, as briefed.)
- Parentage as found — YES, in order: stamp db9dbb0^ == consumer build **f2c3285284351088af06b7a8952410ea4abfa7bd**; build f2c3285^ == land **dfe186cfac623f44902264534f8c03307f46b0a7** (dfe186c resolved in full); land and build are ancestors of stamp (merge-base exits 0). nf-repo tracked-dirty 0 (hub worktree HEAD is a different local branch, ee1613-recoil-aggression — origin/exo is the checked surface).

## demo160 at stamp commit (git show)
- index.html sha256 **9ffa25c304dd3dc2ce72d0f945dee846ba8259d0e56ee1d669a0e97a72be759a** — match (6,600,729 B).
- lite.html sha256 **a2817f055d1196172fdffacda63ea5c62f95d67597dfcbe6c8d3c5633f04a45f** — match.
- NF_SHIP_EE:1702 exactly **1×** in each of index.html, lite.html, game3.js; no other NF_SHIP_EE value in any of those files.

## Captain markers (grep at stamp, reported as found — not invented)
- In **game3.js** (verify.out §3): CAPTAIN_LIMP_PEG_FACTOR **0**, CAPTAIN_STILL_MS **0**, CAPTAIN_HEAD_LAG_MS **2**, captainNoteHz **3**, Captain 9, captain 133, CAPTAIN 18.
- Explanation found in verify2.out (not a mismatch): the constant *definitions* live in **world.js**, which game3.js consumes — world.js: `CAPTAIN_LIMP_PEG_FACTOR = 0.62` ×2, `CAPTAIN_STILL_MS = 3000` ×3, `CAPTAIN_HEAD_LAG_MS = 500` ×2, `captainNoteHz` ×1 (export function). The same definitions appear in the built outputs _built_module3.mjs (2 / 3 / 4 / 4 respectively) and index.html (2 / 3 / 4 / 4), and are pinned in test3.mjs (0.62, 3000, 500 assertions). So all four named markers/values from the build record are present in demo160 at stamp, with definitions in world.js rather than game3.js.

## Gate counts (carried from ship record, NOT re-run, per brief)
- Unit 2413/0; Jenkins nova-fox-e2e #141 SUCCESS 265/0; stress rung 4 run ee1701-k4 (join 4/4, p50 31 / p95 66 ms, sole break host load charged to HOST).

## Jenkins (read-only API)
- nova-fox-e2e lastBuild = **#141, SUCCESS**, building=false, duration 351,758 ms — matches gate run of record; lastCompleted/lastSuccessful also #141; nextBuildNumber **142**; not in queue.

## Awsbox via hub route (read-only)
- **Staging slot still EE 1702** (not superseded): full nova-fox-full.html sha256 **9ffa25c304dd3dc2ce72d0f945dee846ba8259d0e56ee1d669a0e97a72be759a** == hub stamped index; slot index.html sha256 **16ca548ce79889f5d4a9ca24f250430b6b4a4d256912aaef5d920152f0e156d5** (lite + recorded fullUrl patch) — match. Slot index and full each NF_SHIP_EE:1702 ×1.
- assets/1702 present, **56 files**; phext **5ac75f0385c62ec0b21d9745bb1b2fc2bd5337eac489862294810cb131df56ed**, phext.gz **9840190bd678016fc46c35d2587824139fbc2e448cf414f6ca48c765156fd1a3**, manifest **176f3981c4f86e3487b04fb4bb0123c04d47c464c1957938b2bbdf5e802e5f67** — all match ship record.
- Cover: at **assets/cover.jpg** in the slot (not site/cover.jpg or assets/1702/cover.jpg — first script's guessed paths missed; verify2.out located it): sha256 **4509036b850d4d94970b4838e9b61b0a8cef2417e2bc83426f5c6584ce82faeb** — match.
- Staging variants/ still present with 11 pins (untouched, as recorded). install.sh sha256 **dffa932a0cc3b0a616d971a709b051a81bbe5fa1c86198871d617607a082d1e9** — match.
- **Webroot still installed EE 1654** (Will has not installed EE 1702): index dba8cbcf0820ec9e00b519dff1a66df7520f30c6dd87b702fdec6898e642b4cc, full aa8a6a152dbb952a073ab4eb09c17b83f160533262ffdf1826a4a6f0fa9b8fdb; index/full each NF_SHIP_EE:1654 ×1 — all as recorded.

## REBASE-NEEDED
- Grep of top-level *.md in ~/nf-repo on hub (BUILD-QUEUE.md, JOY-BANTER-DRAFT-EMISE.md, JOY-BANTER.md, MR-ENTRY.md, README.md): **total 0**.

## Mismatches
None. Two initial apparent gaps were resolved as verifier path/file assumptions, not ship defects: (1) Captain constant definitions are in world.js (consumed by game3.js), verified present with exact values 0.62 / 3000 / 500; (2) cover.jpg lives at slot assets/cover.jpg, hash matching.
