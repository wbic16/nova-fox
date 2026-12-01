# Nova Fox Harvest Verification — EE 1480 tick (2026-11-29 ~04:25 CST)

Read-only verification only. No code edited, no push/stamp/stage/merge, no Jenkins trigger.

## 1. Hub — aletheia-core, ~/nf-repo (via fleet-ssh.sh)
Evidence: `hub-check.txt`, `jenkins-final.txt`, `jenkins2.txt`

- `git fetch origin`: exit 0
- HEAD: `bbd9f323ef4240afae909982fa662651f3235e8e` (short `bbd9f32`)
- origin/exo: `bbd9f323ef4240afae909982fa662651f3235e8e` — matches HEAD
- `git ls-remote origin refs/heads/exo`: `bbd9f323ef4240afae909982fa662651f3235e8e` — matches HEAD
- Branch: `exo`
- Tracked-dirty count: **0**
- REBASE-NEEDED grep across top-level `*.md` in ~/nf-repo: **total 0**
  (BUILD-QUEUE.md:0, JOY-BANTER-DRAFT-EMISE.md:0, JOY-BANTER.md:0, MR-ENTRY.md:0, README.md:0)
- Builds: highest demo tree = **demo93** → **next free tree = demo94**
  (gaps exist below 93 — 67, 83, 84, 87, 89 absent — but next-free by highest+1 convention is 94)

### Jenkins nova-fox-e2e (read-only REST via hub token, evaluated hub-side; token never printed)
Evidence: `jenkins-final.txt`
- lastBuild: **#92** — result **SUCCESS**, building=false, timestamp 1795947131672
- lastCompletedBuild: #92; lastSuccessfulBuild: #92; lastFailedBuild: #90
- nextBuildNumber: **93**
- Note: the stock `~/hub-japi.sh` on the hub targets a different job (`nova-fox-e2e-p2dig-probe`) and its piped JSON parse failed in probes (`jenkins-probe.txt`); the numbers above come from a direct read-only GET of `/job/nova-fox-e2e/api/json` and `/job/nova-fox-e2e/92/api/json` using the same builders token source, HTTP 200. Nothing was triggered.

## 2. Gateway harvest — https://phext.tech/api/v2/select?p=nova-phox-world
Evidence: `gw-ideas.txt`, `gw-board.txt`, `gw-purchase.txt`, `gw-ledger.txt`, `gw-summary.txt`

| Scroll | Coord | HTTP | Bytes | sha256 (full) | IDEA\| count |
|---|---|---|---|---|---|
| ideas | 1.1.1/1.1.7/1.1.1 | 200 | 125,946 | d7892cd781a679382814e391ee04cf76f60f233cd8ce2fb8766b2165e11b0eeb | **0** |
| board | 1.1.1/1.1.2/1.1.1 | 200 | 3,524 | 304225cb303c85ef92edeb0ce9580f61f3ce78e47db29dd46cea8aaa09e792df | n/a |
| purchase | 1.1.1/1.1.3/1.1.1 | 200 | 65 | cf5562d4bcd1bcb91153386972e15ef21c65b8aa404caeae1e6714f256be0df1 | n/a |
| ledger | 1.1.1/1.1.4/1.1.1 | 200 | 362 | b98fa544c8ee8290a4de443209725e3ca199becbe03067dd140fd55632e2b67f | n/a |

- Ideas vs EE 1460 harvest record (125,946 B, sha256 starting `d7892cd7`, IDEA count 0): **byte-identical by hash — YES**. Size, full sha256 prefix, and IDEA count all match exactly. No new player ideas in the scroll.

## 3. Dated note — ~/memory/2026-11-29.md after 04:24 CST
Evidence: `dated-note-check.txt`
- **No entries after 04:24 CST** were present at check time. Last entries are EE 1478 at 04:23 CST (tick 3956, ATW watch, site-watch, watchdog).
- New player-idea intake after 04:24: **NO**
- Nova Fox entries after 04:24: **none**. (The most recent Nova Fox entry, EE 1477 `crossHomeToNova` ship/stage, is before the cutoff.)

## Summary for coordinator
- Hub HEAD bbd9f32, clean, exo = origin/exo = ls-remote.
- REBASE-NEEDED: 0. No pending merge flags found in hub top-level *.md.
- Ideas: 0 IDEA| lines, hash matches EE 1460 — unchanged, no harvest item.
- Other scrolls: all HTTP 200.
- Dated-note intake: none after 04:24 CST.
- Next free demo tree: demo94.
- Jenkins nova-fox-e2e: lastBuild #92 SUCCESS, nextBuildNumber 93.
