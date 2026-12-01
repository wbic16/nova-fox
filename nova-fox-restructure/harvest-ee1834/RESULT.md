# Nova Fox Harvest — EE 1834

Tick: EE 1834, scheduled Mon 2026-11-30 21:50:31 CST (America/Chicago); measured on this VM at now_unix 1796097110.
Mode: read-only harvest investigation. No DEV-LOOP-LOG.md edited, no game tree edited, no commits/pushes, no staging, no Jenkins trigger.

## 1. Current EE calculation

- now_unix: 1796097110 (saved in `now_unix.txt`)
- EE = floor((1796097110 − 1795327200) / 420) + 1 = floor(769910 / 420) + 1 = 1833 + 1 = **1834**
- **Matches the tick label EE 1834. Yes.** Measured EE does not differ from the sequential log label.

## 2. Gateway harvest — https://phext.tech/api/v2/select?p=nova-phox-world&c=<coord>

One GET per scroll, curl, sequential. All HTTP 200, all `*.curlerr` empty (0 B). No transport failures. Coordinates verified from harvest-ee1833/RESULT.md: ideas at 1.1.1/1.1.7/1.1.1 (not the 1.1.1/1.1.1/1.1.1 implied in the body text), board/purchase/ledger as below.

| Scroll | Coord | HTTP | Bytes | SHA-256 | vs EE 1833 baseline |
|---|---|---|---|---|---|
| ideas | 1.1.1/1.1.7/1.1.1 | 200 | 125946 | d7892cd781a679382814e391ee04cf76f60f233cd8ce2fb8766b2165e11b0eeb | IDENTICAL |
| board | 1.1.1/1.1.2/1.1.1 | 200 | 3524 | 304225cb303c85ef92edeb0ce9580f61f3ce78e47db29dd46cea8aaa09e792df | IDENTICAL |
| purchase | 1.1.1/1.1.3/1.1.1 | 200 | 65 | cf5562d4bcd1bcb91153386972e15ef21c65b8aa404caeae1e6714f256be0df1 | IDENTICAL |
| ledger | 1.1.1/1.1.4/1.1.1 | 200 | 438 | 62811ab4489b953f5f37d537615b5784cb9ba6250937def6c11a5f962dd7373a | IDENTICAL |

Baselines supplied (EE 1833): ideas 125,946 B d7892cd781a679382814e391ee04cf76f60f233cd8ce2fb8766b2165e11b0eeb; board 3,524 B 304225cb303c85ef92edeb0ce9580f61f3ce78e47db29dd46cea8aaa09e792df; purchase 65 B cf5562d4bcd1bcb91153386972e15ef21c65b8aa404caeae1e6714f256be0df1; ledger 438 B 62811ab4489b953f5f37d537615b5784cb9ba6250937def6c11a5f962dd7373a. All four match exactly — no scroll changed.

- Lines starting `^IDEA|` in ideas.raw (`grep -c '^IDEA|'`): **0**
- Total `IDEA` occurrences in ideas.raw (`grep -o IDEA | wc -l`): **0**
- **Player-idea verdict: NO unshipped IDEA lines — the ideas scroll contains zero `IDEA` markers at all, byte-identical to EE 1833.**

## 3. Hub check — aletheia-core (100.88.154.1, wbic16, ~/nf-repo) via fleet-ssh.sh

Transport: **SUCCEEDED, explicitly.** `hub-check.sh` in this directory is a copy of `~/workspace/nova-fox-restructure/harvest-ee1833/hub-check.sh` (byte-identical, verified by `diff`); only the hub-side filename changed to `hub-check-ee1834.sh`. scp (direct proxy recipe) exit 0, chmod via fleet-ssh.sh exit 0, run via fleet-ssh.sh exit 0, hub-side cleanup `rm` exit 0. Raw output in `hub.raw`; run stderr (`hub.stderr`) empty (0 B).

- `git fetch origin` exit 0 (fetch_exit=0 in hub.raw)
- `origin/exo` = 8a2f2a369df7749fcc082c9969ebc04e23458c18
- `git ls-remote origin exo` = 8a2f2a369df7749fcc082c9969ebc04e23458c18 refs/heads/exo
- Both **match the EE 1833 head** — **exo has NOT moved** since EE 1833.
- Hub clone local HEAD = b3de164924ffb2a2ffdb7d52ae04f4f491a8bb38, branch `ee1613-recoil-aggression` (unchanged from EE 1833).
- `REBASE-NEEDED` in top-level `*.md` in ~/nf-repo: **0 files, 0 occurrences**.
- **REBASE-NEEDED open? No.**

## 4. Dated note — ~/memory/2026-11-30.md beyond line 4937

- EE 1833 final baseline supplied: 4937 lines.
- Line count in this run: **4943 lines** (stable at final recount).
- Captured tail: lines 4938–4943, **6 lines, 1092 B**, saved as `dated-note-tail.txt`.

### Scan for new player idea / Nova Fox intake / Will ruling

**No new player idea, no Nova Fox intake, and no new Will ruling on any watched topic found.** None of the watched-topic terms appear in the tail at all (all counts 0 below), and `Nova Fox` itself does not appear (0). The tail is routine watch bookkeeping only (EE 1833 watchdog, ATW playtest watch, awsbox site watch) — no dev-loop content. No hits to quote verbatim (zero hits on every term).

Grep line-counts in `dated-note-tail.txt` (`grep -F -c`): `IDEA|` 0, `flux capacitor` 0, `flux` 0, `D-B7` 0, `D-B8` 0, `Book 7` 0, `Book 8` 0, `persistence` 0, `reserve` 0, `Small One` 0, `route-(c)` 0, `Penny` 0, `3.7` 0, `MERGE REQUEST` 0, `REBASE-NEEDED` 0, `literal-flinch` 0, `flinch` 0, `§3.7` 0, `Nova Fox` 0.

### Tail contents, briefly

- EE 1833 watchdog: count=0, aletheia-core reachable, +4 read-only re-verifications idx 907–910, floor met.
- ATW playtest watch EE 1833 (21:48 CST): no new inbound ATW message after the 2026-11-26 cutoff; processed.txt empty; nothing sent.
- awsbox-site-watch EE 1833 (21:48 CST): probe exit 0, all sites up.
- EE 1833 watchdog pass complete: all 4 top-ups delivered, tasks-source no drift, records STALE (Will-gated corrections), next wrap at idx 894.

## 5. Verdict

**NO CHOOSABLE ITEM — unchanged at EE 1834. Nothing new has arrived since EE 1833.**

- Player-idea verdict: **None.** Ideas scroll byte-identical to EE 1833, 0 `IDEA|` lines / 0 `IDEA` occurrences — no unshipped player ideas exist.
- REBASE-NEEDED open? **No.** 0 files / 0 occurrences hub-side in ~/nf-repo top-level `*.md`, and 0 mentions in the dated-note tail. Priority (1) does not fire.
- MR queue implication: **Consumer does not fire.** No merge requests are evidenced by this harvest (no `MERGE REQUEST` in the dated-note tail, hub head unchanged, scrolls unchanged); consistent with the DEV-LOOP-LOG tail read at run start, which states MR queue EMPTY. No consumer merge window this tick.
- Hub head: origin/exo and ls-remote both 8a2f2a369df7749fcc082c9969ebc04e23458c18 — unchanged since EE 1833 (the EE 1830 cadence daily pass head). Hub clone local HEAD/branch unchanged (b3de164924ffb2a2ffdb7d52ae04f4f491a8bb38 on `ee1613-recoil-aggression`).
- Dated-note findings: 6 new lines (4938–4943), routine watches only; no new player idea, no Nova Fox intake, no Will ruling on flux capacitor recipe, Book 7/8 derivations D-B7/D-B8, Penny persistence proposals 1 or 3, §3.7 reserve-figures monster pass, or Small One route-(c) literal-flinch (all zero hits).
- Anything choosable/new since EE 1833? **No.** All four scrolls byte-identical, exo unmoved, no rulings, no intake. The pipeline remains idle awaiting Will's ruling on the known candidates or a new player idea / named engine item.
- Transport failures? **None.** Gateway 4× HTTP 200 with empty curlerr files; hub scp/chmod/run/rm all exit 0, hub.stderr empty.

## Evidence files in this directory

- `now_unix.txt` — 1796097110, used for the EE calculation
- `ideas.raw`, `board.raw`, `purchase.raw`, `ledger.raw` — raw gateway bodies; `ideas.curlerr`, `board.curlerr`, `purchase.curlerr`, `ledger.curlerr` — all 0 B
- `hub-check.sh` — copy of the EE 1833 hub-check script; `hub.raw` — raw hub output; `hub.stderr` — empty
- `dated-note-tail.txt` — ~/memory/2026-11-30.md lines 4938–4943 (6 lines)
- `RESULT.md` — this file
