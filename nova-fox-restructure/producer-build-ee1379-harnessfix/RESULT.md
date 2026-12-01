# PRODUCER BUILD — harness-only touch-crossing fix — EE 1379 (2026-11-28)

Producer BUILD tick implementing the fix specified in the EE 1376 diagnosis
(`~/workspace/nova-fox-restructure/producer-diagnosis-ee1376-touchflip/RESULT.md` §6).
Executed hub-side on aletheia-core only. **No game code changed, no push to exo,
no NF_SHIP_EE stamp, no awsbox staging, no force anything, exactly one Jenkins trigger.**

## Verdict

**FIX VERIFIED.** Jenkins nova-fox-e2e **#64: SUCCESS — 265 passed / 0 failed**
(the full lineage-baseline count, matching the last all-green run #59).
All five touch names pass, and even the known ladder-trio flake did not appear.
The diagnosis is confirmed: the failure was the harness's blind crossing, not the game.

## 1. Hub state verified first

- `~/nf-repo` after `git fetch origin`: **HEAD == origin/exo ==
  b6550d4b5654bd8238f2515023a47e3f33a00c7d** — exactly as briefed (verify.out).
- `~/nf-flicker`: branch `flicker-build` at `e648ae6c41e7d969045ca5c8f06cd310e884ece8`, clean.
- `~/nf-repo` status: only pre-existing untracked trees (demo28/demo74/demo75) — untouched.

## 2. Placement decision (recorded reasoning)

- **The fix lands in `builds/demo73/cdp_test3.mjs`** — the tracked tuned tree on the exo
  head, and the exact tree Jenkins #63 re-gated and failed on. The consumer re-gates
  from the exo head, so the harness delta must sit on that head's tree as a
  single-file producer delta the consumer can land.
- Implemented in a **producer worktree `~/nf-harnessfix`, branch
  `harness-touchfix-ee1379`**, off b6550d4 (the ~/nf-partnames pattern). `~/nf-repo`'s
  own demo73 checkout was never edited.
- **Jenkins placement:** Jenkins serves `~/nf-repo/<TREE>`, so the fixed tree was
  placed as a copy at **`~/nf-repo/builds/demo76`** (next free tree number after
  demo74 Flicker / demo75 consumer), verified **byte-identical** to the worktree's
  fixed demo73 (`diff -rq` empty; cdp_test3.mjs sha256
  `16e9af77ac8e3f0da9ec7f75729e355d299ec5e9156b32f0b5e85276ed311786` at both ends) —
  the same placed-copy method as demo74/demo75 in prior ticks.
- **Flicker tree NOT edited — flag for the consumer:** `builds/demo74/cdp_test3.mjs`
  in ~/nf-flicker is byte-identical to the *unfixed* harness (sha256
  `205d5f66faedfd286004b76fb49d490379cdf656064af03711f531a8713aed78`, same as unfixed
  demo73). The Flicker MR's delta is a whole-tree addition of demo74, so if the
  consumer re-gates demo74 as-is it will still carry the unfixed harness. The
  consumer build tree for the re-gate must take this commit's one-file harness
  delta into its `cdp_test3.mjs` (it is tree-path-independent: the same patch
  applies to demo74's file, which is currently byte-identical to the file this
  patch was made against). No producer edit to demo74 was made, per brief.

## 3. The fix (exactly §6)

In `builds/demo73/cdp_test3.mjs`, touch section preamble (was lines ~1369–1377):
the bare `key 1/4/9 + walkThroughRift("ashfall")` is replaced by a loop mirroring
`crossHomeToNova`'s discipline faithfully (same structure, same constants):

- up to 3 attempts; each attempt: `NOVA_FOX3.teleportTo(8, 8)` (Nova's Arrival
  meadow), settle `sleep(300)`, play `1`–`4`–`9`, then hold W with a manual poll
  (250 ms) for `state.realm === 'ashfall'` with ~30 s per-attempt patience;
- early abort of an attempt on `!!state.dead`, or on a folded rift
  (`!state.rift && !state.transit`) in the >4 s and <10 s window — the exact
  early-abort expression crossHomeToNova uses;
- W released after every attempt; a failed attempt logs
  `.. touch crossing attempt N failed; retrying`;
- an explanatory comment block citing the EE 1376 diagnosis is included.

Delta: **1 file, +40/−4** (`builds/demo73/cdp_test3.mjs` only).
`world.js` / `game3.js` hashes in the fixed tree are identical to the tuned tree
(world.js `9e7ffe84…`, game3.js `cb48d976…`) — no game code touched.
No check name or assertion changed: the following
`check("the touch tests cross to Ashfall …")` and all flip/correction legs are
byte-untouched. `node --check cdp_test3.mjs` passes.

In the #64 run there were **no** "touch crossing attempt … failed" log lines and
no timeout lines — the crossing landed on the first attempt from the controlled
Arrival start.

## 4. Commit (MERGE REQUEST artifact — producer, local only)

- **Commit: `b6a97195e142112c19899dd923748dbadd05690c`**
- Branch: `harness-touchfix-ee1379` in worktree `~/nf-harnessfix`
- Parent: `b6550d4b5654bd8238f2515023a47e3f33a00c7d` (current exo head, directly —
  no earlier-queued MR delta touches cdp_test3.mjs in demo73; the Flicker MR is a
  separate tree, demo74)
- **NOT pushed** (branch has no upstream; `~/nf-repo` HEAD verified still b6550d4
  after all work). No stamp, no staging.

## 5. Unit (hub-side)

`node test3.mjs` in `~/nf-harnessfix/builds/demo73`: **1314 passed, 0 failed**,
exit 0 — exactly the tuned tree's expected count (unit-commit.out).

## 6. E2E via Jenkins ONLY (exactly one trigger)

- Trigger: builders-token REST hub-side (token read from
  `builders_api_token:` in /root/ldap-credentials.txt — note: on this tick the
  read required sudo; a plain read returns empty and Jenkins answers 401),
  POST buildWithParameters → **HTTP 201, queue item 647**.
- **Build: nova-fox-e2e #64** — TREE=builds/demo76, PORT=9536, HARNESS=cdp_test3.mjs.
- **Result: SUCCESS, 265 passed / 0 failed, duration 366,704 ms.**
- The five touch names, all `ok` in #64 console (hub /tmp/nf1379-console64.txt):
  - `the touch tests cross to Ashfall (a fresh realm for the flip button)` — ok
  - `touch: the flip button turns down upside down` — ok
  - `touch: the fox lands on the new ceiling` — ok
  - `touch: the correction window stands open over the fox's own fresh shift` — ok
  - `touch: a second flip is refused — the realm's shift is spent for today (demo10)` — ok
- Failed check names: **none.** The known ladder trio also passed this run.

Process note (not a Jenkins defect): my first poll script read the token without
sudo, got 401s, and its SSH session was killed at ~13 min; a follow-up status
script with the sudo token read retrieved #64's finished result and console
cleanly. The build itself was unaffected and was triggered exactly once.

## 7. Next tick

**CONSUMER RE-GATE.** This harness MR (b6a9719, demo73/cdp_test3.mjs only) is
merge-ready and green; the Flicker MR (e648ae6) stays queued behind it in log
order. The consumer should land b6a9719's delta on exo, carry the same harness
delta into the consumer build tree's cdp_test3.mjs (see §2 Flicker flag if the
build tree derives from demo74), produce one build from the merged head
(b6550d4 + harness fix + Flicker), and re-gate under the Consumer Gate Standard.
Diagnosis does **not** reopen — the controlled-Arrival crossing passed first try.

## Evidence in this directory

verify.out (hub HEAD/origin/worktrees/flicker), extract.out (walkThroughRift /
crossHomeToNova / touch preamble source), worktree.out (worktree creation +
Flicker delta: whole demo74 tree vs b6550d4), apply.out (patch + diff + hashes),
unit-commit.out (syntax, unit 1314/0, commit), place-trigger.out (byte-identical
copy, queue 647 → build 64), status64b.out + consolebits.out (build #64 SUCCESS
265/0, touch lines, parameters). Hub-side: /tmp/nf1379-console64.txt,
/tmp/nf1379-b64.json, /tmp/nf1379-unit.log.
