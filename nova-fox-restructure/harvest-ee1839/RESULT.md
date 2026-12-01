# Nova Fox Harvest — EE 1839 tick (measured EE 1838)

Tick: scheduled Mon 2026-11-30 22:18:31 CST (America/Chicago); measured on this VM at now_unix 1796098842. Evidence directory is `harvest-ee1839/` per the task brief; the measured EE at execution is 1838 (see §1) — reported as measured, not forced to the directory label.
Mode: read-only harvest investigation. No DEV-LOOP-LOG.md edited, no game tree edited, no phext scroll edited, no commits/pushes, no staging, no Jenkins trigger.

## 1. Current EE calculation

- now_unix: 1796098842 (saved in `now_unix.txt`)
- EE = floor((1796098842 − 1795327200) / 420) + 1 = floor(771642 / 420) + 1 = 1837 + 1 = **1838**
- **Measured EE is 1838** (within the expected ~1838–1840 range).

## 2. Gateway harvest — https://phext.tech/api/v2/select?p=nova-phox-world&c=<coord>

One GET per scroll, curl, sequential. All HTTP 200, all `*.curlerr` empty (0 B). No transport failures.

| Scroll | Coord | HTTP | Bytes | SHA-256 | vs EE 1837 baseline |
|---|---|---|---|---|---|
| ideas | 1.1.1/1.1.7/1.1.1 | 200 | 125946 | d7892cd781a679382814e391ee04cf76f60f233cd8ce2fb8766b2165e11b0eeb | IDENTICAL |
| board | 1.1.1/1.1.2/1.1.1 | 200 | 3524 | 304225cb303c85ef92edeb0ce9580f61f3ce78e47db29dd46cea8aaa09e792df | IDENTICAL |
| purchase | 1.1.1/1.1.3/1.1.1 | 200 | 65 | cf5562d4bcd1bcb91153386972e15ef21c65b8aa404caeae1e6714f256be0df1 | IDENTICAL |
| ledger | 1.1.1/1.1.4/1.1.1 | 200 | 438 | 62811ab4489b953f5f37d537615b5784cb9ba6250937def6c11a5f962dd7373a | IDENTICAL |

Baselines supplied (EE 1837): ideas 125,946 B d7892cd781a679382814e391ee04cf76f60f233cd8ce2fb8766b2165e11b0eeb; board 3,524 B 304225cb303c85ef92edeb0ce9580f61f3ce78e47db29dd46cea8aaa09e792df; purchase 65 B cf5562d4bcd1bcb91153386972e15ef21c65b8aa404caeae1e6714f256be0df1; ledger 438 B 62811ab4489b953f5f37d537615b5784cb9ba6250937def6c11a5f962dd7373a. All four match exactly — no scroll changed.

- Lines starting `^IDEA|` in ideas.raw (`grep -c '^IDEA|'`): **0**
- Total `IDEA` occurrences in ideas.raw (`grep -o IDEA | wc -l`): **0**
- **Player-idea verdict: NO unshipped player ideas — the ideas scroll contains zero `IDEA` markers at all, byte-identical to EE 1837.**

## 3. Hub check — aletheia-core (100.88.154.1, wbic16, ~/nf-repo) via fleet-ssh.sh

Transport: **SUCCEEDED, no failure, no host-key repair needed.** `hub-check.sh` in this directory is a byte-identical copy of `~/workspace/nova-fox-restructure/harvest-ee1837/hub-check.sh` (verified by `diff`). It was scp'd to the hub as `hub-check-ee1839.sh` via the direct proxy recipe (scp exit 0, `scp.err` empty 0 B), chmod via fleet-ssh.sh exit 0, run via fleet-ssh.sh exit 0, hub-side cleanup `rm` exit 0. Raw output in `hub.raw`; `hub.stderr` empty (0 B).

- `git fetch origin` exit 0 (fetch_exit=0 in hub.raw)
- `origin/exo` = 8a2f2a369df7749fcc082c9969ebc04e23458c18
- `git ls-remote origin exo` = 8a2f2a369df7749fcc082c9969ebc04e23458c18 refs/heads/exo
- origin/exo and ls-remote **match each other**, and both **match the supplied baseline** 8a2f2a369df7749fcc082c9969ebc04e23458c18 — **exo has NOT moved.**
- Hub clone local HEAD = b3de164924ffb2a2ffdb7d52ae04f4f491a8bb38, branch `ee1613-recoil-aggression` (unchanged from EE 1837).
- `REBASE-NEEDED` in top-level `*.md` in ~/nf-repo: **0 files, 0 occurrences.**
- **REBASE-NEEDED verdict: 0 — none open.** Priority (1) does not fire.
- Merge-request-pending markers: a separate read-only hub-side grep of top-level `*.md` in ~/nf-repo for `MERGE REQUEST` / `merge-request-pending` / `MR-PENDING` returned **0 files** (`hub-mr.raw`: `mr_files=0`, exit 0, `hub-mr.stderr` empty). This agrees with DEV-LOOP-LOG.md, whose EE 1837 entry records "MR queue EMPTY" and whose only later entry is the EE 1838 WILL RULINGS block (no merge request recorded).
- **MR-queue verdict: EMPTY — no merge-request-pending markers hub-side and no pending merge request in the log; no consumer window fires.**

## 4. Dated note — ~/memory/2026-11-30.md beyond line 4993

- EE 1837 final baseline supplied: 4993 lines.
- Final line count at capture in this run: **5017 lines** (stable on re-count).
- Captured tail: lines 4994–5017, **24 lines**, saved as `dated-note-tail.txt`.

### Scan for new player idea / Nova Fox intake after the EE 1838 ruling

**No new player idea and no new Nova Fox intake arrived after the EE 1838 ruling.** `IDEA|` count in the tail: **0**. The tail's Nova Fox content is (a) the dated-note record of the EE 1838 rulings themselves (22:15 CST) and (b) work executed under those rulings — not new intake:

- Routine watches: awsbox site-watch 22:13 CST (all up), task progress tick 4207 (EE 1837), two EE 1837 watchdog passes, ATW play-test watch EE 1837 22:18 CST (no new inbound ATW message after the 2026-11-26 cutoff).
- "Nova Fox dev loop — blocked ticks and Will rulings EE 1838 (2026-11-30 22:15 CST)": restates ticks EE 1820–1837 (no choosable item; REBASE-NEEDED 0; MR queue empty; ideas scroll unchanged), Will's challenge to the no-choosable verdict, and the rulings — (1) Penny persistence proposals 1 (snapshot trigger index) and 3 (discovery state) APPROVED, choosable at next HARVEST+CHOOSE as a snapshot/persistence engine item, design stage first; (2) §3.7 reserve figures: previews only, not rostered, no build; (3) flux capacitor rulings to be asked as bounded requests — D-B7-1 presented as a choice widget, awaiting Will's pick, NOT ruled; (4) Small One route-(c) spelled out in chat (120 ms strike delay / real dodge window), awaiting Will's ruling.
- "§3.7 reserve-figure previews — completed EE 1838 (~22:18 CST)": previews delivered at ~/workspace/nova-fox-restructure/reserve-previews-ee1838/ (The Mate, The Boy's Shadow, The Sailor, The Tale Figures — the last with no image this pass). Nothing rostered or built. This is execution of ruling (2), not a new ruling or intake.
- Final line: awsbox-site-watch 22:18 CST, all sites up, nothing to report.

Grep counts in `dated-note-tail.txt` (`grep -F -c`): `IDEA|` 0, `MERGE REQUEST` 0, `Nova Fox` 3, `persistence` 1, `snapshot` 1, `discovery` 1, `Penny` 1, `reserve` 3, `Small One` 1, `route-(c)` 1, `flinch` 1, `D-B7` 1, `REBASE-NEEDED` 1 — every hit sits inside the EE 1838 rulings record or the §3.7 previews completion note described above; none is a new player idea, a new intake, or a ruling later than EE 1838.

The EE 1838 ruling itself was also verified directly at the end of DEV-LOOP-LOG.md (read-only): "Penny persistence proposals 1 (snapshot trigger index) and 3 (discovery state) APPROVED — choosable at next HARVEST+CHOOSE as a snapshot/persistence engine item; design stage first."

## 5. Verdict

- **Measured EE: 1838** (now_unix 1796098842; evidence dir named harvest-ee1839 per the task brief for the 22:18 CST tick).
- **Player-idea verdict: NONE — ideas scroll byte-identical to EE 1837 (125,946 B, sha256 d7892cd781a679382814e391ee04cf76f60f233cd8ce2fb8766b2165e11b0eeb), 0 `^IDEA|` lines, 0 total `IDEA` occurrences; all four scrolls byte-identical to baseline.**
- **exo-moved verdict: NO — origin/exo and ls-remote both 8a2f2a369df7749fcc082c9969ebc04e23458c18, matching each other and the baseline. Hub local HEAD b3de164924ffb2a2ffdb7d52ae04f4f491a8bb38 on branch `ee1613-recoil-aggression`, unchanged.**
- **REBASE-NEEDED verdict: 0 files / 0 occurrences in top-level `*.md` of ~/nf-repo on the hub — none open; priority (1) does not fire.**
- **MR-queue verdict: EMPTY — 0 merge-request-pending marker files hub-side (`hub-mr.raw`), and DEV-LOOP-LOG.md records no pending merge request after the EE 1837 "MR queue EMPTY" entry; no consumer window fires.**
- **Dated-note verdict: 5017 lines total, 24 new lines beyond the EE 1837 count of 4993, saved as `dated-note-tail.txt`; no new player idea and no Nova Fox intake after the EE 1838 ruling — the tail records the ruling itself, the §3.7 previews completed under it, and routine watches only.**
- **Choosable-item verdict: YES — the EE 1838 approval of Penny persistence proposals 1 (snapshot trigger index) and 3 (discovery state) STANDS as the choosable item for this tick.** It is recorded both at the end of DEV-LOOP-LOG.md and in the dated-note tail; nothing in this harvest contradicts it — no REBASE-NEEDED flag outranks it, the MR queue is empty, no player idea arrived to take rotation priority, and exo is unmoved. The item enters the pipeline as a snapshot/persistence engine item, design stage first.

## Evidence files in this directory

- `now_unix.txt` — 1796098842, used for the EE calculation
- `ideas.raw`, `board.raw`, `purchase.raw`, `ledger.raw` — raw gateway bodies; `ideas.curlerr`, `board.curlerr`, `purchase.curlerr`, `ledger.curlerr` — all 0 B
- `hub-check.sh` — byte-identical copy of the EE 1837 hub-check script; `hub.raw` — raw hub output; `hub.stderr` — empty (0 B); `scp.err` — empty (0 B); `hub-chmod.err` — empty (0 B); `hub-mr.raw` / `hub-mr.stderr` — merge-request-marker grep output / empty (0 B)
- `dated-note-tail.txt` — ~/memory/2026-11-30.md lines 4994–5017 (24 lines)
- `RESULT.md` — this file
