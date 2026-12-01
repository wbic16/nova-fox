# Nova Fox Harvest — EE 1830

Tick: EE 1830, scheduled 2026-11-30 21:22:31 CST (America/Chicago); measured 2026-11-30 ~21:23 CST / 2026-12-01 03:23 UTC on this VM.
Mode: read-only harvest investigation. No game trees edited, no DEV-LOOP-LOG.md edited, no commits/pushes, no staging, no Jenkins trigger.

## 1. Current EE calculation

- now_unix at measurement: 1796095424 (saved in `now_unix.txt`)
- EE = floor((1796095424 − 1795327200) / 420) + 1
- = floor(768224 / 420) + 1 = floor(1829.10…) + 1 = 1829 + 1 = **1830**
- Matches the tick label EE 1830. No discrepancy.

## 2. Gateway harvest — https://phext.tech/api/v2/select?p=nova-phox-world&c=<coord>

URL pattern replicated exactly from the EE 1829 harvest (`harvest-ee1829/RESULT.md`). All four GETs returned HTTP 200, one GET per scroll only, fetched with curl. Raw bodies saved in this directory (`ideas.raw`, `board.raw`, `purchase.raw`, `ledger.raw`); curl error files are empty (0 B each). No transport failures.

| Scroll | Coord | HTTP | Bytes | SHA-256 | vs EE 1829 baseline |
|---|---|---|---|---|---|
| ideas | 1.1.1/1.1.7/1.1.1 | 200 | 125946 | d7892cd781a679382814e391ee04cf76f60f233cd8ce2fb8766b2165e11b0eeb | IDENTICAL — yes |
| board | 1.1.1/1.1.2/1.1.1 | 200 | 3524 | 304225cb303c85ef92edeb0ce9580f61f3ce78e47db29dd46cea8aaa09e792df | IDENTICAL — yes |
| purchase | 1.1.1/1.1.3/1.1.1 | 200 | 65 | cf5562d4bcd1bcb91153386972e15ef21c65b8aa404caeae1e6714f256be0df1 | IDENTICAL — yes |
| ledger | 1.1.1/1.1.4/1.1.1 | 200 | 438 | 62811ab4489b953f5f37d537615b5784cb9ba6250937def6c11a5f962dd7373a | IDENTICAL — yes |

Baselines given for EE 1829 were: ideas 125946 B / d7892cd781a679382814e391ee04cf76f60f233cd8ce2fb8766b2165e11b0eeb, board 3524 B / 304225cb303c85ef92edeb0ce9580f61f3ce78e47db29dd46cea8aaa09e792df, purchase 65 B / cf5562d4bcd1bcb91153386972e15ef21c65b8aa404caeae1e6714f256be0df1, ledger 438 B / 62811ab4489b953f5f37d537615b5784cb9ba6250937def6c11a5f962dd7373a. All four match exactly — no scroll has changed.

- Lines starting with `IDEA|` in ideas scroll (`grep -c "^IDEA|"`): **0** (grep exit 1, no match)
- Occurrences of the string `IDEA` anywhere in ideas scroll: **0**

## 3. Hub check — aletheia-core (100.88.154.1, wbic16, ~/nf-repo) via fleet-ssh.sh

Transport: SUCCEEDED. `hub-check.sh` in this directory is a copy of the EE 1829 script (same approach: scp'd to the hub via the fleet direct proxy recipe as `/home/wbic16/hub-check-ee1830.sh`, invoked by bare path via `~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh`, hub-side copy removed afterwards). scp exit 0, chmod exit 0, run exit 0, rm exit 0. Raw output: `hub.raw`.

- `git fetch origin` exit 0.
- `origin/exo` = 24dca1131a9d5bd3e2c20f4f1baca209def8ec7a
- `git ls-remote origin exo` = 24dca1131a9d5bd3e2c20f4f1baca209def8ec7a refs/heads/exo
- Both equal the expected head 24dca1131a9d5bd3e2c20f4f1baca209def8ec7a (EE 1809 stamp head) — **exo unmoved, IDENTICAL to baseline**.
- Hub clone local `HEAD` = b3de164924ffb2a2ffdb7d52ae04f4f491a8bb38, branch `ee1613-recoil-aggression` (same local working branch as EE 1829; origin/exo is the comparison that matters).
- `REBASE-NEEDED` across top-level `*.md` in ~/nf-repo: **0 files, 0 occurrences** — identical to baseline (0).

## 4. Dated note — ~/memory/2026-11-30.md beyond line 4853

- EE 1829 captured 4853 lines. At first capture in this run the file held 4861 lines; it grew concurrently during the run to **4865 lines** at final recount.
- Genuinely new lines after the EE 1829 capture: lines 4854–4865, **12 lines**, saved as `dated-note-tail.txt` (2134 B).
- Scan of the captured tail for a new player idea, Nova Fox intake, or a Will ruling on: flux capacitor recipe, Book 7/8 derivations D-B7 / D-B8, Penny persistence proposals 1 and 3, §3.7 reserve-figures monster pass, Small One route-(c) literal-flinch: **none found — 0 for every category**.
- Grep counts in the captured tail: `IDEA|` 0, `flux capacitor` 0, `flux` 0, `D-B7` 0, `D-B8` 0, `Book 7` 0, `Book 8` 0, `persistence` 0, `reserve` 0, `Small One` 0, `route-(c)` 0, `Penny` 0, `3.7` 0, `MERGE REQUEST` 0, `REBASE-NEEDED` 0, `literal-flinch` 0, `flinch` 0, `§3.7` 0. The single string `Nova Fox` occurrence (1) is the EE 1829 task-concurrency watchdog line noting "Nova Fox harvest advancing" — bookkeeping about this loop, not an intake, idea, or ruling.
- Contents of the captured tail, briefly:
  - EE 1829 discord-presence backstop (21:17 CST): spool empty, watcher healthy — nothing to report.
  - 21:18 CST ATW playtest watch: no new inbound ATW message from wbic16@gmail.com after 2026-11-26 17:16 CST; processed list empty.
  - 21:18 CST awsbox-site-watch: probe exit 0, all sites up — nothing to report.
  - EE 1829 task-concurrency watchdog (21:16 CST): count=1, topped up +3 read-only re-verifications (idx 902 rand, 903 syn, 904 chrono); corrections Will-gated. No Nova Fox item.
  - EE 1829 discord-presence backstop (21:22 CST): spool empty, heartbeat fresh — nothing to report.
  - 21:23 CST ATW playtest watch: no new inbound ATW message; processed list empty.
  - Watchdog EE 1829 (21:21 CST): count=0, topped up +4 (idx 905 memchr, 906 getrandom, 907 uuid, 908 miniz_oxide) read-only re-verifications; corrections Will-gated.
  - 21:23 CST awsbox-site-watch: probe exit 0, all sites up — nothing to report.

## 5. Verdict

**NO CHOOSABLE ITEM — unchanged at EE 1830; no change since EE 1829.**

- New choosable item (player idea / new ruling / named engine item): **No.** Player-idea stream: 0 `IDEA|` lines and 0 `IDEA` occurrences in the ideas scroll; no new intake or ruling in the dated-note tail.
- REBASE-NEEDED flag: **No.** 0 files / 0 occurrences hub-side; no producer rebase tick fires.
- Hub exo movement: **No.** Unmoved at 24dca1131a9d5bd3e2c20f4f1baca209def8ec7a (origin/exo and ls-remote agree).
- New ruling: **No.** None in the dated-note tail beyond line 4853 — the listed pending topics (flux capacitor recipe, D-B7/D-B8 derivations, Penny persistence proposals 1 and 3, §3.7 reserve-figures pass, Small One route-(c) literal-flinch) remain unruled in this evidence.
- All four gateway scrolls byte-identical to their EE 1829 baselines.
- Transport failures: **none** — gateway 4× HTTP 200, hub scp/chmod/run/rm all exit 0.

## Evidence files in this directory

- `ideas.raw`, `board.raw`, `purchase.raw`, `ledger.raw` — raw gateway bodies (+ empty `*.curlerr`, 0 B each)
- `hub.raw` — raw hub check output; `hub-check.sh` — the script that produced it (copy of the EE 1829 script)
- `dated-note-tail.txt` — ~/memory/2026-11-30.md lines 4854–4865 (12 lines, final capture)
- `now_unix.txt` — unix timestamp used for the EE calculation (1796095424)
- `RESULT.md` — this file
