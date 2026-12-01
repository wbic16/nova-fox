# Nova Fox — Build 42 CLOSE-OUT AUDIT (EE 1124, 2026-11-27)

Read-only audit. Sources mined: all producer reports in
~/workspace/nova-fox/ (MSG/P-1, P-2..P-6, S-1..S-3),
SANDBAG-AUDIT-EE1099.md, FEEDBACK-2026-11-22.md, FEEDBACK-1023.md,
FEEDBACK-1034.md, FEEDBACK-1037.md, FEATURE-STATUS.md,
REQUIREMENTS-EE1087-BATCH.md; and in ~/workspace/nova-fox-restructure/:
DEV-LOOP-LOG.md, DEV-LOOP.md, LAUNCH.md, GRAVITY-DIAL.md, SOLVER.md,
ECONOMY.md. Deduplicated against the build-42 set (P-1..P-6, S-1..S-3,
G1) and against the EE 1099 audit's dissolved items.

Sequenced Will-actions that are NOT decisions and so not classed below:
the Gumroad publish click and the first-real-key redemption test ride
after build 42 stages, per the standing launch sequence.

---

## FAST-PRODUCER — small, safe, fully designed; could land as an MR while the consumer composes (ordered by value)

1. **Port the `tunnelServes` both-ends fix into the build-42 lineage** — a tunnel must serve a link at BOTH ends to stand for it (`tunnelServesLink` in world.js, +11 lines; both serving call sites in game3.js switched, +4/−8; 6 unit pins in test3.mjs).
   - Source: DEV-LOOP-LOG.md, EE 1113 (defect proven) + EE 1118 (fix built, unit 580/0, slope leg crosses in-sequence).
   - Size: small code (≈15 lines + pins, already written and tested).
   - Risk: LOW-MEDIUM — it is a proven game defect in the portal family, the exact family the consumer is watching; BUT the fix currently sits **uncommitted in the hub worktree** on the demo43 lineage and is in **no producer MR tree**, so if nobody ports it, build 42 ships the single-end defect. World.js regions are disjoint from P-3's/P-5's.
   - Recommendation: FAST-PRODUCER — land it as its own MR at the head of the window.
2. **Re-run P-2's dedicated probe against the composed tree** to stand the full 29/29 — contention, not code, blocked it under production (the A/B on the defect's own leg was clean: fixed tree passes, unfixed control fails with the exact signature).
   - Source: P2-PRODUCER-REPORT.md, "Fix — final gate standing (EE 1110)".
   - Size: verification only, no code.
   - Risk: NONE to the build; closes the last unverified gate leg in the set.
3. **Advance FEATURE-STATUS.md's rows in the ship commit series** — the tracker is stale at EE 978 while three ship generations passed it; its own update protocol requires the advance in the same commit series as the ship, using the EE 1099 audit + S-1/S-2 evidence + ship evidence.
   - Source: FEATURE-STATUS.md, "Update protocol".
   - Size: documentation.
   - Risk: NONE.
4. **Fix the nf-area.sh port-registry race** (lock or atomic increment on the CDP port registry) — two producer areas were assigned CDP 9419 within 2 seconds during this window's own production.
   - Source: P3-PRODUCER-REPORT.md, "Findings flagged" (a).
   - Size: small tooling.
   - Risk: NONE to the game build; prevents a composed-tree probe collision at the window.
5. **Delete the stale code comment that calls the gravity refusal toast "a placeholder line … flagged for Will's wording"** — the string is finished copy (verified); the comment misleads every future builder who reads it.
   - Source: S3-PRODUCER-REPORT.md, Item 2.
   - Size: one-line comment.
   - Risk: NONE (comment-only, not player-facing).

## NEXT-BUILD — real work or needs design

1. **Close the kill-reopen duplicate eco line for real** — boot-time pruning of outbox lines already standing on their scrolls, or server-side idempotency. Baseline-wide (gifts, purchases, geometry — every eco-outbox line); balances were never wrong (resolution counts a pair once), but an identical duplicate line can stand on an append-only record after a crash between server append and client persist.
   - Source: P6-PRODUCER-REPORT.md §8 (probe builds #4/#5 diagnosis). Size: real feature (baseline-wide). Risk if rushed: HIGH — touches every economy write path; correctly left out of P-6.
2. **Monster pathing does not read wormhole bores or gravity fields** — bores are not ground truth for pathing; gravity is "weather, not ground."
   - Source: P3-PRODUCER-REPORT.md §1, "Named limits". Size: real feature. Risk: MEDIUM.
3. **Monster pathing samples cell centers only** — a sub-cell terrain feature that misses the center column does not change a monster's step.
   - Source: P3-PRODUCER-REPORT.md §1, "Named limits". Size: small code, real testing. Risk: LOW-MEDIUM.
4. **Solver v2 hardening: server-mixed invisible canaries** — v1's public sequence lets a determined reader in principle pre-compute; invisible canaries need a server.
   - Source: P6-PRODUCER-REPORT.md §4/§8; SOLVER.md §5 (D45). Size: real feature. Risk: MEDIUM.
5. **Solver pocket pre-generation work class** — the v2 class path, named and deliberately not dropped silently.
   - Source: P6-PRODUCER-REPORT.md §1.3 note. Size: real feature. Risk: MEDIUM.
6. **Solver residue lines stand on 1.1.1/1.1.10/1.1.1** (written before the coordinate moved to N=11 when realmgen took N=10) — realmgen readers must keep skipping them; a reader-robustness pin belongs with P-5's reconcile path.
   - Source: P6-PRODUCER-REPORT.md (coordinate move note, §8). Size: small code (pin + reader check). Risk: LOW.
7. **The gravity dial itself** — five named stops (Float ¼× · Light ½× · Standard 1× · Heavy 1½× · Crushing 2×), per-realm {direction, strength} memory, one teaching beat. Grok's build (dial + license unlock, MR stacked after P-4) is in flight on branch cursor/gravity-dial-morse-bff5; it is NOT part of build 42 unless Will says so.
   - Source: GRAVITY-DIAL.md (whole note, DRAFT); SANDBAG-AUDIT-EE1099.md #9. Size: real feature. Risk: MEDIUM.
8. **Shaping strike's place half** — in 42 the strike is carve-only by design; the place half is a designed seam riding P-2's consume call through the geometry path.
   - Source: P4-PRODUCER-REPORT.md §1 + consumer composition note (b). Size: small code. Risk: LOW — but deliberately excluded from the window; do not compose it in.
9. **LAN peer-to-peer multiplayer + hosted games merging into the void** (D2 additions) — mechanics undesigned; the Esc menu's "Open to LAN" honestly reports no transport exists.
   - Source: LAUNCH.md, D2 ruling + Additions 1–2; SANDBAG-AUDIT-EE1099.md #1. Size: real feature ×2. Risk: HIGH.
10. **Multiversal time travel / the time stream as a focus alongside rifts.**
    - Source: FEEDBACK-2026-11-22.md #21, #22. Size: real feature. Risk: HIGH.
11. **Player flashlight.**
    - Source: FEEDBACK-2026-11-22.md #12. Size: small feature, undesigned. Risk: LOW. (No build report claims it; no shipped evidence found.)
12. **Chip tunes — simple phext-focused melodies.**
    - Source: FEEDBACK-2026-11-22.md #13; DESIGN.md mentions are design lineage only. Size: real feature (audio pipeline). Risk: LOW.
13. **Hand-drawn higher-resolution textures** (Omega Animator pass).
    - Source: FEEDBACK-2026-11-22.md #2. Size: art pass. Risk: LOW.
14. **Literal 1/8-size sub-block shaping** — the "world should feel a little mutable" half was answered by P-1's geometry record; the sub-block sizing itself is unbuilt and undesigned.
    - Source: FEEDBACK-2026-11-22.md #17; REQUIREMENTS-EE1087-BATCH.md Feature 1. Size: real feature. Risk: MEDIUM.
15. **BEAT-fall's line is superseded by the respawn arrival line in the same tick** — it shows, but shares its tick; a one-tick hold would let it land.
    - Source: S1-PRODUCER-REPORT.md, beat-by-beat table (BEAT-fall note). Size: small code. Risk: LOW.

## WILLS-RULING — a decision only Will can make

1. **New Game confirm copy:** add the line stating that shared-chart writes (geometry, gravity, tunnels) persist across a new game? — the current finished prose says "the world starts over" and is silent on it.
   - Source: S3-PRODUCER-REPORT.md, Item 3 flag.
2. **The Lance:** is the base Lance a power-up or the guide's tool? (The build carries it as a data flag, tiers dormant, until ruled.)
   - Source: LAUNCH.md, D12 ruling note; DEV-LOOP.md, "Gates that do not bend".
3. **Token parameters:** (n) the points→loot conversion and (o) the draw timing.
   - Source: DEV-LOOP.md, "Gates that do not bend" (unruled design questions).
4. **Remote-caused gravity turns:** does the wooze apply, or announcement only? (Announcement ON stands unratified.)
   - Source: canon record of the gravity ruling (EE 1034 batch era); no ratification on file.
5. **BEAT-quest "(gasp)":** the parenthetical WAS fed verbatim into the recorded take — keep it, or re-record clean?
   - Source: SANDBAG-AUDIT-EE1099.md #4 (BEAT_LINES verbatim incl. "(gasp)"); contrast the Winds of Change measurement, where the parenthetical was proven NOT vocalized.
6. **The four scriptless tutorial steps:** author lines for them, or leave them lineless by design?
   - Source: narration canon (four scriptless tutorial steps stand open).
7. **Strike hint:** extend the binding-bulge hint beyond the Shadow encounter to ordinary monster contacts?
   - Source: FEATURE-STATUS.md (strike hint row, demo12) + canon (extension is Will's call).
8. **The test client's five questions:** may it act on a purchase key? public spectating? rate/session limits? input arbitration? readonly-by-default on non-loopback?
   - Source: TESTCLIENT-REPORT.md (~/workspace/nova-fox/).
9. **D1(5) shared-world marks posting:** open to all players, with the gateway's ~120 inserts/min as the standing shared budget?
   - Source: LAUNCH.md D1 item (5), still open.
10. **"Fresh fox, purse empty":** rule an economy reset mechanism for a genuinely fresh profile, or accept drip-from-boot (a fox mid-suite is never fresh; the check fails by name with its proof attached)?
    - Source: DEV-LOOP-LOG.md, EE 992 proof + EE 1027/EE 1029 entries ("needs a ruling/reset mechanism, not a harness tweak").
11. **Gravity dial tier line:** which stops, if any, are paid-tier? (Design draft proposes free play keeps the flip + Standard, other stops paid.)
    - Source: GRAVITY-DIAL.md, "The tier line (from PLAN §3)" — PROPOSAL, unsettled.
12. **D47 solver eligibility:** Penelope's judgement-grant default (solver open to all players) is what P-6 shipped — ratify it, or reverse it?
    - Source: P6-PRODUCER-REPORT.md, D47 row; ECONOMY.md §6.4/§7 (D47 deliberately Will's).

## ALREADY-DONE — shipped/verified; do not re-build

1. **In-game console gating** — command-level gate (S-2, demo49, 5d278f5) and leg-level gate so every traversal leg refuses in itself (S-2b, demo50, edbc7ac; probe 23/0). The EE 1099 audit's "ships UNGATED" finding is closed.
   - Source: S2-PRODUCER-REPORT.md incl. S-2b section.
2. **Speedrun definition ratified as v1** — the single built definition (RUN_KIND "nova-fox-run", RUN_VERSION 1) recorded in PLAN.md.
   - Source: S3-PRODUCER-REPORT.md; SANDBAG-AUDIT-EE1099.md #5 (was "unratified").
3. **Chisel Degree shop text** — degree-based throughout (economy.js:489/520/534); the "three strokes" copy survives only in code comments. DISSOLVED at audit, confirmed by S-3.
   - Source: SANDBAG-AUDIT-EE1099.md #10; S3-PRODUCER-REPORT.md Item 1.
4. **Gravity refusal toast** — finished copy, not placeholder ("This realm's gravity has already been shifted today — one shift per realm per day."). DISSOLVED at audit.
   - Source: SANDBAG-AUDIT-EE1099.md #9; S3-PRODUCER-REPORT.md Item 2.
5. **Idea door coordinate** — writes 1.1.1/1.1.7/1.1.1 as ruled; the nearby 1.1.6 hit is forms' formCoord, not a defect. DISSOLVED at audit.
   - Source: SANDBAG-AUDIT-EE1099.md #3.
6. **Reopen/duplication hole in the purse/pack path** — CLOSED, not present: reopened profile read-back is exact, second flush credits nothing (S-2's reopen legs on the money path + P-2's split A2 legs, both green).
   - Source: S2-PRODUCER-REPORT.md (flagged-item section); P2-PRODUCER-REPORT.md (probe revision FINAL, EE 1101).
7. **Chisel-yield defect** (a placed block re-filling a base-solid cell yielded the buried base type) — FIXED at the root via the `chiselYield` judge; landed as demo52 (97f6f67), unit 611/0.
   - Source: P2-PRODUCER-REPORT.md, "Fix" sections.
8. **`backendFlush` double-post race** (overlapping flushes could post the same economy line twice) — FIXED single-flight inside P-6, unit-pinned; the consumer inherits the fix.
   - Source: P6-PRODUCER-REPORT.md (probe build #4 diagnosis + fix).
9. **The Solver contribute-cycles system** — the EE 1099 audit's one true absence ("no code at all") is BUILT by P-6 (demo54, 31629b8; probe 34/0; exactly 2.45 cr per honest hour).
   - Source: P6-PRODUCER-REPORT.md; SANDBAG-AUDIT-EE1099.md #12.
10. **"(Winds of Change)"** — RESOLVED: Will ruled it an atmosphere cue (EE 1100); measurement proved the take never vocalized it; S-1 shipped the atmosphere as sound design (`sfx.windsOfChange()` at both guardian-kill sites).
    - Source: S1-PRODUCER-REPORT.md (Winds treatment); SANDBAG-AUDIT-EE1099.md #4b.
11. **Joy fight-beat takes regression** — demo35's re-recorded Voice 1 takes, lost to every later build by a path-scoped ship commit, are restored into the repo audio set itself and hash-guarded by unit pins (S-1, demo53).
    - Source: S1-PRODUCER-REPORT.md, Finding 1.
12. **Baseline furniture verified present** — Esc menu (all entries), AWEF `nf.scheme` persistence, roadmap panel with suggester names + ship-EE states, all three Fork B faucets, purchase-number record, gravity shift + once-per-day rule: all PRESENT in demo41 already; none needs a build-42 slot.
    - Source: SANDBAG-AUDIT-EE1099.md #1, #2, #7, #8, #9, #11.
13. **Phext intro splash panel** — the game boots behind the phext logo splash (the loading trail rides it); skippable per the standing canon.
    - Source: LOADING-TRAIL-REPORT.md; FEEDBACK-2026-11-22.md #15.

---

## Count by class

- FAST-PRODUCER: 5
- NEXT-BUILD: 15
- WILLS-RULING: 12
- ALREADY-DONE: 13
- **Total: 45**
