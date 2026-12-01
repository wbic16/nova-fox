# Nova Fox CLOSE tick verification — EE 1533 — THE PALE (demo99)

Read-only verifier, hub-side on aletheia-core (100.88.154.1) via fleet-ssh.sh, awsbox via hub route.
Verified: Sun 2026-11-29 10:47 CST (hub: Sun Nov 29 16:47 UTC 2026), EE_NOW=1533.
No edits to game trees, no commit/push/stamp/stage, no Jenkins trigger (read-only GET only), no webroot writes.

**Verdict: ALL-MATCH**

## 1. Hub repo ~/nf-repo (wbic16/nova-fox, branch exo)

- `git fetch origin` exit 0
- branch: `exo`
- HEAD: `ffa651fbcdaa98fec6abb36f869513a3a2e6fb33`
- origin/exo: `ffa651fbcdaa98fec6abb36f869513a3a2e6fb33`
- ls-remote origin refs/heads/exo: `ffa651fbcdaa98fec6abb36f869513a3a2e6fb33`
- Expected stamp commit `ffa651fbcdaa98fec6abb36f869513a3a2e6fb33` ("demo99: stamp NF_SHIP_EE:1532") — **MATCH** (all three equal)
- HEAD log:
  ```
  ffa651f demo99: stamp NF_SHIP_EE:1532
  e334234 demo99: THE PALE (monster stream) — build, unit 1853/0
  bd6e447 demo98: stamp NF_SHIP_EE:1522
  8226b6f demo98: THE REACH (monster stream) — build, unit 1814/0
  97d43ad demo97: stamp NF_SHIP_EE:1513
  ```
- Tracked dirty count: **0**. Porcelain total 5 lines, all untracked (`?? builds/demo28/`, `?? builds/demo74/`, `?? builds/demo75/`, `?? builds/demo76/`, `?? hub-verify-ee1080-readonly.sh`) — same untracked set as prior CLOSE ticks.

Raw output: `verify.out`, `extra.out` in this directory.

## 2. REBASE-NEEDED

- Total across all top-level `*.md` files in ~/nf-repo: **0** — **MATCH** (expected 0)
- Clean recount (extra.out): `BUILD-QUEUE.md:0`, `JOY-BANTER-DRAFT-EMISE.md:0`, `JOY-BANTER.md:0`, `MR-ENTRY.md:0`, `README.md:0`, `REBASE_TOTAL:0`
- Note: verify.out's first-pass loop printed a stray `0` line / arithmetic noise from a `grep -c` fallback; the clean recount in extra.out is authoritative.

## 3. builds/demo99 (hub)

- index.html sha256: `b21f58f51f1e7133c52acfebb29341280b750cca23b0f091e3a931f5c9cd60bd`
  - Expected (ship record): `b21f58f51f1e7133c52acfebb29341280b750cca23b0f091e3a931f5c9cd60bd` — **MATCH**
  - Bytes: `6276820`
  - Valued `NF_SHIP_EE` tokens: exactly **1**, value `NF_SHIP_EE:1532` (count 1) — **MATCH**; no other NF_SHIP_EE value present
- lite.html:
  - sha256: `146336e293d68758f2f9bddda5f04966e48d4223fd28a906acb88c0e19508e3d` — **MATCH** (expected same)
  - Bytes: `10870`
  - `NF_SHIP_EE:1532` count: `1`; no other NF_SHIP_EE value present

## 4. Awsbox staging — ~/fox-phext-launch/site/ (via hub route, host ip-172-30-1-197)

- nova-fox-full.html sha256: `b21f58f51f1e7133c52acfebb29341280b750cca23b0f091e3a931f5c9cd60bd` — **MATCH** (expected `b21f58f5…`); bytes `6276820`; `NF_SHIP_EE:1532` count `1` — **MATCH**
- index.html sha256: `b40a1b7a7b38f07794041480381b97fd7e88793053329c2cb33c51982c39739c` — **MATCH** (expected same); bytes `10878`; `NF_SHIP_EE:1532` count `1` — **MATCH**
- assets/1532: **exists** — top-level entries `41`, file count (`find -type f`) **53**
  - `assets/1532/nova-fox.phext`: `3168c0a36da7eccfd9bfb58a4663279475076fa2e4fdd673161447058a5c1b17` — **MATCH** (expected `3168c0a3…`)
  - `assets/1532/nova-fox.phext.gz`: `24c197d5dcf3aa84ddc2506be6b72bd19004a88bec457e3521a77b48941c811e` — **MATCH** (expected `24c197d5…`)
  - `assets/1532/manifest.json`: `7c274fb386a3bc67ed43e248ecb713f8072d306284cc30ce4a977c5fe4bb7bc9` — **MATCH** (expected `7c274fb3…`)
  - `assets/cover.jpg`: `4509036b850d4d94970b4838e9b61b0a8cef2417e2bc83426f5c6584ce82faeb` — **MATCH** (expected `4509036b…`)

Raw output: `awsbox.out` (staging + webroot sections, split from verify.out).

## 5. Webroot (read-only) — /sites/web/fox.phext.io

- index.html sha256: `5b17d00ae07eac518a218cbfbb1229896dca843fc08d17879ad82e0602845c8d` — **MATCH** (expected `5b17d00a…`, EE 1522 build); bytes `10878`; carries `NF_SHIP_EE:1522` (count 1)
- nova-fox-full.html sha256: `54981ed8e79da75bb2836e5d789a3693d67cf9562e65227120289660fff916d9` — **MATCH** (expected `54981ed8…`, EE 1522 build); bytes `6273493`; carries `NF_SHIP_EE:1522` (count 1)
- Live webroot NF_SHIP_EE value: **1522** (expected still EE 1522, not yet installed to 1532) — **MATCH**
- assets/1532 in webroot: **NO** (does not exist) — **MATCH** (expected no). Webroot asset dirs end at `1522` (plus `cover.jpg`).

Raw output: `webroot.out`.

## 6. Jenkins — nova-fox-e2e (read-only GET, no trigger)

- Job: `nova-fox-e2e`, base `http://100.88.154.1:8080`, auth as `builders` (token read hub-side from `/root/ldap-credentials.txt`, len 34, value never recorded)
- lastBuild number: **107** — **MATCH**
- lastBuild result: **SUCCESS** — **MATCH**
- building: **False** — **MATCH**
- lastBuild timestamp: `1795970052797`
- lastCompletedBuild: also #107; nextBuildNumber: 108

Raw output: `jenkins.out` (first-pass + clean extra.out appended; the clean section is authoritative — the first pass mis-parsed the job-level api/json fields as None but its lastBuild read already agreed: #107 SUCCESS, building False).

## Evidence files (this directory)
RESULT.md, verify.out, extra.out, awsbox.out, webroot.out, jenkins.out, hub-verify.sh, run-verify.sh, hub-extra.sh, run-extra.sh.
