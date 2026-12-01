# TEST EE 1455 — contact-noise fix (demo91) — RESULT

TEST stage for the contact-noise fix, tree builds/demo91 in ~/nf-repo on
aletheia-core (hub-side only; nothing run on this hatch VM except coordination).
Evidence files in this directory: recon.out, unit.out, trigger.out, poll.out,
console-excerpt.txt (copy of poll.out, which carries the console summary,
FAIL grep, contact-noise grep, and tail), plus hub-*.sh / run-*.sh scripts.
Exactly ONE Jenkins trigger was made. No push, no stamp, no staging, no
code edits.

## 1. Recon verdict: PASS (all match — proceeded)
- Hub ~/nf-repo HEAD = `c6cd3b2cc183ea1c5d1d475af540444ef7c0081a` — HEAD_MATCH
  (expected c6cd3b2..., atop 0b32d02)
- Branch = `exo` — BRANCH_MATCH
- Tracked-dirty = 0 — DIRTY_MATCH (untracked only pre-existing builds/demo28/74/75/76 + hub-verify-ee1080-readonly.sh)
- origin/exo = `d80111da4e06dc61d92b0033f3c1f063c6542b24` (ls-remote agrees) — NOT pushed, as expected
- demo91 index.html sha256 = `50fb247b49b297c197646831ca6438442bec95d7cf3f3736f2767f363353c052` — SHA_MATCH
- NF_SHIP_EE token: exactly 1 stamped occurrence, value `NF_SHIP_EE:1440` (inherited, NOT re-stamped)
- Port check: 9582 FREE (also 9583–9586 free); PORT 9582 chosen for e2e
- Recon EE: 1455 (2026-11-29T01:39:48-06:00 hub time)

## 2. Unit
- Command (hub-side): `cd ~/nf-repo/builds/demo91 && node test3.mjs`
- Exit code: 0
- Counts: **1607 passed, 0 failed** — matches expected 1607/0
- Both new EE 1453 pins shown `ok`:
  - `F-GAME-44 (EE 1453) (b): exact overlap (offset 0,0) counts as front — the dwell runs and the hit lands`
  - `F-GAME-44 (EE 1453) (b): near-zero behind offset (< 0.1 units) counts as front — the dwell runs`

## 3. E2E — Jenkins only (never ran cdp_test3.mjs directly)
- Job: `nova-fox-e2e`
- Trigger: POST buildWithParameters, HTTP 201, TREE=builds/demo91, HARNESS=cdp_test3.mjs, PORT=9582, auth as builders (token read hub-side from /root/ldap-credentials.txt; token value never recorded)
- Queue item / queue id: **691** (http://100.88.154.1:8080/queue/item/691/)
- Build number: **86**
- Final result: **SUCCESS**
- Duration: **396812 ms** (~6m 37s)
- E2E summary counts: **265 passed, 0 failed** (`E2E-SUMMARY: 265 passed, 0 failed`)
- Params verified on build: TREE builds/demo91, HARNESS cdp_test3.mjs, PORT 9582

## 4. Named failure set
- **Empty.** No FAIL lines in console (fail grep exit 1 = no matches).
- No new failure names vs lineage baseline 265/0 (Jenkins #82/#84).

## 5. Feedback #24 check
- **PASSED** — console line verbatim:
  `ok  the landed hit sounds the contact noise, not a voice (feedback #24)`
  (console line 115 in the captured console)
- This is the exact check that failed as the sole new name in Jenkins #85 on demo90 (264/1); it now passes on demo91.

## 6. TEST verdict: GREEN
- Unit 1607/0 AND e2e 265/0 with no new failure names vs the 265/0 baseline, and the #24 contact-noise check passed.
- **TEST verdict: GREEN**
