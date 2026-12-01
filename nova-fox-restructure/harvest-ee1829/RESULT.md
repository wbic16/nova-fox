# Nova Fox Harvest — EE 1829

Tick: EE 1829, scheduled 2026-11-30 21:15:31 CST (America/Chicago); measured ~21:16 CST / 2026-12-01 03:16 UTC on this VM.
Mode: read-only harvest investigation. No game trees edited, no DEV-LOOP-LOG.md edited, no commits/pushes, no staging, no Jenkins trigger.

## 1. Current EE calculation

- now_unix at measurement: 1796095003 (saved in `now_unix.txt`)
- EE = floor((1796095003 − 1795327200) / 420) + 1
- = floor(767803 / 420) + 1 = floor(1828.10…) + 1 = 1828 + 1 = **1829**
- Matches the tick label EE 1829. No discrepancy.

## 2. Gateway harvest — https://phext.tech/api/v2/select?p=nova-phox-world&c=<coord>

All four GETs returned HTTP 200, one GET per scroll only, fetched with curl. Raw bodies saved in this directory
(`ideas.raw`, `board.raw`, `purchase.raw`, `ledger.raw`); curl error files are empty (0 B each).

| Scroll | Coord | HTTP | Bytes | SHA-256 | vs EE 1828 baseline |
|---|---|---|---|---|---|
| ideas | 1.1.1/1.1.7/1.1.1 | 200 | 125946 | d7892cd781a679382814e391ee04cf76f60f233cd8ce2fb8766b2165e11b0eeb | IDENTICAL |
| board | 1.1.1/1.1.2/1.1.1 | 200 | 3524 | 304225cb303c85ef92edeb0ce9580f61f3ce78e47db29dd46cea8aaa09e792df | IDENTICAL |
| purchase | 1.1.1/1.1.3/1.1.1 | 200 | 65 | cf5562d4bcd1bcb91153386972e15ef21c65b8aa404caeae1e6714f256be0df1 | IDENTICAL |
| ledger | 1.1.1/1.1.4/1.1.1 | 200 | 438 | 62811ab4489b953f5f37d537615b5784cb9ba6250937def6c11a5f962dd7373a | IDENTICAL |

Baselines given for EE 1828 were: ideas 125946 B / d7892cd781a679382814e391ee04cf76f60f233cd8ce2fb8766b2165e11b0eeb, board 3524 B / 304225cb303c85ef92edeb0ce9580f61f3ce78e47db29dd46cea8aaa09e792df, purchase 65 B / cf5562d4bcd1bcb91153386972e15ef21c65b8aa404caeae1e6714f256be0df1, ledger 438 B / 62811ab4489b953f5f37d537615b5784cb9ba6250937def6c11a5f962dd7373a. All four match exactly — no scroll has changed.

- Lines starting with `IDEA|` in ideas scroll: **0**
- Occurrences of the string `IDEA` anywhere in ideas scroll: **0**

## 3. Hub check — aletheia-core (100.88.154.1, wbic16, ~/nf-repo) via fleet-ssh.sh

Transport: SUCCEEDED. `hub-check.sh` in this directory is a copy of the EE 1828 script (same approach as `~/workspace/nova-fox-restructure/harvest-ee1828/hub-check.sh`, using `~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh`). The script was scp'd to the hub via the fleet direct proxy recipe as `/home/wbic16/hub-check-ee1829.sh`, invoked by bare path via fleet-ssh.sh, and the hub-side copy was removed afterwards (rm exit 0). Raw output: `hub.raw`. scp exit 0, chmod exit 0, run exit 0, rm exit 0.

- `git fetch origin` exit 0.
- `origin/exo` = 24dca1131a9d5bd3e2c20f4f1baca209def8ec7a
- `git ls-remote origin exo` = 24dca1131a9d5bd3e2c20f4f1baca209def8ec7a refs/heads/exo
- Both equal the baseline 24dca1131a9d5bd3e2c20f4f1baca209def8ec7a — **exo unmoved, IDENTICAL to baseline**.
- Hub clone local `HEAD` = b3de164924ffb2a2ffdb7d52ae04f4f491a8bb38, branch `ee1613-recoil-aggression` (same local working branch as EE 1828; origin/exo is the comparison that matters).
- `REBASE-NEEDED` across top-level `*.md` in ~/nf-repo: **0 files, 0 occurrences** — identical to baseline (0).

## 4. Dated note — ~/memory/2026-11-30.md beyond line 4845

- Total line count at capture time: **4853 lines** (unchanged at final recount — no concurrent growth during this run).
- New tail beyond line 4845: lines 4846–4853, **8 lines**, saved as `dated-note-tail.txt`. (Line 4846 is the EE 1827 watchdog wrap-cycle note the EE 1828 harvest had already inspected separately; genuinely new content is lines 4847–4853.)
- Scan of the captured tail for new player ideas, Nova Fox intake, or Will rulings on: flux capacitor recipe, Book 7/8 derivations D-B7/D-B8, Penny's persistence proposals 1 and 3, a §3.7 reserve-figures monster pass, or the Small One route-(c) literal-flinch question: **none found — 0 for every category**.
- Grep counts in the captured tail: `IDEA|` 0, `flux capacitor` 0, `flux` 0, `D-B7` 0, `D-B8` 0, `Book 7` 0, `Book 8` 0, `persistence` 0, `reserve` 0, `Small One` 0, `route-(c)` 0, `Nova Fox` 0, `nova fox` 0, `Penny` 0, `3.7` 0, `MERGE REQUEST` 0, `REBASE-NEEDED` 0, `literal-flinch` 0, `flinch` 0, `§3.7` 0.
- Contents of the captured tail, briefly:
  - Line 4846: EE 1827 watchdog wrap-cycle note (idx 894–897 read-only re-verifications) — already inspected by the EE 1828 harvest; no Nova Fox item.
  - EE 1828 ATW play-test watch (21:13 CST): no new inbound ATW message from wbic16@gmail.com after 2026-11-26 17:16 CST; processed list empty; nothing to report.
  - EE 1828 progress tick 4201 (21:13 CST): register↔mirror parity 207=207 verified; ping-state 215 keys, no register number missing; unregistered-wait sweep batch 150–180 clean (3 Will-wait tasks already covered); no tracked item closed; rollup composed-but-held.
  - EE 1828 awsbox-site-watch (21:13 CST): probe exited 0, all sites up — nothing to report.
  - EE 1828 watchdog: count=0, topped up +4 (idx 898 libc, 899 futures, 900 tracing, 901 sha2) read-only re-verifications; tasks-source 944 / SHA f19e530b no drift; corrections Will-gated. Next wrap-cycle idx 902 (rand). No Nova Fox item named.

## 5. Verdict

**No — no choosable item at EE 1829; no change since EE 1828.**

- Choosable item: **No.** Player-idea stream: 0 `IDEA|` lines and 0 `IDEA` occurrences — nothing to choose; no new intake in the dated-note tail.
- REBASE-NEEDED flag: **No.** 0 files / 0 occurrences hub-side; no producer rebase tick fires.
- Merge requests pending: **No indication in this evidence** — hub exo unmoved, no MERGE REQUEST / REBASE-NEEDED in the dated-note tail, and all scrolls unchanged. (This harvest does not read DEV-LOOP-LOG.md per its read-only scope as briefed; the MR indication is therefore "none found in the evidence checked", not a direct log read.)
- Hub exo movement: **No.** Unmoved at 24dca1131a9d5bd3e2c20f4f1baca209def8ec7a (origin/exo and ls-remote agree).
- New ruling: **No.** None in the dated-note tail beyond line 4845 — the listed pending topics (flux capacitor recipe, D-B7/D-B8 derivations, Penny persistence proposals 1 and 3, §3.7 reserve-figures pass, Small One route-(c) literal-flinch) remain unruled in this evidence.
- All four gateway scrolls byte-identical to their EE 1828 baselines.

## Evidence files in this directory

- `ideas.raw`, `board.raw`, `purchase.raw`, `ledger.raw` — raw gateway bodies (+ empty `*.curlerr`, 0 B each)
- `hub.raw` — raw hub check output; `hub-check.sh` — the script that produced it (copy of the EE 1828 script)
- `dated-note-tail.txt` — ~/memory/2026-11-30.md lines 4846–4853 (capture-time tail)
- `now_unix.txt` — unix timestamp used for the EE calculation (1796095003)
- `RESULT.md` — this file
