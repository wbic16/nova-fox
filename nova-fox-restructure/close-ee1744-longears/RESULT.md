# CLOSE EE 1744 — The Long-Ears (Pillar redesign, F-GAME-90 slice 4) — RESULT: ALL-MATCH

Read-only verification, hub-side on aletheia-core via fleet-ssh.sh, at **EE 1744** (hub: now_unix=1796059627, 2026-11-30T11:27:07-06:00, EE = floor((1796059627−1795327200)/420)+1 = 1744). Evidence: `verify.out` in this directory; scripts `hub-verify.sh`, `runner.sh`. No edits to any repo, tree, staging slot, or webroot were performed (git fetch only; Jenkins queried read-only; awsbox read-only via hub route). Gate counts were carried from the ship record, NOT re-run (see §5).

Ship record under verification: The Long-Ears shipped at EE 1743 in consumer build demo170, land `8804ba2a9aff46f3e2133d0a71d2ea19d60f1059`, stamp `bc23c7f4084f6b8337b18ef0a492a20492f23f92`.

## Verdict: ALL-MATCH — no mismatches

## 1. REBASE-NEEDED
- Grep across top-level *.md in ~/nf-repo (BUILD-QUEUE.md, JOY-BANTER-DRAFT-EMISE.md, JOY-BANTER.md, MR-ENTRY.md, README.md): **total 0 occurrences** — MATCH (expect 0).

## 2. Hub ~/nf-repo commit chain (after git fetch origin)
- origin/exo == ls-remote exo == stamp `bc23c7f4084f6b8337b18ef0a492a20492f23f92` — MATCH. Exo has NOT moved past the EE 1743 stamp.
- Stamp parent (stamp^) = land `8804ba2a9aff46f3e2133d0a71d2ea19d60f1059` — MATCH.
- Land parent (land^) = `5c3baaac84bbd869dff27b20bd44b2e0b9c69062` (EE 1734 stamp head) — MATCH.
- Both land and stamp are ancestors of origin/exo (merge-base --is-ancestor exit 0 for both; prev also exit 0) — MATCH.
- Tracked-dirty count = **0** — MATCH.

## 3. demo170 at stamp commit (via git show, no checkout)
- index.html sha256 actual `a3540e03ef7e9c98863797e8bc9815fa2dc6e20f277da982749c0c7ddbf8a375` == expected `a3540e03ef7e9c98863797e8bc9815fa2dc6e20f277da982749c0c7ddbf8a375` — MATCH.
- lite.html sha256 `e72c95cf8a6b5b2e90b304bcdf99d3869560eeba0c66860228f42d7ccf5030c0`; game3.js sha256 `af5d5749678aec89f8f644b1203f85dfd38a2f818cd8556c0132304c4f02518d`; test3.mjs sha256 `b7a404c836cbbe94c488aa7da6c24433c8936ba0f5122404aae88d007e19ebab` (observed).
- NF_SHIP_EE:1743 exactly **1×** in each of index.html, lite.html, game3.js; distinct values in each file = only `NF_SHIP_EE:1743`, no other value — MATCH.
- `longears:` occurrences in test3.mjs at stamp = **25** — MATCH (build record says 25 new pins). Total case-insensitive `longears` occurrences = 131 (includes imports/constants/source references).

## 4. Jenkins (read-only, hub-side, builders token never printed; token_len=34 only; NO job triggered)
- lastBuild = **#149, SUCCESS, building=False** — MATCH.
- Build #149 specifically: SUCCESS, building False — MATCH.
- nextBuildNumber = **150**; queue = **0 items** — MATCH.

## 5. Carried gate evidence (from ship record, not re-run)
- Unit **2486/0**.
- Jenkins nova-fox-e2e **#149 SUCCESS, 265/0**.
- Stress rung 4, run **ee1743-k4 HELD**: join **4/4**, visibility **3/3**, **p50 40 ms / p95 59 ms**; host-load breaks charged to HOST.

## 6. Awsbox staging + webroot (via hub route, read-only)
Staging ~/fox-phext-launch/site/ still carries EE 1743, not superseded — all MATCH:
- Full (nova-fox-full.html) sha256 `a3540e03ef7e9c98863797e8bc9815fa2dc6e20f277da982749c0c7ddbf8a375` == expected hub/demo170 stamped index — MATCH.
- Slot index.html sha256 `1bceec50e03d8f161b46ac415bda64a6c7fec4bda8cd75608dc865fb0576db18` — MATCH (slot-only fullUrl patch, prefix 1bceec50… as specified).
- Slot index and full each carry NF_SHIP_EE:1743 ×1 — MATCH.
- assets/1743 = **56 files** — MATCH. Observed asset hashes: phext `e51bbfdd5b15f74c24388e9a67fa595cbe1b8c13a014b3e0120b9f2790bf5e70`, phext.gz `71d243a6a62f5d90b09ac92308b31ce712834e150d7af073aa5f6d7e658e363e`, manifest `82201a16d1cc788c2620907dfd5512831173ae1caac7e269ce8d8dc338f879ac`, cover `4509036b850d4d94970b4838e9b61b0a8cef2417e2bc83426f5c6584ce82faeb`.
- install.sh sha256 `dffa932a0cc3b0a616d971a709b051a81bbe5fa1c86198871d617607a082d1e9` — unchanged, MATCH.
- Slot variants/ = exactly {1405, 1659} — MATCH: 1405 = 56 files, index `3e58ed8d275c042f06f3afa5d7b4f9f17387e4d191e4e439c6ba00d60dad9dce`, full `3ce145506502c7797a4af1e26e624f83eddb7ca89eea1551e17aa52f82911871`; 1659 = 59 files, index `a4ff2a8cff01077c2c2d4028042226488d0e03b605059c69b8a19e0c14e51196`, full `060ae6457a9946373716922d67fc4a188ca0c9918d9db20a0ca86c57bda2f1d1`.

Webroot still carries installed EE 1717 — EE 1743 is staged, NOT installed — MATCH:
- webroot index `0d813c1d94a71ac6d0461b305f711d47cded3f572dc5e387ddb2a08f26162918` (prefix 0d813c1d… as specified), full `f5e996e66544cade5fb9b0ccea8f4ce6a7c6aaa76068984f08e10e54e4c78d81`; NF_SHIP_EE:1717 ×1 in webroot index and full.

**Conclusion: the EE 1743 Long-Ears / demo170 ship record verifies end-to-end at EE 1744. The pipeline item is cleared to CLOSE.**
