# TEST EE 1463–1465 — THE STRATUM (monster stream, demo92) — RESULT

TEST stage for THE STRATUM, tree builds/demo92 in ~/nf-repo on
aletheia-core (hub-side only; nothing run on this hatch VM except coordination).
Evidence files in this directory: recon.out, unit.out, trigger.out, poll.out,
console-excerpt.txt (copy of poll.out, which carries the console summary,
FAIL grep, stratum/monster greps, and tail), plus hub-*.sh / run-*.sh scripts.
Exactly ONE Jenkins trigger was made. No push, no stamp, no staging, no
code edits, no MERGE-READY, no consumer action.

EE range: start EE 1464 (recon hub time 2026-11-29T02:41:30-06:00;
directory/task named for the EE 1463 tick) – end EE 1465.

## 1. Recon verdict: PASS (all match — proceeded)
- Hub ~/nf-repo HEAD = `613185187a4939273710bc6f79c08d1fd0461ac8` — HEAD_MATCH
  (cleanup commit, atop build commit 6773936)
- Branch = `exo` — BRANCH_MATCH
- Tracked-dirty = 0 — DIRTY_MATCH (untracked only pre-existing builds/demo28/74/75/76 + hub-verify-ee1080-readonly.sh)
- origin/exo = `613185187a4939273710bc6f79c08d1fd0461ac8`, ls-remote agrees — ORIGIN_MATCH / LSREMOTE_MATCH
- demo92 index.html sha256 = `eacd0525b6cc90981115a8e9bae9539a4253635fdc3ea421d9e40a456502e725` — SHA_MATCH
- NF_SHIP_EE token: exactly 1 stamped occurrence, value `NF_SHIP_EE:1458` (producer stamp, unchanged, NOT re-stamped)
- REBASE-NEEDED grep in ~/nf-repo top-level *.md: count 0 (grep exit 1 = no matches)
- Jenkins nova-fox-e2e: lastBuild #87, result SUCCESS, nextBuildNumber 88 — matches expected baseline state
- Port check: 9582 FREE (also 9583–9586 free); PORT 9582 chosen for e2e
- Recon EE: 1464

## 2. Unit
- Command (hub-side): `cd ~/nf-repo/builds/demo92 && node test3.mjs`
- Exit code: 0
- Counts: **1644 passed, 0 failed** — matches expected 1644/0 (1607 demo91 baseline + 37 new)
- stratum: checks: **37 present, 37 ok** (`stratum_count=37`, `stratum_ok_count=37`) — all pinned items pass, including rise hash / trust-only rise, hp 3 stalker, stages [8,20], actions [guard,lunge,spit] base 6, spit range 11, solitary (no pack share/memory either direction), guard glance shared rule, snare standard factor, realm cap, phase 0 visible, carriable, scar naming Trust Fall.

## 3. E2E — Jenkins only (never ran cdp_test3.mjs directly)
- Job: `nova-fox-e2e`
- Trigger: POST buildWithParameters, HTTP 201, TREE=builds/demo92, HARNESS=cdp_test3.mjs, PORT=9582, auth as builders (token read hub-side from /root/ldap-credentials.txt; token value never recorded)
- Queue item / queue id: **697** (http://100.88.154.1:8080/queue/item/697/)
- Build number: **88**
- Final result: **SUCCESS**
- Duration: **366737 ms** (~6m 7s)
- E2E summary counts: **265 passed, 0 failed** (`E2E-SUMMARY: 265 passed, 0 failed`)
- Params verified on build: TREE builds/demo92, HARNESS cdp_test3.mjs, PORT 9582

## 4. Named failure set
- **Empty.** No FAIL lines in console (fail grep exit 1 = no matches).
- No new failure names vs lineage baseline 265 passed / 0 failed (Jenkins nova-fox-e2e #87 SUCCESS).
- Stratum-specific check: `grep -i stratum` on the e2e console returned no lines (stratum_grep_exit=1) — there are no stratum-named e2e checks and no stratum failures. Generic monster lines present are all `ok` (near monster crossed, far monster stayed home, monster contact drops HP).

## 5. TEST verdict: GREEN
- Unit 1644/0 fully green AND Jenkins #88 SUCCESS with 265/0 and no new failure names vs the 265/0 baseline (#87).
- **TEST verdict: GREEN**
