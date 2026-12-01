# Nova Fox Harvest Investigator — EE 1819 (2026-11-30 ~20:05–20:08 CST) — READ-ONLY

Evidence class: read-back / live GETs — phext.tech gateway GETs live from this VM via curl (raw bodies `ideas.out`/`board.out`/`purchase.out`/`ledger.out`, summary `gateway.out`, script `gateway.py`), hub-side read-only checks on aletheia-core via fleet-ssh.sh (`hub-check.sh`/`runner.sh` → `hub.out`), local dated-note read (`dated-note.out`, `dated-note-tail.txt`). No edits to DEV-LOOP-LOG.md, no builds/tests/commits/pushes/merges/staging, no game tree edited. Only files written are in this directory.

EE calculation: EE 1 = unix 1795327200; EE = floor((now − 1795327200)/420)+1.
- Local start: now_unix=1796090798 → floor(763598/420)+1 = 1818+1 = **1819**.
- Gateway/hub execution: hub clock 2026-11-30T20:07:47-06:00, now_unix=1796090867 → EE **1819**. Local end check now_unix=1796090877 → EE **1819**.

## One-line verdicts
- Gateway: all 4 scrolls HTTP 200, **byte-identical to EE 1818 baseline**, 0 lines starting `IDEA|` in each — NO new player ideas.
- Hub: transport **SUCCEEDED** (scp + fleet-ssh.sh, exit 0); REBASE-NEEDED total **0**; origin/exo **unmoved** at expected EE 1809 stamp head.
- Dated note: **no** new player idea, Nova Fox intake, or Will ruling after ~20:01 CST (EE 1818 tick end).
- **CHOOSE recommendation: NONE — unchanged.** No new choosable item in any stream.

## 1. Gateway harvest — phext `nova-phox-world`, GET https://phext.tech/api/v2/select?p=nova-phox-world&c=<coord>
| Scroll | Coord | HTTP | Bytes | sha256 | lines starting `IDEA\|` | vs EE 1818 baseline |
|---|---|---|---|---|---|---|
| ideas | 1.1.1/1.1.7/1.1.1 | 200 | 125,946 | d7892cd781a679382814e391ee04cf76f60f233cd8ce2fb8766b2165e11b0eeb | 0 | byte-identical |
| board | 1.1.1/1.1.2/1.1.1 | 200 | 3,524 | 304225cb303c85ef92edeb0ce9580f61f3ce78e47db29dd46cea8aaa09e792df | 0 | byte-identical |
| purchase | 1.1.1/1.1.3/1.1.1 | 200 | 65 | cf5562d4bcd1bcb91153386972e15ef21c65b8aa404caeae1e6714f256be0df1 | 0 | byte-identical |
| ledger | 1.1.1/1.1.4/1.1.1 | 200 | 438 | 62811ab4489b953f5f37d537615b5784cb9ba6250937def6c11a5f962dd7373a | 0 | byte-identical |

All four match the EE 1818 baseline bytes and sha256 exactly (given in the task). Note: ideas coord used is 1.1.1/1.1.7/1.1.1, following the prior ticks' machinery (harvest-ee1818/gateway.py), which reproduces the baseline hashes exactly.

## 2. Hub check — aletheia-core (~/nf-repo), via fleet-ssh.sh, exit 0 (`hub.out`)
Transport: **success** — scp of hub-check.sh to wbic16@100.88.154.1 via the Tailscale proxy succeeded, fleet-ssh.sh aletheia-core executed it, runner exit=0. No fetch/push/merge performed this tick; exo head verified read-only via `git rev-parse origin/exo` + `git ls-remote origin exo`.
- `origin/exo` = `24dca1131a9d5bd3e2c20f4f1baca209def8ec7a`; `ls-remote origin exo` = same hash (`refs/heads/exo`); head subject `demo180: stamp NF_SHIP_EE:1809` — matches expected EE 1809 stamp head exactly (equality check = yes, expected is ancestor rc=0, rev-list expected..origin/exo = 0 — head unmoved).
- Hub worktree HEAD `b3de164924ffb2a2ffdb7d52ae04f4f491a8bb38` (known stale producer-branch checkout, not branch of record — unchanged from EE 1818).
- REBASE-NEEDED in top-level `*.md`: **total 0** — BUILD-QUEUE.md:0, JOY-BANTER-DRAFT-EMISE.md:0, JOY-BANTER.md:0, MR-ENTRY.md:0, README.md:0.
- MR queue: **empty** — `no_top_level_md_with_MERGE_REQUEST`.

## 3. Dated note — ~/memory/2026-11-30.md (`dated-note.out`, `dated-note-tail.txt`)
- Total lines: **4,637** (was 4,597 at EE 1818); **0 `IDEA|` occurrences** in the whole file (0 substring, 0 line-start).
- Entries after ~20:01 CST are lines 4598–4637 (tail examined from line 4598, i.e. everything appended since the EE 1818 file state): CW doodle hourly summary (19:59), QTS timeline watch 20:00, a long Home song film V3/V4 record (Scroll Town, daytime events recapped), ATW playtest watch 20:03 (no new message), EE 1818 task-progress/watchdog bookkeeping, evening handoffs (~19:05–20:05: dispatch2 reachability, skills.phext builder failure, reboot delta, hourly phext journal, Sophon pending), skills-phext-freshness EE 1818 20:05. None is Nova Fox intake.
- Scoped keyword counts on lines 4598–end: flux capacitor 0, flux 0, D-B7 0, D-B8 0, Book 7 0, Book 8 0, snapshot trigger 0, discovery state 0, Small One 0, flinch 0, player idea 0, IDEA| 0, Nova Fox 0, Penny persistence 0, §3.7 0. The single `reserve` substring hit is "preserved" (line 4617, Home V4 superseded encode preserved) — not a §3.7 reserve-figures ruling.
- Therefore **no new ruling** on any of: flux capacitor recipe, Book 7/8 derivations D-B7-1..5 / D-B8-1..4, Penny persistence proposals 1 (snapshot trigger index) / 3 (discovery state), §3.7 reserve-figures pass, Small One route-(c). All remain open/unruled as at EE 1818.

## 4. CHOOSE recommendation
**NONE — unchanged from EE 1818.** No REBASE-NEEDED flag to answer (priority 1 does not fire), MR queue empty (priority 2 consumer window does not fire), no mid-pipeline item, and harvest yields nothing choosable: ideas scroll byte-identical with 0 `IDEA|` lines, dated note has no new player idea / intake / ruling. Next tick remains HARVEST + CHOOSE unless Will rules on one of the open candidates (flux capacitor recipe + D-B7/D-B8 derivations, Penny persistence proposals 1/3, §3.7 reserve-figures pass, Small One route-(c)) or a new player idea arrives.

Files in this directory: RESULT.md (this file), gateway.py, gateway.out, ideas.out, board.out, purchase.out, ledger.out, hub-check.sh, runner.sh, hub.out, dated-note.out, dated-note-tail.txt.
