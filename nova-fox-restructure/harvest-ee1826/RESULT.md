# Nova Fox Harvest — EE 1826

Tick: EE 1826, scheduled 2026-11-30 20:54:31 CST (America/Chicago); measured ~20:55 CST / 2026-12-01 02:55 UTC on this VM.
Mode: read-only harvest investigation. No game trees edited, no DEV-LOOP-LOG.md edited, no commits/pushes, no staging, no Jenkins trigger.

## 1. Current EE calculation

- now_unix at measurement: 1796093725 (saved in `now_unix.txt`)
- EE = floor((1796093725 − 1795327200) / 420) + 1
- = floor(766525 / 420) + 1 = floor(1825.059…) + 1 = 1825 + 1 = **1826**
- Matches the tick label EE 1826. No discrepancy.

## 2. Gateway harvest — https://phext.tech/api/v2/select?p=nova-phox-world&c=<coord>

All four GETs returned HTTP 200, one GET per scroll only. Raw bodies saved in this directory
(`ideas.raw`, `board.raw`, `purchase.raw`, `ledger.raw`); curl error files are empty (0 B each).

| Scroll | Coord | HTTP | Bytes | SHA-256 | vs EE 1825 baseline |
|---|---|---|---|---|---|
| ideas | 1.1.1/1.1.7/1.1.1 | 200 | 125946 | d7892cd781a679382814e391ee04cf76f60f233cd8ce2fb8766b2165e11b0eeb | IDENTICAL |
| board | 1.1.1/1.1.2/1.1.1 | 200 | 3524 | 304225cb303c85ef92edeb0ce9580f61f3ce78e47db29dd46cea8aaa09e792df | IDENTICAL |
| purchase | 1.1.1/1.1.3/1.1.1 | 200 | 65 | cf5562d4bcd1bcb91153386972e15ef21c65b8aa404caeae1e6714f256be0df1 | IDENTICAL |
| ledger | 1.1.1/1.1.4/1.1.1 | 200 | 438 | 62811ab4489b953f5f37d537615b5784cb9ba6250937def6c11a5f962dd7373a | IDENTICAL |

Baselines given for EE 1825 were: ideas 125946 B / d7892cd781a679382814e391ee04cf76f60f233cd8ce2fb8766b2165e11b0eeb, board 3524 B / 304225cb303c85ef92edeb0ce9580f61f3ce78e47db29dd46cea8aaa09e792df, purchase 65 B / cf5562d4bcd1bcb91153386972e15ef21c65b8aa404caeae1e6714f256be0df1, ledger 438 B / 62811ab4489b953f5f37d537615b5784cb9ba6250937def6c11a5f962dd7373a. All four match exactly — no scroll has changed.

- Lines starting with `IDEA|` in ideas scroll: **0**
- Occurrences of the string `IDEA` anywhere in ideas scroll: **0**

## 3. Hub check — aletheia-core (100.88.154.1, wbic16, ~/nf-repo) via fleet-ssh.sh

Transport: SUCCEEDED. `hub-check.sh` in this directory is a copy of the EE 1825 script (same approach as `~/workspace/nova-fox-restructure/harvest-ee1825/hub-check.sh`, using `~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh`). The script was scp'd to the hub via the fleet direct proxy recipe as `/home/wbic16/hub-check-ee1826.sh`, invoked by bare path via fleet-ssh.sh, and the hub-side copy was removed afterwards (rm exit 0). Raw output: `hub.raw`. scp exit 0, chmod exit 0, run exit 0, rm exit 0.

- `git fetch origin` exit 0.
- `origin/exo` = 24dca1131a9d5bd3e2c20f4f1baca209def8ec7a
- `git ls-remote origin exo` = 24dca1131a9d5bd3e2c20f4f1baca209def8ec7a refs/heads/exo
- Both equal the EE 1825 baseline 24dca1131a9d5bd3e2c20f4f1baca209def8ec7a — **exo unmoved, IDENTICAL to baseline**.
- Hub clone local `HEAD` = b3de164924ffb2a2ffdb7d52ae04f4f491a8bb38, branch `ee1613-recoil-aggression` (same local working branch as EE 1825; origin/exo is the comparison that matters).
- `REBASE-NEEDED` across top-level `*.md` in ~/nf-repo: **0 files, 0 occurrences** — identical to EE 1825 baseline (0).

## 4. Dated note — ~/memory/2026-11-30.md beyond line 4794

- Total line count at capture time: **4805 lines**.
- New tail beyond line 4794: lines 4795–4805, **11 lines**, saved as `dated-note-tail.txt`.
- Note: the dated note grew concurrently during this run to 4813 lines at final recount; the additional lines 4806–4813 (a pre-compaction flush addendum: reboot delta, startup disruption sweep, skills.phext freshness, Sophon/little-mac pending) were inspected separately and contain none of the scanned topics either.
- Scan of the captured tail for new player ideas, Nova Fox intake, or Will rulings on: flux capacitor recipe, Book 7/8 derivations D-B7/D-B8, Penny's persistence proposals 1 and 3, a §3.7 reserve-figures monster pass, or the Small One route-(c) literal-flinch question: **none found — 0 for every category**.
- Grep counts in the captured tail: `IDEA|` 0, `flux capacitor` 0, `flux` 0, `D-B7` 0, `D-B8` 0, `Book 7` 0, `Book 8` 0, `persistence` 0, `reserve` 0, `Small One` 0, `route-(c)` 0, `Nova Fox` 0, `nova fox` 0, `Penny` 0, `3.7` 0, `MERGE REQUEST` 0, `REBASE-NEEDED` 0.
- Contents of the captured tail, briefly:
  - ATW playtest watch (EE 1825, 20:53 CST): no new inbound ATW message — nothing to report.
  - Task progress tick 4199 (EE 1825): register↔todo.phext mirror parity 207 = 207, unregistered-wait sweep batch 120–150 found no new defects.
  - awsbox-site-watch (EE 1825): probe exited 0, all sites up — nothing to report.
  - EE 1825 task-concurrency watchdog: count=0, topped up +4 phextization re-verifications — no Nova Fox item named.

## 5. Verdict

**No choosable item at EE 1826; no change since EE 1825.**

- Player-idea stream: 0 `IDEA|` lines and 0 `IDEA` occurrences — nothing to choose.
- REBASE-NEEDED: none — 0 files / 0 occurrences hub-side; no producer rebase tick fires.
- Merge requests pending: no indication in this evidence — hub exo unmoved, no MERGE REQUEST / REBASE-NEEDED in the dated-note tail, and all scrolls unchanged. (This harvest does not read DEV-LOOP-LOG.md per its read-only scope as briefed; the MR indication is therefore "none found in the evidence checked", not a direct log read.)
- Hub exo: unmoved at 24dca1131a9d5bd3e2c20f4f1baca209def8ec7a.
- New ruling stream: none in the dated-note tail beyond line 4794 — the listed pending topics (flux capacitor recipe, D-B7/D-B8 derivations, Penny persistence proposals 1 and 3, §3.7 reserve-figures pass, Small One route-(c)) remain unruled in this evidence.
- All four gateway scrolls byte-identical to their EE 1825 baselines.

## Evidence files in this directory

- `ideas.raw`, `board.raw`, `purchase.raw`, `ledger.raw` — raw gateway bodies (+ empty `*.curlerr`, 0 B each)
- `hub.raw` — raw hub check output; `hub-check.sh` — the script that produced it (copy of the EE 1825 script)
- `dated-note-tail.txt` — ~/memory/2026-11-30.md lines 4795–4805 (capture-time tail)
- `now_unix.txt` — unix timestamp used for the EE calculation (1796093725)
- `RESULT.md` — this file
