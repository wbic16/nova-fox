# Nova Fox Harvest — EE 1833

Tick: EE 1833, scheduled Mon 2026-11-30 21:43:31 CST (America/Chicago); measured on this VM at now_unix 1796096679.
Mode: read-only harvest investigation. No DEV-LOOP-LOG.md edited, no game tree edited, no commits/pushes, no staging, no Jenkins trigger.

## 1. Current EE calculation

- now_unix: 1796096679 (saved in `now_unix.txt`)
- EE = floor((1796096679 − 1795327200) / 420) + 1 = floor(769479 / 420) + 1 = 1832 + 1 = **1833**
- **Matches the tick label EE 1833. Yes.**

## 2. Gateway harvest — https://phext.tech/api/v2/select?p=nova-phox-world&c=<coord>

One GET per scroll, curl, sequential. All HTTP 200, all `*.curlerr` empty (0 B). No transport failures.

| Scroll | Coord | HTTP | Bytes | SHA-256 | vs EE 1832 baseline |
|---|---|---|---|---|---|
| ideas | 1.1.1/1.1.7/1.1.1 | 200 | 125946 | d7892cd781a679382814e391ee04cf76f60f233cd8ce2fb8766b2165e11b0eeb | IDENTICAL |
| board | 1.1.1/1.1.2/1.1.1 | 200 | 3524 | 304225cb303c85ef92edeb0ce9580f61f3ce78e47db29dd46cea8aaa09e792df | IDENTICAL |
| purchase | 1.1.1/1.1.3/1.1.1 | 200 | 65 | cf5562d4bcd1bcb91153386972e15ef21c65b8aa404caeae1e6714f256be0df1 | IDENTICAL |
| ledger | 1.1.1/1.1.4/1.1.1 | 200 | 438 | 62811ab4489b953f5f37d537615b5784cb9ba6250937def6c11a5f962dd7373a | IDENTICAL |

Baselines supplied (EE 1832): ideas 125946 B d7892cd781a679382814e391ee04cf76f60f233cd8ce2fb8766b2165e11b0eeb; board 3524 B 304225cb303c85ef92edeb0ce9580f61f3ce78e47db29dd46cea8aaa09e792df; purchase 65 B cf5562d4bcd1bcb91153386972e15ef21c65b8aa404caeae1e6714f256be0df1; ledger 438 B 62811ab4489b953f5f37d537615b5784cb9ba6250937def6c11a5f962dd7373a. All four match exactly — no scroll changed.

- Lines starting `^IDEA|` in ideas.raw (`grep -c '^IDEA|'`): **0**
- Total `IDEA` occurrences in ideas.raw (`grep -o IDEA | wc -l`): **0**

## 3. Hub check — aletheia-core (100.88.154.1, wbic16, ~/nf-repo) via fleet-ssh.sh

Transport: **SUCCEEDED, explicitly.** `hub-check.sh` in this directory is a copy of `~/workspace/nova-fox-restructure/harvest-ee1832/hub-check.sh` (byte-identical, verified by `diff`); only the hub-side filename changed to `hub-check-ee1833.sh`. scp (direct proxy recipe) exit 0, chmod via fleet-ssh.sh exit 0, run via fleet-ssh.sh exit 0, hub-side cleanup `rm` exit 0. Raw output in `hub.raw`; run stderr (`hub.stderr`) empty (0 B).

- `git fetch origin` exit 0 (fetch_exit=0 in hub.raw)
- `origin/exo` = 8a2f2a369df7749fcc082c9969ebc04e23458c18
- `git ls-remote origin exo` = 8a2f2a369df7749fcc082c9969ebc04e23458c18 refs/heads/exo
- Both **match the expected head** 8a2f2a369df7749fcc082c9969ebc04e23458c18 — **exo has NOT moved** since EE 1832.
- Hub clone local HEAD = b3de164924ffb2a2ffdb7d52ae04f4f491a8bb38, branch `ee1613-recoil-aggression` (unchanged from EE 1832).
- `REBASE-NEEDED` in top-level `*.md` in ~/nf-repo: **0 files, 0 occurrences**.

## 4. Dated note — ~/memory/2026-11-30.md beyond line 4922

- EE 1832 final baseline supplied: 4922 lines.
- First line count in this run: **4936 lines** (an initial `wc -l` at run start); the file grew by one line during the run — the tail-capture command's first count was **4937 lines**, and its final recount was also **4937 lines** (stable at final recount).
- Captured tail: lines 4923–4937, **15 lines, 2442 B**, saved as `dated-note-tail.txt`.

### Scan for new player idea / Nova Fox intake / Will ruling

**No new player idea, no Nova Fox intake, and no new Will ruling on any watched topic found.** None of the watched-topic terms appear in the tail at all (all counts 0 below), and `Nova Fox` itself does not appear (0). The tail is routine watch/tick bookkeeping only (ATW playtest watches, site watches, task progress tick 4204, EE 1832 watchdog pass) — no dev-loop content.

Grep line-counts in `dated-note-tail.txt` (`grep -F -c`): `IDEA|` 0, `flux capacitor` 0, `flux` 0, `D-B7` 0, `D-B8` 0, `Book 7` 0, `Book 8` 0, `persistence` 0, `reserve` 0, `Small One` 0, `route-(c)` 0, `Penny` 0, `3.7` 0, `MERGE REQUEST` 0, `REBASE-NEEDED` 0, `literal-flinch` 0, `flinch` 0, `§3.7` 0, `Nova Fox` 0.

### Tail contents, briefly

- ATW play-test watch 21:38 CST: no new inbound ATW message; processed.txt empty.
- Site Watch EE 1832 (21:38 CST): probe exit 0, all sites up; EE 1832 watchdog topped up +4 read-only re-verifications (idx 899–902), all STALE records, corrections Will-gated.
- ATW playtest watch EE 1832 (21:43 CST): no ATW message after the 2026-11-26 cutoff; nothing sent or posted.
- Site-watch (awsbox) 21:43 CST: probe exit 0, all sites up.
- Task progress tick 4204 (EE 1832): register↔mirror parity 208=208; sweep batch 240–270, no unregistered Will waits; offset→270.
- EE 1832 watchdog pass (21:41 CST): topped up +4 wrap-cycle read-only re-verifications (idx 903–906), tasks-source no drift, all STALE, corrections Will-gated; floor met.

## 5. Verdict

**NO CHOOSABLE ITEM — unchanged at EE 1833. No change of any kind vs EE 1832.**

- New choosable item? **No.** Ideas scroll byte-identical, 0 `IDEA|` lines / 0 `IDEA` occurrences; dated-note tail contains no new player idea or Nova Fox intake.
- REBASE-NEEDED? **No.** 0 files / 0 occurrences hub-side in ~/nf-repo top-level `*.md`, and 0 mentions in the dated-note tail.
- Exo moved? **No.** origin/exo and ls-remote both 8a2f2a369df7749fcc082c9969ebc04e23458c18, exactly the expected head. Hub clone local HEAD/branch unchanged (b3de164924ffb2a2ffdb7d52ae04f4f491a8bb38 on `ee1613-recoil-aggression`).
- New ruling on watched topics? **No.** Flux capacitor recipe, Book 7/8 derivations D-B7/D-B8, Penny persistence proposals, §3.7 reserve figures, and Small One route-(c)/literal-flinch do not appear in the tail at all; no MERGE REQUEST either.
- Transport failures? **None.** Gateway 4× HTTP 200 with empty curlerr files; hub scp/chmod/run/rm all exit 0, hub.stderr empty.

## Evidence files in this directory

- `now_unix.txt` — 1796096679, used for the EE calculation
- `ideas.raw`, `board.raw`, `purchase.raw`, `ledger.raw` — raw gateway bodies; `ideas.curlerr`, `board.curlerr`, `purchase.curlerr`, `ledger.curlerr` — all 0 B
- `hub-check.sh` — copy of the EE 1832 hub-check script; `hub.raw` — raw hub output; `hub.stderr` — empty
- `dated-note-tail.txt` — ~/memory/2026-11-30.md lines 4923–4937 (15 lines)
- `RESULT.md` — this file
