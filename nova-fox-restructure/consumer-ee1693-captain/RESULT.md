# Consumer EE 1693 window — RESULT: NO SHIP — consumer build demo160 BLOCKED at the Jenkins e2e gate: nova-fox-e2e #138 FAILURE 264/1, new failure name "strike hint: re-entering the encounter raises the cap again" vs baseline #137 (SUCCESS 265/0, empty set). Failure charged to the BUILD, not the feature, never absorbed. Nothing stamped, nothing staged; awsbox staging still holds EE 1685, webroot still EE 1654, both byte-identical before/after. Land + consumer-build commits remain pushed on exo (f2c3285) — the Captain feature is landed but NOT shipped; its producer may NOT close.

## Verdict
**NO SHIP — build blocked at gate 2 (Jenkins e2e), failure charged to the build.** Unit gate passed; the Jenkins gate introduced one new failure name versus the lineage baseline, which blocks the build under the Consumer Gate Standard (EE 1088). No re-run was taken: the run was not infra-void (265 tests executed), so the EE 1648-style recovery-pass clause does not apply, and re-rolling a named failure would be absorbing it. The stress gate, stamp, stage, and both per-ship legs were NOT RUN — each is downstream of a passed Jenkins gate / a staged ship, and is recorded here explicitly rather than skipped silently.

- **Feature:** The Captain (guardian redesign, F-GAME-90 slice 2, monster stream) — producer tree demo159 in worktree ~/nf-build-ee1690 (branch ee1690-captain), uncommitted at recon, delta base exo 7a64ec3 (EE 1685 stamp head).
- **Land commit:** `dfe186cfac623f44902264534f8c03307f46b0a7` — 107 files, all under builds/demo159/, 0 outside scope, 0 snapshot paths (assets/1685 git-ignored, excluded as briefed). Feature delta vs demo158 = exactly the briefed footprint: CHANGED world.js, game3.js, test3.mjs + built outputs index.html, _built_module3.mjs, lite.html; build3.py and page3.html byte-identical to demo158 (verified by cmp at recon).
- **Consumer build commit:** `f2c3285284351088af06b7a8952410ea4abfa7bd` — demo160 (verified FREE hub-wide at recon) copied from demo159 via copy-tree.sh, built `python3 build3.py` (full, exit 0) then `python3 build3.py --lite` (exit 0). Rebuilt demo160/index.html sha256 `12bc44fe20cec0647004eccd0905191619b2ef1c3be700dba4a751fd3aabf594` — byte-identical to demo159's verified build.
- **Pushes (never forced, ls-remote verified each time):** 7a64ec3 → f2c3285 (land + consumer build). No stamp commit exists. Final exo == ls-remote == `f2c3285284351088af06b7a8952410ea4abfa7bd`.

## 1. Recon (recon.out) — PASS, no stop condition
- exo verified before landing: fetch + ls-remote == `7a64ec35f50cedcd3a82d8d19df133babc748cfa` (demo158 stamp EE 1685) — exactly the briefed head; head had NOT moved.
- Producer worktree ~/nf-build-ee1690: branch ee1690-captain, HEAD 7a64ec3, status exactly `?? builds/demo159/`; demo159/index.html sha256 12bc44fe… (matches the MR record), NF_SHIP_EE:1685 ×1; delta footprint vs demo158 exactly as briefed.
- demo160 FREE (no worktree, no nf-repo builds entry, no exo tree entry).
- Variants archive ~/nf-variants: 11 pins (1405…1659); manifest pins == fragments pins == 11.
- Jenkins at recon: lastBuild #137 SUCCESS, nextBuildNumber 138, port 9596 free, Chromium 158.0.8127.18 resolves.
- Awsbox BEFORE: staging held EE 1685 (slot index 963bcfe3…, full 9868f4c2…), variants/ carried all 11 pins; webroot = installed EE 1654 build (index dba8cbcf…, full aa8a6a15…), no variants/ in webroot; install.sh sha256 dffa932a0cc3b0a616d971a709b051a81bbe5fa1c86198871d617607a082d1e9.

## 2. Gates (landbuild.out, gates.out, poll.out) — GATE 2 FAILED, BUILD BLOCKED
- **Unit:** 2413 passed / 0 failed on demo160 as built (consumer worktree) — Consumer Gate Standard leg 1 met; matches the MR's producer TEST evidence exactly. (Stamped-tree unit run never happened — no stamp.)
- **Jenkins #138 — THE E2E GATE RUN OF RECORD: FAILURE**, queue item **813**, triggered once via builders-token REST hub-side (token read hub-side from /root/ldap-credentials.txt, never printed/logged/recorded; length 34 only), TREE=builds/demo160, HARNESS=cdp_test3.mjs, PORT=9596, duration **351,781 ms**. E2E-SUMMARY: **264 passed, 1 failed**. Failure-name set: **{"strike hint: re-entering the encounter raises the cap again"}** — a NEW name vs baseline #137 (SUCCESS 265/0, empty set) and vs the producer's #137 run of this same feature on demo159. Console context: the failure is preceded by `.. timeout waiting for: guardian encounter again`; the surrounding strike-hint tests (flee/cap-fade, Shadow re-met, vanquish) all pass. Named plainly: whether this is a genuine Captain re-entry regression in the built artifact or a timing flake is UNRESOLVED — under the gate standard either way it blocks this build and is charged to the build, not the feature. Materialized copy of demo160 in ~/nf-repo was removed after the run (nf-repo tracked-dirty 0, demo160 absent at final verify).
- **Stress gate: NOT RUN** — the window stopped at the failed Jenkins gate; no ship decision remained for stress to inform. hub-stress.sh was prepared but not executed.

## 3. Stamp — NOT RUN
No SHIP_EE was computed or stamped. demo160 still carries NF_SHIP_EE:1685. hub-stamp.sh / hub-shipcommit.sh prepared but not executed.

## 4. Stage — NOT RUN; slot and webroot verified untouched
Nothing was staged. Final verify (finalize.out) AFTER the window: staging still holds the EE 1685 build (slot index `963bcfe348b826e55f8f223b429ee7848030ed2dab8dd6e0183dacede0e63841`, full `9868f4c223c55615a8541be4b98ac945ae83b693a97e3761f5612b632194f8a4`, NF_SHIP_EE:1685 ×1) and the webroot still holds the installed EE 1654 build (index `dba8cbcf0820ec9e00b519dff1a66df7520f30c6dd87b702fdec6898e642b4cc`, full `aa8a6a152dbb952a073ab4eb09c17b83f160533262ffdf1826a4a6f0fa9b8fdb`) — both byte-identical to the recon BEFORE state. install.sh on awsbox unchanged: sha256 `dffa932a0cc3b0a616d971a709b051a81bbe5fa1c86198871d617607a082d1e9`. hub-stage.sh prepared but not executed. No install command is offered this window — there is no new staged build to install.

## 5. Gumroad leg — NOT RUN (no ship)
Per-ship legs run after staging; nothing staged, so the leg did not run and nothing was fetched, uploaded, or changed. Not a connector finding this window — the EE 1685 window's `not_connected` blocker stands as the last recorded connector state.

## 6. Wiki sync leg — NOT RUN (no ship)
`wiki-sync.py` takes a ship EE; there is no ship EE this window, so the leg did not run. hub-wiki.sh prepared but not executed.

## 7. Queue state after
- **The Captain (demo159) — LANDED on exo, NOT SHIPPED.** Land dfe186c + consumer build f2c3285 are pushed; the build is gate-blocked by Jenkins #138's new failure name, charged to the build. The MR remains open: the Captain producer may NOT close. Next window options for the coordinator/Will: investigate the "guardian encounter again" timeout (feature-side re-entry path vs harness timing) and re-present the build, or re-run the consumer window once the failure is understood — the failure name stays on the record either way.
- **MR queue: the Captain MR is still pending-ship (landed, unshipped).** No REBASE-NEEDED flags opened by this window (the land applied cleanly on the current head).
- Final hub state (finalize.out): origin/exo == ls-remote == f2c3285284351088af06b7a8952410ea4abfa7bd; producer and consumer worktrees clean; ~/nf-repo tracked-dirty 0; Jenkins lastBuild #138 FAILURE, nextBuildNumber 139.
- Rulings preserved: the Lance stays unruled/dormant, token parameters (n)/(o) keep draft behavior, price is $6 via Gumroad only.

## Evidence files (this directory)
RESULT.md, recon.out (PASS), landbuild.out (land dfe186c + demo160 build + unit 2413/0 + build commit f2c3285), pushland.out (exo → f2c3285), gates.out (trigger #138, queue 813), poll.out (#138 FAILURE 264/1; full console hub-side at /tmp/e2e-ee1693-console.txt), finalize.out (failure context, cleanup, final state, awsbox before==after), hub-*.sh (incl. prepared-but-unexecuted hub-stress.sh, hub-stamp.sh, hub-shipcommit.sh, hub-stage.sh, hub-wiki.sh), runner.sh. Hub-side: /tmp/c1693-unit.log, /tmp/c1693-build-*.log, /tmp/e2e-ee1693-console.txt, /tmp/nf-ee1693-build.txt (=138), /tmp/nf-ee1693-queue.txt (queue item 813), /tmp/nf-ee1693-port.txt (=9596), /tmp/nf-ee1693-land.txt, /tmp/nf-ee1693-buildcommit.txt.
