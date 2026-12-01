# PRODUCER BUILD EE 1398 — #24 harness fix (demo79, cdp_test3.mjs only)

Item: "#24 harness hardening" (engine stream), BUILD stage answering the EE 1397 diagnosis
(verdict (b): harness/pacing artifact, harness-only fix owed). Scope exactly as diagnosed:
cdp_test3.mjs ONLY — no game code, no assertion changes, no #24 detail-string change.
No Jenkins triggered, no e2e run, nothing staged, no stamp (producer build only).
All execution hub-side on aletheia-core (~/nf-repo) via fleet-ssh.sh pattern scripts in this dir.

## Recon (hub-side, recon.out / recon2.out)
- `git ls-remote origin exo` = 92682420128ac7fb9410793a499fb5cd679754cf — matches the brief's expected head.
- After fetch: HEAD == origin/exo == 92682420128ac7fb9410793a499fb5cd679754cf (demo78 commit, EE 1394).
- Tracked tree clean: `git status --porcelain` showed only pre-existing untracked entries
  (builds/demo28/, demo74/, demo75/, demo76/, hub-verify-ee1080-readonly.sh) — no tracked modifications.
- builds/demo79 did not exist. demo78 index.html sha256 = 38eebf39… (matches brief), NF_SHIP_EE:1390 exactly once.

## Tree created
- `cp -a builds/demo78 builds/demo79` on the hub (copy_exit=0). demo77/demo78 untouched.

## Changes — builds/demo79/cdp_test3.mjs only (build.out; diff -u = 71 lines, one hunk @@ -1400,32 +1400,65 @@ plus the comment line)
All inside the touch-crossing preamble retry loop (demo78 ≈L1407–1434), EE 1394 #24 hardening untouched:
1. **Instrumentation (diagnosis fix 1):** new `touchSnap(tag)` helper logging, via one evalJs snapshot,
   `{realm, pos:{x,y,z}, yaw, rift:!!, transit:!!, dead:!!, gravDir}`; called at each attempt start
   (`attempt N start`) and at each attempt exit (`attempt N exit crossed=… riftArmed=…`).
2. **Heading control (fix 2):** after `teleportTo(8, 8)` + settle, added
   `NOVA_FOX3.state.yaw = 0; NOVA_FOX3.state.pitch = 0;` before playing 1-4-9 — the same known heading
   the post-crossing code (and L840/L867 legs) already use; openRift plants heading-relative (game3.js).
3. **Patience + abort (fix 3):** per-attempt poll 30000 → 60000 ms (walkThroughRift parity); new
   `touchRiftArmed` flag set whenever rift/transit is observed during the attempt; the early abort
   (4–10 s window) now additionally requires `!touchRiftArmed`, so it fires only when no rift ever armed.
   Dead-fox abort unchanged.
Plus one comment line in the EE 1379 block noting the patience raise. No check names/assertions touched.

## Verification (hub-side)
- `node --check builds/demo79/cdp_test3.mjs` — exit 0 (clean), re-verified after commit (check_exit=0).
- `diff -rq builds/demo78 builds/demo79` — exactly one line: cdp_test3.mjs differs. Nothing else.
- demo79 index.html sha256 = 38eebf39618291f09853dd09b8232868293125e567eab525d312224985720b3f
  (identical to demo78); `NF_SHIP_EE:1390` count = 1. No rebuild, no restamp.

## Unit suite (hub-side, demo79; unit.out)
- `node test3.mjs` — exit 0, **1350 passed, 0 failed** (matches the expected harness-only count).

## Commit + push (commit.out / verify.out)
- Commit: **9b41c256db8159f1dd8ba7be5f439fcadcf98a4c** — "demo79: #24 harness fix (EE 1398) — …"
  (whole demo79 tree added, 591 files — same whole-tree pattern as the demo78 commit; staged names verified demo79-only).
- Push: `git push origin exo` (never force) completed. Read-back: `git ls-remote origin exo` =
  9b41c256db8159f1dd8ba7be5f439fcadcf98a4c == local HEAD. demo79 status clean after commit.
- Note: the local exec carrying the commit script was interrupted by a service restart mid-run;
  state was verified hub-side afterwards (verify.out) rather than re-run — commit and push had both landed.

## Not done (by design — next ticks)
- No Jenkins e2e triggered and no e2e run directly: the TEST tick gates demo79 via Jenkins.
  The instrumented run's per-attempt logs are the evidence that decides the micro-mechanism (EE 1397 §5).
- Nothing staged to awsbox, no NF_SHIP_EE stamp, no webroot install, no PR merges.

## Evidence index (this dir)
- recon.out / recon2.out — head/ls-remote/status, touch-loop + walkThroughRift/state-field read-backs.
- build.out — copy, exact-match edit confirmations, node --check, diff -rq, full diff -u, index sha + stamp count.
- unit.out — unit tail + "1350 passed, 0 failed".
- commit.out — add/stat/commit/push record from the interrupted run. verify.out — post-restart HEAD/ls-remote/status read-back.
- Hub scripts: hub-recon.sh, hub-recon2.sh, hub-build.sh, hub-edit1398.py, hub-unit.sh, hub-commit.sh, hub-verify.sh (+ run-*.sh wrappers).
