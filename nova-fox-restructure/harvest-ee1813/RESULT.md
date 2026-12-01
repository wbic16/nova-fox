# Nova Fox Harvest Investigator — EE 1813 (2026-11-30 19:23–19:25 CST) — READ-ONLY

Evidence class: read-back / live GETs — phext.tech gateway GETs live from this VM (raw bodies `ideas.out`/`board.out`/`purchase.out`/`ledger.out`, summary `gateway.out`, script `gateway.py`), hub-side read-only checks on aletheia-core via fleet-ssh.sh (`hub-check.sh`/`runner.sh` → `hub.out`), local dated-note read (`dated-note.out`, `dated-note-tail.txt`). No edits to DEV-LOOP-LOG.md, no builds/commits/pushes/staging. Only files written are in this directory.

EE: **1813** — local: now_unix=1796088298 at gateway run (2026-12-01T01:24:58Z = 2026-11-30 19:24:58 CST) → EE = floor((1796088298−1795327200)/420)+1 = 1813. Hub clock: 2026-11-30T19:25:16-06:00, now_unix=1796088316, also EE 1813.

## One-line verdicts
- Gateway: all 4 scrolls HTTP 200, **byte-identical to EE 1812 baseline**, 0 `^IDEA|` lines each — NO new player ideas.
- Dated note: **no** Nova Fox intake / player idea / Will ruling after ~19:20 CST; whole file 0 `IDEA|`.
- Hub: REBASE-NEEDED **0**, MR queue **empty**, origin/exo **unmoved** at `24dca1131a9d5bd3e2c20f4f1baca209def8ec7a`.
- **Choosable item: NONE.** Same state as EE 1812 — priorities (1) REBASE-NEEDED and (2) consumer/MR do not fire, no mid-pipeline item, and harvest yields nothing choosable. The open ruling candidates from EE 1812 remain unruled (see §3).

## 1. Gateway harvest — phext `nova-phox-world`, GET https://phext.tech/api/v2/select?p=nova-phox-world&c=<coord>
| Scroll | Coord | HTTP | Bytes | sha256 | `^IDEA|` | vs EE 1812 baseline |
|---|---|---|---|---|---|---|
| ideas | 1.1.1/1.1.7/1.1.1 | 200 | 125,946 | d7892cd781a679382814e391ee04cf76f60f233cd8ce2fb8766b2165e11b0eeb | 0 | byte-identical |
| board | 1.1.1/1.1.2/1.1.1 | 200 | 3,524 | 304225cb303c85ef92edeb0ce9580f61f3ce78e47db29dd46cea8aaa09e792df | 0 | byte-identical |
| purchase | 1.1.1/1.1.3/1.1.1 | 200 | 65 | cf5562d4bcd1bcb91153386972e15ef21c65b8aa404caeae1e6714f256be0df1 | 0 | byte-identical |
| ledger | 1.1.1/1.1.4/1.1.1 | 200 | 438 | 62811ab4489b953f5f37d537615b5784cb9ba6250937def6c11a5f962dd7373a | 0 | byte-identical |

## 2. Hub check — aletheia-core (~/nf-repo), via fleet-ssh.sh, exit 0 (`hub.out`)
- REBASE-NEEDED in top-level `*.md`: **total 0** — BUILD-QUEUE.md:0, JOY-BANTER-DRAFT-EMISE.md:0, JOY-BANTER.md:0, MR-ENTRY.md:0, README.md:0.
- `origin/exo` = `24dca1131a9d5bd3e2c20f4f1baca209def8ec7a`; `git ls-remote origin exo` = same hash; head subject `demo180: stamp NF_SHIP_EE:1809`.
- Expected `24dca11…` is ancestor of origin/exo (rc=0); rev-list count `24dca11..origin/exo` = **0**; equality check = yes — head unmoved.
- Hub worktree HEAD `b3de164924ffb2a2ffdb7d52ae04f4f491a8bb38` (known stale producer-branch checkout, not branch of record — unchanged from EE 1812).
- MR queue: **empty** — `no_top_level_md_with_MERGE_REQUEST`.

## 3. Dated note — ~/memory/2026-11-30.md
- 4,516 lines; **0 `IDEA|` occurrences** in the whole file.
- Entries after ~19:20 CST (EE 1812 tick end) are only: 19:22 Discord presence backstop (healthy), 19:23 ATW playtest watch (no ATW message), 19:23 awsbox-site-watch (all up), and Task progress tick 4190 (EE 1812, register parity/sweep, no Nova Fox intake). **No Nova Fox player idea, intake, or ruling.**
- Therefore no new ruling on any of: flux capacitor recipe, Book 7/8 derivations D-B7-1..5 / D-B8-1..4, Penny persistence proposals 1/3, §3.7 reserve-figures pass, Small One route-(c). All remain in their EE 1812 status (open/unruled, per the EE 1812 RESULT.md §3 re-check, which this tick's note read does not supersede).

## 4. Choosability
**No choosable item now exists.** Player-idea stream empty and unchanged; no REBASE-NEEDED to answer; no MRs for a consumer window; no mid-pipeline item to advance. Next tick remains HARVEST+CHOOSE unless Will rules on one of the EE 1812 §5 candidates (flux capacitor recipe + D-B7/D-B8, Penny proposals 1/3, §3.7 reserve pass, Small One route-(c)) or a new player idea arrives via the in-game door.

Files in this directory: RESULT.md (this file), gateway.py, gateway.out, ideas.out, board.out, purchase.out, ledger.out, hub-check.sh, runner.sh, hub.out, dated-note.out, dated-note-tail.txt.
