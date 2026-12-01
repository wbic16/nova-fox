# Nova Fox CLOSE tick verification — EE 1582 — Quest Givers S1 (demo114, ship EE 1581)

Read-only verifier, hub-side on aletheia-core (100.88.154.1) via fleet-ssh.sh, awsbox via hub route.
Verified: Sun 2026-11-29 16:33 CST (hub: Sun Nov 29 22:33 UTC 2026), EE_NOW=1582.
No edits to game trees, no commit/push/stamp/stage, no Jenkins trigger (read-only GET only), no webroot writes.

**Verdict: ALL-MATCH** (no mismatches, no superseded items)

## 1. Hub repo ~/nf-repo (wbic16/nova-fox, branch exo) — MATCH

- `git fetch origin` exit 0; branch `exo`
- HEAD: `dd3e97fdecd70805c20e58300d44e32f2e58b694`
- origin/exo: `dd3e97fdecd70805c20e58300d44e32f2e58b694`
- ls-remote origin refs/heads/exo: `dd3e97fdecd70805c20e58300d44e32f2e58b694`
- Expected stamp commit `dd3e97fdecd70805c20e58300d44e32f2e58b694` ("demo114: stamp NF_SHIP_EE:1581") — MATCH, HEAD has not moved beyond it; HEAD subject is exactly that.
- HEAD log: `dd3e97f demo114: stamp NF_SHIP_EE:1581` / `c57f6ee demo114: consumer EE1579 land Quest Givers S1 …` / `33aeda0 demo111: stamp NF_SHIP_EE:1578` / `3aee7e4 demo111: producer harness build EE1576 …`
- Tracked dirty count: **0**. Porcelain total 5, all untracked (`?? builds/demo28/`, `?? builds/demo74/`, `?? builds/demo75/`, `?? builds/demo76/`, `?? hub-verify-ee1080-readonly.sh`).

Raw: `verify.out`, `hub-git.out`.

## 2. REBASE-NEEDED — MATCH

- Total across all top-level `*.md` in ~/nf-repo: **0** (expected 0)
- Per file: `BUILD-QUEUE.md:0`, `JOY-BANTER-DRAFT-EMISE.md:0`, `JOY-BANTER.md:0`, `MR-ENTRY.md:0`, `README.md:0`; `REBASE_TOTAL:0`

## 3. builds/demo114 (hub) — MATCH

- index.html sha256: `3113f6d451500a9a80e508532f670906ee46c2acbd7e9362d81d8ef3d56d056e` — MATCH (expected same); exactly **1×** `NF_SHIP_EE:1581`, no other NF_SHIP_EE value.
- lite.html sha256: `f079178870317df9a4634c2541da1e2a95c04beff948916c3f47d02b67a2d396` — MATCH (expected same); 1× `NF_SHIP_EE:1581`.

## 4. Awsbox staging ~/fox-phext-launch/site/ (via hub, host ip-172-30-1-197) — MATCH (still EE 1581, not superseded)

- nova-fox-full.html sha256: `3113f6d451500a9a80e508532f670906ee46c2acbd7e9362d81d8ef3d56d056e` — MATCH; 1× `NF_SHIP_EE:1581`
- index.html (slot) sha256: `9b1944ce9cd03c2404146bbaa6025ed9a326ab9b3a5dbb8763feceea05b4824f` — MATCH (expected same); 1× `NF_SHIP_EE:1581`
- assets/1581: **present**, file count **56** — MATCH
  - `assets/1581/nova-fox.phext`: `43e6ed2436ed7af32bf115434d922c99e2dda3ca0ccc5844f93ce1ac87949d24` — MATCH
  - `assets/1581/nova-fox.phext.gz`: `9dba00621791a579b5f315795baefb45c835997f5d5f6cea9c31d4ee19c5380c` — MATCH
  - `assets/1581/manifest.json`: `f14a82fd7e380d60e666932f96813445d8cc5ae27e7e804a3420f6d407b00ccc` — MATCH
  - `assets/cover.jpg`: `4509036b850d4d94970b4838e9b61b0a8cef2417e2bc83426f5c6584ce82faeb` — MATCH

Raw: `awsbox.out`, `verify.out`.

## 5. Webroot /sites/web/fox.phext.io (read-only) — MATCH (EE 1581 NOT installed)

- Carries `NF_SHIP_EE:1562` (exactly 1× in both index.html and nova-fox-full.html)
- index.html sha256: `f371a82f2e34036dcfb031f3e2f11490b5eb5ae7e7db5a01a4afd169ce7890fb`
- nova-fox-full.html sha256: `248e3d16eb1236b82b1002d5682122a081bd95cfd218a7d997341634d992f75a`
- assets/1581 in webroot: **NO** (does not exist; file count 0). Webroot asset dirs end at `1562` (plus `cover.jpg`) — also no assets/1578 dir present.
- Conclusion: Will has **not** installed EE 1581 (nor EE 1578) into the webroot; live site remains EE 1562.

Raw: `webroot.out`.

## 6. Jenkins nova-fox-e2e (read-only GET, no trigger) — MATCH

- Auth as `builders` (token read hub-side from /root/ldap-credentials.txt, len 34, value never recorded)
- lastBuild number: **119**, result: **SUCCESS**, building: **False** — MATCH (expected at least #119 SUCCESS; no newer build exists)
- lastCompletedBuild / lastSuccessfulBuild: also #119; nextBuildNumber: 120
- lastBuild timestamp: `1795990599399`; explicit build 119 read-back also SUCCESS / building False.

Raw: `jenkins.out`.

## 7. QG S2/S3 producer branches + DEV-LOOP-LOG MR check — MATCH

- ls-remote `ee1579-qg-s2-bard`: `2303288df02db31c7c339ff9487049fb72347545` — MATCH (fixture record same)
- ls-remote `ee1580-qg-s3-mytheon`: `02f641334b64b07413e7d8c6cc135e223a76f1be` — MATCH (fixture record same)
- (Control: `ee1576-qg-s1-seren` also read back at `30de59d0dbfe9b4269f87f5e805017ad345c9a8b`.)
- MERGE REQUEST entries in ~/workspace/nova-fox-restructure/DEV-LOOP-LOG.md: grep for "MERGE REQUEST" (132 lines, `mr-grep.out`) contains **no line mentioning Bard or Mytheon**; grep for the two branch names / QG S2 / QG S3 in the log (`qg-s2s3-log-grep.out`) shows only design/recon/queue mentions (QG S2 producer work in progress in ~/nf-qg-s2, "not part of this MR"; next-tick note to check for a QG S2 MR first) — **no MR entry for either S2 or S3**.
- Fixture annotations (`fixtures-qg.out`, ACCEPTANCE-FIXTURES.md): S2 Bard status (EE 1580) `BUILT-AWAITING-PLAYED-PATH` — branch @ 2303288d…, tree builds/demo113, unit 1980 → 2009/0; S3 Mytheon status (EE 1582) `BUILT-AWAITING-PLAYED-PATH` — branch @ 02f64133…, tree builds/demo115, unit 2009 → 2041/0; played path not yet run for either. This matches the expected state exactly.

## Evidence files (this directory)

RESULT.md, verify.out, hub-git.out, awsbox.out, webroot.out, jenkins.out, mr-grep.out, qg-s2s3-log-grep.out, fixtures-qg.out, hub-verify.sh, run-verify.sh
