# TEST EE 1526 — THE PALE (monster stream) — demo99 — RESULT

TEST stage only, hub-side only on aletheia-core in ~/nf-repo (wbic16/nova-fox@exo).
No build/edit, no stamp, no staging, no merge/push, no awsbox contact.
E2E via Jenkins only — cdp_test3.mjs was never run directly.
Evidence dir: ~/workspace/nova-fox-restructure/test-ee1526-pale/
Evidence files: verify.out, trigger.out, poll.out; hub-verify.sh / hub-trigger.sh / hub-poll.sh / run.sh are the exact scripts used (token value never recorded; only TOKEN_LEN:34 in trigger.out).

## 1. Hub verification (verify.out, hub 2026-11-29T09:59:03-06:00, EE_NOW=1526)
- Fetch exit 0; branch exo.
- HEAD == origin/exo == ls-remote == `e334234c2761bbe49d136b9f175b6b78e14b6fc5` ("demo99: THE PALE (monster stream) — build, unit 1853/0") — MATCH.
- Tracked dirty: **0** (untracked only: pre-existing demo28/74/75/76, hub-verify-ee1080-readonly.sh).
- builds/demo99 present — MATCH.
- demo99 index.html: **6,276,820 bytes**, sha256 `866058b34e892f8b17316612aeae51d07567ca5b2f6c10b6310f3b83a60957e3` — MATCH to expected.
- `NF_SHIP_EE:1522` exactly **once** in demo99 index.html — MATCH (producer tree, unstamped).
- No mismatches.
- REBASE-NEEDED: grep across top-level *.md in ~/nf-repo — total **0**.
- Ports 9595–9615: all FREE in verify.out.

## 2. Unit (hub-side, builds/demo99, in verify.out)
- Command: `node test3.mjs`
- Result: **1853 passed, 0 failed**, exit code **0** — fully green, matching expected counts. Includes **39 pale: checks**, all ok.

## 3. Jenkins e2e (Jenkins only, via REST, hub-side)
- Job: **nova-fox-e2e**, build **#105**, queue item **735**, trigger HTTP **201**.
- Auth: as `builders`, token read hub-side from `builders_api_token:` in /root/ldap-credentials.txt (token value never recorded; TOKEN_LEN:34).
- Jenkins base: `http://100.88.154.1:8080` (same base hub-japi.sh uses, per prior tick pattern).
- Params: TREE=builds/demo99, HARNESS=cdp_test3.mjs, PORT=**9595** (verified FREE in verify.out for the full 9595–9615 range, and re-verified FREE in trigger.out before trigger — first free port selected).
- Final result: **SUCCESS**, duration **321,693 ms**.
- E2E-SUMMARY: **265 passed, 0 failed**.
- FAIL failure names: **none** (grep FAIL returned no lines, exit 1 in poll.out).

## 4. Baseline comparison
- Lineage baseline: Jenkins #104, **265 passed / 0 failed**, empty failure set.
- This run (#105): **265 passed / 0 failed** — identical counts, FAIL name list empty.
- **No new failure names — PASS.**

## Verdict

**TEST: GREEN**

- Hub verification: all MATCH, tracked dirty 0, REBASE-NEEDED 0.
- Unit: 1853 passed / 0 failed, exit 0, including 39 pale: checks.
- Jenkins nova-fox-e2e #105: SUCCESS, 265 passed / 0 failed, duration 321,693 ms, queue 735, HTTP 201, PORT 9595.
- No new e2e failure names vs the #104 baseline (265/0).

Item is ready for MERGE-READY (producer) per the dev loop — that stage is the coordinator's/next tick's work, not done here.
