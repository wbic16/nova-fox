# CLOSE EE 1668 — ExoSand micro-opt + grains (shipped EE 1659, demo154) — RESULT

## Verdict: ALL-MATCH

No mismatches. All six verification groups match the EE 1657–1659 consumer ship record (`~/workspace/nova-fox-restructure/consumer-ee1657-window/RESULT.md`), with the two expected supersessions noted (hub exo and awsbox staging now carry EE 1665 — expected, not mismatches).

- **Verification EE (hub-side): EE 1668** — computed on aletheia-core at 2026-11-30 02:32:15 CST (unix 1796027535; EE = floor((1796027535−1795327200)/420)+1 = 1668).
- Evidence: `verify.out` (main run, includes appended pin-block count run), `verify2.out`, `hub-verify.sh`, `hub-verify2.sh`, `run-verify.sh`. Read-only throughout: no edits, pushes, Jenkins triggers, staging, or stamping.

## 1. Hub exo — MATCH
- `git fetch origin` exit 0 in ~/nf-repo on aletheia-core.
- origin/exo == ls-remote exo == **e28448347aebe8a37f5e6b790ada04bc7ffe8dc4** ("demo156: stamp NF_SHIP_EE:1665") — the expected current head (EE 1665 superseded EE 1659, expected).
- EE 1659 stamp **2bbf88d1423f593cc36a27bcb2af17cf9e0e43e2** exists, **is an ancestor of origin/exo** (merge-base --is-ancestor exit 0), and its **parent is land commit c21f7aa7f3257a055a3c1736b8fd016126af8990** — exact match.
- **Commits after 2bbf88d on exo: 2** (901b029 EE 1661 land, e284483 EE 1665 stamp).
- ~/nf-repo tracked-dirty: 0.

## 2. demo154 at stamp commit 2bbf88d (via git show) — MATCH
- index.html (full artifact) sha256: **060ae6457a9946373716922d67fc4a188ca0c9918d9db20a0ca86c57bda2f1d1** — exact match to ship record (6,558,643 B).
- lite.html sha256: **34e9576361fd14ffef026bde2640f8a0a37ce3416ad9a0007b0acd58f840c765** — exact match to the hub lite hash in the ship record.
- NF_SHIP_EE:1659 exactly **1×** in each of index.html, lite.html, game3.js; no other NF_SHIP_EE value in any of those three files.

## 3. ExoSand feature presence at stamp commit — MATCH
world.js (builds/demo154 at 2bbf88d):
- `sandGrainHash` ×3 (export at line 1730), `sandGrainMix` ×1 (export at 1734; the literal phrase "grain mix" is 0 — the marker is present by its exact function name; comment at 1722 reads "one hash stands for the mix"), `sandGrainPacking` ×1 (export at 1742, class 0..3).
- `isSandBearingAt` ×3 (export at line 1415, uses at 1489, 1588), with the height-cache markers present under their actual names: `SAND_HEIGHT_CACHE_CHUNKS` = 256, `_sandHeightCache` (Map), `sandHeightCache` ×5 / `_sandHeight` ×7, and the comment "The judgement caches heights per chunk" (lines 1393–1409). (The generic spellings `heightCache`/`height cache`/`cachedHeight` are 0 — cache present by its real names, not absent.)
- `meltWouldFlow` ×1 (export at line 1623).
game3.js / test3.mjs:
- game3.js: `ExoSand` ×3, including the EE 1648 micro-opt tint-pass comment at line 1945.
- test3.mjs: ExoSand MICRO-OPT + GRAINS (EE 1648) pin block present at line 14011; block (117 lines, to line 14128 exclusive) contains exactly **11 `check(` pins** (4 MICRO + 5 GRAIN + 2 PERF) — matches the ship record's 11 ExoSand unit pins.
- Carried gate arithmetic (not re-run, per CLOSE pattern): unit total **2363 = 2319 + 11 ExoSand + 6 lighting + 9 water + 7 wind + 11 historic**.

## 4. REBASE-NEEDED — MATCH
- Per-file `grep -c 'REBASE-NEEDED'` across top-level *.md in ~/nf-repo on the hub (BUILD-QUEUE.md, JOY-BANTER-DRAFT-EMISE.md, JOY-BANTER.md, MR-ENTRY.md, README.md — all 0): **REBASE_TOTAL: 0**.

## 5. Awsbox via hub route, read-only — MATCH (EE 1665 supersession expected)
Staging slot ~/fox-phext-launch/site/ now carries EE 1665 (superseded EE 1659 — NOT a mismatch):
- Full (nova-fox-full.html) sha256: **f6286104d31f35d9dee29f78aa5e4526144d7b96f8f83fa625e774a5903a1d2a** — exact expected match.
- Slot index.html sha256: 9af3c06b7b24dc44e78cca3452610a69ef49cfb8f97bb09483e617785c90e5b9 (reported actual; lite + slot patch form).
- Slot index and full each carry NF_SHIP_EE:1665 ×1.
- assets/ present; assets/1665 present with 56 files.
- variants/ present, **pins count: 10** (1405, 1458, 1562, 1578, 1581, 1598, 1603, 1616, 1621, 1630).
- install.sh sha256: **dffa932a0cc3b0a616d971a709b051a81bbe5fa1c86198871d617607a082d1e9** — exact expected match.
Webroot /sites/web/fox.phext.io — actual current state:
- NF_SHIP_EE: **1654** (×1 in index and full) — still EE 1654, EE 1665 not installed; unchanged from the last CLOSE record.
- Webroot index sha256 dba8cbcf0820ec9e00b519dff1a66df7520f30c6dd87b702fdec6898e642b4cc; full sha256 aa8a6a152dbb952a073ab4eb09c17b83f160533262ffdf1826a4a6f0fa9b8fdb. No assets/1665, no variants/ in webroot.

## 6. Jenkins nova-fox-e2e, read-only via hub builders token — MATCH
- Token read hub-side from /root/ldap-credentials.txt; length 34 only reported, token never printed.
- lastBuild **#134, result SUCCESS, building false**; lastCompletedBuild #134; lastSuccessfulBuild #134; **nextBuildNumber 135**; **queue count 0**. Expected lastBuild #134 SUCCESS — match.

## Carried gate counts (from the ship record, NOT re-run)
- Unit: **2363 passed / 0 failed**.
- Jenkins nova-fox-e2e **#133 SUCCESS, 265 passed / 0 failed** (empty failure-name set).
- Stress rung 4 gameplay **HELD** (join 4/4, visibility 3/3, p50 30 ms / p95 56 ms, 0 errors/wedges), with the sole load break charged to host contention, not the build.
