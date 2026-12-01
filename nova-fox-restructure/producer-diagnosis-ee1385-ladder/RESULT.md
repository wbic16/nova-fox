# PRODUCER DIAGNOSIS EE 1385 — ladder trio on demo77 (Flicker tree) — RESULT

Producer diagnosis tick, hub-side only on aletheia-core. No game code edited, nothing
committed/pushed/stamped/staged, awsbox/webroot untouched. Exactly ONE Jenkins run was
triggered (the decisive experiment, §5). Hub state re-verified read-only at start:
~/nf-repo local HEAD 8474442 (unpushed consumer commits), remote exo of record still
b6550d4 (ls-remote + fetch) — local was not mistaken for remote.

## VERDICT — classification (iii), presenting as the known flake (ii); NOT a Flicker interaction (i)

**The ladder trio failure on demo77 is the EE 1287 / EE 1333 harness artifact, re-fired:**
the cdp ladder checks assert ABSOLUTE credit balances (credits === 10 after conversions,
=== 5 after the pip buy, === 5 after the Beat-2 refusal), but a fox can legitimately hold
**+1 credit before the ladder section ever runs** — the daily-prize draw. That single +1
offset fails all three assertions at once (11 / 6 / 6) while every game behavior is correct.
The delta-based fix prepared at EE 1287 was **never landed** — `ladderBase` appears nowhere
in demo77's (or demo73's) cdp_test3.mjs (grep exit 1, diag12) — so the artifact is live in
every current tree, tuned or Flicker.

**The decisive experiment (§5) settles the Flicker question:** Jenkins #67, run this tick
on the *identical* demo77 tree, passed **all six ladder checks** (263 passed / 2 failed,
the 2 failures being an unrelated flaky menu pair). Same tree, opposite ladder outcome ⇒
the failure is **not deterministic on demo77 and not a Flicker-vs-ladder interaction**.
#65/#66 failing 2/2 (3/3 with #62) is a losing streak of the per-run random draw
(p = (1/3)³ ≈ 3.7% for the three rebased-Flicker runs; unlucky, not impossible — and the
tuned lineage shows the same trio failing intermittently: #41, #56, #61 tuned-only).

## 1. Exact failure payloads from #65 / #66 — THERE ARE NONE (established)

The harness `check()` (demo77 cdp_test3.mjs:29) prints `FAIL  ${name} ${extra}` and the
three ladder checks pass **no extra argument**. The console FAIL lines end after a single
trailing space (verified byte-level with `cat -A`, diag2):

```
FAIL  ladder: ten conversions through the panel mint ten credits $
FAIL  ladder: buying the pip through its button charges 5, once, and records the rung $
FAIL  ladder: a Beat 2 rung is refused through the shop's own path, purse untouched $
```

Identical in #65 and #66 (their full check-name lists are byte-identical, diff exit 0).
So no actual-vs-expected numbers exist in the Jenkins evidence — the assertions are
boolean `===` reads whose values were never logged. What the consoles DO establish:
in both runs the two neighboring ladder checks **passed** — "an owned rung offers no
second buy button" and "the save copy carries the ladder" — which is only possible if
the pip **was bought and recorded**. The buy worked; only the absolute balance reads
failed. That is the signature of a constant offset, not of a broken shop/conversion path.

## 2. The ladder checks' assumed entry state (demo77 cdp_test3.mjs:1199–1216)

```js
await evalJs("NOVA_FOX3.ecoAccrue(90000)"); // 25 more hours of drip: 500 flux
for (let i = 0; i < 10; i++) await evalJs("document.getElementById('btn-convert').click()");
check("ladder: ten conversions …", await evalJs("NOVA_FOX3.ecoState().credits") === 10);
await evalJs("document.querySelector('button[data-rung=\"keepsake-tune-pip\"]').click()");
check("ladder: buying the pip …", … e.credits === 5 && !!e.ladder['keepsake-tune-pip']
      && e.ladder['keepsake-tune-pip'].via === 'bought' …);
check("ladder: a Beat 2 rung is refused …", … r.ok === false && r.reason === 'beat'
      && NOVA_FOX3.ecoState().credits === 5 …);
```

Assumed entry state: **credits === 0 at section entry** (never read, never asserted),
flux ≥ 0 arbitrary (the +500 drip at 50 flux/credit, economy.js:40/347–358, funds exactly
10 conversions regardless of the prior flux balance). Everything else in the section is
self-contained and synchronous DOM/`NOVA_FOX3` calls — no timing, no monster exposure.
The one absolute assumption — zero prior credits — is the defect. (The accrual check
directly above, cdp:1189–1190, was already fixed to a DELTA read under A2-LOAD for
exactly this reason; the ladder checks were not.)

## 3. The pollution mechanism (established at code level + pure-logic repro)

- `playerName` is generated per fresh profile: `"fox-" + Math.floor(1000 + Math.random()*9000)`
  (game3.js:1692–1693). Every Jenkins run uses a fresh CDP profile (mkdtemp), so every
  run draws a **new random name**.
- Standing in the day's pocket scroll claims the daily feat and draws the prize
  (game3.js:5439–5445 → world.js `checkDaily` :3781; today's pocket, computed from
  demo77's own world.js: Nova scroll **(1,1)** — adjacent to Arrival, inside the area
  the suite's ~5 minutes of pre-ladder Nova traversal roams; the claim fires in the
  per-frame update, once per day).
- `dailyPrizeDraw` (economy.js:323–341): deterministic per (playerName, date);
  win share 1/3 pays **+1 credit**. Measured on demo77's own modules over all 9,000
  possible names for 2026-11-28: **3009/9000 = 0.334 win** (diag13).
- Repro on demo77's own economy.js (diag13), harness sequence verbatim: pre-existing
  credits 0 → assertions pass (10 / buy ok / 5 / beat-refusal reason `beat`, credits 5);
  pre-existing credits **1 → 11 / 6 / 6, all three assertions fail, buy still ok, rung
  still recorded, Beat-2 still refused with reason `beat`** — byte-for-byte the
  #65/#66/#62 pattern, including the two neighboring checks passing. (Any other
  pre-ladder credit would do the same; the daily prize is the only credit faucet
  reachable in offline e2e play before the ladder section — solver/handdown paths
  need backend rows, generator accrual needs a paid entitlement.)

## 4. Flicker-delta suspects — examined, ALL CLEARED

- **economy.js: byte-identical** demo73 ↔ demo77 (diff empty, diag7). Conversion
  (50:1, no cap), accrual, buyRung untouched.
- **game3.js delta** (+36/−8 logical; full diff read, diag6/diag8): audio chirps,
  mesh/eye/portrait/strobe rendering, MONSTER_NAMES/intro key, rift-carry lists.
  **Zero** economy, panel, shop, convert, or daily code. The two `NOVA_FOX3.ecoState/
  ecoAccrue/ecoBuyRung` handle blocks are byte-identical to demo73.
- **world.js delta** (+92/−19; full diff read, diag7): fight-stage/action tables for
  `flicker`, the rise ternary (world.js:1125–1128 — Nova surface rises become flicker
  1-in-5), engage list (:1530), the burst/stop transit block + EE 1373 tx/ty
  composition (:1582–1637), pack-memory/search/home drift, spawn fields (hp 2,
  hunter), visibility. **No** economy/daily/panel code; `checkDaily`/`dailyPocket`
  untouched. Flickers can only affect gameplay timing/HP in earlier sections — and
  the ladder section is DOM-eval only (§2), with its sole inherited state being the
  purse, whose credit side Flicker code never writes.
- **test3.mjs delta**: unit pins only; the e2e harness is demo73's + the EE 1379
  touch fix (touch set green in #65/#66/#67).
- **Section order/state #64 vs #65/#66** (diag9): check-name lists differ ONLY in the
  ladder trio (and, for #62, the then-unfixed touch set). Economy checks immediately
  before the ladder pass in every run, including the delta-based accrual check.
  Durations: #64 366.7 s, #65 366.8 s, #66 396.7 s — no timing anomaly at the ladder.

Run history of the trio (all from Jenkins consoles fetched this tick): PASS #42, #57,
#59 (Flicker, untuned base), #64 (tuned-only demo76), **#67 (demo77, this tick)**;
FAIL #41, #56, #61 (tuned-only demo75), #62, #65, #66. Tree-independent, intermittent,
~1/3-shaped — the flake's fingerprint, on every lineage.

## 5. The decisive experiment — Jenkins #67 (the one run this diagnosis authorized)

- Trigger: builders-token REST hub-side (token read from /root/ldap-credentials.txt
  on aletheia-core, never printed; TOKEN_LEN 34 only), HTTP 201, **queue item 653**.
- Params: job `nova-fox-e2e`, **build #67, TREE=builds/demo77, HARNESS=cdp_test3.mjs,
  PORT=9548** (verified free; queue empty; last build was #66).
- Result: **FAILURE, 263 passed / 2 failed, duration 396,762 ms** — but the ladder
  trio **all pass** (all six ladder checks ok). The 2 failures are
  `menu: a new game asks first — nothing is wiped yet` and
  `menu: keeping playing disarms the gate, record intact` — the menu pair recorded
  as flaky at EE 1288 (#42 failed the same pair while its ladder passed). They are
  NOT charged to the ladder/Flicker question; they are named here so the next
  consumer gate counts them honestly (a consumer re-gate on demo77 must expect
  either flake family to be able to fire on any given run until the harness fixes land).

## 6. Named next tick

**Producer harness-fix item (the EE 1287 fix, finally landed):** convert the three
ladder assertions in cdp_test3.mjs to delta form — read `ladderBase =
NOVA_FOX3.ecoState().credits` at ladder-section entry and assert `ladderBase + 10`,
`ladderBase + 5`, `ladderBase + 5` (amounts unchanged, no assertion weakened; the
A2-LOAD accrual delta directly above is the in-file precedent). Then ONE Jenkins
confirmation run. Until that lands, consumer re-gates of demo77 will keep dying on
a ~1/3 coin flip regardless of tree content — **do not charge the trio to Flicker,
to tuning v2, or to any consumer build again.** (This diagnosis does not implement
the fix, per its brief.) Separately: the menu pair's flake (seen #42, #67) deserves
its own diagnosis slot before it blocks a gate the way the ladder trio just did.

## Evidence (this directory)

diag1.out (hub recon + consoles/APIs for #59/#62/#64/#65/#66 fetched), diag2.out
(ladder console lines all builds; byte-level FAIL payload check), diag3–diag4.out
(check() + ladder section source), diag5–diag8.out (economy symbols; game3/world
diffs; ecoState/ecoAccrue handles), diag9.out (credit faucets; #64/#65/#66 name-list
diffs; durations), diag10.out (daily feat/prize trigger + checkDaily), diag11.out
(playerName generation), diag12.out (#61 tuned-only ladder FAIL; ladderBase absent),
diag13.out (daily-prize win share 0.334 + ±credit repro on demo77 modules),
trigger.out (#67: queue 653, HTTP 201), poll.out (#67: 263/2, ladder all ok).
Hub-side consoles: /tmp/nf1385/console-{59,61,62,64,65,66,67}.txt on aletheia-core.
