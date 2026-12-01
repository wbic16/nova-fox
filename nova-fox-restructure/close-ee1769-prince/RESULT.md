# CLOSE EE 1769 — The Prince (Mesa redesign, F-GAME-90 slice 5, monster stream) — RESULT: ALL-MATCH

Read-only verification, hub-side on aletheia-core via fleet-ssh.sh, at **EE 1769** (hub: now_unix=1796069950, 2026-11-30T14:19:10-06:00, EE = floor((1796069950−1795327200)/420)+1 = 1769). Evidence: `verify.out` in this directory; scripts `hub-verify.sh`, `runner.sh`. No edits to any repo, tree, staging slot, or webroot were performed (git fetch only; Jenkins queried read-only; awsbox read-only via hub route). Gate counts were carried from the ship record, NOT re-run (see §5).

Ship record under verification: The Prince shipped at EE 1768 in consumer build demo174, land `2cc74b24031573781d71e8138f74143c1bacf02a`, stamp `07369836a7a2ccac2c01de9a1aa102662d1c3018` (source: ~/workspace/nova-fox-restructure/consumer-ee1766-prince/RESULT.md).

## Verdict: ALL-MATCH — no ship-record mismatches

## 1. REBASE-NEEDED
- Grep across top-level *.md in ~/nf-repo (BUILD-QUEUE.md, JOY-BANTER-DRAFT-EMISE.md, JOY-BANTER.md, MR-ENTRY.md, README.md): **total 0 occurrences** — MATCH (expect 0).

## 2. Hub ~/nf-repo commit chain (after git fetch origin)
- origin/exo == ls-remote exo == stamp `07369836a7a2ccac2c01de9a1aa102662d1c3018` — MATCH. Exo has NOT moved past the EE 1768 stamp.
- Stamp parent (stamp^) = land `2cc74b24031573781d71e8138f74143c1bacf02a` — MATCH.
- Land parent (land^) = `bba1e5648515553d92170dc7d25e570f029c284a` (EE 1757 stamp head) — MATCH.
- Both land and stamp are ancestors of origin/exo (merge-base --is-ancestor exit 0 for both; prev also exit 0) — MATCH.
- Tracked-dirty count = **0** — MATCH. demo174 materialization in ~/nf-repo = absent — MATCH.

## 3. demo174 at stamp commit (via git show, no checkout)
- index.html sha256 actual `59b31efc8d0ba1b6047fa6c4ac034843485127aef4d10107bce6f7eb73cb1df2` == expected `59b31efc8d0ba1b6047fa6c4ac034843485127aef4d10107bce6f7eb73cb1df2` — MATCH.
- lite.html sha256 actual `7f4df9885a5ceba8dbd5540ac484b16051040287bbddd609c1bce7f7f22c46ea` == expected `7f4df9885a5ceba8dbd5540ac484b16051040287bbddd609c1bce7f7f22c46ea` — MATCH.
- game3.js sha256 `2ef2ff2748c2ab695c902867d9aeea190a293c49fbfa5916581eecdcdee069e8`; test3.mjs sha256 `ddc985b6efc65b0d30feb4146a4115bba05cac7425b79bea31c017982eb1dd67` (test3 matches the producer record) — observed.
- NF_SHIP_EE:1768 exactly **1×** in each of index.html, lite.html, game3.js; distinct values in each file = only `NF_SHIP_EE:1768`, no other NF_SHIP_EE value — MATCH.
- `prince:` pins in test3.mjs at stamp = **15** literal occurrences (`grep -o 'prince:'` = 15, lines 8904–8956 in verify.out, each a distinct check) — MATCH to the expected 15. No counting-method expansion needed: literal source count equals the runtime pin count for this item.

## 4. Jenkins (read-only, hub-side, builders token never printed; token_len=34 only; NO job triggered)
- lastBuild = **#153, SUCCESS, building=False** — MATCH.
- Build #153 specifically: SUCCESS, building False — MATCH.
- nextBuildNumber = **154**; queue = **0 items** — MATCH.

## 5. Carried gate evidence (from ship record, not re-run)
- Unit **2520/0** (landed and stamped runs).
- Jenkins nova-fox-e2e **#153 SUCCESS, 265/0**, empty failure-name set.
- Stress rung 4, run **ee1767-k4**: join 4/4, visibility min/median 3, pooled p50 38 ms / p95 69 ms, 0 errors/wedges; host-load breaks charged to HOST.
- Per-ship legs carried: Gumroad **BLOCKED** — connector not_connected; **WIKI-SYNC: synced (EE 1768) — 1 scrolls changed, 0 added**.
- Gumroad artifact (local, consumer dir): nova-fox.html **6,662,368 bytes, sha256 59b31efc8d0ba1b6047fa6c4ac034843485127aef4d10107bce6f7eb73cb1df2** — MATCH to the ship record.

## 6. Awsbox staging + webroot (via hub route, read-only)
Staging ~/fox-phext-launch/site/ carries EE 1768 — all MATCH:
- Full (nova-fox-full.html) sha256 `59b31efc8d0ba1b6047fa6c4ac034843485127aef4d10107bce6f7eb73cb1df2` == expected hub/demo174 stamped index — MATCH.
- Slot index.html sha256 `138c05f36af0656bf4ee74611a38249fe7a84ac019005a3bcec099de2f2f986f` — MATCH (differs from hub lite `7f4df988…` by exactly the recorded fullUrl patch only, per the ship record).
- Slot index and full each carry NF_SHIP_EE:1768 ×1 — MATCH. Full title "Nova Fox (EE1768)".
- assets/1768 = **56 files** — MATCH. Asset hashes: phext `54b4a39313bdbbb1cc421586c3b5de06ba3f6d86c8eabccd963c1c6e229a41c1`, phext.gz `bd95129c1126f2659e3c454534c781a0b312cd3dd1bf6ca1441a1c16c40c6447`, manifest `ae6c53bd74608ddd2d62ea72e2187c111adae96ce4c322f9a4d3b7ebb84e1f44`, cover `4509036b850d4d94970b4838e9b61b0a8cef2417e2bc83426f5c6584ce82faeb` — all MATCH.
- install.sh sha256 `dffa932a0cc3b0a616d971a709b051a81bbe5fa1c86198871d617607a082d1e9` — unchanged, MATCH.
- Slot variants/ = exactly {1405, 1659} — MATCH: 1405 = 56 files, index `3e58ed8d275c042f06f3afa5d7b4f9f17387e4d191e4e439c6ba00d60dad9dce`, full `3ce145506502c7797a4af1e26e624f83eddb7ca89eea1551e17aa52f82911871`; 1659 = 59 files, index `a4ff2a8cff01077c2c2d4028042226488d0e03b605059c69b8a19e0c14e51196`, full `060ae6457a9946373716922d67fc4a188ca0c9918d9db20a0ca86c57bda2f1d1` — all MATCH.

Webroot still carries installed EE 1717 — EE 1768 is staged, NOT installed — MATCH:
- webroot index `0d813c1d94a71ac6d0461b305f711d47cded3f572dc5e387ddb2a08f26162918`, full `f5e996e66544cade5fb9b0ccea8f4ce6a7c6aaa76068984f08e10e54e4c78d81`; NF_SHIP_EE:1717 ×1 in webroot index and full.

**Conclusion: the EE 1768 Prince / demo174 ship record verifies end-to-end at EE 1769. The pipeline item is cleared to CLOSE.**
