# CLOSE EE 1729 — F-GAME-120 "a standing rift crosses from its own cell's ground" — RESULT: ALL-MATCH

Read-only verification, hub-side on aletheia-core via fleet-ssh.sh, at **EE 1729** (hub: now_unix=1796053334, 2026-11-30T09:42:14-06:00, EE = floor((1796053334−1795327200)/420)+1 = 1729). Evidence: `verify.out` and `standfeet.out` in this directory; scripts `hub-verify.sh`, `hub-check-standfeet.sh`, `run-verify.sh`, `runner.sh` (identical runner copy). No edits to any game/staged/live tree, no commits, pushes, staging, or Jenkins triggers were performed (git fetch only). Gate counts were carried from the consumer record, NOT re-run: unit 2457/0, Jenkins nova-fox-e2e #146 SUCCESS 265/0, stress ee1727-k4 rung 4 — cited from ~/workspace/nova-fox-restructure/consumer-ee1726-fgame120/RESULT.md.

## Verdict: ALL-MATCH — no mismatches

## 1. Current EE (hub-side)
- Expected: this CLOSE tick EE 1729. Actual: now_unix=1796053334, date 2026-11-30T09:42:14-06:00, **EE=1729** — MATCH.

## 2. Hub ~/nf-repo commit chain (after git fetch origin)
- origin/exo == ls-remote exo == stamp `341ed59537f0b131556f312548b47e42ff12cdde` — MATCH (expected 341ed59537f0b131556f312548b47e42ff12cdde).
- Stamp parent = land `d9bdd6513933e164f72f8f88bbb24fd1665af592` — MATCH.
- Land parent = `a3457289e092ec2af9f1935e0d7ea0e0c58fe026` (EE 1717 stamp) — MATCH.
- Both land and stamp are ancestors of origin/exo (merge-base --is-ancestor exit 0 for both) — MATCH.
- Tracked-dirty count = **0** — MATCH.
- (Local ~/nf-repo HEAD is b3de164924ffb2a2ffdb7d52ae04f4f491a8bb38 — local checkout branch, not exo; origin/exo is the head of record, as in prior closes.)

## 3. demo166 at stamp commit (via git show, no checkout of staged trees)
- index.html sha256 actual `dc4a314fde970b221f5158b616855a323e33f7ce06e38ba62fcb73b111c328a7` == expected — MATCH.
- lite.html sha256 actual `9e1165a31f6c1c30e308a98c17c02fe7be42c362f99284cba84c713f0e9658d4` == expected — MATCH.
- NF_SHIP_EE:1728 exactly 1× in each of index.html, lite.html, game3.js; no other NF_SHIP_EE value in any of those three (all_values = only NF_SHIP_EE:1728 in each) — MATCH.

## 4. F-GAME-120 markers at stamp
- test3.mjs: `F-GAME-120:` pins = **16** — MATCH (expect 16).
- `approachProgress`: present in world.js (1 occurrence; `export function approachProgress(end, approach, x, z)` at world.js:3896) and in game3.js (2 occurrences; call at game3.js:9024) — MATCH.
- `standFeetY` in game3.js: 4 occurrences; its body (game3.js:8620, see standfeet.out) returns `sub.groundHeightAt(realmId, Math.floor(x), Math.floor(z))` on the normal-gravity path, with the F-GAME-120 (EE 1721) comment — i.e. standFeetY uses groundHeightAt — MATCH. groundHeightAt total in game3.js = 3.

## 5. Jenkins (read-only, hub-side, builders token never printed/logged; token_len=34 only)
- lastBuild = **#146, result SUCCESS, building=False** — MATCH (expect #146 SUCCESS, building false; lastBuild has NOT advanced beyond #146).
- Build #146 specifically: number 146, result SUCCESS, building False — MATCH.
- nextBuildNumber = **147** — MATCH.
- Queue: **0 items** (empty) — MATCH.

## 6. REBASE-NEEDED
- Grep across top-level *.md in ~/nf-repo (BUILD-QUEUE.md, JOY-BANTER-DRAFT-EMISE.md, JOY-BANTER.md, MR-ENTRY.md, README.md): **total 0 occurrences** — MATCH (expect 0).

## 7. Awsbox staging + webroot (via hub route, read-only)
Staging ~/fox-phext-launch/site/ still carries EE 1728 — all MATCH:
- full (nova-fox-full.html) actual `dc4a314fde970b221f5158b616855a323e33f7ce06e38ba62fcb73b111c328a7` == expected.
- slot index.html actual `d89d76ca3875d46fefceff5dc38aa910bfa588ad1d92ad2b3ae984a185a746f1` == expected.
- phext actual `2d7fbfa16d69797dbadf5427c505f67ca7ba16c61f1da784264eac47f1d805a4` == expected; phext.gz actual `c2e5820162046879fe5d10d0848e50bc8388722690f5d66f88946fb6c090df57` == expected; manifest actual `c23332b06dec88e3703486144fccbe3ad6bb9463aef363692780bdc1e56ee96b` == expected; cover actual `4509036b850d4d94970b4838e9b61b0a8cef2417e2bc83426f5c6584ce82faeb` == expected.
- assets/1728 = **56 files** — MATCH; install.sh actual `dffa932a0cc3b0a616d971a709b051a81bbe5fa1c86198871d617607a082d1e9` == expected.
- Slot index and full each carry NF_SHIP_EE:1728 ×1 — MATCH.
- Slot variants/ = exactly {1405, 1659}: 1405 = **56 files**, index `3e58ed8d275c042f06f3afa5d7b4f9f17387e4d191e4e439c6ba00d60dad9dce`, full `3ce145506502c7797a4af1e26e624f83eddb7ca89eea1551e17aa52f82911871`; 1659 = **59 files**, index `a4ff2a8cff01077c2c2d4028042226488d0e03b605059c69b8a19e0c14e51196`, full `060ae6457a9946373716922d67fc4a188ca0c9918d9db20a0ca86c57bda2f1d1` — all MATCH the consumer record.

Webroot still carries installed EE 1717 — i.e. EE 1728 is staged, NOT installed — MATCH:
- webroot index actual `0d813c1d94a71ac6d0461b305f711d47cded3f572dc5e387ddb2a08f26162918` == expected; webroot full actual `f5e996e66544cade5fb9b0ccea8f4ce6a7c6aaa76068984f08e10e54e4c78d81` == expected; NF_SHIP_EE:1717 ×1 in webroot index and full.

## 8. Carried gate evidence (not re-run, per brief)
- Unit 2457/0; Jenkins nova-fox-e2e #146 SUCCESS 265/0; stress ee1727-k4 rung 4 — as recorded in ~/workspace/nova-fox-restructure/consumer-ee1726-fgame120/RESULT.md.

**Conclusion: the EE 1728 F-GAME-120 / demo166 ship record verifies end-to-end at EE 1729. The feature is cleared to CLOSE.**
