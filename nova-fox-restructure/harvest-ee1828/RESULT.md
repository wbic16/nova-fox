# Nova Fox Harvest — EE 1828

Tick: EE 1828, scheduled 2026-11-30 21:08:31 CST (America/Chicago); measured ~21:09 CST / 2026-12-01 03:09 UTC on this VM.
Mode: read-only harvest investigation. No game trees edited, no DEV-LOOP-LOG.md edited, no commits/pushes, no staging, no Jenkins trigger.

## 1. Current EE calculation

- now_unix at measurement: 1796094566 (saved in `now_unix.txt`)
- EE = floor((1796094566 − 1795327200) / 420) + 1
- = floor(767366 / 420) + 1 = floor(1827.05…) + 1 = 1827 + 1 = **1828**
- Matches the tick label EE 1828. No discrepancy.

## 2. Gateway harvest — https://phext.tech/api/v2/select?p=nova-phox-world&c=<coord>

All four GETs returned HTTP 200, one GET per scroll only. Raw bodies saved in this directory
(`ideas.raw`, `board.raw`, `purchase.raw`, `ledger.raw`); curl error files are empty (0 B each).

| Scroll | Coord | HTTP | Bytes | SHA-256 | vs EE 1827 baseline |
|---|---|---|---|---|---|
| ideas | 1.1.1/1.1.7/1.1.1 | 200 | 125946 | d7892cd781a679382814e391ee04cf76f60f233cd8ce2fb8766b2165e11b0eeb | IDENTICAL |
| board | 1.1.1/1.1.2/1.1.1 | 200 | 3524 | 304225cb303c85ef92edeb0ce9580f61f3ce78e47db29dd46cea8aaa09e792df | IDENTICAL |
| purchase | 1.1.1/1.1.3/1.1.1 | 200 | 65 | cf5562d4bcd1bcb91153386972e15ef21c65b8aa404caeae1e6714f256be0df1 | IDENTICAL |
| ledger | 1.1.1/1.1.4/1.1.1 | 200 | 438 | 62811ab4489b953f5f37d537615b5784cb9ba6250937def6c11a5f962dd7373a | IDENTICAL |

Baselines given for EE 1827 were: ideas 125946 B / d7892cd781a679382814e391ee04cf76f60f233cd8ce2fb8766b2165e11b0eeb, board 3524 B / 304225cb303c85ef92edeb0ce9580f61f3ce78e47db29dd46cea8aaa09e792df, purchase 65 B / cf5562d4bcd1bcb91153386972e15ef21c65b8aa404caeae1e6714f256be0df1, ledger 438 B / 62811ab4489b953f5f37d537615b5784cb9ba6250937def6c11a5f962dd7373a. All four match exactly — no scroll has changed.

- Lines starting with `IDEA|` in ideas scroll: **0**
- Occurrences of the string `IDEA` anywhere in ideas scroll: **0**

## 3. Hub check — aletheia-core (100.88.154.1, wbic16, ~/nf-repo) via fleet-ssh.sh

Transport: SUCCEEDED. `hub-check.sh` in this directory is a copy of the EE 1827 script (same approach as `~/workspace/nova-fox-restructure/harvest-ee1827/hub-check.sh`, using `~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh`). The script was scp'd to the hub via the fleet direct proxy recipe as `/home/wbic16/hub-check-ee1828.sh`, invoked by bare path via fleet-ssh.sh, and the hub-side copy was removed afterwards (rm exit 0). Raw output: `hub.raw`. scp exit 0, chmod exit 0, run exit 0, rm exit 0.

- `git fetch origin` exit 0.
- `origin/exo` = 24dca1131a9d5bd3e2c20f4f1baca209def8ec7a
- `git ls-remote origin exo` = 24dca1131a9d5bd3e2c20f4f1baca209def8ec7a refs/heads/exo
- Both equal the baseline 24dca1131a9d5bd3e2c20f4f1baca209def8ec7a — **exo unmoved, IDENTICAL to baseline**.
- Hub clone local `HEAD` = b3de164924ffb2a2ffdb7d52ae04f4f491a8bb38, branch `ee1613-recoil-aggression` (same local working branch as EE 1827; origin/exo is the comparison that matters).
- `REBASE-NEEDED` across top-level `*.md` in ~/nf-repo: **0 files, 0 occurrences** — identical to baseline (0).

## 4. Dated note — ~/memory/2026-11-30.md beyond line 4826

- Total line count at capture time: **4845 lines**.
- New tail beyond line 4826: lines 4827–4845, **19 lines**, saved as `dated-note-tail.txt`. (This includes lines 4827–4837, which the EE 1827 harvest had already inspected separately as concurrent growth, plus genuinely new lines 4838–4845.)
- Note: the dated note grew concurrently during this run to 4846 lines at final recount; the additional line 4846 (EE 1827 watchdog wrap-cycle note, idx 894–897 read-only re-verifications) was inspected separately and contains none of the scanned topics either.
- Scan of the captured tail for new player ideas, Nova Fox intake, or Will rulings on: flux capacitor recipe, Book 7/8 derivations D-B7/D-B8, Penny's persistence proposals 1 and 3, a §3.7 reserve-figures monster pass, or the Small One route-(c) literal-flinch question: **none found — 0 for every category**.
- Grep counts in the captured tail: `IDEA|` 0, `flux capacitor` 0, `flux` 0, `D-B7` 0, `D-B8` 0, `Book 7` 0, `Book 8` 0, `persistence` 0, `reserve` 0, `Small One` 0, `route-(c)` 0, `Nova Fox` 0, `nova fox` 0, `Penny` 0, `3.7` 0, `MERGE REQUEST` 0, `REBASE-NEEDED` 0, `literal-flinch` 0, `flinch` 0, `§3.7` 0.
- Contents of the captured tail, briefly:
  - Task progress tick 4200 (21:03 CST, EE 1827): register↔state reconciliation — 207 register items, 215 requests, fully consistent; unregistered-wait sweep clean (0 hits); no tracked item closed; rollup composed-but-held.
  - EE 1827 watchdog: count=0, topped up +4 read-only re-verifications (idx 907–910) — no Nova Fox item named.
  - ATW play-test watch (21:03 CST and again 21:08 CST): no new inbound ATW message — nothing to report.
  - Site-watch (21:03 CST; awsbox-site-watch EE 1828 at 21:08 CST): probes exited 0, all sites up — nothing to report.
  - skills-phext-freshness check (21:05 CST): Part A BUILDER FAILED — 24 Cloudflare skill dirs not in the shelf scheme, needs deliberate placement; Part B lessons.phext CURRENT. Not a Nova Fox item.

## 5. Verdict

**No — no choosable item at EE 1828; no change since EE 1827.**

- Choosable item: **No.** Player-idea stream: 0 `IDEA|` lines and 0 `IDEA` occurrences — nothing to choose; no new intake in the dated-note tail.
- REBASE-NEEDED flag: **No.** 0 files / 0 occurrences hub-side; no producer rebase tick fires.
- Merge requests pending: **No indication in this evidence** — hub exo unmoved, no MERGE REQUEST / REBASE-NEEDED in the dated-note tail, and all scrolls unchanged. (This harvest does not read DEV-LOOP-LOG.md per its read-only scope as briefed; the MR indication is therefore "none found in the evidence checked", not a direct log read.)
- Hub exo movement: **No.** Unmoved at 24dca1131a9d5bd3e2c20f4f1baca209def8ec7a (origin/exo and ls-remote agree).
- New ruling: **No.** None in the dated-note tail beyond line 4826 — the listed pending topics (flux capacitor recipe, D-B7/D-B8 derivations, Penny persistence proposals 1 and 3, §3.7 reserve-figures pass, Small One route-(c) literal-flinch) remain unruled in this evidence.
- All four gateway scrolls byte-identical to their EE 1827 baselines.

## Evidence files in this directory

- `ideas.raw`, `board.raw`, `purchase.raw`, `ledger.raw` — raw gateway bodies (+ empty `*.curlerr`, 0 B each)
- `hub.raw` — raw hub check output; `hub-check.sh` — the script that produced it (copy of the EE 1827 script)
- `dated-note-tail.txt` — ~/memory/2026-11-30.md lines 4827–4845 (capture-time tail)
- `now_unix.txt` — unix timestamp used for the EE calculation (1796094566)
- `RESULT.md` — this file
