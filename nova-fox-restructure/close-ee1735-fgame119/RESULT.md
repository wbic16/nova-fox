# CLOSE EE 1735 — F-GAME-119 landscape + grid — RESULT: ALL-MATCH

Read-only verification, hub-side on aletheia-core via fleet-ssh.sh, at **EE 1735** (hub: now_unix=1796055604, 2026-11-30T10:20:04-06:00, EE = floor((1796055604−1795327200)/420)+1 = 1735). Evidence: `verify.out` in this directory; scripts `hub-verify.sh`, `runner.sh`. No edits to any game/staged/live tree, no commits, pushes, staging, stamping, installs, or Jenkins triggers were performed (git fetch only). Gate counts were carried from the consumer ship record, NOT re-run (see §5).

Ship record under verification: ~/workspace/nova-fox-restructure/consumer-ee1732/RESULT.md — F-GAME-119 shipped EE 1734 in demo168, land `79595d3eeedff12a4a49084f72737f9bff3ab9cc`, stamp `5c3baaac84bbd869dff27b20bd44b2e0b9c69062`.

## Verdict: ALL-MATCH — no mismatches

## 1. Hub ~/nf-repo commit chain (after git fetch origin)
- origin/exo == ls-remote exo == stamp `5c3baaac84bbd869dff27b20bd44b2e0b9c69062` — MATCH (expected 5c3baaac84bbd869dff27b20bd44b2e0b9c69062).
- Stamp parent (stamp^) = land `79595d3eeedff12a4a49084f72737f9bff3ab9cc` — MATCH.
- Land parent = `341ed59537f0b131556f312548b47e42ff12cdde` (EE 1728 stamp head) — consistent with consumer record.
- Both land and stamp are ancestors of origin/exo (merge-base --is-ancestor exit 0 for both) — MATCH.
- Tracked-dirty count = **0** — MATCH.

## 2. demo168 at stamp commit (via git show, no checkout)
- index.html sha256 actual `efe1ae1afdf674079e1b1d45daab17da6971440ddec2eab64225d44c8fa322c2` == expected `efe1ae1afdf674079e1b1d45daab17da6971440ddec2eab64225d44c8fa322c2` — MATCH.
- lite.html sha256 `6ecdd29d7c246cd1896b46d855f5c466cf25fbf03657591b2585eb63dbf51f7c` — matches consumer record.
- NF_SHIP_EE:1734 exactly **1×** in each of index.html, lite.html, game3.js; distinct values in each file = only `NF_SHIP_EE:1734`, no other value — MATCH.
- F-GAME-119 markers in test3.mjs: `F-GAME-119` total **18** occurrences = 2 section headers (`F-GAME-119:` at the phone block and grid block introductions; literal `F-GAME-119:` count = 2) + **16 check pins** (12 phone-presentation pins + 4 new EE 1725 grid pins: stack-block condition, pad sublabels gated on touch, short-height landscape layout, panels answer to height) — consistent with the consumer record (2457 baseline + 4 new grid pins = 2461 unit).
- `verify-grid-119.mjs` present at stamp (git cat-file exit 0), sha256 `9f7195e05b85bfcef0ad53d516972bce3292002a19b8b82a0f37227e35d27675` — matches the producer/recon hash in the consumer record — MATCH.
- test3.mjs sha256 `8079aa8e874cfc4554af860830d8e8bef8f4c258f5bd5dafe784d5efb6943ac6` — matches producer demo167 hash in the consumer record.

## 3. REBASE-NEEDED
- Grep across top-level *.md in ~/nf-repo (BUILD-QUEUE.md, JOY-BANTER-DRAFT-EMISE.md, JOY-BANTER.md, MR-ENTRY.md, README.md): **total 0 occurrences** — MATCH (expect 0).

## 4. Jenkins (read-only, hub-side, builders token never printed; token_len=34 only; NO job triggered)
- lastBuild = **#147, SUCCESS, building=False** — MATCH (has not advanced beyond the gate run of record).
- Build #147 specifically: SUCCESS, building False — MATCH.
- nextBuildNumber = **148**; queue = **0 items** — MATCH.

## 5. Carried gate evidence (from consumer-ee1732/RESULT.md, not re-run)
- Unit **2461/0** (landed and stamped runs).
- Jenkins nova-fox-e2e **#147 SUCCESS, 265/0** (empty failure-name set vs empty #146 baseline — no new names).
- Stress rung 4, run **ee1733-k4 HELD**: join **4/4**, visibility **3/3**, pooled **p50 40 ms / p95 85 ms**, 0 errors/wedges; both breaks charged to HOST load, not the build.

## 6. Awsbox staging + webroot (via hub route, read-only)
Staging ~/fox-phext-launch/site/ still carries EE 1734 — all MATCH:
- full (nova-fox-full.html) sha256 `efe1ae1afdf674079e1b1d45daab17da6971440ddec2eab64225d44c8fa322c2` == expected (same as demo168 stamped index).
- Slot index.html sha256 `2cf76c763ee32aab85cb8502be150eb476a83cba816d3a85f2dad0c2c50fce55` — matches consumer record (lite + recorded fullUrl slot patch).
- Slot index and full each carry NF_SHIP_EE:1734 ×1 — MATCH.
- assets/1734 = **56 files** — MATCH (expect 56). phext `83c3d9ab1637bd106e789e9ff2825b5930f504d6cc6c9722730cb45f8f1ab69a`, phext.gz `45c227ccb0745ee042ac4a4fa512d473327b752e8ac2e598d781342e29403341`, manifest `32a787c742ef67b431af276663695ee585f8ebaeda2f602a5100acc7c838a215`, cover `4509036b850d4d94970b4838e9b61b0a8cef2417e2bc83426f5c6584ce82faeb` — all match consumer record.
- install.sh sha256 `dffa932a0cc3b0a616d971a709b051a81bbe5fa1c86198871d617607a082d1e9` — unchanged, MATCH.
- Slot variants/ = exactly {1405, 1659} — present: 1405 = 56 files, index `3e58ed8d275c042f06f3afa5d7b4f9f17387e4d191e4e439c6ba00d60dad9dce`, full `3ce145506502c7797a4af1e26e624f83eddb7ca89eea1551e17aa52f82911871`; 1659 = 59 files, index `a4ff2a8cff01077c2c2d4028042226488d0e03b605059c69b8a19e0c14e51196`, full `060ae6457a9946373716922d67fc4a188ca0c9918d9db20a0ca86c57bda2f1d1` — all MATCH the EE 1728/1734 records.

Webroot still carries installed EE 1717 — EE 1734 is staged, NOT installed — MATCH:
- webroot index `0d813c1d94a71ac6d0461b305f711d47cded3f572dc5e387ddb2a08f26162918`, full `f5e996e66544cade5fb9b0ccea8f4ce6a7c6aaa76068984f08e10e54e4c78d81`; NF_SHIP_EE:1717 ×1 in webroot index and full.

**Conclusion: the EE 1734 F-GAME-119 / demo168 ship record verifies end-to-end at EE 1735. The pipeline item is cleared to CLOSE. Fixture F-GAME-119 itself stays OPEN per the consumer record (closure needs Will's played verdict on an installed carrying build, in landscape).**
