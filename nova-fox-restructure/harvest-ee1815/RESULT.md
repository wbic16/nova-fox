# Nova Fox Harvest Investigator — EE 1815 (2026-11-30 19:37–19:39 CST) — READ-ONLY

Evidence class: read-back / live GETs — phext.tech gateway GETs live from this VM (raw bodies `ideas.out`/`board.out`/`purchase.out`/`ledger.out`, summary `gateway.out`, script `gateway.py`), hub-side read-only checks on aletheia-core via fleet-ssh.sh (`hub-check.sh`/`runner.sh` → `hub.out`), local dated-note read (`dated-note.out`, `dated-note-tail.txt`). No edits to DEV-LOOP-LOG.md, no builds/commits/pushes/staging. Only files written are in this directory.

EE: **1815** — local: now_unix=1796089126 at start (2026-12-01T01:38:46Z = 2026-11-30 19:38:46 CST) → EE = floor((1796089126−1795327200)/420)+1 = 1815; rechecked now_unix=1796089169 → 1815. Hub clock: 2026-11-30T19:39:14-06:00, now_unix=1796089154, also EE 1815.

## One-line verdicts
- Gateway: all 4 scrolls HTTP 200, **byte-identical to EE 1814 baseline**, 0 `^IDEA|` lines each — NO new player ideas.
- Dated note: **no** Nova Fox intake / player idea / Will ruling after ~19:32 CST; whole file 0 `IDEA|`.
- Hub: REBASE-NEEDED **0**, MR queue **empty**, origin/exo **unmoved** at `24dca1131a9d5bd3e2c20f4f1baca209def8ec7a`.
- **Choosable item: NO — NONE.** Same state as EE 1814 — priorities (1) REBASE-NEEDED and (2) consumer/MR do not fire, no mid-pipeline item, and harvest yields nothing choosable. The open ruling candidates from EE 1814 remain unruled (see §3).

## 1. Gateway harvest — phext `nova-phox-world`, GET https://phext.tech/api/v2/select?p=nova-phox-world&c=<coord>
| Scroll | Coord | HTTP | Bytes | sha256 | `^IDEA|` | vs EE 1814 baseline |
|---|---|---|---|---|---|---|
| ideas | 1.1.1/1.1.7/1.1.1 | 200 | 125,946 | d7892cd781a679382814e391ee04cf76f60f233cd8ce2fb8766b2165e11b0eeb | 0 | byte-identical |
| board | 1.1.1/1.1.2/1.1.1 | 200 | 3,524 | 304225cb303c85ef92edeb0ce9580f61f3ce78e47db29dd46cea8aaa09e792df | 0 | byte-identical |
| purchase | 1.1.1/1.1.3/1.1.1 | 200 | 65 | cf5562d4bcd1bcb91153386972e15ef21c65b8aa404caeae1e6714f256be0df1 | 0 | byte-identical |
| ledger | 1.1.1/1.1.4/1.1.1 | 200 | 438 | 62811ab4489b953f5f37d537615b5784cb9ba6250937def6c11a5f962dd7373a | 0 | byte-identical |

## 2. Hub check — aletheia-core (~/nf-repo), via fleet-ssh.sh, exit 0 (`hub.out`)
- REBASE-NEEDED in top-level `*.md`: **total 0** — BUILD-QUEUE.md:0, JOY-BANTER-DRAFT-EMISE.md:0, JOY-BANTER.md:0, MR-ENTRY.md:0, README.md:0.
- `origin/exo` = `24dca1131a9d5bd3e2c20f4f1baca209def8ec7a`; `git ls-remote origin exo` = same hash; head subject `demo180: stamp NF_SHIP_EE:1809`.
- Expected `24dca11…` is ancestor of origin/exo (rc=0); rev-list count `24dca11..origin/exo` = **0**; equality check = yes — head unmoved.
- Hub worktree HEAD `b3de164924ffb2a2ffdb7d52ae04f4f491a8bb38` (known stale producer-branch checkout, not branch of record — unchanged from EE 1814).
- MR queue: **empty** — `no_top_level_md_with_MERGE_REQUEST`.

## 3. Dated note — ~/memory/2026-11-30.md
- 4,548 lines; **0 `IDEA|` occurrences** in the whole file.
- Entries after ~19:32 CST (end of the EE 1814 tick, lines 4530–4548) are only: EE 1814 watchdog line (count=1, Nova Fox harvest — not intake), ATW play-test watch 19:33 CST (no ATW message), site-watch 19:33 CST / EE 1814 (all up), task progress tick 4191 (register parity/sweep, no Nova Fox intake), ATW playtest watch 19:38 CST / EE 1815 (no ATW message), and awsbox-site-watch 19:38 CST (all up). Scoped keyword check on lines 4530–4548: flux capacitor 0, D-B7 0, D-B8 0, snapshot trigger 0, discovery state 0, reserve 0, Small One 0, flinch 0, player idea 0. **No Nova Fox player idea, intake, or ruling.**
- Therefore no new ruling on any of: flux capacitor recipe, Book 7/8 derivations D-B7-1..5 / D-B8-1..4, Penny persistence proposals 1 (snapshot trigger index) / 3 (discovery state), §3.7 reserve-figures monster pass, Small One route-(c) literal-flinch question. All remain in their EE 1814 status (open/unruled, per the EE 1814 RESULT.md §3, which this tick's note read does not supersede).

## 4. Choosability
**No choosable item now exists (NO).** Player-idea stream empty and unchanged; no REBASE-NEEDED to answer; no MRs for a consumer window; no mid-pipeline item to advance; no new grounded intake or ruling since EE 1814. Next tick remains HARVEST+CHOOSE unless Will rules on one of the open candidates (flux capacitor recipe + D-B7/D-B8, Penny proposals 1/3, §3.7 reserve pass, Small One route-(c)) or a new player idea arrives via the in-game door.

Files in this directory: RESULT.md (this file), gateway.py, gateway.out, ideas.out, board.out, purchase.out, ledger.out, hub-check.sh, runner.sh, hub.out, dated-note.out, dated-note-tail.txt.
