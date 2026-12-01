# CLOSE EE 1669 — Atmosphere stack (lighting/water/wind) (shipped EE 1659, demo154) — RESULT

## Verdict: ALL-MATCH

No mismatches. All six verification groups match the EE 1657–1659 consumer ship record (`~/workspace/nova-fox-restructure/consumer-ee1657-window/RESULT.md`), with the two expected supersessions noted (hub exo and awsbox staging now carry EE 1665 — expected, not mismatches).

- **Verification EE (hub-side): EE 1669** — computed on aletheia-core at 2026-11-30 02:38:01 CST (unix 1796027881; EE = floor((1796027881−1795327200)/420)+1 = 1669).
- Evidence: `verify.out` (main run), `verify2.out` (atmosphere pin-prefix/block-segment counts), `hub-verify.sh`, `hub-verify2.sh`, `run-verify.sh`, `run-verify2.sh`. Read-only throughout: no edits to the repo, no pushes, no Jenkins triggers, no staging, no stamping.

## 1. Hub exo — MATCH
- `git fetch origin` exit 0 in ~/nf-repo on aletheia-core.
- origin/exo == ls-remote exo == **e28448347aebe8a37f5e6b790ada04bc7ffe8dc4** ("demo156: stamp NF_SHIP_EE:1665") — the expected current head (EE 1665 supersession, expected).
- EE 1659 stamp **2bbf88d1423f593cc36a27bcb2af17cf9e0e43e2** exists, **is an ancestor of origin/exo** (merge-base --is-ancestor exit 0), and its **parent is land commit c21f7aa7f3257a055a3c1736b8fd016126af8990** — exact match.
- **Commits after 2bbf88d on exo: 2** (901b029 EE 1661 land, e284483 EE 1665 stamp).
- ~/nf-repo tracked-dirty: **0**.

## 2. demo154 at stamp commit 2bbf88d (via git show) — MATCH
- index.html sha256: **060ae6457a9946373716922d67fc4a188ca0c9918d9db20a0ca86c57bda2f1d1** — exact match to ship record (6,558,643 B).
- lite.html sha256: **34e9576361fd14ffef026bde2640f8a0a37ce3416ad9a0007b0acd58f840c765** — exact match to ship record.
- NF_SHIP_EE:1659 exactly **1×** in each of index.html, lite.html, game3.js; **no other NF_SHIP_EE value** in any of those three files.

## 3. Atmosphere markers at stamp commit (builds/demo154) — MATCH
world.js:
- `sunDirFor` **×3** — lines 339 (comment), 345 (export), 362 (use in sunGradeFor) — matches ship record ×3.
- `sunGradeFor` **×1** — line 361 (export).
- `waterSurfaceY` **×2** — lines 375 (export), 409 (use in waterCellsForChunk) — matches ship record ×2.
- `waterCellsForChunk` **×1** — line 404 (export).
- `windFor` **×1** — line 390 (export) — matches ship record ×1.

game3.js:
- `atmoState` **×1** — line 14143. `windState` **×1** — line 14142. `MOTE_COUNT` **×6** — lines 13123 (const = 240), 13125, 13126, 13129, 13148, 14143.

test3.mjs atmosphere pin blocks (verify.out + verify2.out):
- Block headers, each exactly **1×**: wind — line 14128 `atmosphere slice 3: the winds of change (F-GAME-112, EE 1649)`; water — line 14140 `atmosphere slice 2: water (F-GAME-111, EE 1649)`; lighting — line 14166 `atmosphere slice 1: lighting (F-GAME-110, EE 1649)`. (File order is wind → water → lighting, the reverse of stack order, from the EOF-append landings.)
- Pin counts by `check("atmo-…:` prefix and by block segment: **lighting (atmo-110) 6, water (atmo-111) 9, wind (atmo-112) 7 — total 22** — exact match to expected 6 + 9 + 7.
- Carried gate arithmetic confirmed: **2363 = 2319 + 11 ExoSand + 6 lighting + 9 water + 7 wind + 11 historic**.

## 4. REBASE-NEEDED — MATCH
- Per-file `grep -c 'REBASE-NEEDED'` across top-level *.md in ~/nf-repo on the hub (BUILD-QUEUE.md, JOY-BANTER-DRAFT-EMISE.md, JOY-BANTER.md, MR-ENTRY.md, README.md — all 0): **REBASE_TOTAL: 0**.

## 5. Awsbox via hub route, read-only — MATCH (EE 1665 supersession expected)
Staging slot ~/fox-phext-launch/site/ now carries EE 1665 (superseded EE 1659 — NOT a mismatch):
- Full (nova-fox-full.html) sha256: **f6286104d31f35d9dee29f78aa5e4526144d7b96f8f83fa625e774a5903a1d2a** — exact expected match.
- Slot index.html sha256: **9af3c06b7b24dc44e78cca3452610a69ef49cfb8f97bb09483e617785c90e5b9** — exact expected match (prefix 9af3c06b…).
- Slot index and full each carry NF_SHIP_EE:1665 ×1.
- assets/1665 present with **56 files**.
- variants/ present, **pins count: 10** (1405, 1458, 1562, 1578, 1581, 1598, 1603, 1616, 1621, 1630).
- install.sh sha256: **dffa932a0cc3b0a616d971a709b051a81bbe5fa1c86198871d617607a082d1e9** — exact expected match.

Webroot /sites/web/fox.phext.io — still EE 1654, not installed with EE 1665:
- Webroot index sha256 **dba8cbcf0820ec9e00b519dff1a66df7520f30c6dd87b702fdec6898e642b4cc**; full sha256 **aa8a6a152dbb952a073ab4eb09c17b83f160533262ffdf1826a4a6f0fa9b8fdb** — exact expected matches.
- Index and full each carry NF_SHIP_EE:1654 ×1; assets/1654 present, **no assets/1665, no variants/ in webroot**.

## 6. Jenkins nova-fox-e2e, read-only via hub builders token — MATCH
- Token read hub-side from /root/ldap-credentials.txt via sudo -n; length **34** only reported, token never printed.
- lastBuild **#134, result SUCCESS, building false**; lastCompletedBuild #134; lastSuccessfulBuild #134; **nextBuildNumber 135**; **queue count 0**.

## Carried gate counts (from the ship record, NOT re-run)
- Unit: **2363 passed / 0 failed**.
- Jenkins nova-fox-e2e **#133 SUCCESS, 265 passed / 0 failed** (empty failure-name set).
- Stress rung 4 gameplay **HELD** (join 4/4, visibility 3/3, p50 30 ms / p95 56 ms, 0 errors/wedges), with the sole load break charged to host contention, not the build.
