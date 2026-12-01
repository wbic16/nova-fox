# Nova Fox Harvest Verification — EE 1496 tick (2026-11-29 ~06:20 CST)

Read-only verification only. No edits to DEV-LOOP-LOG.md, no game-tree edits, no commit/push/merge/stamp/stage, no Jenkins trigger (GET only).

Context: EE 1495 CLOSE closed the `classifyStroke` seam fix (shipped EE 1494, demo95, stamp 22f0e0a) per DEV-LOOP-LOG.md tail (lines 22509–22517). That CLOSE states no MR pending ahead of it and no REBASE-NEEDED open; this tick is HARVEST.

## One-line verdicts
- REBASE-NEEDED count: **0**
- MR pending?: **No** — DEV-LOOP-LOG EE 1495 CLOSE: the seam fix's MR was carried by the EE 1494 consumer build and is no longer pending; no other loop-line MR pending in the log tail.
- Hub head match: **YES** — HEAD == origin/exo == ls-remote == `22f0e0ac5a1eb22bbf8cf9b61c479067d8c43461`, subject "demo95: stamp NF_SHIP_EE:1494", exactly the expected EE 1494 stamp head.
- Ideas yield: **Unchanged, 0 new IDEA lines** — 125,946 B, sha256 identical to EE 1489.
- Dated-note intake: **None after 06:19 CST** — no Nova Fox, no player-idea intake.
- Next free tree: **demo96** (highest in hub builds/ = demo95)
- Jenkins state: **lastBuild #97 SUCCESS** (building=false), lastCompleted #97, lastSuccessful #97, lastFailed #94, nextBuildNumber 98 — matches expected #97 SUCCESS.
- EE_NOW: **1495 by formula hub-side** (UNIX_NOW=1795954852; EE=floor((1795954852−1795327200)/420)+1=1495) — one below the sequential tick label EE 1496, the same formula-vs-sequential offset noted in the EE 1493 log entry.

## 1. Hub — aletheia-core, ~/nf-repo (via fleet-ssh.sh, scripts scp'd and invoked by bare path)
Evidence: `hub-check.txt`, `hub-check.sh`, `run-hub.sh`, `jenkins-final.txt`, `hub-jenkins3.sh`

- `git fetch origin`: exit 0
- HEAD: `22f0e0ac5a1eb22bbf8cf9b61c479067d8c43461` (short `22f0e0a`), subject `demo95: stamp NF_SHIP_EE:1494`
- origin/exo: `22f0e0ac5a1eb22bbf8cf9b61c479067d8c43461` — matches HEAD
- `git ls-remote origin refs/heads/exo`: `22f0e0ac5a1eb22bbf8cf9b61c479067d8c43461` — matches HEAD
- Branch: `exo`
- Tracked-dirty count: **0**
- REBASE-NEEDED grep across top-level `*.md` in ~/nf-repo: **total 0** (BUILD-QUEUE.md:0, JOY-BANTER-DRAFT-EMISE.md:0, JOY-BANTER.md:0, MR-ENTRY.md:0, README.md:0)
- Builds: highest demo tree in hub `builds/` = **demo95** → **next free tree = demo96**

### Jenkins nova-fox-e2e (read-only REST via hub builders token, evaluated hub-side; token never printed — only TOKEN_LEN=34 recorded)
Evidence: `jenkins-final.txt` (HTTP 200)
- lastBuild: **#97** — result **SUCCESS**, building=false, timestamp 1795954012024
- lastCompletedBuild: #97; lastSuccessfulBuild: **#97**; lastFailedBuild: #94
- nextBuildNumber: **98**
- Method: `hub-jenkins3.sh` as in harvest-ee1489 — unsets proxy vars, `curl -g`, Jenkins at 100.88.154.1:8080. GET only — nothing triggered. #97 SUCCESS matches expected and the EE 1494 consumer gate record.

## 2. Gateway harvest — https://phext.tech/api/v2/select?p=nova-phox-world
Evidence: `gw-ideas.txt`, `gw-board.txt`, `gw-purchase.txt`, `gw-ledger.txt`, `gw-summary.txt`, `gw-fetch.sh`

| Scroll | Coord | HTTP | Bytes | sha256 (full) | IDEA\| count |
|---|---|---|---|---|---|
| ideas | 1.1.1/1.1.7/1.1.1 | 200 | 125,946 | d7892cd781a679382814e391ee04cf76f60f233cd8ce2fb8766b2165e11b0eeb | **0** |
| board | 1.1.1/1.1.2/1.1.1 | 200 | 3,524 | 304225cb303c85ef92edeb0ce9580f61f3ce78e47db29dd46cea8aaa09e792df | n/a |
| purchase | 1.1.1/1.1.3/1.1.1 | 200 | 65 | cf5562d4bcd1bcb91153386972e15ef21c65b8aa404caeae1e6714f256be0df1 | n/a |
| ledger | 1.1.1/1.1.4/1.1.1 | 200 | 362 | b98fa544c8ee8290a4de443209725e3ca199becbe03067dd140fd55632e2b67f | n/a |

- All four scrolls **byte-identical by full sha256 to the EE 1489 known values** given in the task — UNCHANGED. No new player ideas (ideas content remains the mutual-registry `person|` occupancy noted at EE 1489, 0 `IDEA|` lines).

## 3. Dated note — ~/memory/2026-11-29.md after 06:19 CST (EE 1495 CLOSE)
Evidence: `dated-note-check.txt`
- **No entries after 06:19 CST** at check time (06:21 CST); last entries are 06:18 CST (ATW playtest watch, awsbox-site-watch) — neither Nova Fox nor player-idea intake.
- Most recent Nova Fox dated-note entry remains the EE 1494 seam-fix ship/stage line (before the cutoff).

## Summary for coordinator
- REBASE-NEEDED: 0. MR pending: No.
- Hub head match: YES — 22f0e0a, clean (tracked-dirty 0), exo = origin/exo = ls-remote.
- Ideas yield: unchanged, 0 new IDEA lines (125,946 B, sha256 d7892cd7…).
- Dated-note intake after 06:19 CST: none.
- Next free tree: demo96.
- Jenkins: #97 SUCCESS, nextBuildNumber 98, GET only.
- EE_NOW (formula, hub-side): 1495 (tick label EE 1496 is sequential; offset noted in §verdicts).
