# CLOSE EE 1758 — F-GAME-114 "the guardian never enters the wall" — RESULT: ALL-MATCH

Read-only verification, hub-side on aletheia-core via fleet-ssh.sh, at **EE 1758** (hub: now_unix=1796065366, 2026-11-30T13:02:46-06:00, EE = floor((1796065366−1795327200)/420)+1 = 1758). Evidence: `verify.out` in this directory (plus `inspect.out` for the pin-count expansion, §3); scripts `hub-verify.sh`, `runner.sh`. No edits to any repo, tree, staging slot, or webroot were performed (git fetch only; Jenkins queried read-only; awsbox read-only via hub route). Gate counts were carried from the ship record, NOT re-run (see §5).

Ship record under verification: F-GAME-114 shipped at EE 1757 in consumer build demo172, land `2cd5d3107cedb22847246a75825bdad495621c7a`, stamp `bba1e5648515553d92170dc7d25e570f029c284a` (source: ~/workspace/nova-fox-restructure/consumer-ee1756-fgame114/RESULT.md).

## Verdict: ALL-MATCH — no ship-record mismatches

One counting-method clarification is recorded in §3: the literal source-text count of `fgame114:` in test3.mjs is 7 sites, which expand at runtime to the expected 19 pins (1 static + 6 per phase × 3 phases). The ship record's "19 pins" is the runtime count and it matches.

## 1. REBASE-NEEDED
- Grep across top-level *.md in ~/nf-repo (BUILD-QUEUE.md, JOY-BANTER-DRAFT-EMISE.md, JOY-BANTER.md, MR-ENTRY.md, README.md): **total 0 occurrences** — MATCH (expect 0).

## 2. Hub ~/nf-repo commit chain (after git fetch origin)
- origin/exo == ls-remote exo == stamp `bba1e5648515553d92170dc7d25e570f029c284a` — MATCH. Exo has NOT moved past the EE 1757 stamp.
- Stamp parent (stamp^) = land `2cd5d3107cedb22847246a75825bdad495621c7a` — MATCH.
- Land parent (land^) = `bc23c7f4084f6b8337b18ef0a492a20492f23f92` (EE 1743 stamp head) — MATCH.
- Both land and stamp are ancestors of origin/exo (merge-base --is-ancestor exit 0 for both; prev also exit 0) — MATCH.
- Tracked-dirty count = **0** — MATCH.

## 3. demo172 at stamp commit (via git show, no checkout)
- index.html sha256 actual `c7fa6d5067d1ee92e350ac245ed93da2ef9a95747762d2040030061dfc600c41` == expected `c7fa6d5067d1ee92e350ac245ed93da2ef9a95747762d2040030061dfc600c41` — MATCH.
- lite.html sha256 actual `aeb249bcb0b42117e8ca194c1c7e3ae3e4555a15160ee5299e24a4e2b0c00145` == expected `aeb249bcb0b42117e8ca194c1c7e3ae3e4555a15160ee5299e24a4e2b0c00145` — MATCH.
- game3.js sha256 `461088269da865691d87a4e4df5539c9e1d014ff8da9a9d5b1e16b720ea7f8e4`; test3.mjs sha256 `147405837dda7c76cc9e37a44d84f29c985ae231de31e45d34e0d13fc50d2d7d` (observed).
- NF_SHIP_EE:1757 exactly **1×** in each of index.html, lite.html, game3.js; distinct values in each file = only `NF_SHIP_EE:1757`, no other NF_SHIP_EE value — MATCH.
- `fgame114:` pins in test3.mjs at stamp = **19 runtime pins** — MATCH to the expected 19, counted as executed checks: 1 static check (body half-extent constant) + 6 checks inside the `for (const hp of [30, 20, 10])` phase loop (passability, stalk, recoil, rush, settle, regression) × 3 phases = 19. Literal source-text occurrences (`grep -o 'fgame114:'`) = **7** (the 1 static site + the 6 loop-body sites) — see `verify.out` (fgame114_colon_count_test3=7) and `inspect.out` (the full loop text, sed 9860–10020, showing the 3-phase loop). This is a counting-method note, not a ship-record mismatch: the record's 19 is the runtime pin count.

## 4. Jenkins (read-only, hub-side, builders token never printed; token_len=34 only; NO job triggered)
- lastBuild = **#151, SUCCESS, building=False** — MATCH.
- Build #151 specifically: SUCCESS, building False — MATCH.
- nextBuildNumber = **152**; queue = **0 items** — MATCH.

## 5. Carried gate evidence (from ship record, not re-run)
- Unit **2505/0**.
- Jenkins nova-fox-e2e **#151 SUCCESS, 265/0**.
- Stress rung 4, run **ee1756-k4 HELD** with host-load breaks charged to HOST.

## 6. Awsbox staging + webroot (via hub route, read-only)
Staging ~/fox-phext-launch/site/ carries EE 1757 — all MATCH:
- Full (nova-fox-full.html) sha256 `c7fa6d5067d1ee92e350ac245ed93da2ef9a95747762d2040030061dfc600c41` == expected hub/demo172 stamped index — MATCH.
- Slot index.html sha256 `c8ce1e866e2ee89b5fde503b551e057222b28e86fdc202eefecc382789bd7800` — MATCH.
- Slot index and full each carry NF_SHIP_EE:1757 ×1 — MATCH.
- assets/1757 = **56 files** — MATCH. Asset hashes: phext `3874b265fa94f9717d141f19afc43b47b4dc195249a7e645a71eb487e2dd8cc6`, phext.gz `c407473f151fc50c9737be8849c47406a0c5357504f12caae557b4a21318c093`, manifest `6f18e024678992f9ca0632aa2c8f76e49d89a18f09b030f09b22338933350bdb`, cover `4509036b850d4d94970b4838e9b61b0a8cef2417e2bc83426f5c6584ce82faeb` — all MATCH.
- install.sh sha256 `dffa932a0cc3b0a616d971a709b051a81bbe5fa1c86198871d617607a082d1e9` — unchanged, MATCH.
- Slot variants/ = exactly {1405, 1659} — MATCH: 1405 = 56 files, index `3e58ed8d275c042f06f3afa5d7b4f9f17387e4d191e4e439c6ba00d60dad9dce`, full `3ce145506502c7797a4af1e26e624f83eddb7ca89eea1551e17aa52f82911871`; 1659 = 59 files, index `a4ff2a8cff01077c2c2d4028042226488d0e03b605059c69b8a19e0c14e51196`, full `060ae6457a9946373716922d67fc4a188ca0c9918d9db20a0ca86c57bda2f1d1` — all MATCH.

Webroot still carries installed EE 1717 — EE 1757 is staged, NOT installed — MATCH:
- webroot index `0d813c1d94a71ac6d0461b305f711d47cded3f572dc5e387ddb2a08f26162918`, full `f5e996e66544cade5fb9b0ccea8f4ce6a7c6aaa76068984f08e10e54e4c78d81`; NF_SHIP_EE:1717 ×1 in webroot index and full.

**Conclusion: the EE 1757 F-GAME-114 / demo172 ship record verifies end-to-end at EE 1758 (with the §3 pin counting-method clarification). The pipeline item is cleared to CLOSE.**
