# Nova Fox Harvest — EE 1822

Tick: EE 1822, 2026-11-30 ~20:26 CST (America/Chicago) / 2026-12-01 02:27 UTC on this VM.
Mode: read-only harvest investigation. No game trees edited, no commits/pushes, no staging, no Jenkins trigger.

## 1. Current EE calculation

- unix_now at measurement: 1796092059
- EE = floor((1796092059 − 1795327200) / 420) + 1
- = floor(764859 / 420) + 1 = floor(1821.09…) + 1 = 1821 + 1 = **1822**
- Matches the tick label EE 1822.

## 2. Gateway harvest — https://phext.tech/api/v2/select?p=nova-phox-world&c=<coord>

All four GETs returned HTTP 200. Raw bodies saved in this directory
(`ideas.raw`, `board.raw`, `purchase.raw`, `ledger.raw`); curl error files are empty (0 B).

| Scroll | Coord | HTTP | Bytes | SHA-256 | vs EE 1821 baseline |
|---|---|---|---|---|---|
| ideas | 1.1.1/1.1.7/1.1.1 | 200 | 125946 | d7892cd781a679382814e391ee04cf76f60f233cd8ce2fb8766b2165e11b0eeb | IDENTICAL |
| board | 1.1.1/1.1.2/1.1.1 | 200 | 3524 | 304225cb303c85ef92edeb0ce9580f61f3ce78e47db29dd46cea8aaa09e792df | IDENTICAL |
| purchase | 1.1.1/1.1.3/1.1.1 | 200 | 65 | cf5562d4bcd1bcb91153386972e15ef21c65b8aa404caeae1e6714f256be0df1 | IDENTICAL |
| ledger | 1.1.1/1.1.4/1.1.1 | 200 | 438 | 62811ab4489b953f5f37d537615b5784cb9ba6250937def6c11a5f962dd7373a | IDENTICAL |

- Lines starting with `IDEA|` in ideas scroll: **0** (also 0 occurrences of the string `IDEA` anywhere in the body).
- Unshipped IDEA lines (IDEA with no later STATUS shipped): **0 — none exist to be unshipped.**
- No change in any scroll since EE 1821.

## 3. Hub check — aletheia-core (100.88.154.1, wbic16, ~/nf-repo) via fleet-ssh.sh

Transport: SUCCEEDED. A script (`hub-check.sh`, copy in this directory, copied from the EE 1821 approach) was scp'd to the hub
using the fleet-ssh direct proxy recipe and invoked by bare path via fleet-ssh.sh; the hub copy
was removed afterwards. Raw output: `hub.raw`.

- `git fetch origin` exit 0.
- `origin/exo` = 24dca1131a9d5bd3e2c20f4f1baca209def8ec7a
- `git ls-remote origin exo` = 24dca1131a9d5bd3e2c20f4f1baca209def8ec7a refs/heads/exo
- Both equal the expected head 24dca1131a9d5bd3e2c20f4f1baca209def8ec7a — **exo unmoved**.
- Note: the hub clone's local HEAD is b3de164924ffb2a2ffdb7d52ae04f4f491a8bb38 on branch
  `ee1613-recoil-aggression` (a local working branch, not exo); origin/exo is the comparison that matters and it matches.
- `REBASE-NEEDED` across top-level `*.md` in ~/nf-repo: **0 files, 0 occurrences.**

## 4. Dated note — ~/memory/2026-11-30.md after EE 1821 tick

File is 4732 lines. Entries after line 4695 (saved as `dated-note-tail.txt`, lines 4696–4732, 37 lines) scanned for:
new player idea (IDEA|), Nova Fox intake, or a Will ruling on (a) flux capacitor recipe,
(b) Book 7/8 derivations D-B7-1..5 / D-B8-1..4, (c) Penny persistence proposals 1/3,
(d) §3.7 reserve-figures pass, (e) Small One route-(c) question.

Counts: **new player ideas 0; Nova Fox intake items 0; Will rulings on any listed topic 0.**
Grep for `IDEA|`, `nova fox`, `flux capacitor`, `D-B7`, `D-B8`, `persistence`, `reserve`, `Small One`, `route-(c)`: **no hits.**

Specifics found in the tail:
- make-no-mistakes (MNM) leg 1 landed / PR verified (EE 1821) and MODELS.md State Stream entries, including Will's corrections on full-state and delta encoding (EE 1821–1822) — these are MODELS.md / state-stream work, NOT Nova Fox intake (no Nova Fox item or ruling named).
- ATW playtest watch (20:23 CST): no new inbound ATW message; nothing to report.
- Task progress tick 4196 / EE 1821 and task-concurrency watchdog entries (20:23 CST): register/mirror verification, read-only re-verifications — no Nova Fox item named.
- None of the tail entries names a Nova Fox item, recipe, derivation, proposal, reserve pass, or route-(c) decision.

## 5. Verdict

**No choosable item at EE 1822.**

- Player-idea stream: 0 IDEA lines, 0 unshipped — nothing to choose.
- REBASE-NEEDED: **none** — 0 files / 0 occurrences hub-side; no producer rebase tick fires.
- MR pending: **none** — MR queue remains EMPTY per the DEV-LOOP-LOG tail state carried from EE 1821 (no new MR recorded; hub exo unmoved); no consumer merge window fires.
- New ruling stream: none — the pending ruling groups (flux capacitor recipe, Book 7/8 derivations D-B7-1..5 / D-B8-1..4, Penny persistence proposals 1/3, §3.7 reserve-figures pass, Small One route-(c)) remain unruled; no ruling appears in today's note after the EE 1821 tick.
- Named engine item: none surfaced in the gateway scrolls (all byte-identical to EE 1821), the hub (exo unmoved at 24dca1131a9d5bd3e2c20f4f1baca209def8ec7a), or the dated note.

The loop remains in the same blocked-awaiting-ruling state recorded for EE 1812–1821. This tick is a silent record-only harvest; no ship, no merge, no build.

## Evidence files in this directory

- `ideas.raw`, `board.raw`, `purchase.raw`, `ledger.raw` — raw gateway bodies (+ empty `*.curlerr`)
- `hub.raw` — raw hub check output; `hub-check.sh` — the script that produced it
- `dated-note-tail.txt` — ~/memory/2026-11-30.md lines 4696–4732
- `RESULT.md` — this file
