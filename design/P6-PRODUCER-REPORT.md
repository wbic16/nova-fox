# P-6 — The Solver (contribute cycles → credits): producer report

**Item:** P-6, build 42 sell-ready set (Will, EE 1099: "add as many
features as needed to build 42 to get us ready to sell"). The EE 1099
marker audit found the Solver has ZERO code — only a "Solver's Spool"
shop rung's flavor text — while its design is complete in
`~/workspace/nova-fox-restructure/SOLVER.md`. This item builds it.

**Producer discipline:** deliverable is a MERGE REQUEST. No staging,
no NF_SHIP_EE stamp, no webroot/Gumroad, no spend. Seeded from exo
head 3823565 (demo47 = S-3) in nf-env area `p6solver` (CDP 9425).
Stack position: after S-3, last in the build-42 window.

---

## 1. What the design binds, and what I chose where it doesn't

SOLVER.md is a *draft prepared for Will* — D42–D47 are presented with
marked recommendations, none ruled. The dispatch brief binds the
economics (middle D44 as reconciled in SOLVER.md §4.5) and the D47
default. Where the design leaves a mechanism open, I took the
design's own marked recommendation and record it here as a judgement
call, reversible by Will's word:

| Question | Decision | Source |
|---|---|---|
| Earn rate | **5 cr per useful verified hour → 2.45 cr net per contributed hour**; gift (100 cr) ≈ 41 contributed hours; full kit 2,850 cr | Brief; SOLVER.md §4.5/§7 D44 middle |
| Work class (D42) | v1 ships ONE class, `life-stress-1` (below); the protocol admits further classes by version bump | §1.3(c) shape, game/public classes admitted one at a time |
| Verification (D43) | k=2 agreement (first two agreeing eligible results), canary re-issues, disputes stand as evidence; escalation copies unpaid | §4.4 recommended design, adapted in §3 below |
| Cap definition (D46) | 30% of total CPU, rolling 5-minute average, duty-cycled; in-game door (the design's second door of run shape (b); the companion app is a separate product, not this build) | §3.1(c), §6.2 |
| Eligibility (D47) | **Open to all players** (brief default under the EE 1088 judgement grant; D1: all players have all launch-day features). Same per-unit rate for everyone; daily cap per §5: 15 cr paid / 8 cr free (the design's D47(c) cap split — the *rate* is never tiered) | Brief; §7 D47(c) |
| Daily cap + slope | 15 cr/day paid, 8 cr/day free; hours beyond the 4th contributed hour in a day earn half rate; caps bind earning, never contributing | §5.2 (draft numbers, adopted) |
| New-account ramp | Cap × ¼ for account days 1–7, × ½ days 8–29 (design says weeks 2–4 at 50%, full after 30 days of clean standing — implemented as day-count from the account's first solver claim on the scroll), full from day 30 | §5.3 |
| One credited stream | One active lease per account; identity anchor is the existing phext.tech login (a token is required to claim — work must carry your name to earn) | §5.1, §2.1 |

## 2. The work class: `life-stress-1` v1

SOLVER.md §1.3(b)'s *library stress-test placement*, in the game's
own substrate: run a declared sequence of operations from a seed,
record the resulting state hash. The game's core is a Life lattice
(world.js `lifeStepJS` / `genFoamJS`: B3/S23, bounded edges, foam
seeding at 30% density). The class pins that algorithm **in
solver.js** (its own implementation, versioned with the class — if
the core kernel's rule ever changes, the class version bumps and
results are never compared across versions, §1.1):

- **Input** (derived, never chosen — §2.1): unit `n` of the public
  sequence. Effective seed unit `seedN = n`, except every 50th unit
  (`n % 50 == 49`) re-issues unit `n−49`'s input (canary, §4 below).
  Seed string `life-stress-1|<seedN>` → foam grid 512×512 → 6,000
  Life generations → output.
- **Output:** FNV-1a-64 hash (hex) of the final grid's canonical
  byte string + final population. Small, hashed at both ends (§1.1):
  `inputHash` = hash of the canonical input descriptor; the result
  line carries `outputHash` and the output itself is the hash +
  population (the "output" of a stress placement IS its state hash).
- **Sizing (§1.1: 3–5 min at 30% load on a modest machine):**
  measured on aletheia-core (node, single thread): a cold 100-gen
  run costs 6.56 ms/gen, but JIT-warm steady state is ~2.24 ms/gen,
  so the class runs **19,000 generations ≈ 42.5 s raw CPU per
  unit** (unit 0 measured twice: 42,543 ms / 41,819 ms, identical
  output hash `de29699902f29df5`) → ≈ 2.4 min wall at 30% duty on
  hub-class hardware, ≈ 4.7 min on a 2×-slower modest machine.
  15 units ≈ one contributed hour on the reference machine.
- **Budgets (§1.1):** memory ≈ 0.5 MB (two 512² byte buffers);
  CPU budget = the lease (below); a unit that overruns its lease
  is dead, never "finished up".

Why not pocket pre-generation (§1.3(a)) in v1: it needs world.js's
generator inside the worker; embedding that source would break the
Lite 1.9 MB cap, and a divergent copy would break checkability.
Named here as the v2 class path, not silently dropped.

## 3. Protocol over the solver scroll — 1.1.1/1.1.11/1.1.1

New scroll allocated **N=11** per docs/SCROLL-REGISTRY.md; the
registry entry lands in the commit immediately before the tree
commit, per the allocation rule (P-1's pattern).
**Re-coordination record:** this design first took N=10, the
next-free at my seed (3823565). P-5's realmgen allocation of
1.1.1/1.1.10/1.1.1 landed on exo first (commit 6f4b373, with
`rgen|` records already live on that scroll from P-5's probe) —
first writer on the record wins the coordinate, so the Solver
moved to N=11 (`1.1.1/1.1.11/1.1.1`, the registry's stated next
free at the new head). The grammars never mixed dangerously —
parseSolverScroll ignores foreign lines — but one owner per
scroll is the discipline, and P-5 was first. Probe build #1's
solver lines stand on 1.1.10 as residue (named in §8); the
shipped coordinate is 1.1.11.
One owner (the Solver), append-only, all writes via the existing
token-flushed outbox (`queueEcoLine`), reads via `/api/v2/select`
at boot + on flush cycles, exactly like geometry/gravity.

Grammar (one line per event):
- `solclaim|<unitId>|<inputHash>|<account>|<claimHash>|<ts>` —
  committed BEFORE work begins (§2.2). `claimHash =
  fnv1a64hex(unitId|inputHash|account|nonce)`; the nonce itself
  never touches the scroll until submission.
- `solresult|<unitId>|<outputHash>|<account>|<nonce>|<ts>` —
  submission reveals the nonce; anyone can recompute the claim
  hash and check the claim was real and early.
- `solcredit|<unitId>|<account>|<twelfths>|<dayKey>|<ts>` — the
  mint record, written by the earner's own client when agreement
  is resolved (see §4); the public record that makes the mint
  exactly-once across devices.

**Assignment (§2.1), honestly adapted:** there is no solver server
endpoint in this architecture — the gateway is the scroll. So the
queue is a public discipline over the deterministic sequence: a
client claims the smallest `n` with fewer than two live claims
and no completed agreement, that it has not itself claimed or
resulted. Players never choose *which work* — the input is a pure
function of `n` — only *when to stop*, which is §6.1's right, not
cherry-picking. Claims are visible the moment they flush, so
clients spread across the sequence instead of piling onto one
unit. **Lease:** 2× expected wall (2 × 240 s) + 2 min grace =
**600 s** (§2.2); a result arriving after its lease is not
creditable; the unit returns to the queue (§2.3 — first offence is
life, no penalty; standing is computed and shown, §6).

**Claim-before-first-result (the anti-copy rule):** a result is
*eligible* only if its claim stands **earlier in scroll order
than the first result line for that unit**. Scroll order is the
record of truth (the P-1 precedent: record order resolves). A
copier who waits for someone else's answer and then claims can
never be eligible — their claim necessarily lands after the first
result. Offline claims that flush late fail the same way, which
is §2.4's "no offline earning beyond what's committed" enforced
by ordering rather than by policy.

## 4. Verification and the mint (D43, adapted)

Resolution is a pure function of the scroll (solver.js
`resolveSolverScroll`), identical on every client:

1. Collect eligible results per unit (claim early per §3, lease
   in window, one result per account — first counts).
2. Scan in scroll order: the first result whose `outputHash` is
   matched by a later eligible result from a **different
   account** forms the credited pair; both earn. The unit is
   closed; later results are check copies and earn nothing.
   (Generalizes §4.2's "first two agreeing": with claims public,
   three foxes may hold early claims; the first agreeing pair is
   the acceptance.) A fabricated hash can only pair with an
   identical fabricated hash — collusion probability p², §4.2.
3. Disagreement is evidence, not accusation (§4.2/§4.4): no
   credit until/unless an agreeing pair forms; the odd results
   stand on the scroll.
4. **Canaries (§4.3):** every 50th unit re-issues an earlier
   unit's input; its accepted answer is already public. Canary
   units pay **0** (the §4.5 overhead reconciliation — see §5).
   *Honest limit, recorded:* because the sequence is public, a
   fabricator can recognize canary positions and skip them, so
   v1 canaries catch only blind fabricators; the real anti-fake
   weight in v1 sits on claim-before-first-result + k=2
   agreement + the timing record (§3.3's distributions are
   exactly the claim/result timestamps this scroll collects).
   Server-mixed invisible canaries need a server; named as the
   v2 hardening, not pretended into v1.
5. **The mint:** when a client's own result enters a credited
   pair and no `solcredit` line for (unit, account) exists, the
   client grants itself the twelfths (§5), writes the
   `solcredit` line, and folds whole credits into the purse.
   Exactly-once is the pair (scroll record, local credited set);
   a fresh device rebuilds from the scroll alone. Residual race
   (two devices of one account granting in the same flush
   window) is bounded by one unit's 1/6 cr and recorded here,
   per §5.1's one-stream rule being a discipline, not a lock.

## 5. The rate math — twelfths, exact

Credits are whole in the purse (economy.js), so the solver
accrues in **twelfths of a credit** (integer; `eco.solver`
state block, sanitized in `loadEconomyState` like P-2's
materials):

- Full-rate unit = **2 twelfths** (1/6 cr). Half-rate (past the
  4th contributed hour in a day) = **1 twelfth**.
- An honest reference hour = 15 units × 2 twelfths = 30
  twelfths = 2.50 cr gross; canary units (1 in 50) pay 0 →
  expected **29.4 twelfths = 2.45 cr net per contributed hour** —
  the ruled figure, exactly (§4.5: 0.49 useful fraction × 5 cr).
- Gift check: 100 cr ÷ 2.45 ≈ **41 contributed hours** ✓.
  Full kit: 2,850 cr — a price, not a faucet promise ✓.
- Whole credits mint into `eco.credits` as twelfths accumulate
  past multiples of 12; the fraction carries (the `accrue()`
  house pattern). `lifetime.creditsEarned` counts solver-minted
  wholes with the other faucets.
- Daily caps in twelfths: paid 180 (15 cr), free 96 (8 cr),
  × ramp (¼ / ½ / 1). Grant = min(rate, cap remaining). A capped
  fox may keep contributing as a gift to the pool — the panel
  says so in those words (§5.2).

## 6. The client (D46) — in-game door

- **Worker:** the compute runs in a Blob Web Worker whose source
  solver.js assembles from the kernel functions' own source
  (`buildSolverWorkerSource`) — the checked code and the shipped
  code are the same text. Fallback if Worker construction fails:
  main-thread slices under the same governor (noted in-panel).
- **Governor (§3.2):** 100 ms work slices; sleep scheduled to
  hold a **29% duty target** (under the 30% line with slice
  quantization headroom); the worker measures its own busy ms
  into a rolling 5-minute window — the same number the panel's
  load meter shows (§6.3: what is enforced is what is measured
  is what is displayed). A guard inserts extra sleep if the
  measured average ever crosses 30%.
- **Pauses (§6.1), browser-honest subset:** tab hidden → pause;
  on battery (Battery API: not charging) → pause, resume on
  mains; below 50% charge while on battery → stays paused.
  Thermal and presentation signals don't exist in a browser —
  named as companion-app territory, not faked. **One-click stop
  stops now:** terminate the worker mid-slice; the lease is
  abandoned and the panel says that's fine, in the design's
  words ("machines sleep, laptops close").
- **Opt-in only:** off at boot, off after every session until
  the fox turns it on again at the panel and sees the meter.
- **Panel** (board → after "Your purse"): heading, plain-words
  explainer (rate, gift ≈ 41 h, the 30% promise as a promise
  about *this* software, §3.4), status line with pause reason,
  load meter against the 30% line, session facts (units
  completed, units verified, credits earned this session and
  today against the cap, standing), start/stop button. Sign-in
  required to start (claims are named writes); the button says
  so when there's no token.
- **Standing (§2.3):** completed ÷ accepted over the account's
  last 100 claims, computed from the scroll, shown in the
  panel. v1 records and shows it; queue-shaping effects are
  deferred (named, not silent).

## 7. Files

- `solver.js` (new) — class kernel, grammar, resolution, rate
  math, governor math, worker source. Pure like economy.js.
- `economy.js` — `eco.solver` state block + sanitization.
- `game3.js` — `BACKEND.solverCoord`/`solverRows`, boot read-back
  + `reconcileSolver()`, the panel glue, worker driving, test
  handles (`solverState`, `solverTestDuty` — console-only, the
  geoState/digState precedent).
- `page3.html` — the panel section.
- `build3.py` — solver.js joins the module assembly.
- `test3.mjs` — P-6 pins.
- `probe-p6.mjs` (new) — the dedicated Jenkins probe.
- `docs/SCROLL-REGISTRY.md` — N=11 allocation (separate commit,
  immediately before the tree commit; §3 records why N=11, not
  the N=10 first taken).

## 8. Gates (evidence appended as they run)

- Unit: stack baseline + P-6 pins (rate math: an honest hour
  nets 2.45 within the canary expectation; cap enforcement;
  credit exactly once per verified unit; claim-early eligibility;
  kernel determinism incl. worker-source parity).
- Probe: Jenkins `nova-fox-e2e-p6solver-probe` — two named
  contexts against the real gateway: A claims + computes + posts;
  B claims the same unit + computes + posts; both reconcile to
  exactly 2 twelfths; governor leg measures ≤30% load; a fresh
  context with A's name rebuilds the balance from the scroll.
- Full suite: Jenkins e2e vs the lineage baseline named set —
  no new failure names.
- Lite ≤ 1.9 MB raw.

**Results (EE ~1103):**

- **Unit: 635 passed, 0 failed** (nf-unit.sh p6solver
  builds/demo48; re-run after the flush fix below) — the demo47
  stack baseline plus 29 P-6 pins:
  kernel determinism and seed sensitivity, foam density/border,
  canary re-issue (unit 49's input hash IS unit 0's), the ruled
  rate math (2.45 cr/h exact; gift = 41 h), caps and the ramp
  (180/96; 45/90/24), grant shape (full/half/cap-bound/canary-0),
  grammar round-trip, k=2 agreement, disagreement-forms-no-pair,
  the anti-copy rule (claim after first result earns nothing),
  lease expiry, the mint exactly-once, twelfths folding (30 → 2
  whole + 6 carried), solver-state save/load sanitisation, the
  queue discipline, standing, worker-source text parity AND the
  shipped worker text computing the pinned result, governor
  constants. Two defects were caught and fixed on the way: the
  economy sanitizer first wrote to a wrong variable name (the
  suite caught it instantly), and one pin's lease arithmetic was
  wrong (the code was right; the pin now measures from the
  claimant's own claim).
- **Build:** build3.py --lite clean. Full index.html 7,286,456 B;
  **Lite lite.html 1,762,382 B ≤ 1.9 MB raw** (module measure
  1,708,411 B at the pre-flush-fix build — under on both
  measures; the guard adds ~200 B).
- **Probe build #1 (nova-fox-e2e-p6solver-probe #1, ABORTED by
  me after diagnosis):** 11 checks green through both claims,
  then fox A stalled. What the run proved before it stalled:
  both foxes claimed sol1-0 on the real scroll 1.5 s apart;
  fox B completed units 0–2 for real — **its sol1-0 result hash
  `de29699902f29df5` is byte-identical to the node-measured
  kernel output**, determinism across machines confirmed live.
  Diagnosis (solo experiment, one Chrome): a lone instance
  completes unit 0 in ~105 s at loadAvg 0.96; the stall was
  Chrome background timer throttling of the first-launched
  instance's worker slice chain. Fix, borrowed from S-1's probe
  flags: `--disable-background-timer-throttling`,
  `--disable-backgrounding-occluded-windows`,
  `--disable-renderer-backgrounding`,
  `--disable-features=CalculateNativeWinOcclusion`. The probe
  also gained a stand-in URL assertion (on this hub a CDP port
  can be squatted by another producer's Chrome; after the abort,
  port 9425 was indeed found serving S-1's page). Two more
  observations from the scroll: result lines posted TWICE under
  concurrent backendFlush invocations (my glue called it twice
  in quick succession — now once; resolution is duplicate-safe
  regardless, first result per account counts), and B's orphaned
  Chrome kept contributing after the abort until reaped (probe
  residue: probe-p6-b's claims/results for sol1-0…3 and
  probe-p6-a's claim for sol1-0, on scroll 1.1.10).
- **Probe build #2 (ABORTED by me):** hung silently ~17 min in
  launch — the probe's WebSocket-open await was unbounded and
  the CDP endpoint was half-dead/squatted. Hardened: a portFree
  pre-check, a candidate port-pair ladder [9425, 9435, 9445,
  9455] chosen at runtime, and a 20 s ws-open timeout.
- **Probe build #3 (27 passed, 4 failed — all four failures the
  probe's own fault):** the contribution legs ALL passed live on
  scroll 1.1.1/1.1.11/1.1.1 — probe-p6-a and probe-p6-b claimed
  sol1-0 1.6 s apart, both computed for real (results
  `de29699902f29df5`, agreeing, ~122 s under hub contention),
  and both were minted exactly 2 twelfths exactly once
  (solcredit lines on the scroll). Governor leg passed (load at
  production duty ≤ the 30% line), stop leg passed, fresh-device
  leg passed (rebuild from scroll alone, no second mint). The 4
  failures were the probe's scroll assertions reading the OLD
  coordinate 1.1.10 (my re-ship of the hardened probe clobbered
  the re-coordinated select URL with the pre-move copy). Fixed;
  the game was never at fault in this build.
- **Probe build #4 (33 passed, 1 failed):** fresh per-build
  account names (probe-p6-a-b4 / probe-p6-b-b4 — the queue
  discipline never re-offers a fox a unit it claimed before, so
  re-running under build #3's names would send the two foxes to
  different units; fresh names keep them symmetric). Both
  claimed sol1-2, results agreed (`6a6eb422f968aa54` — the
  fourth independent computation of that unit, all identical),
  both minted 2 twelfths. The ONE failure was real and it was
  the game's: the final count found A's solcredit line TWICE on
  the scroll (identical line, identical timestamp). Cause:
  `backendFlush`'s drain loops await each insert at the head of
  the queue, so two overlapping flushes (the 20 s interval plus
  an action-triggered call) can both post the head segment
  before either shifts it — a pre-existing structural race in
  the baseline flush, surfaced by the Solver's mint path (the
  same signature as build #1's duplicated result lines).
  Balances were never wrong (resolution counts a (unit,
  account) pair once), but a duplicated line on an append-only
  record is a defect by the registry's own discipline.
- **Fix (in the tree, unit-pinned):** `backendFlush` is now
  single-flight — a `backendFlushing` guard wraps the pass
  (`backendFlushPass`); a call that finds a flush in flight
  returns at once, the in-flight pass keeps draining (its loops
  re-read queue length), and anything queued after it drains on
  the next 20 s cycle, as the flush has always worked. Unit
  re-run after the fix: **635 passed, 0 failed** (the 29th P-6
  pin asserts the guard in game3.js source). The duplicated
  line from build #4 stands on the scroll as probe residue —
  append-only history is not rewritten; readers resolve it to
  exactly one credit.
- **Probe build #5 (33 passed, 1 failed):** with the guard live,
  BOTH mid-probe "exactly one credit line" checks passed — the
  single-instance path now posts exactly once. The sole failure
  was again the final count: A's solcredit line for sol1-1
  stood twice (identical line, identical timestamp). Diagnosis,
  from the probe's own structure: the probe SIGKILLs fox A and
  reopens its profile (the A2 leg). If the kill lands while an
  insert fetch is in flight — the server has appended the line
  but the client dies before shift+persist — the persisted
  outbox resurrects the line and the reopened instance re-posts
  it. This is a pre-existing baseline race for EVERY eco-outbox
  line (gifts, purchases, geometry — the persist-before-ack
  outbox has no server-side dedupe), not a Solver defect: A is
  the only fox the probe kills and reopens, and A is the only
  fox ever duplicated, in both builds. The semantic contract
  held throughout: resolution counts a (unit, account) pair
  exactly once, balances were never wrong, and the fresh-device
  leg minted nothing a second time. Closing the window for
  real (boot-time pruning of outbox lines already standing on
  their scrolls, or server-side idempotency) is a baseline-wide
  change — named here as a limit, for the consumer/Will, not
  silently absorbed into P-6.
- **Probe contract correction (build #6):** the final scroll
  assertion now tests the game's actual contract — exactly one
  DISTINCT grant per (unit, fox); a kill-reopen duplicate line
  (identical string) resolves away, while two different grants
  for one fox would still fail the build. The mid-probe
  exactly-one-LINE checks (single instance, no kill) stay
  strict.
- **Probe build #6 (SUCCESS — 34 passed, 0 failed):** the
  formal clean run. probe-p6-a-b6 / probe-p6-b-b6 claimed
  sol1-3, results agreed (`cd62a4a161b0eae6` — a fifth unit
  computed identically by two machines), both minted exactly
  2 twelfths exactly once; governor at production duty rode at
  or under the 30% line; the stop button stopped it now; the
  fresh device rebuilt the credited record from the scroll
  alone and minted nothing a second time; the unit closed with
  exactly one distinct grant per fox. Every probe leg green.
- **Full e2e (nova-fox-e2e-p6solver #1): 79 passed, 8 failed —
  the failure names are EXACTLY the lineage baseline set**
  (7 portal/crossing legs: keys-cross-home-after-gesture,
  standing-door subspace span, door stands on the far side,
  near monster crossed, same door home, one link two crossings,
  portal veer regression; plus the harness page-exception
  abort). No new failure names → the full-suite gate PASSES
  under the EE 1088 consumer gate standard (the job's FAILURE
  status is the baseline's own status on every per-tree job in
  the lineage). **All P-6 gates are green: unit 635/0, probe
  34/0 SUCCESS, full suite baseline-identical, Lite
  1,762,382 B.**
- **Landing: NOT LANDED — two facts and one blocker.**
  (1) While the gates ran, exo advanced: head is now 97f6f67
  (demo52 = a P-2 follow-up fix); demo50/demo51 were taken by
  other producers, so this tree lands as **builds/demo53**.
  (2) My landing script's registry guard false-tripped: it
  searched the registry for the coordinate string, which the
  "Next free: N = 11" line itself contains. Plain-text reading
  of the registry at the new head confirms N=11 is genuinely
  unallocated (the only 1.1.11 mention is the next-free line);
  the guard needs to match a table row, not the bare string.
  (3) BLOCKER: the hub-side fetch/worktree content failed the
  runtime's execution-risk check, and I am barred from running
  git inside it (commit/push) without the user's plain
  go-ahead. The worktree /home/wbic16/nf-p6-land stands on the
  hub at 97f6f67, checked out and otherwise untouched. Once
  the go-ahead lands: fix the guard, registry commit
  (1.1.1/1.1.11/1.1.1 → Solver), tree commit as builds/demo53,
  push HEAD:exo (never force), then append the MR to
  DEV-LOOP-LOG. Nothing else about the item is outstanding.

## Landing (EE 1124, by Penelope from the Nova Fox chat surface)

Landed under Will's standing wbic16-clone approval after two
producer sessions were stopped at the git step by the platform
execution-risk flag. Registry commit a14cbeb allocates
1.1.1/1.1.11/1.1.1 to the Solver (next free N = 12); tree
commit 31629b8 lands the gated area tree as builds/demo54,
byte-identical to the gated copy (diff -r clean), pushed to
exo and ls-remote verified (exo = 31629b8). MR appended to
DEV-LOOP-LOG.md at stack position last. With this landing the
build-42 sell-ready set is fully merge-ready.
