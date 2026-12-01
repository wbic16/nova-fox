# Consumer EE 1600 (F-GAME-90 slice 1 THE WHISTLER + XS-2 THE MELT + THE SAND SKILL) — RESULT: PASS — SHIPPED EE 1603

## Verdict
**PASS — THE WHISTLER (F-GAME-90 slice 1) + XS-2 THE MELT + THE SAND SKILL (F-GAME-78 + F-GAME-89) SHIPPED at EE 1603.** Both pending merge requests landed cleanly, in log order, onto a fresh consumer tree copied from the current head tree (demo124) — no conflicts on any file, no REBASE-NEEDED. The merged build passed both gates fully, was stamped in a fresh ship worktree on builds/demo126 only, pushed to exo without force, and staged to awsbox with sha256 verified at both ends. Webroot untouched. No feature was flagged; both producers may CLOSE.

- Consumer tree: **demo126** — NOT the expected demo125: the full scan (all hub worktrees + ~/nf-repo/builds + remote branches, recon.out) found demo125 already taken by the ~/nf-qg-sjoi worktree. demo126 was verified FREE everywhere before use; taken numbers supersede, per the brief.
- Unit: **2121 passed / 0 failed** (demo126, hub-side `node test3.mjs`, exit 0 — exactly the expected arithmetic 2058 (head) + 27 (Whistler) + 36 (XS-2); run three times: landed-tree pre-check, gates run on the pushed tree, and stamped tree — all 2121/0)
- Jenkins: **nova-fox-e2e #123 — SUCCESS**, queue item **777**, triggered exactly once via builders-token REST hub-side (token read hub-side from /root/ldap-credentials.txt, never printed/logged/recorded; length 34 only), params TREE=builds/demo126, HARNESS=cdp_test3.mjs, PORT=9596 (verified free), duration **412,384 ms**
- E2E: **265 passed / 0 failed** (E2E-SUMMARY). Failure names: **none** — no new failure names vs lineage baseline #119/#120/#122 SUCCESS 265/0, empty set. Console-close resume leg passed (`ok console: play resumes unbroken after it closes`, console123.out line 248).
- Land commit: **3e0ccd0300d9ad1370ec9a817d4aa09e22480fab** ("demo126: consumer EE1600 land F-GAME-90 slice 1 THE WHISTLER … + XS-2 THE MELT + THE SAND SKILL … — three-way merge-file per file, sequential WHISTLER then XS-2, all clean; base tree demo124@6e27118"; 1508 files, 0 outside builds/demo126/). Push range 6e27118 → 3e0ccd0 on exo, never forced; ls-remote read-back matches; ~/nf-repo fast-forwarded. Pushed BEFORE gates per the prescribed order.
- **SHIP_EE: 1603** (computed hub-side at stamp time, 2026-11-29T18:55:30-06:00). Stamp commit: **e0d4a6702e30dc715cc02b3fa868ee9129982868** ("demo126: stamp NF_SHIP_EE:1603", 61 files: demo126 changes + assets/1603). Push range 3e0ccd0 → e0d4a67 on exo, never forced; ls-remote read-back matches; ~/nf-repo fast-forwarded.
- EE note: window assigned EE 1600; recon ran EE 1600, land/gates EE 1601–1602, stamp landed EE 1603, post-ship verify EE 1604 — ship EE is the stamp-time EE per standing rule.
- Process note: the local runner call for the land commit was interrupted by a service restart after the hub-side script had already completed; the outcome was NOT assumed — checkstate.out re-verified hub-side that the commit existed, was pushed (ls-remote == 3e0ccd0), ~/nf-repo was fast-forwarded, and the consumer worktree was clean, before any further step ran. Nothing was re-run.

## 1. Recon (recon.out, tokdiag.out) — PASS with one supersede
- ~/nf-repo HEAD == origin/exo == ls-remote == **6e2711819975ee156f268f74ce577e1043761aa2** — head had NOT moved from the coordinator-verified value. Tracked-dirty 0 (pre-existing untracked only: demo28/74/75/76, hub-verify script).
- REBASE-NEEDED total across top-level *.md in ~/nf-repo: **0** (re-verified).
- Producer branches verified: ls-remote `ee1589-whistler` == **2a6f19172965bbfacf941ce6ec51af8713ab25c2** (expected value); ls-remote `ee1590-exosand-xs2` == **284c78051b6a4da3ebe055f21ae558ab3486a086** (expected value).
- Delta bases proven by sha256: Whistler hand-edited files (world.js, game3.js, test3.mjs) differ demo116@e80a801 vs demo119@2a6f191, while build3.py and page3.html are byte-identical to base (as briefed). XS-2 base demo117@d5d22ce is byte-identical to demo117 inside the XS-2 commit 284c780 for every delta file; hand-edited files (world.js, economy.js, game3.js, test3.mjs) differ vs demo118@284c780, build3.py/page3.html identical (as briefed).
- **Consumer tree number — demo126, NOT demo125:** demo125 is taken by ~/nf-qg-sjoi (worktree scan in recon.out). demo126 verified FREE across all worktrees, ~/nf-repo/builds, and remote branches before use.
- Jenkins idle at recon (queue 0 at trigger time; recon's own Jenkins probe initially failed on a token-extraction bug in this window's recon script — diagnosed in tokdiag.out: the file requires `sudo -n` and the working extraction is the precedent sed/awk form, length 34; all later scripts used it and read the API fine: lastBuild #122 at recon lineage, next 123).
- Ports 9596–9615 all free; 9596 selected at trigger time.
- Awsbox BEFORE: staging index b6e63d9873b7d710b442310d13bc7934ba5ab6c28cf1070b706c250fae2ac4d6, full 463a39b756acba4b0014697cccb63fa28b912ca834d2401d68a04bee1dcc057e, cover 4509036b850d4d94970b4838e9b61b0a8cef2417e2bc83426f5c6584ce82faeb, phext 3e5c514b…, phext.gz 26d1272e…, manifest 187b071f… (EE1598 ship; NF_SHIP_EE:1598 ×1; assets top 1598). Webroot BEFORE: index 9b1944ce…, full 3113f6d4… (the EE1581 build still installed at recon time).

## 2. Landing (land.out, build.out, mergecommit.out, checkstate.out) — ALL CLEAN, no REBASE-NEEDED
- Fresh consumer worktree ~/nf-consumer-ee1600 (branch consumer-ee1600) at exo head 6e27118. demo126 created as a **copy of the head tree demo124** (1508 files) — no producer tree was ever copied over the head.
- STEP 1 — Whistler delta (three-way `git merge-file`; current = demo126 copy of head demo124; base = demo116 files at e80a801; other = demo119 files at 2a6f191): `world.js`, `game3.js`, `test3.mjs` — **all rc=0, 0 conflict markers, APPLIED_CLEAN**.
- STEP 2 — XS-2 delta onto the post-Whistler tree (base = demo117 files at d5d22ce; other = demo118 files at 284c780): `world.js`, `economy.js`, `game3.js`, `test3.mjs` — **all rc=0, 0 conflict markers, APPLIED_CLEAN**. The anticipated test3.mjs EOF-append conflict did NOT occur this window: both producers' appended test blocks merged cleanly in sequence (Whistler first, XS-2 on top), so no union resolution was needed and no producer content was altered.
- `node --check` clean on game3.js, world.js, economy.js, test3.mjs after both steps.
- Rebuild hub-side with build3.py: exit 0, narration healthy — **"38 beats embedded, 28 in manifest"** (10 banter takes hooked, 0 unrecognized; "intro film: NOT EMBEDDED" as expected). The count is unchanged from the demo124 lineage: XS-2's sand-skill beat asset (beat-sandmelt.mp3) is present in the built assets, but the embedded/manifest beat counts read the same 38/28 as the head lineage — reported as read, not adjusted. Built index.html and lite.html each exactly **1× NF_SHIP_EE:1598 (UNSTAMPED, inherited)** before gates. Pre-gate demo126 index.html sha256 8cd4a702fb79f9318c60a13fea7240f3ad6814f35cff17652e39f12fc412f4b8, lite.html c056583a833859f1690ca2c89f94151df6706576ef34105f90c389e92b250357.
- Committed and pushed (see Verdict); ~/nf-repo ff'd to 3e0ccd0; consumer worktree clean (status 0).

## 3. Gates (gates.out, poll.out, console123.out) — PASS
- Unit on demo126 as landed and pushed: **2121/0**, exit 0 (Consumer Gate Standard leg 1 met; exactly the expected 2058 + 27 + 36).
- Jenkins #123 SUCCESS, **265/0**, failure set empty → Consumer Gate Standard (EE 1088) met: no new failure names vs the #119/#120/#122 baseline empty set. Triggered exactly once; not re-triggered.

## 4. Stamp (stamp.out, shipcommit.out)
- Fresh ship worktree ~/nf-ship-ee1603 (branch ship-ee1603) at 3e0ccd0; NF_SHIP_EE:1598→1603 and title EE1598→EE1603 in game3.js + page3.html of builds/demo126 in the ship worktree only; `python3 build3.py --lite` showed **"narration: 38 beats embedded, 28 in manifest"** (10 banter takes hooked, 0 unrecognized; "intro film: NOT EMBEDDED" as expected); index.html and lite.html each exactly 1× NF_SHIP_EE:1603; title "Nova Fox (EE1603)"; stamped unit 2121/0. Stamped index.html sha256 fb663f85301f0ab593546279e68c04ca966962eb33b674a4abbc372f1fd77ecb, lite.html 00e53f0c10e3f8823ba3930596ff9def40a04e324cd40c491e587841c7a46f4c.
- Committed and pushed (see Verdict); ~/nf-repo ff'd to e0d4a67; ship worktree clean (status 0).

## 5. Stage + verify (stage.out, verify.out)
Staged via hub route to awsbox ~/fox-phext-launch/site/: lite→index.html, full→nova-fox-full.html, assets/1603/ (56 files), cover.jpg. Slot-only patch applied: exactly 1× `"fullUrl": "index.html"` → `"fullUrl": "nova-fox-full.html"` in slot index only; packageUrl resolves to assets/1603/nova-fox.phext.gz. All staged relative URLs resolve in slot.

sha256 both ends AFTER stamping:
- full: hub fb663f85301f0ab593546279e68c04ca966962eb33b674a4abbc372f1fd77ecb == slot fb663f85301f0ab593546279e68c04ca966962eb33b674a4abbc372f1fd77ecb
- index (lite): hub 00e53f0c10e3f8823ba3930596ff9def40a04e324cd40c491e587841c7a46f4c → slot b235406fda5695b7d38c286d65f08c19aa48079d6f05ab1e45f285c9a6082db0 (difference is exactly the recorded fullUrl patch)
- phext: 51d1ce10643b994defff5372aebd3912b7c4761490f4732656495388176313a6 (both ends)
- phext.gz: 320a23b665dc61daa30fefe1eaa7e547600d5cf5d3ace7dc8421fe7af9631f59 (both ends)
- manifest: 0408a99ca9f5def99fe7007ce3952a0b9ba45ac75a0dde93983d137d80b4ea7f (both ends)
- cover: 4509036b850d4d94970b4838e9b61b0a8cef2417e2bc83426f5c6584ce82faeb (both ends)

**Webroot NOT written**: before/after identical within the staging step (index b6e63d98…2db0, full 463a39b7…ecb — the EE1598 build, which Will had installed since the EE1596 window; no assets/1603 in webroot, webroot assets top remains 1598). Final hub state: ~/nf-repo HEAD == origin/exo == ls-remote == e0d4a6702e30dc715cc02b3fa868ee9129982868, tracked-dirty 0, demo126 NF_SHIP_EE:1603 ×1. Jenkins queue after: 0 items; lastBuild #123, nextBuildNumber 124.

**Will's install step (his sudo step):** run the fixed install.sh on awsbox to install the staged EE 1603 build from ~/fox-phext-launch/site/ into the webroot.

## 6. Queue state after
- **F-GAME-90 slice 1 THE WHISTLER (demo119 delta) — SHIPPED at EE 1603** in consumer build demo126 (land commit 3e0ccd0, stamp commit e0d4a67). Its producer may now CLOSE.
- **XS-2 THE MELT + THE SAND SKILL, F-GAME-78 + F-GAME-89 (demo118 delta) — SHIPPED at EE 1603** in the same build. Its producer may now CLOSE.
- No REBASE-NEEDED flags raised this window; no feature left pending ship from this window's queue.
- Rulings preserved: the Lance stays unruled/dormant, token parameters (n)/(o) keep draft behavior, price is $6 via Gumroad only.

## Evidence files (this directory)
RESULT.md, recon.out (includes the demo-number scan), tokdiag.out, land.out, build.out, mergecommit.out, checkstate.out, gates.out, poll.out, console123.out, stamp.out, shipcommit.out, stage.out, verify.out, hub-*.sh, run-*.sh, runner.sh. Hub-side: /tmp/e2e123-console.txt, /tmp/unit-ee1600.log, /tmp/unit-ee1600-pre.log, /tmp/unit-stamped-ee1600.log, /tmp/ship-ee1600-ee.txt (=1603), /tmp/nf-ee1600-build.txt (=123), /tmp/nf-ee1600-queue.txt (queue item 777), /tmp/nf-ee1600-port.txt (=9596).
