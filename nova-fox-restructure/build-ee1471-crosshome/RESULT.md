# BUILD EE 1471 — `crossHomeToNova` second-call-site timeout follow-up (engine stream) — demo93 — RESULT

BUILD stage only, hub-side only on aletheia-core in ~/nf-repo (wbic16/nova-fox@exo).
No stamp, no staging, no merge, no force-push, no DEV-LOOP-LOG.md edit.
Design binding: EE 1470 entry + `design-ee1470-crosshome/RESULT.md` (§6–§8).
Evidence files in this dir: verify.out, recon2.out, probe.out (first, failed edit attempt — see Deviations),
probe2.out, commit-probe.out, trigger.out, poll.out, consolecheck.out, fix.out, commit-fix.out,
plus hub-*.sh / run.sh (exact scripts).

## Preconditions verified (verify.out, hub 2026-11-29T03:33:16-06:00, EE 1471)
- Fetch exit 0; branch exo; HEAD == origin/exo == ls-remote == `8b141318e70ed36cd82b3763e3b708e862e7df91` (demo92 stamp EE 1467) — MATCH.
- Tracked dirty: **0** (untracked only: pre-existing demo28/74/75/76, hub-verify script).
- builds/demo92 present; builds/demo93 absent — MATCH.
- demo92 cdp_test3.mjs sha256 `5534e33ee30156e5d1db4225fdbacd5a082c05adfe57625f011733b4bff8d127` — MATCH.
- demo92 index.html sha256 `4c72a82de74d3efe4dfa55b335048089698e0242dde4363cbe8c427d68b8c4fa`, exactly 1 × `NF_SHIP_EE:1467`.
- Recon (recon2.out): rift link id = `state.riftLink.id` (also `portalState().linkId`); state.rift carries {x, z, feetY, end};
  scheme = `state.scheme`; console handle `NOVA_FOX3.nfConsole` exports open()/close()/toggle()/isOpen() (game3.js L13207–13215).
  Port 9587 verified FREE before trigger (also 9588–9590 free).

## Step 1 — demo93 created
`cp -a builds/demo92 builds/demo93` hub-side. All edits ONLY in builds/demo93/cdp_test3.mjs.
game3.js untouched (sha256 in final tree `40f43ad2bd6f8abe90748f65c733a83c51aaea1bb08f858c4a80601bc18dbd4a`, identical to demo92);
test3.mjs untouched (`8d91907adc04896605e44c4efd42b96a3f45d76bfedd056e7bd6daf15cc71652`).

## Step 2 — Decisive probe (before any fix)
Probe implementation (cdp_test3.mjs only, probe2.out diff):
- `crossHomeSnap` extended, existing fields/behavior kept, adding: `consoleOpen` (nfConsole.isOpen()),
  `linkId` (state.riftLink.id), `scheme` (state.scheme), `ring` {x, z, feetY, end} from state.rift.
- New `posttune` snapshot per attempt, immediately after the 1-4-9 tune keys.
- New `midpoll` snapshot per attempt, once, ~5 s into the W-hold poll loop.
- No check condition, timing, or condition weakened/changed by the probe.
- node --check cdp_test3.mjs: OK. Unit hub-side in demo93: **1644 passed / 0 failed**.
- Probe commit pushed: `278383929f4fef6212b76ccd2705651708d53009` (whole demo93 tree, 910 files, 0 outside builds/demo93/), push 8b14131..2783839, exit 0, never forced.

Jenkins probe run (Jenkins only; cdp_test3.mjs never run directly):
- Job **nova-fox-e2e**, build **#90**, queue item 701, trigger HTTP 201, params TREE=builds/demo93, HARNESS=cdp_test3.mjs, PORT=9587, auth as builders (token read hub-side from /root/ldap-credentials.txt; value never recorded).
- Final result: **FAILURE**, duration 576,746 ms. E2E-SUMMARY: **247 passed, 18 failed** — probe evidence only, NOT the TEST verdict (see note below).

Probe evidence verbatim (poll.out; site 1 = first crossHome sequence, site 2 = second):
Site 1 (console closed):
```
.. crossHomeToNova attempt 1 start: {"realm":"ashfall","pos":{"x":8.5,"y":16,"z":8.5},"yaw":0,"pitch":0,"rift":false,"transit":false,"dead":false,"gravDir":1,"consoleOpen":false,"linkId":null,"scheme":"WASD","ring":null}
.. crossHomeToNova attempt 1 posttune: {"realm":"ashfall","pos":{"x":8.5,"y":16,"z":8.5},"yaw":0,"pitch":0,"rift":true,"transit":false,"dead":false,"gravDir":1,"consoleOpen":false,"linkId":11,"scheme":"WASD","ring":{"x":8.5,"z":5.1,"feetY":15,"end":"a"}}
.. crossHomeToNova attempt 1 midpoll: {"realm":"ashfall","pos":{"x":8.5,"y":16,"z":-2.92},"yaw":0,"pitch":0,"rift":true,"transit":true,"dead":false,"gravDir":1,"consoleOpen":false,"linkId":11,"scheme":"WASD","ring":{"x":8.5,"z":5.1,"feetY":15,"end":"a"}}
.. crossHomeToNova attempt 1 exit crossed=true reason=crossed: {"realm":"nova","pos":{"x":8.5,"y":18,"z":8.08},"yaw":0,"pitch":0,"rift":true,"transit":false,"dead":false,"gravDir":1,"consoleOpen":false,"linkId":11,"scheme":"WASD","ring":{"x":8.5,"z":11.9,"feetY":17,"end":"b"}}
```
Site 2 (console open; all 3 attempts identical in the decisive fields — attempt 1 shown in full, 2–3 verbatim in poll.out):
```
.. crossHomeToNova attempt 1 start: {"realm":"ashfall","pos":{"x":8.5,"y":16,"z":8.5},"yaw":0.873,"pitch":0,"rift":true,"transit":false,"dead":false,"gravDir":1,"consoleOpen":true,"linkId":12,"scheme":"WASD","ring":{"x":10.2,"z":11.44,"feetY":13,"end":"b"}}
.. crossHomeToNova attempt 1 posttune: {"realm":"ashfall","pos":{"x":8.5,"y":16,"z":8.5},"yaw":0.873,"pitch":0,"rift":true,"transit":false,"dead":false,"gravDir":1,"consoleOpen":true,"linkId":12,"scheme":"WASD","ring":{"x":10.2,"z":11.44,"feetY":13,"end":"b"}}
.. crossHomeToNova attempt 1 midpoll: {"realm":"ashfall","pos":{"x":8.5,"y":16,"z":8.5},"yaw":0.873,"pitch":0,"rift":true,"transit":false,"dead":false,"gravDir":1,"consoleOpen":true,"linkId":12,"scheme":"WASD","ring":{"x":10.2,"z":11.44,"feetY":13,"end":"b"}}
.. crossHomeToNova attempt 1 exit crossed=false reason=timeout: {"realm":"ashfall","pos":{"x":8.5,"y":16,"z":8.5},"yaw":0.873,"pitch":0,"rift":true,"transit":false,"dead":false,"gravDir":1,"consoleOpen":true,"linkId":12,"scheme":"WASD","ring":{"x":10.2,"z":11.44,"feetY":13,"end":"b"}}
```
Attempts 2 and 3 at site 2: start/posttune/midpoll/exit all `consoleOpen:true, linkId:12, scheme:"WASD"`, pos {8.5,16,8.5} at every sample, all `exit crossed=false reason=timeout` (poll.out lines for attempts 2–3 verbatim).
Snapshot counts in probe run: start=4, posttune=4, midpoll=4, exit=4, failed-retrying=3 (site 1: 1 attempt crossed; site 2: 3 attempts timed out).

### Verdict: CONFIRMED — candidate 1 (console capture)
All three §7 predictions hold exactly:
(i) `consoleOpen` true at site 2, false at site 1;
(ii) rift link id unchanged after the 1-4-9 tune at site 2 (12 → 12 at posttune, still 12 at exit — the standing leftover door, never replaced), while at site 1 the tune opened a new link (null → 11);
(iii) mid-poll pos at site 2 still {8.5, 16, 8.5} with scheme WASD, while site 1's mid-poll pos had already displaced to z=-2.92 in transit.
Candidate 1 is NOT falsified; Step 3 proceeded. No game code was touched.

Probe-run failure note (plain, per brief): Jenkins #90 ended 247 passed / 18 failed. All 18 FAIL lines sit at console lines 59–195, BEFORE the first crossHome execution (line 208) — the first is an early `walkThroughRift` timeout ("walking through the rift crosses to Ashfall Haven") followed by its guide-beat/touch cascade (consolecheck.out). The probe code executes only inside crossHomeToNova, first called after those legs, and site 1 crossed on attempt 1 in this same run. These counts are probe evidence only, not a TEST verdict; the TEST tick's Jenkins run on the fixed tree is the verdict run.

## Step 3 — Fix (probe confirmed; harness-first, cdp_test3.mjs only)
Per EE 1470 fix shape A, variant (a) via the exported console handle:
- On entry to `crossHomeToNova` (after the already-in-Nova early-out, which is untouched and returns before any console handling): read `nfConsole.isOpen()`; if open, `nfConsole.close()` + 200 ms settle, with a `..` diagnostic log line.
- The attempt loop is wrapped in try/finally: the finally block re-opens the console (`nfConsole.open()` + settle + log) if it was open on entry and is not open at return — so EVERY return path (crossed return, exhausted-retries return, and exception propagation) restores the console state, and later console legs are unaffected.
- Probe snapshot fields (consoleOpen/linkId/scheme/ring, posttune, midpoll) kept — they are the TEST acceptance evidence.
- NOT changed: game code (capture behavior untouched), any check name/assertion/condition, the "console: typing never reaches the game" and Backquote open/close checks, crossHome's own conditions (30 s poll, folded window 4–10 s, dead abort, 3 attempts).
- node --check cdp_test3.mjs: OK. Unit hub-side in demo93 after fix: **1644 passed / 0 failed**.
- Fix commit pushed: `039e1b995a7ad11b436679f67ffdaca5c56eaaf1` — 1 file changed, 22 insertions(+) (cdp_test3.mjs only), push 2783839..039e1b9, exit 0, never forced. Final HEAD == ls-remote == 039e1b9, tracked dirty 0.
- NO second Jenkins trigger was made — the full e2e verdict belongs to the TEST tick. **The fix is unverified by e2e until TEST** (the only e2e run, #90, was pre-fix probe evidence).

## Diffstat / index / stamp (final tree)
- demo93 vs demo92: exactly ONE file differs — cdp_test3.mjs (probe + fix). Final cdp_test3.mjs sha256 `dda24d3ef12d0c3ad768fbe95be52126a6cc6b412e808d562aece6793968aa4a`.
- index.html sha256 `4c72a82de74d3efe4dfa55b335048089698e0242dde4363cbe8c427d68b8c4fa` (identical to demo92), with `NF_SHIP_EE:1467` exactly once, unchanged. No stamp applied, no staging.

## Commits + pushes
- Probe: `278383929f4fef6212b76ccd2705651708d53009` — push 8b14131..2783839 exo, exit 0.
- Fix: `039e1b995a7ad11b436679f67ffdaca5c56eaaf1` — push 2783839..039e1b9 exo, exit 0.
- Neither push forced. Unit counts: probe run 1644/0, fix run 1644/0.

## Deviations
- First probe script (hub-probe.sh / probe.out) failed its second edit assertion (the 1-4-9 key sequence occurs twice in the file; count was 2, python aborted before writing, so demo93 was left an unmodified copy and its unit run there is just the demo92 baseline 1644/0). Corrected in hub-probe2.sh by anchoring the edit on the unique start-snapshot line and recreating demo93 from scratch; probe2.out is the operative probe evidence. No other deviation.
- Probe Jenkins #90's 18 pre-crossHome failures (above) are recorded plainly; they are not absorbed and not charged to this item by BUILD — TEST should compare its run's failure names against both the 265/0 lineage baseline and this probe run's set.
- Rulings preserved: Lance dormant, token (n)/(o) draft behavior, $6 Gumroad only. No DEV-LOOP-LOG.md edit (coordinator writes the log entry from this RESULT).
