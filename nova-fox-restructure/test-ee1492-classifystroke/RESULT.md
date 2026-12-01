# TEST EE 1492 — `classifyStroke` closing-segment seam fix (engine stream) — demo95 — RESULT

TEST stage only, hub-side only on aletheia-core in ~/nf-repo (wbic16/nova-fox@exo).
No build/edit, no stamp, no staging, no merge/push, no awsbox contact.
E2E via Jenkins only — cdp_test3.mjs was never run directly.
Evidence dir: ~/workspace/nova-fox-restructure/test-ee1492-classifystroke/
Evidence files: verify.out, trigger.out, poll.out; hub-verify.sh / hub-trigger.sh / hub-poll.sh / run.sh are the exact scripts used (token value never recorded; only TOKEN_LEN:34 in trigger.out).

## 1. Hub verification (verify.out, hub 2026-11-29T05:53:08-06:00, EE_NOW=1491 at verify; task tick EE 1492)
- Fetch exit 0; branch exo.
- HEAD == origin/exo == ls-remote == `f4afc5951f2bc48752dacc995a801d423e654f30` — MATCH (expected feature/build commit).
- Tracked dirty: **0** (untracked only: pre-existing demo28/74/75/76, hub-verify script).
- builds/demo95 present — MATCH.
- demo95 index.html: **6,263,786 bytes**, sha256 `1fda39a6e93aa2d718ed7ced410845eb418497bf33fd372f393c987868d9d765` — MATCH to expected.
- `NF_SHIP_EE:1487` exactly **once** in demo95 index.html — MATCH (producer tree, unchanged).
- No mismatches.
- REBASE-NEEDED: grep across top-level *.md in ~/nf-repo (BUILD-QUEUE.md, JOY-BANTER-DRAFT-EMISE.md, JOY-BANTER.md, MR-ENTRY.md, README.md) — total **0**.

## 2. Unit (hub-side, builds/demo95, in verify.out)
- Command: `node test3.mjs`
- Result: **1697 passed, 0 failed**, exit code **0** — fully green, matching BUILD's expected counts. All 14 new classifyStroke seam pins pass.

## 3. Jenkins e2e (Jenkins only, via REST, hub-side)
- Job: **nova-fox-e2e**, build **#96**, queue item **713**, trigger HTTP **201**.
- Auth: as `builders`, token read hub-side from `builders_api_token:` in /root/ldap-credentials.txt (token value never recorded).
- Jenkins base: `http://100.88.154.1:8080` — confirmed as the base hub-japi.sh (/home/wbic16/hub-japi.sh) uses.
- Params: TREE=builds/demo95, HARNESS=cdp_test3.mjs, PORT=**9593** (verified FREE in verify.out for 9593–9602, and re-verified FREE in trigger.out before trigger). Parameter pattern confirmed against recent builds in trigger.out: #95 (TREE builds/demo95, HARNESS cdp_test3.mjs, PORT 9588, SUCCESS) and #93 (TREE builds/demo94, HARNESS cdp_test3.mjs, PORT 9587, SUCCESS).
- Final result: **SUCCESS**, duration **306,716 ms**.
- E2E-SUMMARY: **265 passed, 0 failed**.
- FAIL failure names: **none** (grep FAIL returned no lines, exit 1 in poll.out).

## 4. Baseline comparison
- Lineage baseline: Jenkins #95, **265 passed / 0 failed**.
- This run (#96): **265 passed / 0 failed** — identical counts, FAIL name list empty.
- **No new failure names — PASS.**

## Verdict

**TEST: GREEN**

- Hub verification: all MATCH, tracked dirty 0, REBASE-NEEDED 0.
- Unit: 1697 passed / 0 failed, exit 0.
- Jenkins nova-fox-e2e #96: SUCCESS, 265 passed / 0 failed, duration 306,716 ms, queue 713, HTTP 201, PORT 9593.
- No new e2e failure names vs the #95 baseline.

Item is ready for MERGE-READY (producer) per the dev loop — that stage is the coordinator's/next tick's work, not done here.
