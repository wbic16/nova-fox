# Consumer EE1401 (run EE 1401–1402) — RESULT: GATE FAIL → NOTHING STAGED, NOTHING PUSHED

## Verdict
**GATE FAIL.** Unit green, but Jenkins e2e #72 FAILED with 8 failed names — all NEW vs the 265/0 lineage baseline (empty failure set). Per the Consumer Gate Standard (EE 1088) the failure is charged to the consumer build (demo80), NOT to the merged features. No stamp, no push, no staging. The landing + build commits exist ONLY locally on the hub (see §5).

## 1. Recon (hub-side, aletheia-core) — PASS (recon.out)
- ~/nf-repo HEAD == origin/exo == ls-remote == `9b41c256db8159f1dd8ba7be5f439fcadcf98a4c` (demo79 commit) — exactly as the coordinator stated; head had NOT moved. Tracked-dirty 0 (untracked demo28/74/75/76 + one hub script, pre-existing, untouched).
- builds/demo78 and builds/demo79 present; builds/demo80 did NOT exist (next free tree = demo80, confirmed).
- ~/nf-workshop HEAD == `00a1f638b432c11b46246c5381a076700976d544` on branch portal-168-workshop, as stated.
- demo79 cdp_test3.mjs sha256 = `674bfa2fadebd7b5f440e3475e3735a0c88e10d0dc2d57fdae24b6abdfdb2878` (matches the log's 674bfa2f…).
- Workshop demo78 cdp_test3.mjs sha256 = ab5eaea3… == demo77's — cdp confirmed NOT part of the Workshop delta. Workshop lite.html (a993a6b9…) byte-identical to repo demo78's — correctly excluded.
- Jenkins nova-fox-e2e idle (busyExecutors 0, queue 0, last build #71, next 72); port 9552 free (9551 was demo77's; 9552 chosen for demo80).
- Awsbox staging at recon: EE 1390 build (site/index.html 80ffbbf3…, 1 × NF_SHIP_EE:1390); webroot index a5a884ee…, full 1bafbd8b….

## 2. Landing — Workshop 6-file tree delta into builds/demo78 — CLEAN (land.out)
Copied from ~/nf-workshop/builds/demo78, hash-verified per file (workshop == repo after copy):
- world.js `476b65492be0989aae8aa28f59a03925127a23a43edbf1ed8f2565defed1d30c`
- game3.js `9013e27502d421babeac5686cec2561b0cb4f06a741f0ce6d7717326b4f9a2fb`
- page3.html `196d4897e0d7dfb511943a406fde6ed381ecf9267ea898e03b50e40509c1938f`
- test3.mjs `65900e8f5c3abea20c09a805240f8dce9ab71678dc4d75359f935a9352f53c22`
- index.html `c7ecaa2c11408a485a3ce7ea534608b23224e1e1248c8f3beed395699c8f92cc`
- _built_module3.mjs `2f87c250a3fe233cc10fbe72adb3aaec8342cad9b8a72c280013f6ecb6f6ec9d`

Exactly those 6 files changed, nothing else. Landing commit (LOCAL ONLY, not pushed): **db210fb8aa7ae063897861a52aa981f1a44524f0** "demo78: consumer landing of portal 168 Workshop tree delta (00a1f63, EE 1395 MR)" — 6 files, +989/−69. No REBASE-NEEDED: the delta landing path was clean, as the MR's stack note specified. The whole 00a1f63 commit was never cherry-picked.

## 3. Consumer build tree — builds/demo80 (land.out)
- `cp -a` of the landed demo78 → demo80, then demo80/cdp_test3.mjs overwritten with demo79's: sha256 `674bfa2fadebd7b5f440e3475e3735a0c88e10d0dc2d57fdae24b6abdfdb2878` (verified). `diff -rq demo78 demo80` = cdp_test3.mjs only. demo80 index.html still carries exactly 1 × NF_SHIP_EE:1390 (unstamped, correct pre-gate).
- Build commit (LOCAL ONLY, not pushed): **05bce49c33895edc72bf42ab0d49fe25b89c9870** "demo80: consumer build tree = landed demo78 (Workshop) + demo79 cdp_test3.mjs (#24)".

## 4. Gates (Consumer Gate Standard EE 1088) — FAIL (gates.out, poll.out)
- (a) Unit hub-side, builds/demo80: `node test3.mjs` exit 0 — **1373 passed, 0 failed** (exactly the expected Workshop count: 1350 base + 23 net new).
- (b) E2E via Jenkins ONLY (cdp_test3.mjs never run directly): job **nova-fox-e2e**, build **#72**, queue item **663**, triggered ONCE via REST as builders (token read hub-side from /root/ldap-credentials.txt, never printed/logged, length 34; HTTP 201), params TREE=builds/demo80, HARNESS=cdp_test3.mjs, PORT=9552. Duration **456,741 ms**, result **FAILURE**. E2E-SUMMARY: **198 passed, 8 failed** (the run aborted early on a CDP timeout, so only 206 of the lineage's 265 checks reported).
- Failed names, verbatim (ALL new vs the 265/0 baseline's empty set):
  1. `fox vision: the deep room is the Hall`
  2. `fox vision: N inside the Hall wakes the sense`
  3. `fox vision: the Keeper stands revealed in a dark phase`
  4. `fox vision: the revealed Keeper lights up in the view`
  5. `console: veer probe crosses to Ashfall Haven (the carve)` — detail: "PASS crossed to Nova Prime in 5.3s; closest approach 0.754 of a 1.467 disc."
  6. `console: slope probe crosses on a standable rise (the carve)` — detail: "the two gates, measured: distance 2.200 vs trigger 1.118 — NOT met · height |dy| 3.01 vs 2.4 — NOT met."
  7. `console: slope probe tells no pre-carve story (height gate met, no anchoring story)` — same gate detail as #6.
  8. `harness error: CDP timeout: no response to Runtime.evaluate (id 2482) within 30s`
- (c) Verdict: **FAIL** — 8 new failure names. No re-run was made (the trigger-once discipline stands; diagnosis is a later producer/consumer tick's work, not this window's).

## 5. Ship / push / stage — NONE (verify-fail.out)
- No NF_SHIP_EE stamp was made (gates failed first). No ship EE, no stamp commit.
- **Pushed: NOTHING.** Read-back at EE 1402: local hub HEAD = 05bce49 (demo80 commit, atop landing db210fb), but origin/exo == ls-remote == `9b41c256db8159f1dd8ba7be5f439fcadcf98a4c` — the landing and build commits remain hub-local only, exactly as the gate-fail rule requires. A later consumer window can re-attempt from these local commits or re-land; nothing on exo changed.
- **Staged: NOTHING.** Awsbox slot after the run is byte-identical to recon: site/index.html 80ffbbf3a4e60704e79ea31c649f06d46ec078035afa8ca4d9cbf9c616500811, site/nova-fox-full.html 38eebf39618291f09853dd09b8232868293125e567eab525d312224985720b3f, assets/ still tops out at 1390 (no new assets dir).
- **Webroot NOT touched** (before == after): /sites/web/fox.phext.io/index.html a5a884ee7776b65cf632af4b5a99d5515c7c3cbeaa78ceee181c4f48f1cf4150, nova-fox-full.html 1bafbd8b2fba09dfbd88d196980bfb33426e571895e94702384eea92d56b276a, webroot assets/ still has no 1390+ directory beyond its prior state. No install command for Will — nothing shipped.

## 6. Ship status of the two features — NEITHER SHIPPED
- Portal code 168: The Workshop (EE 1395 MR): landed cleanly into demo78 (local commit db210fb) and carried by demo80, unit 1373/0 — but NOT shipped: the consumer build carrying it failed its e2e gate. NOT marked REBASE-NEEDED (its landing was clean; the gate failure is charged to the build).
- #24 harness hardening (EE 1400–1401 MR): its exact cdp_test3.mjs (674bfa2f…) was carried by demo80 and its own Jenkins #71 evidence (265/0 on demo79) stands — but NOT shipped, same reason.

## 7. Deviations / notes
- The e2e failure pattern (fox-vision Hall/Keeper ×4, carve probes ×3, then a CDP timeout abort) is recorded verbatim above for the next tick's diagnosis; this window made no attempt to attribute it to either feature — per the gate standard it is charged to the build.
- demo77 (staged) and every staged/live tree were never edited. No force-push, no PR merge, no webroot write, no credential value recorded (token length 34 only).

## Evidence files (this directory)
recon.out, land.out, gates.out, poll.out, verify-fail.out, hub-*.sh, run-*.sh. Hub-side: /tmp/e2e72-console.txt, /tmp/unit-ee1401.log on aletheia-core.
