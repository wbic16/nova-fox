# PR Trackdown — the PRs the lost-work sweep surfaced

- **Compiled:** EE 1530 (clock formula; the dispatch brief estimated EE ~1533 — the formula governs).
- **Source of the list:** the lost-work sweep's durable record — `ledger.phext` Volume 3 WAITING scrolls (71 lost-work scrolls) plus the latest run's report, `~/workspace/lost-work-sweep-2026-11-29/report.md` (run of 2026-11-29 07:44 CST, EE 1507). 19 PRs are named across that record; every one was re-verified against live GitHub state via the custom.github connector on 2026-11-29.
- **Scope note:** this is an accounting only. Nothing was merged, closed, or pushed.
- **Headline:** all 19 sweep-surfaced PRs are still **open**. None has merged or closed since the sweep flagged it. 10 are genuine unmerged work whose only copy is the branch itself (below, flagged first). The other 9 are this morning's nova-fox resurrection PRs, whose content already landed by another route.

---

## ⚠ TRUE LOST WORK — the branch/PR is the only copy (10 PRs)

Each of these carries commits that are **not in exo** (live compare: diverged, 1–3 commits ahead of exo) and no other landing route exists in the record. If the branch goes, the work goes with it. Oldest first:

| PR | Open | Age | Carries (one line) | Recommendation |
|---|---|---|---|---|
| [wbic16/exocortical#3](https://github.com/wbic16/exocortical/pull/3) | 2026-10-25 | 35 d | Per-chain Squid proxy caches with fail-open clients + per-chain Ollama installer caching (2 commits, 13 files, +1644/−364) | **Land** — oldest open PR in the set; ranch proxy infrastructure, nothing supersedes it in the record |
| [wbic16/vtpu#2](https://github.com/wbic16/vtpu/pull/2) | 2026-10-31 | 29 d | RG-1A D-pipe differential oracle test + comparison-semantics fixes (1 commit, 3 files, +437/−4) | **Land** — reality-gate test work, unique to this branch |
| [wbic16/vtpu#9](https://github.com/wbic16/vtpu/pull/9) | 2026-10-31 | 29 d | RG-2A experimental append-only TTSM snapshot log (1 commit, 4 files, +773/−19) | **Land** — same reality-gate batch as #2 |
| [wbic16/libphext-rs#15](https://github.com/wbic16/libphext-rs/pull/15) | 2026-11-16 | 13 d | TOAPDD — 20 Knuth-concept phext-native integration test suites, 96 tests (3 commits, 21 files, +5358/−0, tests + docs only) | **Land** — additive only (zero deletions); lowest-risk merge in the set |
| [wbic16/register#9](https://github.com/wbic16/register/pull/9) | 2026-11-16 | 13 d | Per-user scoping for the register service (1 commit, 11 files, +739/−110) | **Land first in its stack** — #11 is stacked on it |
| [wbic16/register#11](https://github.com/wbic16/register/pull/11) | 2026-11-17 | 12 d | qexo service token answers to the scope owner's check — composition fix stacked on #9 (2 commits, 7 files, +597/−19) | **Land after #9** — base is `emise/per-user-scoping`, not exo |
| [wbic16/quarterexo#38](https://github.com/wbic16/quarterexo/pull/38) | 2026-11-19 | 10 d | qexo v1.8.1 "relief line" — plan states its distance back to GREEN (1 commit, 7 files, +244/−3) | **Land first in its stack** — #39 and #40 stack on it |
| [wbic16/quarterexo#39](https://github.com/wbic16/quarterexo/pull/39) | 2026-11-19 | 10 d | qexo v1.8.2 "input check" — plan names a split disk picture (1 commit, 7 files, +368/−3) | **Land after #38** — base is `emise/relief-line-v1.8.1` |
| [wbic16/quarterexo#40](https://github.com/wbic16/quarterexo/pull/40) | 2026-11-20 | 9 d | qexo v1.8.3 "host line" — plan judges its CPU/RAM snapshot (1 commit, 7 files, +316/−12) | **Land after #39** — base is `emise/input-check-v1.8.2` |
| [wbic16/phext-lattice#94](https://github.com/wbic16/phext-lattice/pull/94) | 2026-11-20 | 9 d | Scroll-by-scroll diff and merge — sync module + `/api/diff` + `/api/merge` (1 commit, 4 files, +699/−2) | **Land** — a real phext-lattice feature (the lattice's sync primitive), unmerged anywhere else |

All ten were opened by wbic16 (the API records the token owner as PR author); the content authors per the sweep record are: exocortical#3 — Cursor Agent; vtpu#2/#9 — Will Bickford; libphext-rs#15 — Emise; register#9 — Emise; register#11 — Theia; quarterexo#38/#39/#40 — Emise; phext-lattice#94 — Theia. Every one targets `exo` except the three stacked PRs noted (register#11 → #9's branch; quarterexo#39 → #38's branch; quarterexo#40 → #39's branch). exo has moved 1–26 commits past each branch's base, so each will need a rebase at landing time — none is conflict-checked here; this accounting did not attempt merges.

---

## Nova-fox resurrection PRs (9) — content already landed by another route

Opened by the sweep itself in this morning's EE 1507 run under Will's nova-fox rule (2026-11-28), after the branches were flagged PR-less. Each head SHA below matches the tip DEV-LOOP-LOG recorded when the consumer composed these legs. Their content was cherry-picked into the consumer composition `gfix-compose` (final `cd88395`, EE ~1291) and shipped in the demo71 lineage (EE 1306) and everything after — which is why live compare shows each branch diverged from exo (ahead 1–2 original commits, behind 77): the commits were rewritten by cherry-pick, so the branch tips are not ancestors even though the work is in. All nine PRs are open, created 2026-11-29, authored by wbic16.

| PR | Branch → exo | Carries (per DEV-LOOP-LOG leg record) | Recommendation |
|---|---|---|---|
| [wbic16/nova-fox#2](https://github.com/wbic16/nova-fox/pull/2) | `g7-keyboard` (tip `b10257e`) | F-GROK-7 AWEF strike via shared strikeTarget() + F-GROK-11 sfx.unlock on splash-dismiss (1 commit, 4 files, +209/−72; unit 1055/0 at the leg) | **Close as superseded** — landed via gfix-compose |
| [wbic16/nova-fox#3](https://github.com/wbic16/nova-fox/pull/3) | `g8-card` (tip `a7780e5`) | F-GROK-8 sign-in card as a splash-state surface + F-GROK-12 portrait visibility (1 commit, 5 files, +82/−7; unit 1052/0) | **Close as superseded** — landed via gfix-compose |
| [wbic16/nova-fox#4](https://github.com/wbic16/nova-fox/pull/4) | `g10-probes` (tip `5fddf91`) | F-GROK-10 harness probes rewritten to Grok's section-6 carve asserts (1 commit, 1 file, +50/−19; unit 1047/0) | **Close as superseded** — landed via gfix-compose |
| [wbic16/nova-fox#5](https://github.com/wbic16/nova-fox/pull/5) | `g10b-slope-print` (tip `331848d`) | F-GROK-10 companion — nfLegSlope print no longer recites the anchoring story (1 commit, 1 file, +1/−1) | **Close as superseded** — landed via gfix-compose |
| [wbic16/nova-fox#6](https://github.com/wbic16/nova-fox/pull/6) | `g9-fight` (tip `a500aae`) | F-GROK-9 fight feel — glimmer morph timing, strike tell, #lowhp wash fix, status text bound to creature life (1 commit, 10 files, +335/−94; unit 1053/0) | **Close as superseded** — landed via gfix-compose |
| [wbic16/nova-fox#7](https://github.com/wbic16/nova-fox/pull/7) | `g14-bore` (tip `05cb028`) | F-GROK-14 mid-bore lighting — transit PointLight so bore walls read against fog (1 commit, 4 files, +88/−0; unit 1049/0) | **Close as superseded** — landed via gfix-compose |
| [wbic16/nova-fox#8](https://github.com/wbic16/nova-fox/pull/8) | `g13-sky` (tip `4e0633d`) | F-GROK-13 — status-board word wrap + the subspace sky rework (galaxies at authored subspace positions, per-realm projection) (2 commits, 5 files, +794/−155; rework folded last into cd88395) | **Close as superseded** — landed via gfix-compose, rework included |
| [wbic16/nova-fox#9](https://github.com/wbic16/nova-fox/pull/9) | `g12-harness` (tip `d8a81dd`) | F-GROK-12 harness alignment — e2e check asserts portrait on screen by default (1 commit, 1 file, +2/−2; content also arrived via `7a272fd` per the EE 1288 ruling) | **Close as superseded** — landed via gfix-compose |
| [wbic16/nova-fox#10](https://github.com/wbic16/nova-fox/pull/10) | `g15-console-div` (tip `af472545`) | F-GAME-10 fix — close the unclosed `#nfconsole` div in page3.html so the Esc menu renders (1 commit, 6 files, +11/−8; landed EE 1292) | **Close as superseded** — landed; the fixture it fixed is part of the shipped lineage |

Closing these PRs loses nothing: the branches themselves stay on GitHub regardless (the nova-fox exception means the sweep never deletes a nova-fox branch), and the content is in exo's history. The PRs' purpose — making the branches visible after resurrection — is served.

---

## Context row (not sweep-surfaced)

| PR | State | Note |
|---|---|---|
| [wbic16/nova-fox#1](https://github.com/wbic16/nova-fox/pull/1) | **Merged** (created 2026-11-27) | "gameplay pass — the dial was invisible (Grok/xAI)", `cursor/gravity-dial-morse-bff5` → exo, 4 commits. Live compare: head fully contained in exo (ahead 0, behind 79). Never flagged by the sweep because it merged; listed here only so the nova-fox PR sequence #1–#10 is complete in one place. |

## Nova Fox producer branches named in the brief — no PRs exist for them

- `player-identity-build` (tip `500900f`) — pushed as a producer branch, **no PR was ever opened**; its delta landed through the consumer route and shipped at EE 1458. Not sweep-surfaced as a PR (the sweep flags it, if at all, as a branch, and its content is no longer unlanded).
- `ee1427-fixes` (tip `1bc8826`) — **hub-local only, never pushed**, so no PR can exist; its F-GAME-60/61/62 deltas likewise shipped at EE 1458 via the consumer.
- `ee1440-phantom-f44` (tip `22dff5d`) — pushed, **no PR opened**; the F-GAME-44 delta shipped at EE 1458 via the consumer.

None of the three is lost work: all three features are in the staged EE 1458 build's lineage. They are named here because the brief asked after them; the sweep's PR list proper is the 19 above.

## Method and limits

- PR list = every PR named in a ledger WAITING scroll + the EE 1507 run report; the two sources agree exactly (19 PRs).
- Live state (title, state, head/base, author, dates, commit/file counts, exo-containment compare) pulled per-PR from the GitHub API on 2026-11-29 at EE 1530.
- "Landed by another route" for the nova-fox nine rests on DEV-LOOP-LOG's composition record (leg tips matching PR head SHAs byte-for-byte; composition `cd88395`) — the log is the record of the consumer's cherry-picks; no patch-id comparison was run.
- The remaining 52 lost-work scrolls name branches with **no PR at all** — outside this task's scope (PRs only), unchanged from the sweep's own report.
