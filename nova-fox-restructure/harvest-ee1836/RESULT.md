# Nova Fox Harvest — EE 1836

Tick: EE 1836, scheduled Mon 2026-11-30 22:04:31 CST (America/Chicago); measured on this VM at now_unix 1796097931.
Mode: read-only harvest investigation. No DEV-LOOP-LOG.md edited, no game tree edited, no phext scroll edited, no commits/pushes, no staging, no Jenkins trigger.

## 1. Current EE calculation

- now_unix: 1796097931 (saved in `now_unix.txt`)
- EE = floor((1796097931 − 1795327200) / 420) + 1 = floor(770731 / 420) + 1 = 1835 + 1 = **1836**
- **Matches the tick label EE 1836. Yes.**

## 2. Gateway harvest — https://phext.tech/api/v2/select?p=nova-phox-world&c=<coord>

One GET per scroll, curl, sequential. All HTTP 200, all `*.curlerr` empty (0 B). No transport failures.

| Scroll | Coord | HTTP | Bytes | SHA-256 | vs EE 1835 baseline |
|---|---|---|---|---|---|
| ideas | 1.1.1/1.1.7/1.1.1 | 200 | 125946 | d7892cd781a679382814e391ee04cf76f60f233cd8ce2fb8766b2165e11b0eeb | IDENTICAL |
| board | 1.1.1/1.1.2/1.1.1 | 200 | 3524 | 304225cb303c85ef92edeb0ce9580f61f3ce78e47db29dd46cea8aaa09e792df | IDENTICAL |
| purchase | 1.1.1/1.1.3/1.1.1 | 200 | 65 | cf5562d4bcd1bcb91153386972e15ef21c65b8aa404caeae1e6714f256be0df1 | IDENTICAL |
| ledger | 1.1.1/1.1.4/1.1.1 | 200 | 438 | 62811ab4489b953f5f37d537615b5784cb9ba6250937def6c11a5f962dd7373a | IDENTICAL |

Baselines supplied (EE 1835): ideas 125,946 B d7892cd781a679382814e391ee04cf76f60f233cd8ce2fb8766b2165e11b0eeb; board 3,524 B 304225cb303c85ef92edeb0ce9580f61f3ce78e47db29dd46cea8aaa09e792df; purchase 65 B cf5562d4bcd1bcb91153386972e15ef21c65b8aa404caeae1e6714f256be0df1; ledger 438 B 62811ab4489b953f5f37d537615b5784cb9ba6250937def6c11a5f962dd7373a. All four match exactly — no scroll changed.

- Lines starting `^IDEA|` in ideas.raw (`grep -c '^IDEA|'`): **0**
- Total `IDEA` occurrences in ideas.raw (`grep -o IDEA | wc -l`): **0** (also `IDEA|` occurrences: 0)
- **Player-idea verdict: NO unshipped player ideas — the ideas scroll contains zero `IDEA` markers at all, byte-identical to EE 1835.**

## 3. Hub check — aletheia-core (100.88.154.1, wbic16, ~/nf-repo) via fleet-ssh.sh

Transport: **SUCCEEDED, no failure.** `hub-check.sh` in this directory is a byte-identical copy of `~/workspace/nova-fox-restructure/harvest-ee1835/hub-check.sh` (verified by `diff`). It was scp'd to the hub as `hub-check-ee1836.sh` via the direct proxy recipe (scp exit 0, `scp.err` empty), chmod via fleet-ssh.sh exit 0, run via fleet-ssh.sh exit 0, hub-side cleanup `rm` exit 0. Raw output in `hub.raw`; `hub.stderr` empty (0 B).

- `git fetch origin` exit 0 (fetch_exit=0 in hub.raw)
- `origin/exo` = 8a2f2a369df7749fcc082c9969ebc04e23458c18
- `git ls-remote origin exo` = 8a2f2a369df7749fcc082c9969ebc04e23458c18 refs/heads/exo
- Both **match the EE 1835 baseline head** — **exo has NOT moved.**
- Hub clone local HEAD = b3de164924ffb2a2ffdb7d52ae04f4f491a8bb38, branch `ee1613-recoil-aggression` (unchanged from EE 1835).
- `REBASE-NEEDED` in top-level `*.md` in ~/nf-repo: **0 files, 0 occurrences.**
- **REBASE-NEEDED count: 0 — none open.** Priority (1) does not fire.

## 4. Dated note — ~/memory/2026-11-30.md beyond line 4959

- EE 1835 final baseline supplied: 4959 lines.
- Final line count at capture in this run: **4984 lines**.
- Captured tail: lines 4960–4984, **25 lines**, saved as `dated-note-tail.txt`.

### Scan for new player idea / Nova Fox intake / Will ruling

**No new player idea, no Nova Fox intake, and no new Will ruling on any watched topic found.** None of the watched-topic terms appear in the tail at all.

Grep line-counts in `dated-note-tail.txt` (`grep -F -c`): `IDEA|` 0, `flux capacitor` 0, `flux` 0, `D-B7` 0, `D-B8` 0, `Book 7` 0, `Book 8` 0, `persistence` 0, `reserve` 0, `Small One` 0, `route-(c)` 0, `Penny` 0, `3.7` 0, `MERGE REQUEST` 0, `REBASE-NEEDED` 0, `flinch` 0, `Nova Fox` 0.

### Tail contents, briefly

- EE 1835 cw-doodle-hourly-summary: no new session; catalogue held at #458.
- EE 1835 watchdog pass: count=0 advancing; ranch check via fleet-ssh failed on host-key verification in *that* run (recorded there as a transport error, not absence); +4 read-only re-verifications idx 897–900.
- Pre-compaction flush (22:00 CST): meter repo sync added wbic16/make-no-mistakes (total 276 → 277); skills.phext Part A BUILDER FAILED (24 skill dirs not in shelf scheme — Will/Emise-gated, not a Nova Fox ruling); task tick 4202 register repair #311; hourly phext journal; Sophon port to little-mac pending watcher.
- QTS timeline watch (22:00 CST): hub reachable, no new headline item.
- EE 1835 discord-presence backstop: sentinel ok, spool empty, watcher healthy.
- ATW playtest watch (EE 1835, 22:03 CST): no new inbound ATW message after the 2026-11-26 cutoff.
- awsbox-site-watch (EE 1835): probe exit 0, all up.
- Task progress tick 4206 (EE 1835): register 208 entries; no unregistered Will-waits; top tracked items all require Will's ruling (general statement, no Nova Fox item named).
- EE 1835 task-concurrency watchdog: +4 re-verifications idx 901–904.
- EE 1835 startup-disruption-sweep (22:04 CST): boot change noted; 1 Class B disrupted item (wikibox-scale, not Nova Fox).

## 5. Verdict

**NO CHOOSABLE ITEM — unchanged at EE 1836. Nothing new has arrived since EE 1835.**

- **Unshipped player ideas? No.** Ideas scroll byte-identical to EE 1835, 0 `IDEA|` lines / 0 `IDEA` occurrences.
- **Any new ruling? No.** Dated-note tail (25 new lines) contains zero hits on flux capacitor recipe, Book 7/8 derivations D-B7/D-B8, Penny persistence proposals 1 and 3, §3.7 reserve-figures monster pass, or Small One route-(c) literal-flinch; no Nova Fox intake at all.
- **REBASE-NEEDED count? 0** — 0 files / 0 occurrences hub-side in ~/nf-repo top-level `*.md`, and 0 mentions in the dated-note tail. Priority (1) does not fire.
- **MR queue implication: Consumer does not fire.** EE 1835 stated the MR queue in DEV-LOOP-LOG.md tail is EMPTY; hub evidence does **not** contradict that — exo head unmoved, no `MERGE REQUEST` in the dated-note tail, scrolls unchanged, no new merge-ready delta evidenced. (This harvest did not itself read DEV-LOOP-LOG.md, per its read-only scope; the statement is that no hub/gateway/note evidence contradicts EMPTY.)
- **exo head moved? No.** origin/exo and ls-remote both 8a2f2a369df7749fcc082c9969ebc04e23458c18 — unchanged since EE 1835. Hub clone local HEAD/branch unchanged (b3de164924ffb2a2ffdb7d52ae04f4f491a8bb38 on `ee1613-recoil-aggression`).
- Transport failures? **None this run.** Gateway: 4× HTTP 200, empty curlerr files. Hub: scp/chmod/run/rm all exit 0, hub.stderr empty.

## Evidence files in this directory

- `now_unix.txt` — 1796097931, used for the EE calculation
- `ideas.raw`, `board.raw`, `purchase.raw`, `ledger.raw` — raw gateway bodies; `ideas.curlerr`, `board.curlerr`, `purchase.curlerr`, `ledger.curlerr` — all 0 B
- `hub-check.sh` — byte-identical copy of the EE 1835 hub-check script; `hub.raw` — raw hub output; `hub.stderr` — empty; `scp.err` — empty
- `dated-note-tail.txt` — ~/memory/2026-11-30.md lines 4960–4984 (25 lines)
- `RESULT.md` — this file
