# CLOSE EE 1811 — The Small One (monster stream) — RESULT: ALL-MATCH

Read-only verification, hub-side on aletheia-core via fleet-ssh.sh, at **EE 1811** (hub: now_unix=1796087671, 2026-11-30T19:14:31-06:00 CST, EE = floor((1796087671−1795327200)/420)+1 = 1811). Evidence: `verify.out` and `smallone-count.out` in this directory; scripts `hub-verify.sh`, `runner.sh`, `check-smallone.sh`. No edits to any repo, tree, staging slot, or webroot were performed (git fetch only; Jenkins queried read-only via builders token, token never printed — length 34 only; awsbox read-only via hub route). No unit/e2e re-run — this is a read-only CLOSE verification.

Ship record under verification: The Small One (new monster kind `smallone`, F-GAME-90 §4 item 4) shipped at EE 1809 in consumer build demo180, land `482861d2995d2115c9d1b1755922049b24b0e065`, stamp `24dca1131a9d5bd3e2c20f4f1baca209def8ec7a` (source: ~/workspace/nova-fox-restructure/regate-ee1808-smallone/RESULT.md).

## Verdict: ALL-MATCH — no mismatches

## 1. REBASE-NEEDED
- Grep across top-level *.md in ~/nf-repo (BUILD-QUEUE.md, JOY-BANTER-DRAFT-EMISE.md, JOY-BANTER.md, MR-ENTRY.md, README.md): **total 0 occurrences** — MATCH (expect 0).

## 2. Hub ~/nf-repo commit chain (after git fetch origin)
- origin/exo == ls-remote exo == stamp `24dca1131a9d5bd3e2c20f4f1baca209def8ec7a` — MATCH. Exo has NOT moved past the EE 1809 stamp.
- Stamp parent (stamp^) = land `482861d2995d2115c9d1b1755922049b24b0e065` — MATCH.
- Land parent (land^) = prev `e3e9c39227dff607d647d8ead59eddb3ef031f08` (EE 1792 stamp) — MATCH.
- Land, stamp, and prev (e3e9c39) are all ancestors of origin/exo (merge-base --is-ancestor exit 0 for each) — MATCH.
- Tracked-dirty count = **0** — MATCH. demo180 materialization in ~/nf-repo = **absent** — MATCH.

## 3. demo180 at stamp commit (via git show, no checkout)
- index.html sha256 `9d452bcb6ee7a8c57f78b0179717c38b36fa9e321f4b0b7486f529e2c145f8df` — MATCH to expected.
- lite.html sha256 `26004e3b4b7ab1c056af1602ccfbc638981198275203705925dbefbb4bee0d06` — MATCH to expected.
- game3.js sha256 `13025df1df04a3a03fc5a3fc5559e9af00ecbf32dab9a8297922b6b7a5fc22f8`; test3.mjs sha256 `dabfc0832c645767a0cd0a0a0ec600f12740844b15711bcc157ba83c8f2dd325`; world.js sha256 `64dc3b77581966a822a121c24a0e468ddd464195a482de0330bdb0ac00829f56` — observed.
- NF_SHIP_EE:1809 exactly **1×** in each of index.html, lite.html, game3.js; distinct NF_SHIP_EE values in each file = only `NF_SHIP_EE:1809`, no other value — MATCH.
- Small One pins — method: literal `grep -o` / `grep -n` on `git show <stamp>:builds/demo180/test3.mjs` (verify.out), plus a follow-up count in `smallone-count.out`:
  - Literal `smallone:` occurrences total = **50**.
  - `check("smallone:` occurrences = **49** — MATCH to the expected 49 new smallone pins.
  - The 50th literal is not a check: line 10080, `gameSrc.includes('smallone: { name: "THE SMALL ONE"')`, the source-string argument inside the intro-card pin at line 10079. Reconciled fully; no discrepancy.
  - Total case-insensitive `smallone` occurrences in test3.mjs = 164 (observed).
- SMALLONE constants in world.js at stamp (git show, grep -n): **12× `SMALLONE`** — the designed constants at lines 4967–4973: `SMALLONE_FLINCH_LEAD_MS = 120` (flinch lead 120 ms — MATCH), `SMALLONE_EAR_SCALE = 1.25` (ear scale 1.25 — MATCH), `SMALLONE_BODY_SCALE = 0.6` (body scale 0.6 — MATCH), plus `SMALLONE_VOICE_HZ = 880`, `SMALLONE_VOICE_HZ2 = 1170`, `SMALLONE_VOICE_GAIN = 0.1`, `SMALLONE_VOICE_MS = 90`, and the `smallOneEarScale`/`smallOneBodyScale` helpers and flinch-window use (lines 4974–4982). Lowercase `smallone` in world.js = 22 occurrences (observed).

## 4. Jenkins (read-only, hub-side; NO job triggered)
- lastBuild = **#160, SUCCESS, building=False** — MATCH.
- Build #160 specifically: SUCCESS, building False — MATCH.
- nextBuildNumber = **161**; queue = **0 items** — MATCH.

## 5. Awsbox staging + webroot (via hub route, read-only)
Staging ~/fox-phext-launch/site/ carries EE 1809 — all MATCH:
- Full (nova-fox-full.html) sha256 `9d452bcb6ee7a8c57f78b0179717c38b36fa9e321f4b0b7486f529e2c145f8df` — MATCH to expected full hash.
- Slot index.html sha256 `3d4bb82ad187f2df4bc0786e7d84ecfdbefe072295f1489eb79f3d674512cd8d` — MATCH (differs from hub lite by exactly the recorded fullUrl patch, per ship record).
- Slot index and full each carry NF_SHIP_EE:1809 ×1 — MATCH. Full title "Nova Fox (EE1809)".
- assets/1809 = **56 files** — MATCH. Asset hashes: phext `4945fc78d173a3f56a61d447c383c96f61ad0b9b67897ce5a9f833b513da0f02`, phext.gz `a58c83f1f938baf9d5c9d79f748d0167fe04955803276e4a5e4f7c0bc28c392e`, manifest `97b2562a6da082a86c0cdd3cc5c8d54577a286259dc6b750474cce054b24374c`, cover (assets/cover.jpg) `4509036b850d4d94970b4838e9b61b0a8cef2417e2bc83426f5c6584ce82faeb` — all MATCH.
- install.sh sha256 `dffa932a0cc3b0a616d971a709b051a81bbe5fa1c86198871d617607a082d1e9` — unchanged, MATCH.
- Slot variants/ = exactly {1405, 1659} — MATCH: 1405 = 56 files, index `3e58ed8d275c042f06f3afa5d7b4f9f17387e4d191e4e439c6ba00d60dad9dce`, full `3ce145506502c7797a4af1e26e624f83eddb7ca89eea1551e17aa52f82911871`; 1659 = 59 files, index `a4ff2a8cff01077c2c2d4028042226488d0e03b605059c69b8a19e0c14e51196`, full `060ae6457a9946373716922d67fc4a188ca0c9918d9db20a0ca86c57bda2f1d1` — all MATCH to the ship record.

Webroot currently carries installed EE 1779 — EE 1809 is staged, NOT installed:
- webroot index `f952bd27b9edc3c0b1eeb2b22bc69321e71fdd02d83e0f76649c380be5792ab5`, full `2f38f85d9bf23cb53d88fd4b6dcf7ecaa7677bd4b63620071f8f65e9f74e85fd`; NF_SHIP_EE:1779 ×1 in webroot index and full; full title "Nova Fox (EE1779)". This matches the ship record (webroot was the installed EE 1779 build at stage time and the consumer window did not write it). Installing EE 1809 remains Will's sudo step.

## 6. Hub measured time
- now_unix=1796087671, date 2026-11-30T19:14:31-06:00 (CST), EE computed = **1811** — matches this CLOSE tick's EE.

**Conclusion: the EE 1809 Small One / demo180 ship record verifies end-to-end at EE 1811. The pipeline item is cleared to CLOSE.**
