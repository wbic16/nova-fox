# S-2 — Money path + login verification (build 42 sell-ready set)

Producer item S-2 under the producer/consumer model. Deliverable:
a MERGE REQUEST (or a verified-clean report if nothing is broken).
Never a ship: no NF_SHIP_EE stamp, nothing staged, webroot and
Gumroad untouched, nothing published, no money spent, no real
Gumroad key used (the first real-key test stays Will's post-publish
step).

Dispatched EE 1099 (Will: "add as many features as needed to build
42 to get us ready to sell"). Stack position: after S-1
(P-1 -> P-2 -> P-3 -> P-4 -> P-5 -> S-1 -> S-2 -> S-3).

## Seed and area

- Hub area `s2money` (CDP port 9423), exported from origin/exo
  `11d19cd173e9f2c0f7718a37778f955b0da9062b` (demo46, P-2 — the
  current head; nf-sync verdict SYNCED at EE 1098).
- Working tree: the area copy of `builds/demo46` over
  `engine/integration` (the P-1/P-3/P-4 producer precedent).
  Source hashes at seed: game3.js 34c1d55f…, economy.js
  aa434f80…, world.js fa25742f….

## The gaps under test (FEATURE-STATUS, frozen EE 978)

1. Sellable core: "no real key redeemed; accrual unobserved".
2. Ladder shop: "no funded buy exercised".
3. Gravity: "shift not exercised (shared-world side effect)".
4. Real player login flow: never verified end-to-end (backend
   verified EE 948 only; the EE 948 pass named this exact gap).

## Method notes

- Exercises run against the LIVE gateway (https://phext.tech) with
  the game page served as https://fox.phext.io from a local
  stand-in on the hub (the P-1/P-2 precedent — the gateway's CORS
  admits only the game's own origin; phext.tech itself is never
  spoofed).
- Test buyer identity: clearly named TEST in every record it
  writes. Subspace is append-only; test records are permanent and
  are named as test records in the record text itself.
- Login legs: the flow is phext.tech SSO (OAuth: github/google/x)
  -> GET /api/game-login -> token in URL fragment -> game stores
  token -> Bearer inserts. Legs are recorded individually below,
  including exactly where the automatable path ends.

## Updates to the brief (EE 1100)

1. **Gravity leg DISCHARGED by Will's testimony** (chat, EE 1100):
   "I tested gravity shift effects, they were good at the time."
   His playtest is the exercise of record for FEATURE-STATUS's
   "shift not exercised" gap. No shared-world shift was burned
   re-proving it; this report records his testimony as the gravity
   verification, dated EE 1100.
2. **Added item — console gating:** the in-game console shipped
   ungated (NF_COMMANDS, Backquote). Under the EE 1088 judgement
   grant, `rift-straight` (a traversal test command in a shared
   world) is now gated behind the same login token that gates
   gateway writes; the read-only diagnostics stay open. See Fixes.

## Recon (before any exercise)

- Probe token: /home/wbic16/msg-probe/token.txt stands restored
  (operator task) — payload sub/name `emise-msg-probe`, 30-day
  expiry. The gateway logs its inserts under that sub; every
  record line the exercises write names its TEST identity in the
  line itself (TEST-GIVER-S2 / TESTBUYER-S2).
- Purchase scroll 1.1.1/1.1.3/1.1.1: **empty**. Economy ledger
  1.1.1/1.1.4/1.1.1: **empty**. (So the test buyer's claim stands
  at position 1 when it lands.)
- Gateway health: ok, SQ reachable.
- Gumroad verify door, from the hub, fake TEST key:
  `{"success":false,"message":"That license does not exist for
  the provided product."}` — the door answers; the negative leg
  is exercisable live. No real key used, nothing spent.
- 401 control: POST insert with a garbage Bearer token → **401**;
  the control line never landed.

## Fixes

### Console gate (added item, EE 1100) — implemented in this tree

- `game3.js`: NF_COMMANDS' `rift-straight` entry gains
  `gated: true` (the only gated command); `nfConsoleRun` refuses
  a gated command when `gameToken()` stands empty, printing the
  refusal by name ("rift-straight runs only when you are signed
  in — it walks a rift in a shared world, so it stands behind the
  same login token that saves to the shared chart"). The check
  sits before the busy check, so a refusal never starts a walk.
  Diagnostics (where/purse/gravity/version/portal/geometry/
  bridge/state/help/clear) carry no gate.
- `cdp_test3.mjs` (the suite harness, in-tree): the console
  section's straight leg now runs as a signed-in fox — a token
  stands in localStorage for that one command and is removed
  immediately after, so the merge and idea-door sections below
  still meet the logged-out fox they assert (hasToken === false
  at their lines). Without this, the assigned gate would have
  added a new failure name to the full suite; with it, the leg
  asserts the same crossing, under the new product truth.
- Unit pins (test3.mjs, source pins — the established glue
  pattern): 5 pins — rift-straight is the one gated command; the
  runner refuses a gated command with no token; the refusal
  names the shared chart's token; the gate precedes the busy
  check; the diagnostics carry no gate.
- **Named scope note:** the gate covers the `rift-straight`
  command exactly as instructed. `rift-veer` and `rift-slope`
  remain ungated, and `runall` invokes the straight leg
  internally (nfLegStraight, not via the command) — flagged here
  for the parent/Will rather than silently extended beyond the
  instructed scope.
- Gates so far: unit **611 passed / 0 failed** (606 stack
  baseline + 5 S-2 pins), nf-unit.sh s2money hub-side. Artifacts
  rebuilt with build3.py --lite: Full index.html 7,247,179 B on
  disk; **Lite 1,733,914 B on disk — under the 1.9 MB cap**; the
  inherited NF_SHIP_EE:1081 stamp stands exactly once (producers
  do not stamp).

## Added item (EE 1100, flagged by name from P-2's probe closure)

P-2's dedicated probe, on its first run whose writes actually
landed, failed two A2 legs: "A's profile reopens, pack intact"
and "the carve-back yields the placed type again" (undiagnosed;
the pack check is compound and prints no detail). The open
question is money-path shaped — could a reopened profile restore
its pack from a stale economy snapshot (a duplication-shaped
hole)? — and it is added to S-2's exercises by name: **reopen a
funded test profile after writes have flushed, and verify the
pack/purse read-back equals the server's current economy record
exactly — no stale snapshot, no double-count.**

Code reading ahead of the exercise (demo46 sources, this tree):

- The pack IS economy state: `eco.materials` (BLOCK id -> count),
  persisted with the purse in the single LS store
  `nova-phox-economy` via `persistEco()`. There is no second
  economy snapshot anywhere in the client.
- `backendFlush` never replaces eco from the server: it mutates
  in place only (handdowns applied, purchase number read back,
  pending gift retried). The ONLY whole-state economy replacement
  in the game is `loadLocalSave` — a save copy the player loads
  by hand, by design ("a copy restores it").
- The double-count path is closed by construction:
  `applyHanddowns` skips ids in `eco.handdownIdsApplied`, and
  that id list is part of the persisted state and restored by
  `loadEconomyState` — a reopen cannot re-credit a handdown
  whose credit was persisted. `loadEconomyState` restores
  materials for every MATERIAL_DEFS type, count for count.
- What the server record can and cannot judge: the ledger holds
  handdowns, gift issuance/redemption, spew pools, and purchase
  claims; pack counts and ladder buys are local-record facts.
  So the exercise checks the purse against the ledger exactly,
  and the pack by reopen read-back equality (pre-flush state vs
  post-reopen state), plus a second flush after reopen to prove
  nothing is written or credited twice.

Exercise result (Jenkins `nova-fox-e2e-s2money-probe2` build #1,
EE 1100): **the reopen legs pass in full** — after a real sale
and a full flush, the reopened profile's pack is count-for-count
identical, credits exact, `handdownsReceived` still 25 (the
server's handdown lines to the buyer sum to exactly what the
client credited), exactly one `gift-redeemed` line and one
purchase claim on the server, and a second flush after reopen
writes no duplicate of either. **Verdict on the flagged
question: no stale-snapshot restore, no double-count — the
duplication-shaped hole is not present in the purse/pack path.**

**Stand-down (EE 1101) and the pack leg's primary evidence:**
the parent stood this item down on P-2's own revised probe —
Jenkins `nova-fox-e2e-p2dig-probe` build #8 (28/29) split the
old compound A2 check into three separately named legs (profile
reopens (boot returns) / pack count exact after reopen / pack
types exact after reopen) and **all three PASS**: the reopened
profile's pack matched the expected record exactly, first read
and settled — with a pack earned through real carving, the case
my seeded pack could only approximate. That is the pack leg's
evidence of record; my reopen legs above corroborate on the
purse/server-record half, which was S-2's own remit. The one
real defect P-2's work surfaced is in the chisel yield, not the
economy store: a placed block over a base-solid cell yields the
buried base type and the placed type vanishes (tryChisel yields
baseBlockAt on base-branch breaks; P-2 probe build #7 evidence,
geometry scroll lines 38/39 at ashfall (68,22,64)). It is named
in P-2's tree commits (f3ddd35) and is **P-2 producer work, not
S-2's** — recorded here by name so it is not lost, not fixed
here.

## Exercise record

All exercises run in probe-s2.mjs via Jenkins (REST, builders
identity). Run history: job `nova-fox-e2e-s2money-probe` #1
failed at startup (the Jenkins user could not read the 0600
gift-key file — file loosened to group jenkins, 640); #2 ran the
full A context and failed 4 legs, **all four probe bugs, no
product defect**: (a) the login 302 capture watched
`Network.responseReceived` only — the hop surfaces as
`redirectResponse` on the following request; the endpoint's 302
was independently proven by curl the same hour (Location:
`https://phext.tech/?next=%2Fapi%2Fgame-login%3Fback%3D…`);
(b) the Gumroad wait returned on the note's first word ("asking
Gumroad about that key…") instead of its verdict; (c) the pack
seed double-parsed the economy store (it is single-encoded —
the LS wrapper's own JSON shape). #3 was stopped by hand within
~2 minutes when a job-config update failed (HTTP 500 on POST
config.xml; createItem works, config POST does not — the re-run
job was created fresh as `nova-fox-e2e-s2money-probe2`); #3 wrote
nothing to any scroll (verified by read-back before re-issue).
Because subspace is append-only, the re-run took a fresh buyer
(TESTBUYER-S2B), a fresh handdown (s2-test-hd2), and gift #2
(hash 2e84b692f97d5aa2). **`nova-fox-e2e-s2money-probe2` build #1:
65 passed, 0 failed.** The legs, by name:

| Exercise | Expected | Observed |
|---|---|---|
| LOGIN hand-off | signed-out GET /api/game-login → 302 to phext.tech/?next=… round-tripping the game-login path | **as expected**, captured in-browser (redirectResponse) and by curl |
| LOGIN landing | buyer lands on phext.tech sign-in (github/google/x OAuth) | **as expected**; the OAuth click-through itself is the platform's own surface — the one leg no probe can drive; it is the same class as Will's post-publish first-real-key step |
| LOGIN token return | token arriving in the `#np_token=` fragment is stored, fragment stripped | **as expected** (hasToken true; stored token byte-equal; hash empty) |
| Token-gated writes | flush with token posts outbox lines; garbage Bearer → 401 (recon) | **as expected** |
| Funding (Fork B faucet 3) | TEST handdown of 25 credits applies exactly once | **as expected** — credited 25; a second flush credits nothing more |
| Gumroad door, fake key | the live verify door refuses TEST-INVALID-KEY-0000, no entitlement | **as expected** — "the door answered and rejected the key" from inside the real page (run #2's hub-side curl agrees) |
| Gift key, never issued | NFG-TEST-TEST-TEST-TEST refused by name | **as expected** — "no record of that gift key"; still free |
| Gift redemption | the issued TEST gift redeems in the real panel; entitlement paid/gift; flight gate opens on the paid path | **as expected** |
| Purchase record | claim lands on scroll 1.1.1/1.1.3/1.1.1; number reads back from the record | **as expected** — TESTBUYER-S2 stands at № 1 (run #2), TESTBUYER-S2B at № 2 (probe2); client-carried number equals the record's own count both times |
| Accrual | ecoAccrue(3600) spews ~100 flux, mints ~10 credits | **as expected** — deltas matched the module's own arithmetic from the pre-call fractions |
| Funded buy ×2 | keepsake-tune-pip −5, chisel-first-degree −10, through the shop's real buttons | **as expected** — exact balances, rungs held `via: "bought"` |
| Buy refusals | requires (flute-harmonics), funds (realm-anchor-cord, 110), owned, beat, granted | **all five refuse by name**, purse and ladder untouched |
| Persistence | paid standing, purse, rungs, pack survive reload | **as expected** |
| REOPEN after flush (P-2 flag) | pack/purse read-back == server record, exactly | **as expected** — see the flagged-item section above |
| Console gate (with token) | rift-straight admitted; diagnostics run | **as expected** |
| Console gate (no token, fresh profile) | rift-straight REFUSED by name; where/version/purse/gravity print | **as expected** |
| Spent key, second fox | the same gift key refuses TESTBUYER2-S2 ("already been spent"), still free | **as expected** |
| Page health | zero page exceptions in both contexts | **as expected** |

Setup legs (via s2-issue.mjs through the gateway's own write
path, operator token): gift-issued + handdown inserts returned
200 and read back standing, for both run #2 (TESTBUYER-S2,
gift hash 76ab6eb865e304e3) and probe2 (TESTBUYER-S2B, gift hash
2e84b692f97d5aa2). Daily prize draws for both buyers on the run
date, computed with the tree's own module: **not won** either
time — the credit arithmetic carries no prize noise.

## Gates

- **Unit: 611 passed / 0 failed** (606 stack baseline + the 5
  S-2 console-gate pins), nf-unit.sh s2money, hub-side.
- **Dedicated probe: Jenkins `nova-fox-e2e-s2money-probe2`
  build #1 — 65 passed / 0 failed** (all exercise legs above).
- **Full e2e: Jenkins `nova-fox-e2e-s2money` build #2 — 79
  passed / 8 failed, the lineage baseline named set exactly**
  (keys-cross-home, standing-door span, far-side door, near
  monster crossed, same door home, one link two crossings, veer
  defect 1, harness page-exception) — **no new failure names.**
  Build #1 of the same job ran 82/9: the same 8 plus "portal
  regression: the slope leg's ground really rises 3 to the ring"
  (rise −4 measured). A pristine control — area `s2base`, an
  untouched export of the seed 11d19cd, Jenkins
  `nova-fox-e2e-s2base` build #1 — ran 79/8 with the slope leg
  passing, and the s2money re-run (build #2) also landed on
  79/8. The slope-setup check measures surfaceY at fixed columns
  after path-dependent earlier legs, its total check count
  varies by run (91 vs 87), and the name sits in the loop
  lineage's known failure families under hub contention
  (DEV-LOOP-LOG, EE 1104 tick: load 75+). Recorded as
  run-to-run variance in a known family, **not** a regression
  from this tree's only harness diff (the console section's
  token seeding, which executes after the slope leg) — the
  consumer should still see this paragraph, not a bare "79/8".
- **Lite: 1,733,914 B on disk** (build measure 1,732,943) —
  under the 1.9 MB cap. Full index.html 7,247,179 B.
  NF_SHIP_EE:1081 stands exactly once, untouched (producers do
  not stamp).

## Merge request

Landed EE 1105. **Tree `builds/demo49`, commit
`5d278f560ac8ab00917117f6506ce03cd1d06bd7` on exo** (pushed from
a temporary worktree on the hub, fetch-first, never forced;
ls-remote verified exo = 5d278f5 at landing; the shared nf-repo
worktree was never touched). Base: exo 11d19cd (demo46) as
seeded; the commit's parent is f3ddd35 (P-2's probe-revision
head at landing) — the consumer rebases the delta in stack
order. Footprint vs demo46: game3.js (console gate), cdp_test3.mjs
(harness accommodation), test3.mjs (5 pins), probe-s2.mjs (new),
rebuilt index.html / lite.html / _built_module3.mjs. The full
MERGE REQUEST is appended to
~/workspace/nova-fox-restructure/DEV-LOOP-LOG.md (item S-2,
stack position after S-1).

## S-2b — leg-level console gate (follow-up, EE 1105)

Producer fix under the producer/consumer model; deliverable is a
MERGE REQUEST (stack position immediately after S-2). S-2's own
scope note named the hole: `rift-veer`/`rift-slope` ungated, and
`runall` reaches the straight leg internally (nfLegStraight, not
via the command), bypassing the command-level gate. Ruling
(Penelope, EE 1088 judgement grant): the traversal legs are gated
at the LEG level, not the command level — any path that moves the
fox through a rift (straight, veer, slope, and runall's internal
reach) requires the login token; the read-only diagnostics stay
open exactly as S-2 left them.

- Area `s2bgate` (CDP port 9429), seeded from origin/exo 5d278f5
  (S-2's demo49 head). Working tree: the area copy of
  builds/demo49 over engine/integration (the S-2 precedent).
- Status: IN PROGRESS — recon complete (legs nfLegStraight /
  nfLegVeer / nfLegSlope in game3.js; nfRunAll calls them
  directly; harness console section in cdp_test3.mjs drives all
  three legs + runall and will take the S-2 token-seeding
  accommodation extended to veer/slope/runall). Results appended
  below as they land.

### The change (game3.js)

- New `nfLegGate(name)`: returns true when `gameToken()` stands;
  otherwise prints the refusal by name ("REFUSED <leg> runs only
  when you are signed in — it walks a rift in a shared world, so
  it stands behind the same login token that saves to the shared
  chart…") and returns false.
- Each leg refuses in itself, as its first act — before its
  header, its rift, or any step: `nfLegStraight` /
  `nfLegVeer` / `nfLegSlope` open with
  `if (!nfLegGate("<leg>")) return "notrun";`. A refused leg
  counts "notrun" in runall, which is the honest count: it did
  not run, and nothing walked.
- The command layer keeps S-2's early refusal and extends it:
  `rift-veer` and `rift-slope` gain `gated: true` beside
  `rift-straight`'s, and the runner's refusal now names the
  command actually run (`${name.toLowerCase()}`) instead of the
  one hardcoded name. `runall` itself carries no gate — its
  diagnostics (geometry, bridge) must run signed out; its legs
  now refuse in themselves. Diagnostics unchanged in effect.
- `cdp_test3.mjs` (harness accommodation, S-2's pattern
  extended): the console section stands the token for each
  traversal leg it runs (veer, slope, runall — straight already
  had it) and removes it immediately after each, so the
  logged-out sections below still meet the fox they assert.
- `test3.mjs`: the two S-2 pins that pinned the old shape are
  amended (three gated commands, not one; the refusal wording
  pin now matches the shared template), and a new S-2b block
  adds 6 pins: the leg gate checks the same token; the leg
  refusal names the leg + the shared chart's token; each leg
  refuses as its first act (straight/veer/slope); runall reaches
  the legs through the same gated functions.

### Gates so far

- **Unit: 617 passed / 0 failed** (611 S-2 baseline + 6 S-2b
  pins), nf-unit.sh s2bgate, hub-side.
- **Dedicated probe: Jenkins `nova-fox-e2e-s2bgate-probe`
  build #1 (recreated job) — 23 passed / 0 failed**
  (probe-s2b.mjs, new in this tree). Signed out: all three legs
  refuse by name via their commands AND inside runall (counted
  notrun, diagnostics still ran), the fox unmoved with no rift
  standing after every refusal; diagnostics print. With the
  operator token standing: all three legs admitted (each leg's
  own header answers, no REFUSED), runall clean; token removed,
  the gate refuses again. Zero page exceptions.
  Run history: the probe's first run (discarded job numbering)
  went 18/3, all three failures probe-side lessons, no product
  defect: (a) the spawn-settle drift — arriving generation
  carried the fox +2.07 in y during a fully refused runall
  (x/z/realm unmoved); the probe now settles the fox first and
  compares a walk's actual signature (x/z/realm + rift);
  (b)+(c) a placeholder token evaporates mid-sequence — the
  game drops any token the gateway answers 401 (the flush
  paths), so veer/straight were admitted and slope then refused
  over the cleared token; the probe now seeds the real operator
  token (NF_TOKEN_FILE), which the gateway answers and the game
  keeps. Both lessons are recorded in probe-s2b.mjs's header.
- Artifacts rebuilt with build3.py --lite: Full index.html
  7,248,489 B on disk; **Lite 1,734,410 B — under the 1.9 MB
  cap**; NF_SHIP_EE:1081 stands exactly once in each artifact
  (producers do not stamp).
- **Full e2e: Jenkins `nova-fox-e2e-s2bgate` build #1 — 83
  passed / 8 failed, the lineage baseline named set exactly,
  no new failure names** (keys-cross-home, standing-door span,
  far-side door, near monster crossed, same door home, one
  link two crossings, veer defect 1, harness page-exception).
  The 83 vs the seed's 79 is the suite's documented check-count
  variance (S-2's own two runs totaled 91 and 87 checks); the
  named set is the standard and it matches name for name. The
  harness page-exception abort still ends the run before the
  console section on this lineage, as on the seed tree — so the
  suite itself does not exercise the cdp_test3.mjs
  accommodation; the gate's live behavior stands on the
  dedicated probe above. (Process note: my first poll of this
  build misread a transient API response as FAILURE while the
  suite was still running; the verdict here is from the build's
  own on-disk record — build.xml + log — read after completion.)
- **MERGE REQUEST LANDED (EE 1107): tree `builds/demo50`,
  commit `edbc7ac1388a1102d8fe8855e6e28b316f87b5d1` on exo**
  (pushed from a temporary worktree on the hub, fetch-first,
  never forced; ls-remote verified exo = edbc7ac at landing;
  the shared nf-repo worktree was never touched). Base: exo
  5d278f5 (S-2's demo49) — stack position immediately after
  S-2. Delta vs demo49 is exactly 7 files: game3.js (the leg
  gate), test3.mjs (2 pins amended + 6 new), cdp_test3.mjs
  (harness accommodation), probe-s2b.mjs (new), and the rebuilt
  index.html / lite.html / _built_module3.mjs. The full MERGE
  REQUEST is appended to
  ~/workspace/nova-fox-restructure/DEV-LOOP-LOG.md (item S-2b).
- Cleanup: the 127.0.0.8 stand-in (s2b-serve.py) stopped after
  the runs; Jenkins jobs nova-fox-e2e-s2bgate-probe /
  nova-fox-e2e-s2bgate remain as the run record. The operator
  probe token file stands untouched (it is shredded only after
  build 42 ships, per the standing instruction).

## Cleanup

- /home/wbic16/s2-probe/gift-key.txt shredded after the probe
  runs (both TEST keys are spent on the record; nothing of value
  remains in the file, and the EE 948 discipline stands).
- The 127.0.0.3 stand-in server (s2-serve.py) stopped.
- Jenkins jobs nova-fox-e2e-s2money-probe / -probe2 /
  nova-fox-e2e-s2money / nova-fox-e2e-s2base remain as the run
  record; area `s2base` remains registered as the control.
- TEST records standing on the shared scrolls, by design:
  gift-issued ×2, gift-redeemed ×2 (hashes 76ab6eb865e304e3,
  2e84b692f97d5aa2), handdowns s2-test-hd1/hd2 (25 credits each),
  purchase claims TESTBUYER-S2 (№ 1) and TESTBUYER-S2B (№ 2) —
  every line names its TEST identity in the record itself.
