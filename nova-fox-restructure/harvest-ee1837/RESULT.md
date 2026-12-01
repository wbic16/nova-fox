# Nova Fox Harvest — EE 1837

Tick: scheduled Mon 2026-11-30 22:11:31 CST (America/Chicago); measured on this VM at now_unix 1796098371.
Mode: read-only harvest investigation. No DEV-LOOP-LOG.md edited, no game tree edited, no phext scroll edited, no commits/pushes, no staging, no Jenkins trigger.

## 1. Current EE calculation

- now_unix: 1796098371 (saved in `now_unix.txt`)
- EE = floor((1796098371 − 1795327200) / 420) + 1 = floor(771171 / 420) + 1 = 1836 + 1 = **1837**
- **Measured EE is 1837** (within the expected 1836/1837 range; this tick is EE 1837).

## 2. Gateway harvest — https://phext.tech/api/v2/select?p=nova-phox-world&c=<coord>

One GET per scroll, curl, sequential. All HTTP 200, all `*.curlerr` empty (0 B). No transport failures.

| Scroll | Coord | HTTP | Bytes | SHA-256 | vs EE 1836 baseline |
|---|---|---|---|---|---|
| ideas | 1.1.1/1.1.7/1.1.1 | 200 | 125946 | d7892cd781a679382814e391ee04cf76f60f233cd8ce2fb8766b2165e11b0eeb | IDENTICAL |
| board | 1.1.1/1.1.2/1.1.1 | 200 | 3524 | 304225cb303c85ef92edeb0ce9580f61f3ce78e47db29dd46cea8aaa09e792df | IDENTICAL |
| purchase | 1.1.1/1.1.3/1.1.1 | 200 | 65 | cf5562d4bcd1bcb91153386972e15ef21c65b8aa404caeae1e6714f256be0df1 | IDENTICAL |
| ledger | 1.1.1/1.1.4/1.1.1 | 200 | 438 | 62811ab4489b953f5f37d537615b5784cb9ba6250937def6c11a5f962dd7373a | IDENTICAL |

Baselines supplied (EE 1836): ideas 125946 B d7892cd781a679382814e391ee04cf76f60f233cd8ce2fb8766b2165e11b0eeb; board 3524 B 304225cb303c85ef92edeb0ce9580f61f3ce78e47db29dd46cea8aaa09e792df; purchase 65 B cf5562d4bcd1bcb91153386972e15ef21c65b8aa404caeae1e6714f256be0df1; ledger 438 B 62811ab4489b953f5f37d537615b5784cb9ba6250937def6c11a5f962dd7373a. All four match exactly — no scroll changed.

- Lines starting `^IDEA|` in ideas.raw (`grep -c '^IDEA|'`): **0**
- Total `IDEA` occurrences in ideas.raw (`grep -o IDEA | wc -l`): **0**
- **Player-idea verdict: NO unshipped player ideas — the ideas scroll contains zero `IDEA` markers at all, byte-identical to EE 1836.**

## 3. Hub check — aletheia-core (100.88.154.1, wbic16, ~/nf-repo) via fleet-ssh.sh

Transport: **SUCCEEDED, no failure, no host-key repair needed.** `hub-check.sh` in this directory is a byte-identical copy of `~/workspace/nova-fox-restructure/harvest-ee1836/hub-check.sh` (verified by `diff`). It was scp'd to the hub as `hub-check-ee1837.sh` via the direct proxy recipe (scp exit 0, `scp.err` empty 0 B), chmod via fleet-ssh.sh exit 0, run via fleet-ssh.sh exit 0, hub-side cleanup `rm` exit 0. Raw output in `hub.raw`; `hub.stderr` empty (0 B).

- `git fetch origin` exit 0 (fetch_exit=0 in hub.raw)
- `origin/exo` = 8a2f2a369df7749fcc082c9969ebc04e23458c18
- `git ls-remote origin exo` = 8a2f2a369df7749fcc082c9969ebc04e23458c18 refs/heads/exo
- Both **match the supplied baseline** 8a2f2a369df7749fcc082c9969ebc04e23458c18 — **exo has NOT moved.**
- Hub clone local HEAD = b3de164924ffb2a2ffdb7d52ae04f4f491a8bb38, branch `ee1613-recoil-aggression` (unchanged from EE 1836).
- `REBASE-NEEDED` in top-level `*.md` in ~/nf-repo: **0 files, 0 occurrences.**
- **REBASE-NEEDED verdict: 0 — none open.** Priority (1) does not fire.

## 4. Dated note — ~/memory/2026-11-30.md beyond line 4984

- EE 1836 final baseline supplied: 4984 lines.
- Final line count at capture in this run: **4993 lines**.
- Captured tail: lines 4985–4993, **9 lines**, saved as `dated-note-tail.txt`.

### Scan for new player idea / Nova Fox intake / Will ruling

**No new player idea, no Nova Fox intake, and no new Will ruling on any watched topic found.** None of the watched-topic terms appear in the tail at all. No verbatim hits to quote (zero hits).

Grep line-counts in `dated-note-tail.txt` (`grep -F -c`): `IDEA|` 0, `flux capacitor` 0, `flux` 0, `D-B7` 0, `D-B8` 0, `Book 7` 0, `Book 8` 0, `persistence` 0, `reserve` 0, `Small One` 0, `route-(c)` 0, `Penny` 0, `3.7` 0, `MERGE REQUEST` 0, `REBASE-NEEDED` 0, `flinch` 0, `Nova Fox` 0, `§3.7` 0.

Watched topics checked explicitly: flux capacitor recipe — 0; Book 7/8 derivations D-B7/D-B8 — 0; Penny persistence proposals 1 and 3 — 0 (`persistence`/`Penny` both 0); §3.7 reserve-figures monster pass — 0 (`reserve`/`3.7`/`§3.7` all 0); Small One route-(c) literal-flinch — 0 (`Small One`/`route-(c)`/`flinch` all 0).

### Tail contents, briefly

- skills-phext-freshness check (EE 1836, 22:05 CST): Part A BUILDER FAILED (skill dirs not in shelf scheme — same gated failure, not a Nova Fox ruling); Part B lessons.phext CURRENT.
- ATW play-test watch (22:08 CST): no new inbound ATW message after the 2026-11-26 cutoff.
- awsbox-site-watch (EE 1836): probe exit 0, all up, nothing to report.
- EE 1836 task-concurrency watchdog: count=0 advancing; +4 phextization wrap-cycle re-verifications idx 905–908, corrections Will-gated (general, no Nova Fox item named).

## 5. Verdict

- **Measured EE: 1837**
- **Player-idea verdict: NONE — ideas scroll byte-identical to EE 1836 (125946 B, sha256 d7892cd781a679382814e391ee04cf76f60f233cd8ce2fb8766b2165e11b0eeb), 0 `^IDEA|` lines, 0 total `IDEA` occurrences.**
- **exo-moved verdict: NO — origin/exo and ls-remote both 8a2f2a369df7749fcc082c9969ebc04e23458c18, matching the baseline. Hub local HEAD b3de164924ffb2a2ffdb7d52ae04f4f491a8bb38 on branch `ee1613-recoil-aggression`, unchanged.**
- **REBASE-NEEDED verdict: 0 files / 0 occurrences in top-level `*.md` of ~/nf-repo on the hub — none open; priority (1) does not fire.**
- **Dated-note verdict: 4993 lines total, 9 new lines beyond the EE 1836 count of 4984, saved as `dated-note-tail.txt`; zero hits on any watched topic (flux capacitor recipe, D-B7/D-B8, Penny persistence proposals 1 and 3, §3.7 reserve-figures monster pass, Small One route-(c) literal-flinch), no new player idea and no Nova Fox intake.**
- **Anything choosable arrived? NO — nothing choosable arrived at EE 1837. All four scrolls unchanged, exo unmoved, no REBASE-NEEDED, no new ruling or intake in the dated note.**

## Evidence files in this directory

- `now_unix.txt` — 1796098371, used for the EE calculation
- `ideas.raw`, `board.raw`, `purchase.raw`, `ledger.raw` — raw gateway bodies; `ideas.curlerr`, `board.curlerr`, `purchase.curlerr`, `ledger.curlerr` — all 0 B
- `hub-check.sh` — byte-identical copy of the EE 1836 hub-check script; `hub.raw` — raw hub output; `hub.stderr` — empty (0 B); `scp.err` — empty (0 B); `hub-chmod.err`
- `dated-note-tail.txt` — ~/memory/2026-11-30.md lines 4985–4993 (9 lines)
- `RESULT.md` — this file
