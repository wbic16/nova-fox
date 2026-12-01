# Nova Fox Harvest Investigator — EE 1817 (2026-11-30 19:52–19:53 CST) — READ-ONLY

Evidence class: read-back / live GETs — phext.tech gateway GETs live from this VM via curl (raw bodies `ideas.out`/`board.out`/`purchase.out`/`ledger.out`, summary `gateway.out`, script `gateway.py`), hub-side read-only checks on aletheia-core via fleet-ssh.sh (`hub-check.sh`/`runner.sh` → `hub.out`), local dated-note read (`dated-note.out`, `dated-note-tail.txt`). No edits to DEV-LOOP-LOG.md, no builds/commits/pushes/staging. Only files written are in this directory.

EE: **1817** — local: now_unix=1796089958 at start (2026-11-30 19:52:38 CST) → EE = floor((1796089958−1795327200)/420)+1 = 1817; end now_unix=1796090003 → 1817. Hub clock: 2026-11-30T19:53:22-06:00, now_unix=1796090002, also EE 1817.

## One-line verdicts
- Gateway: all 4 scrolls HTTP 200, **byte-identical to EE 1816 baseline**, 0 `^IDEA|` lines each — NO new player ideas. Ideas body fetched with curl (per EE 1816 urllib-truncation note) and hash-verified.
- Dated note: **no** Nova Fox intake / player idea / Will ruling after ~19:48 CST; whole file 0 `IDEA|`. The single post-19:48 "Nova Fox" hit is the EE 1816 watchdog bookkeeping line ("count=1 (Nova Fox harvest)"), not intake.
- Hub: REBASE-NEEDED **0**, MR queue **empty**, origin/exo **unmoved** at `24dca1131a9d5bd3e2c20f4f1baca209def8ec7a`.
- **Choosable item: NO — NONE.** Same state as EE 1816 — priorities (1) REBASE-NEEDED and (2) consumer/MR do not fire, no mid-pipeline item, and harvest yields nothing choosable.

## 1. Gateway harvest — phext `nova-phox-world`, GET https://phext.tech/api/v2/select?p=nova-phox-world&c=<coord>
| Scroll | Coord | HTTP | Bytes | sha256 | `^IDEA|` | vs EE 1816 baseline |
|---|---|---|---|---|---|---|
| ideas | 1.1.1/1.1.7/1.1.1 | 200 | 125,946 | d7892cd781a679382814e391ee04cf76f60f233cd8ce2fb8766b2165e11b0eeb | 0 | byte-identical |
| board | 1.1.1/1.1.2/1.1.1 | 200 | 3,524 | 304225cb303c85ef92edeb0ce9580f61f3ce78e47db29dd46cea8aaa09e792df | 0 | byte-identical |
| purchase | 1.1.1/1.1.3/1.1.1 | 200 | 65 | cf5562d4bcd1bcb91153386972e15ef21c65b8aa404caeae1e6714f256be0df1 | 0 | byte-identical |
| ledger | 1.1.1/1.1.4/1.1.1 | 200 | 438 | 62811ab4489b953f5f37d537615b5784cb9ba6250937def6c11a5f962dd7373a | 0 | byte-identical |

## 2. Hub check — aletheia-core (~/nf-repo), via fleet-ssh.sh, exit 0 (`hub.out`)
- REBASE-NEEDED in top-level `*.md`: **total 0** — BUILD-QUEUE.md:0, JOY-BANTER-DRAFT-EMISE.md:0, JOY-BANTER.md:0, MR-ENTRY.md:0, README.md:0.
- `origin/exo` = `24dca1131a9d5bd3e2c20f4f1baca209def8ec7a`; `git ls-remote origin exo` = same hash; head subject `demo180: stamp NF_SHIP_EE:1809` (EE 1809 stamp head, as expected).
- Expected `24dca11…` is ancestor of origin/exo (rc=0); rev-list count `24dca11..origin/exo` = **0**; equality check = yes — head unmoved.
- Hub worktree HEAD `b3de164924ffb2a2ffdb7d52ae04f4f491a8bb38` (known stale producer-branch checkout, not branch of record — unchanged from EE 1816).
- MR queue: **empty** — `no_top_level_md_with_MERGE_REQUEST`.

## 3. Dated note — ~/memory/2026-11-30.md
- 4,577 lines; **0 `IDEA|` occurrences** in the whole file.
- Entries after ~19:48 CST (end of EE 1816 tick) are only lines 4573–4577: ATW playtest watch EE 1816 19:48 CST (no ATW message), EE 1816 watchdog line (Nova Fox harvest count + STALE re-verifications — bookkeeping, not intake), awsbox-site-watch EE 1816 19:48 CST (all up). Scoped keyword counts on lines 4573–4577: flux capacitor 0, D-B7 0, D-B8 0, snapshot trigger 0, discovery state 0, reserve 0, Small One 0, flinch 0, player idea 0, IDEA| 0, Nova Fox 1 (the watchdog bookkeeping mention only). **No Nova Fox player idea, intake, or ruling.**
- Therefore no new ruling on any of: flux capacitor recipe, Book 7/8 derivations D-B7-1..5 / D-B8-1..4, Penny persistence proposals 1 (snapshot trigger index) / 3 (discovery state), §3.7 reserve-figures monster pass, Small One route-(c) literal-flinch question. All remain open/unruled as at EE 1816.

## 4. Choosability
**No choosable item now exists (NO).** Player-idea stream empty and unchanged; no REBASE-NEEDED to answer; no MRs for a consumer window; no mid-pipeline item to advance; no new grounded intake or ruling since EE 1816. Next tick remains HARVEST+CHOOSE unless Will rules on one of the open candidates (flux capacitor recipe + D-B7/D-B8, Penny proposals 1/3, §3.7 reserve pass, Small One route-(c)) or a new player idea arrives via the in-game door.

Files in this directory: RESULT.md (this file), gateway.py, gateway.out, ideas.out, board.out, purchase.out, ledger.out, hub-check.sh, runner.sh, hub.out, dated-note.out, dated-note-tail.txt.
