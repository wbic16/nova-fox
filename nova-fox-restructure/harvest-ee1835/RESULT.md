# Nova Fox Harvest — EE 1835

Tick: EE 1835, scheduled Mon 2026-11-30 21:57:31 CST (America/Chicago); measured on this VM at now_unix 1796097554.
Mode: read-only harvest investigation. No DEV-LOOP-LOG.md edited, no game tree edited, no commits/pushes, no staging, no Jenkins trigger.

## 1. Current EE calculation

- now_unix: 1796097554 (saved in `now_unix.txt`)
- EE = floor((1796097554 − 1795327200) / 420) + 1 = floor(770354 / 420) + 1 = 1834 + 1 = **1835**
- **Matches the tick label EE 1835. Yes.**

## 2. Gateway harvest — https://phext.tech/api/v2/select?p=nova-phox-world&c=<coord>

One GET per scroll, curl, sequential. All HTTP 200, all `*.curlerr` empty (0 B). No transport failures.

| Scroll | Coord | HTTP | Bytes | SHA-256 | vs EE 1834 baseline |
|---|---|---|---|---|---|
| ideas | 1.1.1/1.1.7/1.1.1 | 200 | 125946 | d7892cd781a679382814e391ee04cf76f60f233cd8ce2fb8766b2165e11b0eeb | IDENTICAL |
| board | 1.1.1/1.1.2/1.1.1 | 200 | 3524 | 304225cb303c85ef92edeb0ce9580f61f3ce78e47db29dd46cea8aaa09e792df | IDENTICAL |
| purchase | 1.1.1/1.1.3/1.1.1 | 200 | 65 | cf5562d4bcd1bcb91153386972e15ef21c65b8aa404caeae1e6714f256be0df1 | IDENTICAL |
| ledger | 1.1.1/1.1.4/1.1.1 | 200 | 438 | 62811ab4489b953f5f37d537615b5784cb9ba6250937def6c11a5f962dd7373a | IDENTICAL |

Baselines supplied (EE 1834): ideas 125,946 B d7892cd781a679382814e391ee04cf76f60f233cd8ce2fb8766b2165e11b0eeb; board 3,524 B 304225cb303c85ef92edeb0ce9580f61f3ce78e47db29dd46cea8aaa09e792df; purchase 65 B cf5562d4bcd1bcb91153386972e15ef21c65b8aa404caeae1e6714f256be0df1; ledger 438 B 62811ab4489b953f5f37d537615b5784cb9ba6250937def6c11a5f962dd7373a. All four match exactly — no scroll changed.

- Lines starting `^IDEA|` in ideas.raw (`grep -c '^IDEA|'`): **0**
- Total `IDEA` occurrences in ideas.raw (`grep -o IDEA | wc -l`): **0**
- **Player-idea verdict: NO unshipped IDEA lines — the ideas scroll contains zero `IDEA` markers at all, byte-identical to EE 1834.**

## 3. Hub check — aletheia-core (100.88.154.1, wbic16, ~/nf-repo) via fleet-ssh.sh

Transport: **SUCCEEDED, after one initial failure and repair.** First attempt: scp/chmod/run/rm all exit 255, "Host key verification failed" (this VM's known_hosts wiped, per TOOLS.md). Repair: one SSH connection with `-o StrictHostKeyChecking=accept-new` exit 0 (host key added). Retry: scp (direct proxy recipe) exit 0, chmod via fleet-ssh.sh exit 0, run via fleet-ssh.sh exit 0, hub-side cleanup `rm` exit 0. Raw output in `hub.raw`; final run stderr (`hub.stderr`) empty (0 B). `hub-check.sh` in this directory is a copy of `~/workspace/nova-fox-restructure/harvest-ee1834/hub-check.sh` (byte-identical, verified by `diff`); only the hub-side filename changed to `hub-check-ee1835.sh`.

- `git fetch origin` exit 0 (fetch_exit=0 in hub.raw)
- `origin/exo` = 8a2f2a369df7749fcc082c9969ebc04e23458c18
- `git ls-remote origin exo` = 8a2f2a369df7749fcc082c9969ebc04e23458c18 refs/heads/exo
- Both **match the EE 1834 baseline head** — **exo has NOT moved** since EE 1834.
- Hub clone local HEAD = b3de164924ffb2a2ffdb7d52ae04f4f491a8bb38, branch `ee1613-recoil-aggression` (unchanged from EE 1834).
- `REBASE-NEEDED` in top-level `*.md` in ~/nf-repo: **0 files, 0 occurrences**.
- **REBASE-NEEDED open? No.**

## 4. Dated note — ~/memory/2026-11-30.md beyond line 4943

- EE 1834 final baseline supplied: 4943 lines.
- Line count at first capture in this run: **4950 lines**; the file continued to grow during the run (concurrent watch entries), and the tail was refreshed to the final recount.
- Final line count: **4959 lines**.
- Captured tail: lines 4944–4959, **16 lines, 2582 B**, saved as `dated-note-tail.txt`.

### Scan for new player idea / Nova Fox intake / Will ruling

**No new player idea, no Nova Fox intake, and no new Will ruling on any watched topic found.** None of the watched-topic terms appear in the tail at all (all counts 0 below). `Nova Fox` appears once (count 1) — only in the EE 1834 watchdog line "count=1 (Nova Fox harvest EE 1834)", which is bookkeeping about the previous harvest, not intake. The tail is routine watch bookkeeping only — no dev-loop content. No hits to quote verbatim (zero hits on every watched term).

Grep line-counts in `dated-note-tail.txt` (`grep -F -c`): `IDEA|` 0, `flux capacitor` 0, `flux` 0, `D-B7` 0, `D-B8` 0, `Book 7` 0, `Book 8` 0, `persistence` 0, `reserve` 0, `Small One` 0, `route-(c)` 0, `Penny` 0, `3.7` 0, `MERGE REQUEST` 0, `REBASE-NEEDED` 0, `literal-flinch` 0, `flinch` 0, `§3.7` 0, `Nova Fox` 1.

### Tail contents, briefly

- EE 1834 ATW playtest watch (21:53 CST): no new inbound ATW message after the 2026-11-26 cutoff; processed.txt empty; nothing sent.
- EE 1834 task-progress-tick 4205: outside waking hours — no rollup; register verified 208 waits, mirror matches; no unregistered Will-waits in top-30 sweep.
- Site-watch 21:53 CST (EE 1834): probe exit 0, all sites up.
- EE 1834 watchdog: count=1 (Nova Fox harvest EE 1834), +3 read-only re-verifications idx 894–896, floor met, tasks-source no drift, next wrap idx 897.
- EE 1835 ATW playtest watch (21:58 CST): no new inbound ATW message after the cutoff; processed.txt empty; no action.
- Site-watch EE 1835 (21:58 CST): probe exit 0, no DOWN lines; one INCONCLUSIVE nginx SSH line (exit 255) ignored per job rules, state unchanged.
- Reboot-delta-tracker (21:58 CST): boot snapshot deltas — MEMORY.md changed; hotel-booking and wearables-comms system skills changed.
- Meter-repo-sync (21:59 CST): exit 0, no new repos/forks, total 277.

## 5. Verdict

**NO CHOOSABLE ITEM — unchanged at EE 1835. Nothing new has arrived since EE 1834.**

- Player-idea verdict: **None.** Ideas scroll byte-identical to EE 1834, 0 `IDEA|` lines / 0 `IDEA` occurrences — no unshipped player ideas exist.
- REBASE-NEEDED open? **No.** 0 files / 0 occurrences hub-side in ~/nf-repo top-level `*.md`, and 0 mentions in the dated-note tail. Priority (1) does not fire.
- MR queue implication: **Consumer does not fire.** No merge requests are evidenced by this harvest (no `MERGE REQUEST` in the dated-note tail, hub head unchanged, scrolls unchanged). No consumer merge window this tick.
- Hub head: origin/exo and ls-remote both 8a2f2a369df7749fcc082c9969ebc04e23458c18 — unchanged since EE 1834. Hub clone local HEAD/branch unchanged (b3de164924ffb2a2ffdb7d52ae04f4f491a8bb38 on `ee1613-recoil-aggression`).
- Dated-note findings: 16 new lines (4944–4959), routine watches only; no new player idea, no Nova Fox intake, no Will ruling on flux capacitor recipe, Book 7/8 derivations D-B7/D-B8, Penny persistence proposals, §3.7 reserve-figures, or Small One route-(c) literal-flinch (all zero hits).
- Anything choosable/new since EE 1834? **No.** All four scrolls byte-identical, exo unmoved, no rulings, no intake. The pipeline remains idle awaiting Will's ruling on the known candidates or a new player idea / named engine item.
- Transport failures? **Gateway: none** (4× HTTP 200, empty curlerr files). **Hub: one initial failure, recovered** — first scp/ssh attempt exit 255 on host-key verification (known_hosts wiped on this VM); repaired with a single `StrictHostKeyChecking=accept-new` connection (exit 0), after which scp/chmod/run/rm all exit 0 and hub.stderr is empty. Final hub evidence is complete and valid.

## Evidence files in this directory

- `now_unix.txt` — 1796097554, used for the EE calculation
- `ideas.raw`, `board.raw`, `purchase.raw`, `ledger.raw` — raw gateway bodies; `ideas.curlerr`, `board.curlerr`, `purchase.curlerr`, `ledger.curlerr` — all 0 B
- `hub-check.sh` — copy of the EE 1834 hub-check script; `hub.raw` — raw hub output; `hub.stderr` — empty (final run)
- `dated-note-tail.txt` — ~/memory/2026-11-30.md lines 4944–4959 (16 lines)
- `RESULT.md` — this file
