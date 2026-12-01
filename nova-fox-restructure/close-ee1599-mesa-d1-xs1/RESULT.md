# Nova Fox CLOSE tick verification — EE 1599–1600 — THE MESA + F-GAME-88 D1 + F-GAME-77 XS-1 (demo124, ship EE 1598)

Read-only verifier, hub-side on aletheia-core (100.88.154.1) via fleet-ssh.sh, awsbox via hub route.
Verified: Sun 2026-11-29 18:33 CST (hub: Mon Nov 30 00:33 UTC 2026), EE_NOW=1600 (run started EE 1599).
No edits to game trees, no commit/push/stamp/stage, no Jenkins trigger (read-only GET only), no webroot writes.

**Verdict: ALL-MATCH** (no mismatches). **No mismatch blocks CLOSE** — THE MESA, F-GAME-88 D1, and F-GAME-77 XS-1 stand shipped at EE 1598 exactly as recorded in DEV-LOOP-LOG.md §EE 1596–1599, and the EE 1598 ship is still the live state everywhere checked.

## 1. Hub repo ~/nf-repo (wbic16/nova-fox, branch exo) — MATCH

- `git fetch origin` exit 0; branch `exo`
- HEAD: `6e2711819975ee156f268f74ce577e1043761aa2`
- origin/exo: `6e2711819975ee156f268f74ce577e1043761aa2`
- ls-remote origin refs/heads/exo: `6e2711819975ee156f268f74ce577e1043761aa2`
- Expected stamp commit `6e2711819975ee156f268f74ce577e1043761aa2` ("demo124: stamp NF_SHIP_EE:1598") — MATCH, HEAD has not moved beyond it; HEAD subject is exactly that.
- HEAD log: `6e27118 demo124: stamp NF_SHIP_EE:1598` / `ca4e1be demo124: consumer re-gate EE1596 …` / `3f396ea demo120: consumer EE1591 land MESA + F-GAME-88 D1 + F-GAME-77 XS-1 …` / `e80a801 demo116: THE MESA …`
- Tracked dirty count: **0**. Porcelain total 5, all untracked (`?? builds/demo28/`, `?? builds/demo74/`, `?? builds/demo75/`, `?? builds/demo76/`, `?? hub-verify-ee1080-readonly.sh`) — same pre-existing set as the ship record.
- REBASE-NEEDED across all top-level `*.md` in ~/nf-repo: **0** (expected 0). Per file: `BUILD-QUEUE.md:0`, `JOY-BANTER-DRAFT-EMISE.md:0`, `JOY-BANTER.md:0`, `MR-ENTRY.md:0`, `README.md:0`; `REBASE_TOTAL:0`

Raw: `verify.out`, `hub-git.out`.

## 2. builds/demo124 (hub) — MATCH

- index.html sha256: `463a39b756acba4b0014697cccb63fa28b912ca834d2401d68a04bee1dcc057e` — MATCH (expected same); exactly **1×** `NF_SHIP_EE:1598`, no other NF_SHIP_EE value.
- lite.html sha256: `c056583a833859f1690ca2c89f94151df6706576ef34105f90c389e92b250357` — matches the ship record's hub lite hash; 1× `NF_SHIP_EE:1598`.

## 3. Shipped features present in demo124 — MATCH (grep -o counts, index.html)

- **THE MESA** (monster): `mesaRises` **3**, `mesa` **45** in index.html; sources: world.js `mesaRises` 3, `mesa` 31.
- **F-GAME-88 D1** (dopamine loop readout): `scoreFloaterText` **2**, `scoreFloaterPrev` **3** in index.html (same counts in game3.js); `scoreline` 3, `questline` 4; page3.html carries `id="scoreline"` and `id="questline"` with **no `class="opt"`** — the D1 default-render state (score/quest lines un-gated) is in the shipped tree.
- **F-GAME-77 XS-1** (ExoSand warm sand): `isSandBearingAt` **2**, `thermalWarmthAt` **2**, `newThermalField` **2**, `warmTintFor` **2**, `thermalTick` **2** in index.html; sources (world.js): `isSandBearingAt` 2, `thermalWarmthAt` 1, `newThermalField` 1, `warmTintFor` 2.

All three features are present in the stamped demo124 build with nonzero markers at the expected seams.

## 4. Awsbox staging ~/fox-phext-launch/site/ (via hub, host ip-172-30-1-197) — MATCH (EE 1598 staged, not superseded)

- nova-fox-full.html sha256: `463a39b756acba4b0014697cccb63fa28b912ca834d2401d68a04bee1dcc057e` — MATCH; 1× `NF_SHIP_EE:1598`
- index.html (slot) sha256: `b6e63d9873b7d710b442310d13bc7934ba5ab6c28cf1070b706c250fae2ac4d6` — MATCH (expected same; differs from hub lite only by the recorded slot-only fullUrl patch); 1× `NF_SHIP_EE:1598`
- assets/1598: **present**, file count **56** — MATCH
  - `assets/1598/nova-fox.phext`: `3e5c514b9cfe75bd214025cdf9f6f9625383195c0760bd83af4ddf05efc4eabb` — MATCH
  - `assets/1598/nova-fox.phext.gz`: `26d1272e38fa59c802e5c6b605a2269edb67c5eb2954af7e447105330f7a21fd` — MATCH
  - `assets/1598/manifest.json`: `187b071ffd02fd377e53d45546f20eadf71bbe700053b74af206d3571dbb3bb6` — MATCH
  - `assets/cover.jpg`: `4509036b850d4d94970b4838e9b61b0a8cef2417e2bc83426f5c6584ce82faeb` — MATCH

Raw: `awsbox.out`, `verify.out`.

## 5. Webroot /sites/web/fox.phext.io (read-only) — MATCH (EE 1598 NOT installed; still EE 1581)

- Carries `NF_SHIP_EE:1581` (exactly 1× in both index.html and nova-fox-full.html) — as the ship record states (before==after, still EE 1581).
- index.html sha256: `9b1944ce9cd03c2404146bbaa6025ed9a326ab9b3a5dbb8763feceea05b4824f`
- nova-fox-full.html sha256: `3113f6d451500a9a80e508532f670906ee46c2acbd7e9362d81d8ef3d56d056e`
- assets/1598 in webroot: **NO** (does not exist; file count 0). Webroot asset dirs end at `1581` (plus `cover.jpg`).
- Conclusion: Will has **not** installed EE 1598 into the webroot; live site remains EE 1581. Will's install step remains.

Raw: `webroot.out`.

## 6. Jenkins nova-fox-e2e (read-only GET, no trigger) — MATCH

- Auth as `builders` (token read hub-side from /root/ldap-credentials.txt, len 34, value never recorded)
- lastBuild number: **122**, result: **SUCCESS**, building: **False** — MATCH (expected #122 SUCCESS; no newer build exists)
- lastCompletedBuild / lastSuccessfulBuild: also #122; nextBuildNumber: 123
- lastBuild timestamp: `1795997609996`; explicit build 122 read-back also SUCCESS / building False.

Raw: `jenkins.out`.

## 7. Pending MRs after the EE 1598 ship (DEV-LOOP-LOG.md grep + hub ls-remote) — MATCH (both still producer-waits, not shipped)

- **F-GAME-90 Whistler** (EE 1589–1591 MR, log line 23589): heading "MERGE REQUEST — F-GAME-90 slice 1: THE WHISTLER …; producer waits for the consumer"; branch `ee1589-whistler` @ `2a6f19172965bbfacf941ce6ec51af8713ab25c2` (log line 23594) — hub ls-remote read-back this tick: `2a6f19172965bbfacf941ce6ec51af8713ab25c2` — MATCH. Tree demo119. Not shipped: the EE 1596–1599 ship section names only THE MESA + F-GAME-88 D1 + F-GAME-77 XS-1 as SHIPPED EE 1598.
- **XS-2 F-GAME-78 + F-GAME-89** (EE 1590–1592 MR, log line 23604): heading "MERGE REQUEST — ExoSand XS-2: THE MELT + THE SAND SKILL (F-GAME-78 + F-GAME-89) … producer waits for the consumer"; branch `ee1590-exosand-xs2` @ `284c78051b6a4da3ebe055f21ae558ab3486a086` (log line 23609) — hub ls-remote read-back this tick: `284c78051b6a4da3ebe055f21ae558ab3486a086` — MATCH. Tree demo118. Not shipped: the EE 1598 ship section's queue state names XS-2 producer worktrees as "not part of this re-gate".
- **Next consumer queue, in log order:** (1) F-GAME-90 Whistler (MR EE 1589–1591, demo119), then (2) XS-2 F-GAME-78+F-GAME-89 (MR EE 1590–1592, demo118, stacked on XS-1's delta).

Raw: `log-mr-grep.out`, `hub-git.out` (§6b ls-remote).

## Evidence files (this directory)

RESULT.md, verify.out, hub-git.out, awsbox.out, webroot.out, jenkins.out, log-mr-grep.out, hub-verify.sh, run-verify.sh
