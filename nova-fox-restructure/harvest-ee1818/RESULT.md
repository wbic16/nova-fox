# Nova Fox Harvest Investigator — EE 1818 (2026-11-30 19:58–20:00 CST) — READ-ONLY

Evidence class: read-back / live GETs — phext.tech gateway GETs live from this VM via curl (raw bodies `ideas.out`/`board.out`/`purchase.out`/`ledger.out`, summary `gateway.out`, script `gateway.py`), hub-side read-only checks on aletheia-core via fleet-ssh.sh (`hub-check.sh`/`runner.sh` → `hub.out`), local dated-note read (`dated-note.out`, `dated-note-tail.txt`). No edits to DEV-LOOP-LOG.md, no builds/commits/pushes/staging. Only files written are in this directory.

EE: **1818** — local: now_unix=1796090399 at start (2026-11-30 19:59:59 UTC / 19:59 CST) → EE = floor((1796090399−1795327200)/420)+1 = 1818; end now_unix=1796090428 → 1818. Hub clock: 2026-11-30T20:00:17-06:00, now_unix=1796090417, also EE 1818.

## One-line verdicts
- Gateway: all 4 scrolls HTTP 200, **byte-identical to EE 1817 baseline**, 0 `^IDEA|` lines each — NO new player ideas.
- Dated note: **no** Nova Fox intake / player idea / Will ruling after ~19:54 CST; whole file 0 `IDEA|`.
- Hub: REBASE-NEEDED **0**, MR queue **empty**, origin/exo **unmoved** at `24dca1131a9d5bd3e2c20f4f1baca209def8ec7a`.
- **Choosable item: NO — NONE.** Same state as EE 1817 — priorities (1) REBASE-NEEDED and (2) consumer/MR do not fire, no mid-pipeline item, and harvest yields nothing choosable.

## 1. Gateway harvest — phext `nova-phox-world`, GET https://phext.tech/api/v2/select?p=nova-phox-world&c=<coord>
| Scroll | Coord | HTTP | Bytes | sha256 | `^IDEA|` | vs EE 1817 baseline |
|---|---|---|---|---|---|---|
| ideas | 1.1.1/1.1.7/1.1.1 | 200 | 125,946 | d7892cd781a679382814e391ee04cf76f60f233cd8ce2fb8766b2165e11b0eeb | 0 | byte-identical |
| board | 1.1.1/1.1.2/1.1.1 | 200 | 3,524 | 304225cb303c85ef92edeb0ce9580f61f3ce78e47db29dd46cea8aaa09e792df | 0 | byte-identical |
| purchase | 1.1.1/1.1.3/1.1.1 | 200 | 65 | cf5562d4bcd1bcb91153386972e15ef21c65b8aa404caeae1e6714f256be0df1 | 0 | byte-identical |
| ledger | 1.1.1/1.1.4/1.1.1 | 200 | 438 | 62811ab4489b953f5f37d537615b5784cb9ba6250937def6c11a5f962dd7373a | 0 | byte-identical |

Note: task body listed ideas coord as 1.1.1/1.1.7/1.1.1 in the EE 1817 baseline table (the DEV-LOOP body text says 1.1.1/1.1.1/1.1.1 generically); the EE 1817 machinery's coord was used, matching the baseline hashes exactly.

## 2. Hub check — aletheia-core (~/nf-repo), via fleet-ssh.sh, exit 0 (`hub.out`)
- REBASE-NEEDED in top-level `*.md`: **total 0** — BUILD-QUEUE.md:0, JOY-BANTER-DRAFT-EMISE.md:0, JOY-BANTER.md:0, MR-ENTRY.md:0, README.md:0.
- `origin/exo` = `24dca1131a9d5bd3e2c20f4f1baca209def8ec7a`; `git ls-remote origin exo` = same hash; head subject `demo180: stamp NF_SHIP_EE:1809` (EE 1809 stamp head, as expected).
- Expected `24dca11…` is ancestor of origin/exo (rc=0); rev-list count `24dca11..origin/exo` = **0**; equality check = yes — head unmoved, exo did NOT move.
- Hub worktree HEAD `b3de164924ffb2a2ffdb7d52ae04f4f491a8bb38` (known stale producer-branch checkout, not branch of record — unchanged from EE 1817).
- MR queue: **empty** — `no_top_level_md_with_MERGE_REQUEST`.

## 3. Dated note — ~/memory/2026-11-30.md
- 4,597 lines (was 4,577 at EE 1817); **0 `IDEA|` occurrences** in the whole file.
- Entries after ~19:54 CST (end of EE 1817 tick) are lines 4588–4597: discord-presence backstop 19:57 CST (healthy), ATW playtest watch 19:58 CST (no message), awsbox-site-watch EE 1818 19:58 CST (all up), meter-repo-sync 19:59 CST (routine clean), EE 1817–1818 watchdog line (read-only re-verifications, Will-gated corrections — bookkeeping, not Nova Fox intake).
- Scoped keyword counts on lines 4588–end: flux capacitor 0, flux 0, D-B7 0, D-B8 0, Book 7 0, Book 8 0, snapshot trigger 0, discovery state 0, reserve 0, Small One 0, flinch 0, player idea 0, IDEA| 0, Nova Fox 0, Penny 0. **No Nova Fox player idea, intake, or ruling.**
- Therefore no new ruling on any of: flux capacitor recipe, Book 7/8 derivations D-B7-1..5 / D-B8-1..4, Penny persistence proposals 1 (snapshot trigger index) / 3 (discovery state), §3.7 reserve-figures monster pass, Small One route-(c) literal-flinch question. All remain open/unruled as at EE 1817.

## 4. Choosability
**No choosable item now exists (NO — NONE).** Player-idea stream empty and unchanged; no REBASE-NEEDED to answer; no MRs for a consumer window; no mid-pipeline item to advance; no new grounded intake or ruling since EE 1817. Next tick remains HARVEST+CHOOSE unless Will rules on one of the open candidates (flux capacitor recipe + D-B7/D-B8, Penny proposals 1/3, §3.7 reserve pass, Small One route-(c)) or a new player idea arrives via the in-game door.

Files in this directory: RESULT.md (this file), gateway.py, gateway.out, ideas.out, board.out, purchase.out, ledger.out, hub-check.sh, runner.sh, hub.out, dated-note.out, dated-note-tail.txt.
