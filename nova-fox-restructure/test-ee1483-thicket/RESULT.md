# TEST EE 1483 — THE THICKET (monster stream) — demo94 — RESULT

TEST stage only, hub-side only on aletheia-core in ~/nf-repo (wbic16/nova-fox@exo).
No DEV-LOOP-LOG.md edit, no stamp, no staging, no merge, no push, no game-tree edit.
E2E via Jenkins only — cdp_test3.mjs was never run directly.
Evidence class: read-back (hub verify.out, unit.out, trigger.out, poll.out in this dir; hub-*.sh / run.sh are the exact scripts).
Evidence dir: ~/workspace/nova-fox-restructure/test-ee1483-thicket/
This is THE THICKET's FIRST test stage.

## 1. Hub verification (verify.out, hub 2026-11-29T04:49:19-06:00, EE 1482 at verify; task EE 1483)
- Fetch exit 0; branch exo.
- HEAD == origin/exo == ls-remote == `07965ff7449bb439004b035b0ac3e3a350223a30` — MATCH (expected THE THICKET cleanup commit).
- Parent in log: `1593c00 demo94: THE THICKET (monster stream) — build, unit 1683/0` — MATCH (build commit is parent).
- Tracked dirty: **0** (untracked only: pre-existing demo28/74/75/76, hub-verify-ee1080-readonly.sh).
- builds/demo94 present — MATCH.
- demo94 index.html sha256 `324794289c36a462419a33c636822197b9b2681e341b29cf50dfb057346a7846` — MATCH to expected.
- `NF_SHIP_EE:1477` exactly **once** in demo94 index.html — MATCH.
- No mismatches. Jenkins was triggered only after this verification passed.
- Note: the first verify ssh leg hit a broken-pipe disconnect after the unit start (verify.out ends at `===UNIT===` / broken pipe); hub-side unit file was then recovered / rerun via hub-unit.sh — see §2. All identity/hash/stamp checks had completed before the disconnect.

## 2. REBASE-NEEDED check
- Across top-level `*.md` in ~/nf-repo: **total 0** occurrences of `REBASE-NEEDED` (verify.out, python count `REBASE_NEEDED_TOTAL_TOPLEVEL_MD 0`; per-file counts all 0).

## 3. Unit (hub-side, builds/demo94, unit.out)
- Command: `node test3.mjs`
- Result: **1683 passed, 0 failed**, exit code **0** — fully green.
- Matches expected 1683 / 0 (1644 baseline + 39 thicket checks).

## 4. Jenkins e2e (Jenkins only, via REST, hub-side)
- Job: **nova-fox-e2e**, build **#93** (expected next, last was #92 SUCCESS — MATCH), queue item **707**, trigger HTTP **201**.
- Auth: as `builders`, token read hub-side from `builders_api_token:` in /root/ldap-credentials.txt (token value never recorded; length 34 in trigger.out only).
- Params: TREE=builds/demo94, HARNESS=cdp_test3.mjs, PORT=**9587** (verified FREE in verify.out for 9587–9595, and re-verified FREE in trigger.out before trigger).
- Final result: **SUCCESS**, duration **306,727 ms**.
- E2E-SUMMARY: **265 passed, 0 failed**.
- FAIL check names: **none** (grep FAIL returned no lines, exit 1 in poll.out).

## 5. Acceptance analysis
- Vs empty lineage baseline (265 passed / 0 failed, Jenkins #92): #93 is exactly **265 passed / 0 failed** — identical counts. FAIL name list is empty.
- **No new failure names.**

## Verdict

**TEST GREEN**

- Unit: 1683 passed / 0 failed, exit 0.
- Jenkins nova-fox-e2e #93: SUCCESS, 265 passed / 0 failed, duration 306,727 ms, queue 707, HTTP 201, PORT 9587.
- Hub HEAD / hash / stamp all matched expected values; REBASE-NEEDED total 0.
- This is THE THICKET's first TEST stage and it is GREEN — not a TEST failure.

Item is ready for MERGE-READY (producer) per the dev loop — that stage is the coordinator's/next tick's work, not done here.
