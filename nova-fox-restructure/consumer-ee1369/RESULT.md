# Consumer EE 1369 — RESULT: MR1 LANDED + PUSHED; FLICKER REBASE-NEEDED (world.js); CONSUMER BUILD GATE FAIL (Jenkins #60/#61 touch set) — NOTHING STAGED

Tick ran EE 1369–1372 (2026-11-28 15:40–16:00 CST), hub-side on aletheia-core.

## Exo head
- Before: `ebd9b62870ca8fa9e9beb96afdc8ff7fee677707` (EE 1361 stamp) — verified head == origin/exo == ls-remote at recon.
- After: `b6550d4b5654bd8238f2515023a47e3f33a00c7d` — MR1 landed by fast-forward and pushed (never forced); final verify: nf-repo HEAD == origin/exo == ls-remote == b6550d4, tracked-clean.

## Landing, per MR (log order)
1. **Monster movement tuning v2 (`b6550d4`, builds/demo73) — LANDED.** Parent is exactly ebd9b62; fast-forward ebd9b62..b6550d4, pushed to exo. 9 files, unit 1314/0 (producer) re-confirmed on the consumer tree (below).
2. **THE FLICKER (`c109c03`, builds/demo74) — REBASE-NEEDED, SKIPPED, not landed.** Two findings:
   - Git stack is linear (ebd9b62 → b6550d4 → c109c03), but the Flicker tree was built on the UNTUNED demo73 (its world.js carries FAMILIAR_RANGE_CELLS = 48, RISE_MIN_CELLS = 34, no PURSUIT_CAP_CELLS; unit 1302 = 1266 base + 36, not 1314 + 36) — the "stack base b6550d4" was genealogical only.
   - The consumer's single-tree combination (3-way merge per logical file: base = ebd9b62 demo73, tuned = b6550d4 demo73, flicker = demo74) merged game3.js and test3.mjs CLEANLY but world.js CONFLICTED in 3 hunks, all genuine semantic overlaps (full hunks in land2.out):
     1. Rise-kind selection + spawn guard (husk/flicker rise ternary vs tuning's `placeOk` spawn guard) — ~line 1128 of merged file.
     2. Engage condition (Flicker adds `m.kind === "flicker"` vs tuning's rewritten comment + `!heldOff && !guardOn` conditions) — ~line 1530.
     3. Pursuit steps (Flicker's transit burst/stop block inserted exactly where tuning applies `steps = Math.min(steps, PURSUIT_CAP_CELLS)`) — ~line 1602.
   - **REBASE-NEEDED flag owed in DEV-LOOP-LOG.md: THE FLICKER (`c109c03`, branch flicker-build, ~/nf-flicker) — conflicting file: builds/demo74/world.js (logical world.js) against the tuning v2 delta now on exo at b6550d4; 3 hunks as above. Producer to rebase Flicker's world.js delta onto b6550d4's tuned world.js (game3.js/test3.mjs already combine cleanly).** Per the model the consumer did not force or hand-resolve the merge. (The first ff attempt also hit the pre-existing untracked builds/demo74/ copy in ~/nf-repo blocking the c109c03 fast-forward; that copy was verified byte-identical to the committed demo74 via `diff -rq` — moot once Flicker was skipped; the untracked copy was left untouched.)

## Consumer build
- Tree: **builds/demo75** (next free tree; verified demo74 was latest), created hub-side in ~/nf-repo as a copy of the tuned demo73 at b6550d4. It remains in ~/nf-repo as an untracked tree (same posture as demo74). The earlier demo75 attempt containing conflict markers was deleted before this clean copy was made.
- Unit gate: **1314 passed, 0 failed** (run twice — at build and at final verify), exit 0.

## Jenkins e2e gate — FAIL (charged to the build, not the merged feature)
- Job **nova-fox-e2e**, TREE=builds/demo75, PORT=9533, triggered via REST as builders (HTTP 201).
- **Build #60** (queue item 639): FAILURE, duration 456,768 ms — **E2E-SUMMARY: 260 passed, 5 failed.** Failed names (ALL NEW vs the lineage baseline — #55/#57/#59 = 265/0, empty set):
  - `the touch tests cross to Ashfall (a fresh realm for the flip button) nova`
  - `touch: the flip button turns down upside down`
  - `touch: the fox lands on the new ceiling 17.0001`
  - `touch: the correction window stands open over the fox's own fresh shift {"dir":1,"known":4,"allowed":false,"correction":false}`
  - `touch: a second flip is refused — the realm's shift is spent for today (demo10) {"dir":1,"known":4,"allowed":false,"correction":false}`
- **ONE flake-hypothesis re-run, build #61** (queue item 641): FAILURE, duration 456,747 ms — **257 passed, 8 failed.** The same 5 touch names reproduced byte-identically (same payloads) PLUS the known ladder trio (`ladder: ten conversions through the panel mint ten credits`, `ladder: buying the pip through its button charges 5, once, and records the rung`, `ladder: a Beat 2 rung is refused through the shop's own path, purse untouched`). Verdict: the touch set is a reproducible failure, NOT the ladder flake; the re-run's ladder trio is the known flake riding along and is not the blocking set.
- **Gate verdict (Consumer Gate Standard EE 1088): FAIL** — 5 new failure names vs baseline. No stamp, no staging. The failure is charged to consumer build demo75; MR1's landing stands on exo (per procedure, a failed consumer build does not un-land merged features). Root cause not diagnosed this tick — the touch/flip set failing on the tuned tree is producer-side follow-up (the tuning delta is the only delta in demo75; whether tuning caused it or it is harness/environment is unproven — Jenkins never ran the tuned demo73 before this tick).

## Staging / webroot (unchanged — verified at final verify, EE 1372)
- No stamp commit, no NF_SHIP_EE change, no slot backup taken, nothing staged.
- Awsbox slot still the EE 1361 build: site/index.html sha256 `a5a884ee7776b65cf632af4b5a99d5515c7c3cbeaa78ceee181c4f48f1cf4150` (the EE 1363 fullUrl-patched copy), site/nova-fox-full.html sha256 `1bafbd8b2fba09dfbd88d196980bfb33426e571895e94702384eea92d56b276a`, NF_SHIP_EE:1361 ×1. Existing backups untouched (site.bak-ee1207, site.bak-ee1273-…, site.bak-ee1319-… ×2).
- Webroot recheck (hub-side curl https://fox.phext.io/): HTTP 200, sha256 a5a884ee… — still serving the EE 1361 build, exactly as before the tick. Webroot never written.
- No ship event → no install command for Will this tick.

## Evidence (this directory)
recon.out, land.out (first landing attempt + merge attempt), land2.out (conflict hunks, MR1 push, demo75 unit), trigger.out / trigger2.out (#60 / #61 triggers), poll.out / poll2.out (#60 / #61 results + FAIL lines), verify.out (final state), hub-*.sh / run-*.sh for every leg. Hub-side scratch (merged/conflicted world.js, unit/build logs, Jenkins consoles) under /tmp/nf-consumer-1369/ and /tmp/nf1369*-console.txt on aletheia-core.
