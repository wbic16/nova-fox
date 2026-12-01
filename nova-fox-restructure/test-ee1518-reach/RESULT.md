# TEST EE 1518 — THE REACH (monster stream) — demo98 — RESULT

TEST stage only, hub-side only on aletheia-core in ~/nf-repo (wbic16/nova-fox@exo).
No build/edit, no stamp, no staging, no merge/push, no awsbox contact.
E2E via Jenkins only — cdp_test3.mjs was never run directly.
Evidence dir: ~/workspace/nova-fox-restructure/test-ee1518-reach/
Evidence files: verify.out, trigger.out, poll.out; hub-verify.sh / hub-trigger.sh / hub-poll.sh / run.sh are the exact scripts used (token value never recorded; only TOKEN_LEN:34 in trigger.out).

## 1. Hub verification (verify.out, hub 2026-11-29T09:08:28-06:00, EE_NOW=1519)
- Fetch exit 0; branch exo.
- HEAD == origin/exo == ls-remote == `8226b6ff3ae8f955850fbed9aacb0e010e362751` ("demo98: THE REACH (monster stream) — build, unit 1814/0") — MATCH.
- Tracked dirty: **0** (untracked only: pre-existing demo28/74/75/76, hub-verify-ee1080-readonly.sh).
- builds/demo98 present — MATCH.
- demo98 index.html: **6,273,493 bytes**, sha256 `4ec8fe01eb9947e27e71af16423d3e83eb72fb8b9e5eef1a18edbc6deb2f009d` — MATCH to expected.
- `NF_SHIP_EE:1513` exactly **once** in demo98 index.html — MATCH (producer tree, unstamped).
- No mismatches.
- REBASE-NEEDED: grep across top-level *.md in ~/nf-repo — total **0**.
- Ports 9595–9615: all FREE in verify.out.

## 2. Unit (hub-side, builds/demo98, in verify.out)
- Command: `node test3.mjs`
- Result: **1814 passed, 0 failed**, exit code **0** — fully green, matching expected counts. Includes **39 reach: checks**, all ok.

## 3. Jenkins e2e (Jenkins only, via REST, hub-side)
- Job: **nova-fox-e2e**, build **#103**, queue item **729**, trigger HTTP **201**.
- Auth: as `builders`, token read hub-side from `builders_api_token:` in /root/ldap-credentials.txt (token value never recorded; TOKEN_LEN:34).
- Jenkins base: `http://100.88.154.1:8080` (same base hub-japi.sh uses, per prior tick pattern).
- Params: TREE=builds/demo98, HARNESS=cdp_test3.mjs, PORT=**9595** (verified FREE in verify.out for the full 9595–9615 range, and re-verified FREE in trigger.out before trigger — first free port selected).
- Final result: **SUCCESS**, duration **321,704 ms**.
- E2E-SUMMARY: **265 passed, 0 failed**.
- FAIL failure names: **none** (grep FAIL returned no lines, exit 1 in poll.out).

## 4. Baseline comparison
- Lineage baseline: Jenkins #102, **265 passed / 0 failed**, empty failure set.
- This run (#103): **265 passed / 0 failed** — identical counts, FAIL name list empty.
- **No new failure names — PASS.**

## Verdict

**TEST: GREEN**

- Hub verification: all MATCH, tracked dirty 0, REBASE-NEEDED 0.
- Unit: 1814 passed / 0 failed, exit 0, including 39 reach: checks.
- Jenkins nova-fox-e2e #103: SUCCESS, 265 passed / 0 failed, duration 321,704 ms, queue 729, HTTP 201, PORT 9595.
- No new e2e failure names vs the #102 baseline (265/0).

Item is ready for MERGE-READY (producer) per the dev loop — that stage is the coordinator's/next tick's work, not done here.
