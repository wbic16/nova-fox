# Nova Fox CLOSE tick verification — EE 1605 — F-GAME-90 slice 1 THE WHISTLER + XS-2 (F-GAME-78 THE MELT + F-GAME-89 THE SAND SKILL) (demo126, ship EE 1603)

Read-only verifier, hub-side on aletheia-core (100.88.154.1) via fleet-ssh.sh, awsbox via hub route.
Verified: Sun 2026-11-29 19:09–19:10 CST (hub: Mon Nov 30 01:09–01:10 UTC 2026), EE_NOW=1605 (hub and local agree).
No edits to game trees, no commit/push/stamp/stage, no Jenkins trigger (read-only GET only), no webroot writes.

**Verdict: ALL-MATCH** (no mismatches). **No mismatch blocks CLOSE** — THE WHISTLER and XS-2 stand shipped at EE 1603 exactly as recorded in the consumer RESULT (~/workspace/nova-fox-restructure/consumer-ee1600-whistler-xs2/RESULT.md) and DEV-LOOP-LOG.md §EE 1600–1604. Ship-record gates (unit 2121/0, Jenkins #123 SUCCESS 265/0) are taken from that record; this tick re-verified the durable state, not the test runs.

## 1. Hub repo ~/nf-repo (wbic16/nova-fox, branch exo) — MATCH

- `git fetch origin` exit 0; branch `exo`
- HEAD: `e0d4a6702e30dc715cc02b3fa868ee9129982868`
- origin/exo: `e0d4a6702e30dc715cc02b3fa868ee9129982868`
- ls-remote origin refs/heads/exo: `e0d4a6702e30dc715cc02b3fa868ee9129982868`
- Expected stamp commit `e0d4a6702e30dc715cc02b3fa868ee9129982868` ("demo126: stamp NF_SHIP_EE:1603") — MATCH, HEAD has not moved beyond it; HEAD subject is exactly that.
- HEAD~1 (land commit): `3e0ccd0300d9ad1370ec9a817d4aa09e22480fab` — MATCH (expected land commit).
- HEAD log: `e0d4a67 demo126: stamp NF_SHIP_EE:1603` / `3e0ccd0 demo126: consumer EE1600 land F-GAME-90 slice 1 THE WHISTLER … + XS-2 …` / `6e27118 demo124: stamp NF_SHIP_EE:1598` …
- Tracked dirty count: **0**. Porcelain total 5, all untracked (`?? builds/demo28/`, `?? builds/demo74/`, `?? builds/demo75/`, `?? builds/demo76/`, `?? hub-verify-ee1080-readonly.sh`) — same pre-existing set as prior closes.
- REBASE-NEEDED across all top-level `*.md` in ~/nf-repo: **0** (expected 0). Per file: `BUILD-QUEUE.md:0`, `JOY-BANTER-DRAFT-EMISE.md:0`, `JOY-BANTER.md:0`, `MR-ENTRY.md:0`, `README.md:0`; `REBASE_TOTAL:0`

Raw: `verify.out`, `hub-git.out`.

## 2. builds/demo126 (hub) — MATCH

- index.html sha256: `fb663f85301f0ab593546279e68c04ca966962eb33b674a4abbc372f1fd77ecb` — MATCH (expected same); exactly **1×** `NF_SHIP_EE:1603`, no other NF_SHIP_EE value.
- lite.html sha256: `00e53f0c10e3f8823ba3930596ff9def40a04e324cd40c491e587841c7a46f4c` — MATCH (expected hub lite hash); exactly 1× `NF_SHIP_EE:1603`.

## 3. Shipped features present in demo126 — MATCH (grep -o counts)

- **THE WHISTLER (F-GAME-90 slice 1)** — index.html: `whistler` **76**, `Whistler` **4**, `whistleGainAt` **5**, `syncWhistler` **4**, `THE WHISTLER` **9**. Sources: game3.js `whistler` 70, `Whistler` 4, `whistleGainAt` 3, `syncWhistler` 4, `THE WHISTLER` 8; world.js `whistler` 6, `whistleGainAt` 2, `THE WHISTLER` 1 (world.js `Whistler` 0, `syncWhistler` 0 — the lowercase/function seams carry it there).
- **XS-2 THE MELT + THE SAND SKILL (F-GAME-78 + F-GAME-89)** — index.html: `MELT` **25**, `Sand Power` **8**, `sandSkill` **3**, `meltDeltaAt` **2**, `creditDefeatFlux` **7**, `FLUX_PER_DEFEAT` **6**, `trySandMelt` **6**. Sources: game3.js `MELT` 4, `Sand Power` 6, `sandSkill` 2, `creditDefeatFlux` 4, `FLUX_PER_DEFEAT` 1, `trySandMelt` 4 (`meltDeltaAt` 0 — it lives in world.js); world.js `MELT` 19, `Sand Power` 2, `sandSkill` 1, `meltDeltaAt` 2, `creditDefeatFlux` 1, `trySandMelt` 1 (`FLUX_PER_DEFEAT` 0 — it lives in economy.js); economy.js `MELT` 2, `creditDefeatFlux` 2, `FLUX_PER_DEFEAT` 5, `trySandMelt` 1.

Both features are present in the stamped demo126 build with nonzero markers at the expected seams; every zero above is a per-file seam placement, with the marker nonzero in the built index.html and in at least one source file.

## 4. Awsbox staging ~/fox-phext-launch/site/ (via hub, host ip-172-30-1-197) — MATCH (EE 1603 staged, not superseded)

- nova-fox-full.html sha256: `fb663f85301f0ab593546279e68c04ca966962eb33b674a4abbc372f1fd77ecb` — MATCH; 1× `NF_SHIP_EE:1603`
- index.html (slot) sha256: `b235406fda5695b7d38c286d65f08c19aa48079d6f05ab1e45f285c9a6082db0` — MATCH (expected same; differs from hub lite only by the recorded slot-only fullUrl patch); 1× `NF_SHIP_EE:1603`
- assets/1603: **present**, file count **56** — MATCH
  - `assets/1603/nova-fox.phext`: `51d1ce10643b994defff5372aebd3912b7c4761490f4732656495388176313a6` — MATCH
  - `assets/1603/nova-fox.phext.gz`: `320a23b665dc61daa30fefe1eaa7e547600d5cf5d3ace7dc8421fe7af9631f59` — MATCH
  - `assets/1603/manifest.json`: `0408a99ca9f5def99fe7007ce3952a0b9ba45ac75a0dde93983d137d80b4ea7f` — MATCH
  - `assets/cover.jpg`: `4509036b850d4d94970b4838e9b61b0a8cef2417e2bc83426f5c6584ce82faeb` — MATCH

Raw: `awsbox.out`, `verify.out`.

## 5. Webroot /sites/web/fox.phext.io (read-only) — EE 1598 still installed; EE 1603 NOT installed

- Carries `NF_SHIP_EE:1598` (exactly 1× in both index.html and nova-fox-full.html) — the same state the consumer recorded at ship time; Will has **not** installed EE 1603 since.
- index.html sha256: `b6e63d9873b7d710b442310d13bc7934ba5ab6c28cf1070b706c250fae2ac4d6` (the EE 1598 slot build)
- nova-fox-full.html sha256: `463a39b756acba4b0014697cccb63fa28b912ca834d2401d68a04bee1dcc057e` (demo124 full)
- assets/1603 in webroot: **NO** (does not exist; file count 0). assets/1598 present; webroot asset dirs end at `1598` (plus `cover.jpg`).
- Conclusion: EE 1603 is staged, NOT installed; Will's install step remains.

Raw: `webroot.out`.

## 6. Jenkins nova-fox-e2e (read-only GET, no trigger) — MATCH

- Auth as `builders` (token read hub-side from /root/ldap-credentials.txt, len 34, value never recorded)
- lastBuild number: **123**, result: **SUCCESS**, building: **False** — MATCH (expected #123 SUCCESS; no newer build exists)
- lastCompletedBuild / lastSuccessfulBuild: also #123; nextBuildNumber: 124
- lastBuild timestamp: `1795999660202`; explicit build 123 read-back also SUCCESS / building False.

Raw: `jenkins.out`.

## Evidence files (this directory)

RESULT.md, verify.out, hub-git.out, awsbox.out, webroot.out, jenkins.out, hub-verify.sh, run-verify.sh
