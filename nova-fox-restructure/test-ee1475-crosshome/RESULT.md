# TEST EE ~1475 — `crossHomeToNova` second-call-site timeout follow-up (engine stream) — demo93 — RESULT

TEST stage only, hub-side only on aletheia-core in ~/nf-repo (wbic16/nova-fox@exo).
No DEV-LOOP-LOG.md edit, no stamp, no staging, no merge, no force-push.
E2E via Jenkins only — cdp_test3.mjs was never run directly.
Evidence class: read-back (hub verify.out, trigger.out, poll.out in this dir; hub-*.sh / run.sh are the exact scripts).
Evidence dir: ~/workspace/nova-fox-restructure/test-ee1475-crosshome/

## 1. Hub verification (verify.out, hub 2026-11-29T03:54:48-06:00, EE 1474 at verify; task EE ~1475)
- Fetch exit 0; branch exo.
- HEAD == origin/exo == ls-remote == `039e1b995a7ad11b436679f67ffdaca5c56eaaf1` — MATCH (expected fix commit).
- Tracked dirty: **0** (untracked only: pre-existing demo28/74/75/76, hub-verify script).
- builds/demo93 present — MATCH.
- demo93 index.html sha256 `4c72a82de74d3efe4dfa55b335048089698e0242dde4363cbe8c427d68b8c4fa` — MATCH to BUILD result.
- `NF_SHIP_EE:1467` exactly **once** in demo93 index.html — MATCH.
- demo93 cdp_test3.mjs sha256 `dda24d3ef12d0c3ad768fbe95be52126a6cc6b412e808d562aece6793968aa4a` — MATCH to BUILD result.
- No mismatches.

## 2. Unit (hub-side, builds/demo93, in verify.out)
- Command: `node test3.mjs`
- Result: **1644 passed, 0 failed**, exit code **0** — fully green.

## 3. Jenkins e2e (Jenkins only, via REST, hub-side)
- Job: **nova-fox-e2e**, build **#91**, queue item **703**, trigger HTTP **201**.
- Auth: as `builders`, token read hub-side from `builders_api_token:` in /root/ldap-credentials.txt (token value never recorded; length only in trigger.out).
- Params: TREE=builds/demo93, HARNESS=cdp_test3.mjs, PORT=**9587** (verified FREE in verify.out for 9587–9592, and re-verified FREE in trigger.out before trigger).
- Final result: **SUCCESS**, duration **321,703 ms**.
- E2E-SUMMARY: **265 passed, 0 failed**.
- FAIL check names: **none** (grep FAIL returned no lines, exit 1 in poll.out).

## 4. crossHomeToNova snapshot evidence (poll.out, Jenkins #91 console)

### Site 1 — first crossHomeToNova sequence (console closed, lines 196–203)
No console-close diagnostic before this sequence; all snapshots `consoleOpen:false`.
- attempt 1 start: realm ashfall, pos {8.5,16,8.5}, rift:true, linkId:12, scheme WASD
- attempt 1 posttune: linkId:13 (new link opened by tune), ring end a
- attempt 1 midpoll: pos {-96.09,17,-352.32}, realm ashfall
- attempt 1 exit: **crossed=false reason=timeout**, pos {-97.7,20,-354.7}
- attempt 1 failed; retrying
- attempt 2 start: rift:false, linkId:null
- attempt 2 posttune: rift:true, linkId:14
- attempt 2 exit: **crossed=true reason=crossed**, realm nova, pos {8.25,19,8.16}
Overall site 1: crossed (on attempt 2). No FAIL check resulted — e2e summary is 0 failed.

### Site 2 — second crossHomeToNova sequence (console open on entry — the fixed call site, lines 228–233)
- Diagnostic before start: `crossHomeToNova: console was open on entry - closed for the crossing, re-opens on return`
- attempt 1 start: realm ashfall, pos {8.5,16,8.5}, yaw 0.873, **consoleOpen:false** (after the fix closed it), linkId:15, scheme WASD, ring end b
- attempt 1 posttune: **linkId:16** (tune opened a NEW link, 15 → 16 — in #90 probe this stayed 12 → 12), ring end a
- attempt 1 midpoll: realm **nova**, pos {8.5,18.01,8.5}, consoleOpen:false, linkId:16
- attempt 1 exit: **crossed=true reason=crossed**, realm nova, pos {8.18,19,8.23}
- Diagnostic after: `crossHomeToNova: console re-opened on return (it was open on entry)`
Overall site 2: **crossed=true on attempt 1** — the timeout cause is eliminated as evidenced by the probe fields (console closed on entry, linkId advances at posttune, midpoll already in Nova).

### Additional (third) crossHomeToNova sequence (lines 235–239, for completeness)
Also console-open on entry (same diagnostic before/after), attempt 1 start consoleOpen:false linkId:17, posttune linkId:18, exit **crossed=true reason=crossed**, console re-opened on return.

Snapshot counts in #91: start=4, posttune=4, midpoll=2, exit=4, failed-retrying=1.

Contrast with #90 probe (BUILD): site 2 there had consoleOpen:true at every sample, linkId 12→12 at posttune, midpoll pos unchanged {8.5,16,8.5}, all 3 attempts exit crossed=false reason=timeout.

## 5. Acceptance analysis

### (a) vs empty lineage baseline 265/0
#91 is exactly **265 passed / 0 failed** — identical counts to baseline. FAIL name list is empty.
**No new failure names.**

### (b) vs Jenkins #90 probe run's 18-failure set
#90 FAIL names verbatim (from build-ee1471-crosshome/consolecheck.out):
1. walking through the rift crosses to Ashfall Haven
2. crossing applies Ashfall's own palette (feedback #27)
3. the Swift Charm is taken up in Ashfall
4. guide advances to the ashfall beat
5. guide reaches the hand-over (the taught loop is complete)
6. after the hand-over the guide waits on the fight, panel out of the way
7. guide advances to the mark beat (the mark that stays, staged)
8. guide advances to the gravity beat (its moment: a mark exists)
9. guide advances to the gesture beat
10. guide advances to the quest beat (every verb in hand)
11. guide reaches its closing beat
12. strike hint: the cap stands and names the assigned binding (WASD: F)
13. strike hint: reassigning the scheme re-letters the cap (AWEF: the click)
14. the guide retires when told to explore
15. touch: a world-owned probe point exists for the drag legs
16. touch: a drag on the world turns the fox
17. touch: a drawn triangle opens the bridge rift, and spends the arming
18. touch: an upward drag sounds the flute, and spends the arming

None of these 18 names appear as FAIL in #91 (there are no FAIL lines at all in #91). All 18 are absent / eliminated in this run. Note #90's 18 were pre-crossHome cascade failures recorded by BUILD as probe evidence, not charged to this item; the comparison is reported as requested regardless.

### (c) DESIGN EE1470 acceptance
- No new failure names vs baseline: **PASS** (0 failures).
- Site-2 snapshots show crossed=true / timeout cause eliminated: **PASS** (crossed=true on attempt 1, consoleOpen:false after fix-close, linkId 15→16 at posttune, midpoll in Nova, console re-opened on return).

## Verdict

**TEST: GREEN**

- Unit: 1644 passed / 0 failed, exit 0.
- Jenkins nova-fox-e2e #91: SUCCESS, 265 passed / 0 failed, duration 321,703 ms, queue 703, HTTP 201, PORT 9587.
- Site-2 crossHomeToNova crossed=true on attempt 1 with the console-capture cause eliminated per probe fields.
- This is not a TEST failure at all, so the first-TEST-failure question does not arise; for the record, BUILD's #90 was probe evidence, not a TEST failure, as instructed.

Item is ready for MERGE-READY (producer) per the dev loop — that stage is the coordinator's/next tick's work, not done here.
