# TEST EE 1499 — THE WITHE (monster stream) — demo96 — RESULT

TEST stage only, hub-side only on aletheia-core in ~/nf-repo (wbic16/nova-fox@exo).
No build/edit, no stamp, no staging, no merge/push, no awsbox contact.
E2E via Jenkins only — cdp_test3.mjs was never run directly.
Evidence dir: ~/workspace/nova-fox-restructure/test-ee1499-withe/
Evidence files: verify.out, trigger.out, poll.out; hub-verify.sh / hub-trigger.sh / hub-poll.sh / run.sh are the exact scripts used (token value never recorded; only TOKEN_LEN:34 in trigger.out).

## 1. Hub verification (verify.out, hub 2026-11-29T06:43:15-06:00, EE_NOW=1498 at verify; task tick EE 1499)
- Fetch exit 0; branch exo.
- HEAD == origin/exo == ls-remote == `2534bfef98af0fa06649786043af8390b479f1fe` ("demo96: THE WITHE — build, unit 1736/0") — MATCH.
- Tracked dirty: **0** (untracked only: pre-existing demo28/74/75/76, hub-verify script).
- builds/demo96 present — MATCH.
- demo96 index.html: **6,266,989 bytes**, sha256 `09fd4595155197a08b4731da5a198eed8b2a5af1ed904a8447085f387c908e46` — MATCH to expected.
- `NF_SHIP_EE:1494` exactly **once** in demo96 index.html — MATCH (producer tree, unstamped).
- No mismatches.
- REBASE-NEEDED: grep across top-level *.md in ~/nf-repo — total **0**.

## 2. Unit (hub-side, builds/demo96, in verify.out)
- Command: `node test3.mjs`
- Result: **1736 passed, 0 failed**, exit code **0** — fully green, matching BUILD's expected counts. Includes **39 withe: checks**, all ok.

## 3. Jenkins e2e (Jenkins only, via REST, hub-side)
- Job: **nova-fox-e2e**, build **#98**, queue item **717**, trigger HTTP **201**.
- Auth: as `builders`, token read hub-side from `builders_api_token:` in /root/ldap-credentials.txt (token value never recorded; TOKEN_LEN:34).
- Jenkins base: `http://100.88.154.1:8080` (same base hub-japi.sh uses, per prior tick pattern).
- Params: TREE=builds/demo96, HARNESS=cdp_test3.mjs, PORT=**9594** (verified FREE in verify.out for 9594–9610, and re-verified FREE in trigger.out before trigger).
- Final result: **SUCCESS**, duration **321,711 ms**.
- E2E-SUMMARY: **265 passed, 0 failed**.
- FAIL failure names: **none** (grep FAIL returned no lines, exit 1 in poll.out).

## 4. Baseline comparison
- Lineage baseline: Jenkins #97, **265 passed / 0 failed**, empty failure set.
- This run (#98): **265 passed / 0 failed** — identical counts, FAIL name list empty.
- **No new failure names — PASS.**

## Verdict

**TEST: GREEN**

- Hub verification: all MATCH, tracked dirty 0, REBASE-NEEDED 0.
- Unit: 1736 passed / 0 failed, exit 0, including 39 withe: checks.
- Jenkins nova-fox-e2e #98: SUCCESS, 265 passed / 0 failed, duration 321,711 ms, queue 717, HTTP 201, PORT 9594.
- No new e2e failure names vs the #97 baseline (265/0).

Item is ready for MERGE-READY (producer) per the dev loop — that stage is the coordinator's/next tick's work, not done here.
