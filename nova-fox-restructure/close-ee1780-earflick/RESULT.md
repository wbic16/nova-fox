# CLOSE EE 1780 — Wire the Prince's dormant ear-flick trigger (engine stream) — RESULT: ALL-MATCH

Read-only verification, hub-side on aletheia-core via fleet-ssh.sh, at **EE 1780** (hub: now_unix=1796074751, 2026-11-30T15:39:11-06:00 CST, EE = floor((1796074751−1795327200)/420)+1 = 1780). Evidence: `verify.out` in this directory; scripts `hub-verify.sh`, `runner.sh`. No edits to any repo, tree, staging slot, or webroot were performed (git fetch only; Jenkins queried read-only via builders token, token never printed — length 34 only; awsbox read-only via hub route). No unit/e2e re-run — this is a read-only CLOSE verification.

Ship record under verification: ear-flick trigger wiring shipped at EE 1779 in consumer build demo176, land `c149acc047f03daa6419a1c7785f22446e260592`, stamp `4d88d85d16e22a22ae87b9dd7cbbe72f46ff7f6c` (source: ~/workspace/nova-fox-restructure/consumer-ee1778-earflick/RESULT.md).

## Verdict: ALL-MATCH — no mismatches

## 1. REBASE-NEEDED
- Grep across top-level *.md in ~/nf-repo (BUILD-QUEUE.md, JOY-BANTER-DRAFT-EMISE.md, JOY-BANTER.md, MR-ENTRY.md, README.md): **total 0 occurrences** — MATCH (expect 0).

## 2. Hub ~/nf-repo commit chain (after git fetch origin)
- origin/exo == ls-remote exo == stamp `4d88d85d16e22a22ae87b9dd7cbbe72f46ff7f6c` — MATCH. Exo has NOT moved past the EE 1779 stamp.
- Stamp parent (stamp^) = land `c149acc047f03daa6419a1c7785f22446e260592` — MATCH.
- Land parent (land^) = `07369836a7a2ccac2c01de9a1aa102662d1c3018` (EE 1768 stamp) — MATCH.
- Land, stamp, and prev (0736983) are all ancestors of origin/exo (merge-base --is-ancestor exit 0 for each) — MATCH.
- Tracked-dirty count = **0** — MATCH. demo176 materialization in ~/nf-repo = **absent** — MATCH. (Ship worktree ~/nf-ship-ee1779/builds/demo176 is PRESENT, as expected — that is the ship worktree, not ~/nf-repo.)

## 3. demo176 at stamp commit (via git show, no checkout)
- index.html sha256 `2f38f85d9bf23cb53d88fd4b6dcf7ecaa7677bd4b63620071f8f65e9f74e85fd` — MATCH to expected.
- lite.html sha256 `c08c62dd5591ac2fceb9a91ea2e00e9fa4d7e3dea314694d08145c643e44be55` — MATCH to expected.
- game3.js sha256 `00fa5fcc1774dfe2e0802a9200b284fd9d5d4de63463747748209dbd2e941bbc`; test3.mjs sha256 `5f9f09fbd5f92c0970483fa2ccda38770c55885c1db0fb6850e194014c7d1926` (matches producer record) — observed.
- NF_SHIP_EE:1779 exactly **1×** in each of index.html, lite.html, game3.js; distinct NF_SHIP_EE values in each file = only `NF_SHIP_EE:1779`, no other value — MATCH.
- Ear-flick writer pins — method: literal `grep -o` / `grep -n` on `git show <stamp>:builds/demo176/game3.js` and `.../test3.mjs`:
  - game3.js `_lastSoundAt`: **4 total occurrences = 1 reader + 3 writers** — MATCH to expected (reader + 3 writers). Reader: line 6486 `const snd = m._lastSoundAt || 0;` (1× `m._lastSoundAt || 0`). Writers: 2× `m._lastSoundAt = performance.now()` (line 7648 stepFightEvents spit site; line 8186 applyStrikeHit) + 1× `best._lastSoundAt = performance.now()` (line 8322 tryStrike) = 3 assignments.
  - test3.mjs ear-flick pins: **5** literal `prince: ear-flick` check lines (lines 8937, 8941, 8945, 8949, 8957: spit writer, applyStrikeHit writer, tryStrike/best writer, mesa-gated-at-every-site, performance.now()-clock) — MATCH to the build record's 5 new pins. Total `prince:` occurrences in test3.mjs = 20.

## 4. Jenkins (read-only, hub-side; NO job triggered)
- lastBuild = **#155, SUCCESS, building=False** — MATCH.
- Build #155 specifically: SUCCESS, building False — MATCH.
- nextBuildNumber = **156**; queue = **0 items** — MATCH.

## 5. Awsbox staging + webroot (via hub route, read-only)
Staging ~/fox-phext-launch/site/ carries EE 1779 — all MATCH:
- Full (nova-fox-full.html) sha256 `2f38f85d9bf23cb53d88fd4b6dcf7ecaa7677bd4b63620071f8f65e9f74e85fd` — MATCH to expected full hash.
- Slot index.html sha256 `f952bd27b9edc3c0b1eeb2b22bc69321e71fdd02d83e0f76649c380be5792ab5` — MATCH (differs from hub lite by exactly the recorded fullUrl patch, per ship record).
- Slot index and full each carry NF_SHIP_EE:1779 ×1 — MATCH. Full title "Nova Fox (EE1779)".
- assets/1779 = **56 files** — MATCH. Asset hashes: phext `1907a1dd17e816a211fc44b5d30149de30cf1c0558904a1057e783af70a82c26`, phext.gz `fc44bcfd7dcc9fbfee4fe68bffc89e6cf4c1cd18e1cbf91824a5a52942ec3266`, manifest `7b77290bf0094093572ae5bb579962a2e52961dccaa21a566983a827f3e36c34`, cover (assets/cover.jpg) `4509036b850d4d94970b4838e9b61b0a8cef2417e2bc83426f5c6584ce82faeb` — all MATCH.
- install.sh sha256 `dffa932a0cc3b0a616d971a709b051a81bbe5fa1c86198871d617607a082d1e9` — unchanged, MATCH.
- Slot variants/ = exactly {1405, 1659} — MATCH: 1405 = 56 files, index `3e58ed8d275c042f06f3afa5d7b4f9f17387e4d191e4e439c6ba00d60dad9dce`, full `3ce145506502c7797a4af1e26e624f83eddb7ca89eea1551e17aa52f82911871`; 1659 = 59 files, index `a4ff2a8cff01077c2c2d4028042226488d0e03b605059c69b8a19e0c14e51196`, full `060ae6457a9946373716922d67fc4a188ca0c9918d9db20a0ca86c57bda2f1d1` — all MATCH to the ship record.

Webroot currently carries installed EE 1768 — EE 1779 is staged, NOT installed:
- webroot index `138c05f36af0656bf4ee74611a38249fe7a84ac019005a3bcec099de2f2f986f`, full `59b31efc8d0ba1b6047fa6c4ac034843485127aef4d10107bce6f7eb73cb1df2`; NF_SHIP_EE:1768 ×1 in webroot index and full; full title "Nova Fox (EE1768)". This matches the ship record's stage-time note (webroot was EE 1768 at stage time, installed outside that window). Installing EE 1779 remains Will's sudo step.

## 6. Hub measured time
- now_unix=1796074751, date 2026-11-30T15:39:11-06:00 (CST), EE computed = **1780** — matches this CLOSE tick's EE.

**Conclusion: the EE 1779 ear-flick / demo176 ship record verifies end-to-end at EE 1780. The pipeline item is cleared to CLOSE.**
