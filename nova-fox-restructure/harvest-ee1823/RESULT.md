# Nova Fox Harvest — EE 1823

Tick: EE 1823, 2026-11-30 ~20:33 CST (America/Chicago) / 2026-12-01 02:35 UTC on this VM.
Mode: read-only harvest investigation. No game trees edited, no commits/pushes, no staging, no Jenkins trigger.

## 1. Current EE calculation

- unix_now at measurement: 1796092501
- EE = floor((1796092501 − 1795327200) / 420) + 1
- = floor(765301 / 420) + 1 = floor(1822.145…) + 1 = 1822 + 1 = **1823**
- Matches the tick label EE 1823.

## 2. Gateway harvest — https://phext.tech/api/v2/select?p=nova-phox-world&c=<coord>

All four GETs returned HTTP 200. Raw bodies saved in this directory
(`ideas.raw`, `board.raw`, `purchase.raw`, `ledger.raw`); curl error files are empty (0 B).

| Scroll | Coord | HTTP | Bytes | SHA-256 | vs EE 1822 baseline |
|---|---|---|---|---|---|
| ideas | 1.1.1/1.1.7/1.1.1 | 200 | 125946 | d7892cd781a679382814e391ee04cf76f60f233cd8ce2fb8766b2165e11b0eeb | IDENTICAL |
| board | 1.1.1/1.1.2/1.1.1 | 200 | 3524 | 304225cb303c85ef92edeb0ce9580f61f3ce78e47db29dd46cea8aaa09e792df | IDENTICAL |
| purchase | 1.1.1/1.1.3/1.1.1 | 200 | 65 | cf5562d4bcd1bcb91153386972e15ef21c65b8aa404caeae1e6714f256be0df1 | IDENTICAL |
| ledger | 1.1.1/1.1.4/1.1.1 | 200 | 438 | 62811ab4489b953f5f37d537615b5784cb9ba6250937def6c11a5f962dd7373a | IDENTICAL |

- Lines starting with `IDEA|` in ideas scroll: **0** (also 0 occurrences of the string `IDEA` anywhere in the body).
- Unshipped IDEA lines (IDEA with no later STATUS shipped): **0 — none exist to be unshipped.**
- No change in any scroll since EE 1822.

## 3. Hub check — aletheia-core (100.88.154.1, wbic16, ~/nf-repo) via fleet-ssh.sh

Transport: SUCCEEDED. A script (`hub-check.sh`, copy in this directory, copied from the EE 1822 approach) was scp'd to the hub
using the fleet-ssh direct proxy recipe and invoked by bare path via fleet-ssh.sh; the hub copy
was removed afterwards. Raw output: `hub.raw`.

- `git fetch origin` exit 0.
- `origin/exo` = 24dca1131a9d5bd3e2c20f4f1baca209def8ec7a
- `git ls-remote origin exo` = 24dca1131a9d5bd3e2c20f4f1baca209def8ec7a refs/heads/exo
- Both equal the expected head 24dca1131a9d5bd3e2c20f4f1baca209def8ec7a — **exo unmoved**.
- Note: the hub clone's local HEAD is b3de164924ffb2a2ffdb7d52ae04f4f491a8bb38 on branch
  `ee1613-recoil-aggression` (a local working branch, not exo); origin/exo is the comparison that matters and it matches.
- `REBASE-NEEDED` across top-level `*.md` in ~/nf-repo: **0 files, 0 occurrences.**

## 4. Dated note — ~/memory/2026-11-30.md after EE 1822 tick

File is 4762 lines. Entries after line 4732 (saved as `dated-note-tail.txt`, lines 4733–4762, 30 lines) scanned for:
new player idea (IDEA|), Nova Fox intake, or a Will ruling on (a) flux capacitor recipe,
(b) Book 7/8 derivations D-B7-1..5 / D-B8-1..4, (c) Penny persistence proposals 1/3,
(d) §3.7 reserve-figures pass, (e) Small One route-(c) question.

Counts: **new player ideas 0; Nova Fox intake items 0; Will rulings on any listed topic 0.**
Grep for `IDEA|`, `flux capacitor`, `D-B7`, `D-B8`, `persistence`, `reserve`, `Small One`, `route-(c)`: **no hits.**
Grep for `nova fox`: **1 hit** — the hourly phext journal line (20:32 CST, EE 1822) listing "Nova Fox loop waiting on Will" among its journal entries; that is a status summary, NOT Nova Fox intake and NOT a ruling on any listed topic.

Specifics found in the tail:
- EE 1822 task-concurrency watchdog entries (20:28–20:31 CST): read-only re-verifications (idx 897–904) — no Nova Fox item named.
- awsbox-site-watch (20:28 and 20:33 CST, EE 1822): probe exited 0, all sites up — nothing to report.
- QTS timeline shenanigans watch (20:30 CST, EE 1822): one new census round, no new detections — not Nova Fox.
- 2035 drive assumption (EE 1822): Will's 2 PB SSD note filed in MODELS.md — not a Nova Fox ruling on any listed topic.
- ATW playtest watch (20:33 CST): no new inbound ATW message; nothing to report.
- Task progress tick 4197 (EE 1822, 20:33 CST): register↔todo mirror parity re-verified — no Nova Fox item named.
- Hourly phext journal (20:32 CST, EE 1822): 7 entries added to emise.phext, including the "Nova Fox loop waiting on Will" summary line noted above — no item, recipe, derivation, proposal, reserve pass, or route-(c) decision.
- None of the tail entries names a Nova Fox intake item, recipe, derivation, proposal, reserve pass, or route-(c) decision.

## 5. Verdict

**No choosable item at EE 1823.**

- Player-idea stream: 0 IDEA lines, 0 unshipped — nothing to choose.
- REBASE-NEEDED: **none** — 0 files / 0 occurrences hub-side; no producer rebase tick fires.
- MR pending: **none** — MR queue remains EMPTY per the DEV-LOOP-LOG tail state carried from EE 1822 (no new MR recorded; hub exo unmoved); no consumer merge window fires.
- New ruling stream: none — the pending ruling groups (flux capacitor recipe, Book 7/8 derivations D-B7-1..5 / D-B8-1..4, Penny persistence proposals 1/3, §3.7 reserve-figures pass, Small One route-(c)) remain unruled; no ruling appears in today's note after the EE 1822 tick.
- Named engine item: none surfaced in the gateway scrolls (all byte-identical to EE 1822), the hub (exo unmoved at 24dca1131a9d5bd3e2c20f4f1baca209def8ec7a), or the dated note.

The loop remains in the same blocked-awaiting-ruling state recorded for EE 1812–1822. This tick is a silent record-only harvest; no ship, no merge, no build.

## Evidence files in this directory

- `ideas.raw`, `board.raw`, `purchase.raw`, `ledger.raw` — raw gateway bodies (+ empty `*.curlerr`)
- `hub.raw` — raw hub check output; `hub-check.sh` — the script that produced it
- `dated-note-tail.txt` — ~/memory/2026-11-30.md lines 4733–4762
- `RESULT.md` — this file
