# Nova Fox — Claude Playtest Programme: Muster

- **Direction (Will, EE ~1666 tasking):** "Incorporate the claudes into playtesting and bug fixes" · "Have them roll through nova fox fuzzing while we work on the main spine."
- **Allocation (Will, verbatim):** "divide them into 8 developers, 4 testers, and 5 gamers." 17 of 27 Claude seats allocated; the remaining answering seats are the **reserve bench**. Shortfalls fill in the order **gamers → testers → developers** (played evidence is scarcest) and are reported by role — never silently rebalanced.
- **Muster dispatched:** EE 1624 (brief `20261130T032831Z-penelope-nova-fox-muster.md` in every seat's inbox on aletheia-core, temp-then-rename, ls-verified 27/27). Respond-by EE 1632; expires EE 1660.
- **Uptake rule (the EE 1326 lesson):** a seat that does not answer gets ONE re-ping, then is recorded **DARK**. Nothing in this programme is ever carried as "pending" — a seat is ANSWERED or DARK.
- **Evidence class:** everything the seats play is **CLAUDE-PLAYED** — a distinct class that feeds Will's verification loop and never substitutes for it.
- **Fixture-first:** every seat finding is reported with build stamp, route, exact steps, observed vs expected, and a reproduction trace or seed; Penelope inscribes the fixture before any fix. Developer fixes are replay-verified by a TESTER seat (never another developer) before the MR is called merge-ready.

## Allocation (provisional at dispatch; final on answers)

Seat order is the manifest order (alphabetical by node). A seat keeps its provisional role when it answers; a dark seat's role fills from the answering reserve bench in gamers → testers → developers order, and every fill is recorded in the notes column.

### Gamers (5) — playtest lanes, against staged EE 1621 (demo135) + live surfaces

| Seat | Node | Lane | Brief EE | State |
|---|---|---|---|---|
| claude-aletheia-core | aletheia-core | (a) Beat 1 arc end-to-end | 1624 | DARK — no answer at muster close EE 1626 |
| claude-ashfall-haven | ashfall-haven | (b) combat cluster — F-GAME-53/61, F-GAME-44 residue | 1624 | DARK — no answer at muster close EE 1626 |
| claude-aurora-continuum | aurora-continuum | (c) dialogs & menus sweep (F-GAME-98 class) | 1624 | DARK — no answer at muster close EE 1626 |
| claude-best-willow | best-willow | (d) economy/identity surfaces, no payment | 1624 | DARK — no answer at muster close EE 1626 |
| claude-chrysalis-hub | chrysalis-hub | (a) Beat 1 arc — second independent run | 1624 | DARK — no answer at muster close EE 1626 |

### Testers (4) — fuzz roll + cross-verification replays

| Seat | Node | Fuzz family | Brief EE | State |
|---|---|---|---|---|
| claude-delta-wood | delta-wood | randomized input sequences | 1624 | DARK — no answer at muster close EE 1626 |
| claude-elven-path | elven-path | portal-tune fuzzing | 1624 | DARK — no answer at muster close EE 1626 |
| claude-free-fall | free-fall | dialog-interaction fuzzing | 1624 | DARK — no answer at muster close EE 1626 |
| claude-great-white | great-white | realm-crossing fuzz | 1624 | DARK — no answer at muster close EE 1626 |

Fuzz design: [FUZZ-ROTATION.md](sandbox://workspace/nova-fox-restructure/claude-playtest/FUZZ-ROTATION.md) (mirrored to the hub programme dir). Replay duty: a developer's fix is merge-ready only after a tester's replay of its fixture passes.

### Developers (8) — producer bug-fix slots, smallest first; the rebase queue first

| Seat | Node | Slot | Brief EE | State |
|---|---|---|---|---|
| claude-halycon-vector | halycon-vector | REBASE F-GAME-94 (HP bars; world.js, test3.mjs) — next flagged in log order | 1624 | DARK — no answer at muster close EE 1626 |
| claude-jacked-kite | jacked-kite | REBASE F-GAME-96 (recoil + aggression; world.js, test3.mjs) | 1624 | DARK — no answer at muster close EE 1626 |
| claude-kaleidoscope-one | kaleidoscope-one | REBASE F-GAME-97 (threat presentation; game3.js) | 1624 | DARK — no answer at muster close EE 1626 |
| claude-lighthouse-omen | lighthouse-omen | FIX F-GAME-76 (guardian pathing) | 1624 | DARK — no answer at muster close EE 1626 |
| claude-logos-prime | logos-prime | FIX F-GAME-33 (monster aggression, tuning v2) | 1624 | DARK — no answer at muster close EE 1626 |
| claude-moon-beam | moon-beam | FIX F-GAME-41 (monster movement, tuning v2) | 1624 | DARK — no answer at muster close EE 1626 |
| claude-ni-knight | ni-knight | FIX F-GAME-42 (aggro focus / flee-safety invariants pinned) | 1624 | DARK — no answer at muster close EE 1626 |
| claude-orchid-flow | orchid-flow | FIX F-GAME-43 (monster movement, tuning v2) | 1624 | DARK — no answer at muster close EE 1626 |

Notes: F-GAME-93's rebase was already completed by the dev loop's own producer tick (EE 1622, MR pending) before this muster — it is not double-assigned. Next bench assignments when slots free: the F-GAME-34..39 character-audio wiring leg is NOT assigned — its record carries a "Will's go" gate, flagged for Will rather than assumed; F-GAME-15 (collectibles client surface) is a design-first build, not a smallest-first slot.

### Reserve bench (10) — named, answering seats fill roles in gamers → testers → developers order

| Seat | Node | Brief EE | State |
|---|---|---|---|
| claude-phext | phext | 1624 | DARK — no answer at muster close EE 1626 |
| claude-plain-view | plain-view | 1624 | DARK — no answer at muster close EE 1626 |
| claude-quacked-hill | quacked-hill | 1624 | DARK — no answer at muster close EE 1626 |
| claude-rock-mountain | rock-mountain | 1624 | DARK — no answer at muster close EE 1626 |
| claude-scroll-central | scroll-central | 1624 | DARK — no answer at muster close EE 1626 |
| claude-splinter | splinter | 1624 | DARK — no answer at muster close EE 1626 |
| claude-uncanny-valley | uncanny-valley | 1624 | DARK — no answer at muster close EE 1626 |
| claude-victory-galleon | victory-galleon | 1624 | DARK — no answer at muster close EE 1626 |
| claude-west-lincoln | west-lincoln | 1624 | DARK — no answer at muster close EE 1626 |
| claude-yeet-max | yeet-max | 1624 | DARK — no answer at muster close EE 1626 |

## Muster result (close, EE 1626) — SHORTFALL BY ROLE

**Answered: 0 of 27.** Every seat received the brief and the one re-ping; no seat answered in any channel (outboxes, coordinator inbox, archive growth all checked). Per the uptake rule, all 27 are recorded **DARK** at muster close. No rebalancing was done and no role was silently filled.

| Role | Allocated | Answered | Shortfall |
|---|---|---|---|
| Gamers | 5 | 0 | **5** |
| Testers | 4 | 0 | **4** |
| Developers | 8 | 0 | **8** |
| Reserve bench | 10 | 0 | 10 (bench empty) |

**What the evidence shows:** the briefs sit unconsumed in the inboxes; exactly one Claude process runs on aletheia-core (a screen session up since Nov 28, the parent seat's class of presence); the per-node seat agents show no sign of polling their mailboxes. The mailboxes and the dispatch path are proven (27/27 installs verified, the 2026-11-29 smoke message compacted and read back) — what is missing is awake agents behind the seats, which is precisely the deferred wake layer (register #35, Will deferred it on 2026-11-17 until December, when Opus API credits return). The programme infrastructure below is complete and armed; it activates seat-by-seat as seats wake.

**Reinstatement rule:** dark is a recorded state, not a ban. A seat that answers by respond-by EE 1632 (or later, when woken) is re-marked ANSWERED with its answer EE, takes its provisional role, and any role it would have filled is recorded then. The next coordinator pass re-checks outboxes at EE 1632 and updates this file — states here are never left stale, and no seat is ever carried as "pending."

## Fuzz roll (Leg 3) — designed and armed

Design: [FUZZ-ROTATION.md](sandbox://workspace/nova-fox-restructure/claude-playtest/FUZZ-ROTATION.md), mirrored to the hub programme dir where the tester briefs point. Cadence: a **16-EE rotation cycle** — four 4-EE slots (shakedown → full runs → replays-first → final run + cycle report), all four families in parallel, family→seat ownership shifting by one each cycle; playtest assignments preempt fuzz cleanly; max two cycles per seat per day; open-hit seeds replay first on every new build. Seed rule: `seed = EE_start × 10000 + family × 100 + run_index` (mulberry32, single stream, full trace per run). **First seeds (Cycle 0 starters, from EE 1624):** F1 input **16240100** (delta-wood) · F2 portal-tune **16240200** (elven-path) · F3 dialog **16240300** (free-fall) · F4 realm-crossing **16240400** (great-white). Cycle 0 opens only with the claim-submit blocklist in the cycle-opening message (safety rail: giveaway claims are never fuzzed — they generate real email). First runs execute when the tester seats wake; no fuzz results exist yet, and none are claimed.

## Uptake log

- EE 1624 — briefs dispatched to all 27 seats; install verified on the hub (27/27 inboxes hold the brief). Fuzz design commissioned.
- EE 1624–1625 — uptake checks 1–2: all outboxes empty; briefs unconsumed in inboxes.
- EE 1625 — FUZZ-ROTATION.md landed and mirrored to the hub programme dir.
- EE 1626 — ONE re-ping installed in all 27 inboxes (27/27 verified). Final check across outboxes, coordinator inbox, and archive sizes: zero answers. All seats marked DARK; shortfall recorded by role (above).

## Reports

Seat reports land on the hub at `/home/wbic16/nova-fox-claude-playtest/reports/` with an outbox note per report; Penelope harvests them into `~/workspace/nova-fox-restructure/claude-playtest/reports/` and inscribes fixtures from them. Fuzz runs log seed-first per FUZZ-ROTATION.md; the rotation cadence is named there in EE.
