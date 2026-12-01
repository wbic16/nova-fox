# Nova Fox Harvest — EE 1832

Tick: EE 1832, scheduled Mon 2026-11-30 21:36:31 CST (America/Chicago); measured on this VM at now_unix 1796096278.
Mode: read-only harvest investigation. No DEV-LOOP-LOG.md edited, no game tree edited, no commits/pushes, no staging, no Jenkins trigger.

## 1. Current EE calculation

- now_unix: 1796096278 (saved in `now_unix.txt`)
- EE = floor((1796096278 − 1795327200) / 420) + 1 = floor(769078 / 420) + 1 = 1831 + 1 = **1832**
- **Matches the tick label EE 1832. Yes.**

## 2. Gateway harvest — https://phext.tech/api/v2/select?p=nova-phox-world&c=<coord>

One GET per scroll, curl, sequential. All HTTP 200, all `*.curlerr` empty (0 B). No transport failures.

| Scroll | Coord | HTTP | Bytes | SHA-256 | vs EE 1831 baseline |
|---|---|---|---|---|---|
| ideas | 1.1.1/1.1.7/1.1.1 | 200 | 125946 | d7892cd781a679382814e391ee04cf76f60f233cd8ce2fb8766b2165e11b0eeb | IDENTICAL |
| board | 1.1.1/1.1.2/1.1.1 | 200 | 3524 | 304225cb303c85ef92edeb0ce9580f61f3ce78e47db29dd46cea8aaa09e792df | IDENTICAL |
| purchase | 1.1.1/1.1.3/1.1.1 | 200 | 65 | cf5562d4bcd1bcb91153386972e15ef21c65b8aa404caeae1e6714f256be0df1 | IDENTICAL |
| ledger | 1.1.1/1.1.4/1.1.1 | 200 | 438 | 62811ab4489b953f5f37d537615b5784cb9ba6250937def6c11a5f962dd7373a | IDENTICAL |

Baselines supplied (EE 1831): ideas 125946 B d7892cd781a679382814e391ee04cf76f60f233cd8ce2fb8766b2165e11b0eeb; board 3524 B 304225cb303c85ef92edeb0ce9580f61f3ce78e47db29dd46cea8aaa09e792df; purchase 65 B cf5562d4bcd1bcb91153386972e15ef21c65b8aa404caeae1e6714f256be0df1; ledger 438 B 62811ab4489b953f5f37d537615b5784cb9ba6250937def6c11a5f962dd7373a. All four match exactly — no scroll changed.

- Lines starting `^IDEA|` in ideas.raw (`grep -c '^IDEA|'`): **0**
- Total `IDEA` occurrences in ideas.raw (`grep -o IDEA | wc -l`): **0**

## 3. Hub check — aletheia-core (100.88.154.1, wbic16, ~/nf-repo) via fleet-ssh.sh

Transport: **SUCCEEDED, explicitly.** `hub-check.sh` in this directory is a copy of `~/workspace/nova-fox-restructure/harvest-ee1831/hub-check.sh` (byte-identical, verified by `diff`); only the hub-side filename changed to `hub-check-ee1832.sh`. scp (direct proxy recipe) exit 0, chmod via fleet-ssh.sh exit 0, run via fleet-ssh.sh exit 0, hub-side cleanup `rm` exit 0. Raw output in `hub.raw`; run stderr (`hub.stderr`) empty (0 B).

- `git fetch origin` exit 0 (fetch_exit=0 in hub.raw)
- `origin/exo` = 8a2f2a369df7749fcc082c9969ebc04e23458c18
- `git ls-remote origin exo` = 8a2f2a369df7749fcc082c9969ebc04e23458c18 refs/heads/exo
- Both differ from the expected head 24dca1131a9d5bd3e2c20f4f1baca209def8ec7a — **exo HAS MOVED** (see §4: the dated-note tail attributes the move to the EE 1830 cadence daily pass commit `8a2f2a3` "cadence: EE 1830 daily pass (2026-11-30)…", committed and pushed to exo from hub-side ~/nf-cadence-wt, ls-remote verified there; not a dev-loop feature merge/ship).
- Hub clone local HEAD = b3de164924ffb2a2ffdb7d52ae04f4f491a8bb38, branch `ee1613-recoil-aggression` (unchanged from EE 1831).
- `REBASE-NEEDED` in top-level `*.md` in ~/nf-repo: **0 files, 0 occurrences**.

## 4. Dated note — ~/memory/2026-11-30.md beyond line 4901

- EE 1831 baseline supplied: 4901 lines.
- First line count in this run: **4922 lines**; final line count: **4922 lines** (stable at final recount).
- Captured tail: lines 4902–4922, **21 lines, 4280 B**, saved as `dated-note-tail.txt`.

### Scan for new player idea / Nova Fox intake / Will ruling

**No new player idea, no Nova Fox intake, and no new Will ruling on any watched topic found.** None of the watched-topic terms appear in the tail at all (all counts 0 below). The tail's Nova Fox content is (a) the EE 1830 cadence daily pass record (see §3 — it explains the exo move and restates "dev loop idle, NO CHOOSABLE ITEM EE 1812–1830 — needs Will's next build order or a ruling to land Quest Givers S2–S10 re-land queue", i.e. a restatement that a ruling is still needed, not a new ruling), and (b) cadence discussion of REBASE-NEEDED as a historical delay cause / new GATE-RULES rule 8 — not a REBASE-NEEDED flag on a waiting feature (hub-side count is 0).

Grep line-counts in `dated-note-tail.txt` (`grep -F -c`): `IDEA|` 0, `flux capacitor` 0, `flux` 0, `D-B7` 0, `D-B8` 0, `Book 7` 0, `Book 8` 0, `persistence` 0, `reserve` 0, `Small One` 0, `route-(c)` 0, `Penny` 0, `3.7` 0, `MERGE REQUEST` 0, `REBASE-NEEDED` 2 (both in the cadence-pass section: "Largest delay cause: REBASE-NEEDED stacking on test3.mjs anchors" and GATE-RULES rule 8 partial-ship window for REBASE-NEEDED items), `literal-flinch` 0, `flinch` 0, `§3.7` 0, `Nova Fox` 3.

### Tail contents, briefly

- Discord-presence backstop EE 1833 (21:32 CST): spool empty, watcher healthy.
- ATW play-test watch 21:33 CST: no new inbound ATW message.
- Site-watch EE 1831: probe exit 0, all sites up.
- Task progress tick 4203 (EE 1831): register↔mirror parity 208=208; unregistered-wait sweep batch 210–240, no new defects; sweep offset 210→240.
- Task-concurrency watchdog EE 1831: count=1, topped up +3 read-only re-verifications; floor met.
- **Nova Fox cadence daily pass — EE 1830 (run 2026-11-30 21:28 CST): executed hub-side in ~/nf-cadence-wt on aletheia-core (fetch+rebase to origin/exo 24dca11 first); updated cadence docs/graph; stats 99 items, 97 built, 94 deploy-ready, median inception→built 4 EE, inception→deploy-ready 14 EE; largest delay cause REBASE-NEEDED stacking on test3.mjs anchors (Portal Slice 1, 31 EE); GATE-RULES rule 8 enacted (partial-ship window for REBASE-NEEDED items); ruling needed restated (dev loop idle, NO CHOOSABLE ITEM EE 1812–1830, awaiting Will's next build order or a ruling on the Quest Givers S2–S10 re-land queue); committed + pushed to exo as 8a2f2a369df7749fcc082c9969ebc04e23458c18, ls-remote verified, never forced; report routed to the Nova Fox chat.**
- Discord-presence backstop EE 1834 (21:37 CST): spool empty, watcher healthy.

## 5. Verdict

**NO CHOOSABLE ITEM — unchanged at EE 1832. One change vs EE 1831: exo moved, explained by the cadence daily pass, not by a dev-loop ship.**

- New choosable item? **No.** Ideas scroll byte-identical, 0 `IDEA|` lines / 0 `IDEA` occurrences; dated-note tail contains no new player idea or Nova Fox intake.
- REBASE-NEEDED? **No.** 0 files / 0 occurrences hub-side in ~/nf-repo top-level `*.md`. The 2 `REBASE-NEEDED` mentions in the dated-note tail are cadence-pass discussion (historical delay cause + GATE-RULES rule 8), not a flag on a waiting feature.
- Exo moved? **Yes.** origin/exo and ls-remote both 8a2f2a369df7749fcc082c9969ebc04e23458c18, vs expected/EE 1831 head 24dca1131a9d5bd3e2c20f4f1baca209def8ec7a. Per the dated-note tail, the new head is the EE 1830 cadence daily pass commit `8a2f2a3`, pushed from hub-side ~/nf-cadence-wt — a cadence-docs commit, not a consumer feature merge or ship. Hub clone local HEAD/branch unchanged (b3de164924ffb2a2ffdb7d52ae04f4f491a8bb38 on `ee1613-recoil-aggression`).
- New ruling on watched topics? **No.** Flux capacitor recipe, Book 7/8 derivations D-B7/D-B8, Penny persistence proposals 1 and 3, §3.7 reserve-figures monster pass, and Small One route-(c) literal-flinch do not appear in the tail at all; the cadence pass only restates that the dev loop awaits Will's next build order / a ruling on the Quest Givers S2–S10 re-land queue.
- Transport failures? **None.** Gateway 4× HTTP 200 with empty curlerr files; hub scp/chmod/run/rm all exit 0, hub.stderr empty.

## Evidence files in this directory

- `now_unix.txt` — 1796096278, used for the EE calculation
- `ideas.raw`, `board.raw`, `purchase.raw`, `ledger.raw` — raw gateway bodies; `ideas.curlerr`, `board.curlerr`, `purchase.curlerr`, `ledger.curlerr` — all 0 B
- `hub-check.sh` — copy of the EE 1831 hub-check script; `hub.raw` — raw hub output; `hub.stderr` — empty
- `dated-note-tail.txt` — ~/memory/2026-11-30.md lines 4902–4922 (21 lines)
- `RESULT.md` — this file
