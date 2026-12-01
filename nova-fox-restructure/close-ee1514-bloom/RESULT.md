# Nova Fox CLOSE tick verification — EE 1514 — THE BLOOM (demo97)

Read-only verifier, hub-side on aletheia-core (100.88.154.1) via fleet-ssh.sh, awsbox via hub route.
Verified: Sun 2026-11-29 ~08:32–08:33 CST (hub: Sun Nov 29 14:32–14:33 UTC 2026).
No edits to game code, no staging/stamping/push/merge, no Jenkins trigger, no webroot writes.

**Verdict: ALL-MATCH** (with two clarifications noted in §1 and §4 — neither is a mismatch against the ship record).

## 1. Hub repo ~/nf-repo (wbic16/nova-fox, branch exo)

- `git fetch origin` exit 0
- branch: `exo`
- HEAD: `97d43ad9e7f92dd8f9e55dd5b453d48e41289b9a`
- origin/exo: `97d43ad9e7f92dd8f9e55dd5b453d48e41289b9a`
- ls-remote origin refs/heads/exo: `97d43ad9e7f92dd8f9e55dd5b453d48e41289b9a`
- Expected stamp commit `97d43ad9e7f92dd8f9e55dd5b453d48e41289b9a` — **MATCH** (all three equal)
- HEAD log:
  ```
  97d43ad demo97: stamp NF_SHIP_EE:1513
  fc375ad demo97: THE BLOOM (monster stream) — build, unit 1775/0
  8d9d5c8 demo96: stamp NF_SHIP_EE:1504
  2534bfe demo96: THE WITHE (monster stream) — build, unit 1736/0
  22f0e0a demo95: stamp NF_SHIP_EE:1494
  ```
- Tracked dirty count: **0 tracked modifications**. Clarification: `git status --porcelain` printed 5 lines, all untracked (`??`):
  ```
  ?? builds/demo28/
  ?? builds/demo74/
  ?? builds/demo75/
  ?? builds/demo76/
  ?? hub-verify-ee1080-readonly.sh
  ```
  So porcelain line count = 5, tracked-file dirty count = 0.

Raw output: `verify.out` in this directory.

## 2. builds/demo97 (hub)

- index.html sha256: `662f7fa0e98c8a11c4d6ed60f006e749fc939fd46dffc9b54eb1507627f13d8e`
  - Expected (ship record): `662f7fa0e98c8a11c4d6ed60f006e749fc939fd46dffc9b54eb1507627f13d8e` — **MATCH**
  - Bytes: `6270275`
  - `NF_SHIP_EE:1513` count: `1` (expected exactly 1) — **MATCH**; no other NF_SHIP_EE value present
- lite.html (present):
  - sha256: `cc75370f2331ae73f11520ffd49940d063d2eeeb032e9fcdedd36c1f8fb101a1`
  - Bytes: `10870`
  - `NF_SHIP_EE:1513` count: `1`

## 3. REBASE-NEEDED

- Total across all top-level `*.md` files in ~/nf-repo: **0** — **MATCH** (expected 0)
- Files checked: `BUILD-QUEUE.md:0`, `JOY-BANTER-DRAFT-EMISE.md:0`, `JOY-BANTER.md:0`, `MR-ENTRY.md:0`, `README.md:0`

## 4. Awsbox staging — ~/fox-phext-launch/site/ (via hub route, host ip-172-30-1-197)

- index.html sha256: `00f2d73947d6b4e808c7b0ac0d8f48aa0111e21ee2ea3f839598b24b540c710b`
  - Ship record prefix/suffix `00f2d739…710b` — **MATCH** (full hash as above)
  - Bytes: `10878`; `NF_SHIP_EE:1513` count: `1` — **MATCH**
- nova-fox-full.html sha256: `662f7fa0e98c8a11c4d6ed60f006e749fc939fd46dffc9b54eb1507627f13d8e`
  - Expected: `662f7fa0e98c8a11c4d6ed60f006e749fc939fd46dffc9b54eb1507627f13d8e` — **MATCH**
  - Bytes: `6270275`; `NF_SHIP_EE:1513` count: `1` — **MATCH**
- assets/1513: **exists**
  - Clarification on counting: `ls assets/1513 | wc -l` = `41` top-level entries; `find assets/1513 -type f | wc -l` = **53 files** — matches expected file count 53.

Raw output: `awsbox.out` in this directory (staging + webroot sections).

## 5. Webroot (read-only) — /sites/web/fox.phext.io (nginx root for fox.phext.io)

- index.html sha256: `bccecf3ebd14eeabe1ba46c6b810f86056dfea80486e10293d3f5495d8e2bde4`
  - Prior record `bccecf3e…bde4` — **MATCH**; bytes `10878`; carries `NF_SHIP_EE:1440` (count 1)
- nova-fox-full.html sha256: `10bb5078493db367a87332b7456c2f287b51ffe0df519333defb71a67ba0f735`
  - Prior record `10bb5078…f735` — **MATCH**; bytes `6210056`; carries `NF_SHIP_EE:1440` (count 1)
- Live webroot NF_SHIP_EE value: **1440** (expected EE 1440, not yet installed to 1513) — **MATCH**
- assets/1513 in webroot: **NO** (does not exist) — **MATCH** (expected no). Webroot asset dirs end at `1440` (plus `cover.jpg`).

## 6. Jenkins — nova-fox-e2e (read-only GET, no trigger)

- Job: `nova-fox-e2e`, base `http://100.88.154.1:8080`, auth as `builders` (token read hub-side from `/root/ldap-credentials.txt`, never printed)
- lastBuild number: **102** — **MATCH**
- lastBuild result: **SUCCESS** — **MATCH**
- building: **False** — **MATCH**
- lastBuild timestamp: `1795962002424`
- lastCompletedBuild: also #102

Note: an initial tree-parameter query returned an empty body (HTTP 200) due to missing curl `-g`; the follow-up full `api/json` + `lastBuild/api/json` GETs above are the authoritative evidence, saved in `jenkins.out` / `jenkins2.out`. The separate probe job `nova-fox-e2e-p2dig-probe` (lastBuild #9, FAILURE) is a different job and not the one specified for this check.

Raw outputs in this directory: `verify.out` (hub git/demo97/REBASE), `awsbox.out` (staging + webroot), `jenkins.out` / `jenkins2.out` (Jenkins), `webroot.out` (webroot section, also appended to awsbox.out).
