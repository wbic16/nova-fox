# CLOSE EE 1718 — The Honeybear (F-GAME-90 slice 3) — RESULT: ALL-MATCH

Read-only verification, hub-side on aletheia-core via fleet-ssh.sh, at **EE 1718** (hub: now_unix=1796048538, 2026-11-30T08:22:18-06:00, EE = floor((1796048538−1795327200)/420)+1 = 1718). Evidence: `verify.out` in this directory; scripts `hub-verify.sh`, `run-verify.sh`, `runner.sh` (identical runner copy). No edits to staged/live trees, no commits, pushes, staging, or Jenkins triggers were performed (git fetch only). Gate counts were carried from the consumer record, NOT re-run: unit 2441/0, Jenkins nova-fox-e2e #144 SUCCESS 265/0, stress ee1716-k4 rung 4.

## Verdict: ALL-MATCH — no mismatches

## 1. Current EE (hub-side)
- now_unix=1796048538, date 2026-11-30T08:22:18-06:00, **EE=1718** — MATCH (this CLOSE tick).

## 2. Hub ~/nf-repo commit chain (after git fetch origin)
- origin/exo == ls-remote exo == stamp `a3457289e092ec2af9f1935e0d7ea0e0c58fe026` — MATCH.
- Stamp parent = land `b3e3757ac46fc02f143ebeffa265dc14696cb8e5` — MATCH.
- Land parent = `9df44ecd720a8c34889b5d2a40f099b89de9aa13` (EE1705 stamp) — MATCH.
- Both land and stamp are ancestors of origin/exo (merge-base --is-ancestor exit 0 for both).
- Tracked-dirty count = **0**.
- (Local ~/nf-repo HEAD is b3de164924ffb2a2ffdb7d52ae04f4f491a8bb38 — local checkout branch, not exo; origin/exo is the head of record, as in prior closes.)

## 3. demo164 at stamp commit (via git show, no checkout)
- index.html sha256 `f5e996e66544cade5fb9b0ccea8f4ce6a7c6aaa76068984f08e10e54e4c78d81` — MATCH.
- lite.html sha256 `d0ea43e76445c79d02fb8f20c9b641fede0d0f68b272090a359973998bbc705b` — MATCH.
- NF_SHIP_EE:1717 exactly 1× in each of index.html, lite.html, game3.js; no other NF_SHIP_EE value in any of those three — MATCH. (page3.html carries no literal NF_SHIP_EE token, same shape as prior stamps.)

## 4. Honeybear markers at stamp
- test3.mjs: `honeybear:` pins = **28** — MATCH (expect 28); total case-insensitive `honeybear` occurrences in test3.mjs = 164.
- game3.js: `honeybear`=70, `Honeybear`=8, `syncHoneybear`=7, `honeybearHum`=10, `HONEYBEAR`=11; case-insensitive total = 89.
- world.js: `honeybear`=33, `Honeybear`=3, `syncHoneybear`=0, `honeybearHum`=3, `HONEYBEAR`=40; case-insensitive total = 76.
- Head-scale constants present in world.js: `HONEYBEAR_HEAD_BASE_D = 0.62`, `HONEYBEAR_HEAD_SCALE = 1.10`, `honeybearHeadD() = BASE_D * SCALE`, `HONEYBEAR_TOTAL_H = 1.85`, `HONEYBEAR_HEAD_TILT_DEG = 6` — all present as shipped.

## 5. Jenkins (read-only)
- lastBuild = **#144, result SUCCESS, building=False** — MATCH.
- nextBuildNumber = **145** — MATCH.
- Queue: **0 items** (empty) — MATCH/checkable.

## 6. REBASE-NEEDED
- Grep across top-level *.md in ~/nf-repo (BUILD-QUEUE.md, JOY-BANTER-DRAFT-EMISE.md, JOY-BANTER.md, MR-ENTRY.md, README.md): **total 0 occurrences** — MATCH (expect 0).

## 7. Awsbox staging + webroot (via hub route, read-only)
Staging ~/fox-phext-launch/site/ still carries EE 1717 — all MATCH:
- full (nova-fox-full.html) `f5e996e66544cade5fb9b0ccea8f4ce6a7c6aaa76068984f08e10e54e4c78d81`
- slot index.html `0d813c1d94a71ac6d0461b305f711d47cded3f572dc5e387ddb2a08f26162918`
- phext `f4e7c6a4a4d2cd0ce2f73f11cc3e62a44cfb5ff4f861b8b2b1f44f5266e8de8f`; phext.gz `dc895aaaf770070b1484f036259eb934bdd59bae6b5cf15e8960fa988e197db5`; manifest `ef29512afd460918420e117b287863011b3ca2328a03a749c93b8bdb6e9e1915`; cover `4509036b850d4d94970b4838e9b61b0a8cef2417e2bc83426f5c6584ce82faeb`
- assets/1717 = **56 files**; install.sh `dffa932a0cc3b0a616d971a709b051a81bbe5fa1c86198871d617607a082d1e9`
- Slot index and full each carry NF_SHIP_EE:1717 ×1.
- Slot variants/ = exactly {1405, 1659}: 1405 = 56 files, index `3e58ed8d275c042f06f3afa5d7b4f9f17387e4d191e4e439c6ba00d60dad9dce`, full `3ce145506502c7797a4af1e26e624f83eddb7ca89eea1551e17aa52f82911871`; 1659 = 59 files, index `a4ff2a8cff01077c2c2d4028042226488d0e03b605059c69b8a19e0c14e51196`, full `060ae6457a9946373716922d67fc4a188ca0c9918d9db20a0ca86c57bda2f1d1`.

Webroot still installed EE 1654 — MATCH:
- index `dba8cbcf0820ec9e00b519dff1a66df7520f30c6dd87b702fdec6898e642b4cc`, full `aa8a6a152dbb952a073ab4eb09c17b83f160533262ffdf1826a4a6f0fa9b8fdb`, NF_SHIP_EE:1654 ×1 in webroot index and full.

## 8. Carried gate evidence (not re-run, per brief)
- Unit 2441/0; Jenkins nova-fox-e2e #144 SUCCESS 265/0; stress ee1716-k4 rung 4 — as recorded in ~/workspace/nova-fox-restructure/consumer-ee1715-honeybear/RESULT.md.

**Conclusion: the EE 1717 Honeybear ship record verifies end-to-end at EE 1718. The feature is cleared to CLOSE.**
