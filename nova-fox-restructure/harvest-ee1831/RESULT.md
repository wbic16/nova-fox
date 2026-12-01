# Nova Fox Harvest — EE 1831

Tick: EE 1831, scheduled Mon 2026-11-30 21:29:31 CST (America/Chicago); measured on this VM at now_unix 1796095850.
Mode: read-only harvest investigation. No DEV-LOOP-LOG.md edited, no game tree edited, no commits/pushes, no staging, no Jenkins trigger.

## 1. Current EE calculation

- now_unix: 1796095850 (saved in `now_unix.txt`)
- EE = floor((1796095850 − 1795327200) / 420) + 1 = floor(768650 / 420) + 1 = 1830 + 1 = **1831**
- **Matches the tick label EE 1831. Yes.**

## 2. Gateway harvest — https://phext.tech/api/v2/select?p=nova-phox-world&c=<coord>

One GET per scroll, curl, sequential. All HTTP 200, all `*.curlerr` empty (0 B). No transport failures.

| Scroll | Coord | HTTP | Bytes | SHA-256 | vs EE 1830 baseline |
|---|---|---|---|---|---|
| ideas | 1.1.1/1.1.7/1.1.1 | 200 | 125946 | d7892cd781a679382814e391ee04cf76f60f233cd8ce2fb8766b2165e11b0eeb | IDENTICAL |
| board | 1.1.1/1.1.2/1.1.1 | 200 | 3524 | 304225cb303c85ef92edeb0ce9580f61f3ce78e47db29dd46cea8aaa09e792df | IDENTICAL |
| purchase | 1.1.1/1.1.3/1.1.1 | 200 | 65 | cf5562d4bcd1bcb91153386972e15ef21c65b8aa404caeae1e6714f256be0df1 | IDENTICAL |
| ledger | 1.1.1/1.1.4/1.1.1 | 200 | 438 | 62811ab4489b953f5f37d537615b5784cb9ba6250937def6c11a5f962dd7373a | IDENTICAL |

Baselines supplied: ideas 125946 B d7892cd781a679382814e391ee04cf76f60f233cd8ce2fb8766b2165e11b0eeb; board 3524 B 304225cb303c85ef92edeb0ce9580f61f3ce78e47db29dd46cea8aaa09e792df; purchase 65 B cf5562d4bcd1bcb91153386972e15ef21c65b8aa404caeae1e6714f256be0df1; ledger 438 B 62811ab4489b953f5f37d537615b5784cb9ba6250937def6c11a5f962dd7373a. All four match exactly — no scroll changed.

- Lines starting `^IDEA|` in ideas.raw (`grep -c '^IDEA|'`): **0**
- Total `IDEA` occurrences in ideas.raw (`grep -o IDEA | wc -l`): **0**

## 3. Hub check — aletheia-core (100.88.154.1, wbic16, ~/nf-repo) via fleet-ssh.sh

Transport: **SUCCEEDED, explicitly.** `hub-check.sh` in this directory is a copy of `~/workspace/nova-fox-restructure/harvest-ee1830/hub-check.sh` (no content change needed; only the hub-side filename changed to `hub-check-ee1831.sh`). scp (direct proxy recipe) exit 0, chmod via fleet-ssh.sh exit 0, run via fleet-ssh.sh exit 0, hub-side cleanup `rm` exit 0. Raw output in `hub.raw`; run stderr (`hub.stderr`) empty.

- `git fetch origin` exit 0 (fetch_exit=0 in hub.raw)
- `origin/exo` = 24dca1131a9d5bd3e2c20f4f1baca209def8ec7a
- `git ls-remote origin exo` = 24dca1131a9d5bd3e2c20f4f1baca209def8ec7a refs/heads/exo
- Both equal the expected head 24dca1131a9d5bd3e2c20f4f1baca209def8ec7a — **exo unmoved**.
- Hub clone local HEAD = b3de164924ffb2a2ffdb7d52ae04f4f491a8bb38, branch `ee1613-recoil-aggression` (unchanged from EE 1830).
- `REBASE-NEEDED` in top-level `*.md` in ~/nf-repo: **0 files, 0 occurrences**.

## 4. Dated note — ~/memory/2026-11-30.md beyond line 4865

- EE 1830 final recount: 4865 lines (baseline supplied).
- First line count in this run: **4901 lines**; final line count: **4901 lines** (stable at final recount; file had already grown to 4901 before the tail capture, so no growth was observed during this run's capture window after that first count).
- Captured tail: lines 4866–4901, **36 lines, 11258 B**, saved as `dated-note-tail.txt`.

### Scan for new player idea / Nova Fox intake / Will ruling

**None found as a new item.** All hits for the watched ruling topics come from a single line in the tail (tail line 11) that *summarises* the EE 1820–1830 ticks as "blocked awaiting Will's ruling" on those same topics — it is a restatement that they remain unruled, not a new ruling. Other hits are unrelated (Home Song V3/V4).

Grep line-counts in `dated-note-tail.txt` (`grep -F -c`): `IDEA|` 0, `flux capacitor` 1, `flux` 1, `D-B7` 1, `D-B8` 1, `Book 7` 1, `Book 8` 0 (the summary writes "Book 7/8"), `persistence` 1, `reserve` 2 (1 = §3.7 line in the summary; 1 = "preserved" in the Home V4 delivery note), `Small One` 1, `route-(c)` 1, `Penny` 3 (1 in the Nova Fox summary; 2 in Home Song notes), `3.7` 1, `MERGE REQUEST` 0, `REBASE-NEEDED` 1 (the summary's "REBASE-NEEDED 0"), `literal-flinch` 1, `flinch` 1, `§3.7` 1, `Nova Fox` 1.

### Tail contents, briefly

- Task progress tick 4202 (EE 1830): register↔mirror parity 208=208; unregistered-wait sweep repaired register #311 (Zero Index, PR #57); sweep offset 180→210.
- Ranch Artists / Home V4 shipped live note (Orin's slot empty and named) — not Nova Fox.
- **Nova Fox dev loop EE 1820–1830 summary: repeated HARVEST+CHOOSE, no choosable item, no ship/merge/build, REBASE-NEEDED 0, MR queue empty, exo unmoved, ideas scroll unchanged, no new player ideas/intake/ruling; loop blocked awaiting Will's ruling on (1) flux capacitor recipe + Book 7/8 derivations D-B7-1…5 / D-B8-1…4, (2) Penny persistence proposals 1 and 3, (3) §3.7 reserve-figures monster pass, (4) Small One route-(c) literal-flinch.**
- EE 1831 cw-doodle daily summary: 0 sessions for Nov 30.
- ATW play-test watch 21:28 CST: no new inbound ATW message.
- awsbox site-watch EE 1830: probe exit 0, all sites up.
- EE 1830 task-concurrency watchdog: count=0, topped up +4 re-verifications.
- Home song V3 / voice-workflow repair / V4 detailed record (Scroll Town) — includes Will rulings from earlier on 2026-11-30 about Home V4 / artist packets, unrelated to the Nova Fox watched topics.
- qts-timeline-shenanigans-watch EE 1831: silent, no change.

## 5. Verdict

**NO CHOOSABLE ITEM — unchanged at EE 1831.**

- New choosable item? **No.** Ideas scroll byte-identical, 0 `IDEA|` lines / 0 `IDEA` occurrences; dated-note tail contains no new player idea or Nova Fox intake.
- REBASE-NEEDED? **No.** 0 files / 0 occurrences hub-side in ~/nf-repo top-level `*.md`.
- Exo moved? **No.** origin/exo and ls-remote both 24dca1131a9d5bd3e2c20f4f1baca209def8ec7a, matching the expected head.
- New ruling on watched topics? **No.** Flux capacitor recipe, Book 7/8 derivations D-B7/D-B8, Penny persistence proposals 1 and 3, §3.7 reserve-figures monster pass, and Small One route-(c) literal-flinch appear only in a summary stating they are still awaiting Will's ruling.
- Transport failures? **None.** Gateway 4× HTTP 200 with empty curlerr files; hub scp/chmod/run/rm all exit 0, hub.stderr empty.

## Evidence files in this directory

- `now_unix.txt` — 1796095850, used for the EE calculation
- `ideas.raw`, `board.raw`, `purchase.raw`, `ledger.raw` — raw gateway bodies; `ideas.curlerr`, `board.curlerr`, `purchase.curlerr`, `ledger.curlerr` — all 0 B
- `hub-check.sh` — copy of the EE 1830 hub-check script; `hub.raw` — raw hub output; `hub.stderr` — empty
- `dated-note-tail.txt` — ~/memory/2026-11-30.md lines 4866–4901 (36 lines)
- `RESULT.md` — this file
