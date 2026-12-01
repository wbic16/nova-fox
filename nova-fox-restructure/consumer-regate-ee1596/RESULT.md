# Consumer re-gate EE 1596 (demo124) — RESULT: PASS — SHIPPED EE 1598

## Verdict
**PASS — THE MESA + F-GAME-88 D1 + F-GAME-77 XS-1 SHIPPED at EE 1598.** demo124 (demo120 lineage plus the EE 1595 harness-only fix) passed both gates fully, was stamped in a fresh ship worktree on builds/demo124 only, pushed to exo without force, and staged to awsbox with sha256 verified at both ends. Webroot untouched. The Jenkins #121 failure name (`clean UI: quest, score and sync lines are optional, off by default`) is cleared: in #122 the renamed check passed (`ok clean UI: quest and score lines render by default, sync line is optional, off by default`, console line 155).

- Unit: **2058 passed / 0 failed** (demo124, hub-side `node test3.mjs`, exit 0; stamped tree also 2058/0)
- Jenkins: **nova-fox-e2e #122 — SUCCESS**, queue item **775**, triggered exactly once via builders-token REST hub-side (token read hub-side from /root/ldap-credentials.txt, never printed/logged/recorded; length 34 only), params TREE=builds/demo124, HARNESS=cdp_test3.mjs, PORT=9596 (verified free), duration **427,227 ms**
- E2E: **265 passed / 0 failed** (E2E-SUMMARY). Failure names: **none** — no new failure names vs lineage baseline #119/#120 SUCCESS 265/0, empty set. Console-close resume leg passed (`ok console: play resumes unbroken after it closes`, console line 248).
- Land commit: **ca4e1be87b0e51fa95086744ad44b91da5569017** ("demo124: consumer re-gate EE1596 - THE MESA + F-GAME-88 D1 + F-GAME-77 XS-1 (carried from head demo120 at 3f396ea) with harness-only delta from ee1595-harness-d1-fix 911f776: cdp_test3.mjs clean-UI check updated to D1 behaviour"; 1452 files, 0 outside builds/demo124/). Push range 3f396ea → ca4e1be on exo, never forced; ls-remote read-back matches; ~/nf-repo fast-forwarded.
- **SHIP_EE: 1598** (computed hub-side at stamp time, 2026-11-29T18:21:56-06:00). Stamp commit: **6e2711819975ee156f268f74ce577e1043761aa2** ("demo124: stamp NF_SHIP_EE:1598", 61 files: demo124 changes + assets/1598). Push range ca4e1be → 6e271181 on exo, never forced; ls-remote read-back matches; ~/nf-repo fast-forwarded.
- EE note: tick assigned EE ~1596; recon ran at hub EE 1596, gates triggered EE 1596, stamp landed EE 1598, post-ship verify EE 1599 — ship EE is the stamp-time EE per standing rule.

## 1. Recon (recon.out, treenum.out) — PASS
- ~/nf-repo HEAD == origin/exo == ls-remote == **3f396ea1862615beb0f24f82f411e009e8d45131** — head had NOT moved from the coordinator-verified value. Tracked-dirty 0 (pre-existing untracked only: demo28/74/75/76, hub-verify script).
- REBASE-NEEDED total across top-level *.md: **0**.
- ls-remote `ee1595-harness-d1-fix` == **911f7764c4675c6279d716eb967c4286abba2037** (expected value).
- demo120/index.html sha256 == 7b44dfa169f069c9f1f97a8074af49ed9ea0d733d170ef30d0c18fdd793343d1, exactly 1× NF_SHIP_EE:1581. demo123 cdp_test3.mjs via commit 911f776 sha256 ea1fa551581bb6a1b6ad9aba45c29c3c927e87a4f549bc3ac37bf556dbfcbb47 (vs demo120's cea80012…).
- Jenkins idle (busyExecutors 0, queue 0), lastBuild #121, next 122. Ports 9596–9615 all free; 9596 selected at trigger time.
- **Consumer tree number — demo124:** full scan of all hub worktrees + ~/nf-repo/builds + remote branches found demo121, demo122, demo123 already taken (demo123 = ~/nf-harness-ee1595). **demo124 was verified FREE everywhere** before use (the brief's expected number, confirmed).
- Awsbox BEFORE: staging index 9b1944ce9cd03c2404146bbaa6025ed9a326ab9b3a5dbb8763feceea05b4824f, full 3113f6d451500a9a80e508532f670906ee46c2acbd7e9362d81d8ef3d56d056e, cover 4509036b850d4d94970b4838e9b61b0a8cef2417e2bc83426f5c6584ce82faeb (EE1581 ship; NF_SHIP_EE:1581 ×1; assets top 1581). Webroot BEFORE: **identical to staging** (the EE1581 build had been installed).

## 2. Landing (land.out, mergecommit.out) — harness-only, proven
- Fresh consumer worktree ~/nf-consumer-ee1596 (branch consumer-ee1596) at exo head 3f396ea. demo124 created as a **copy of the head tree demo120** (1452 files) — no producer tree was copied over the head.
- ONLY the harness delta applied: `cdp_test3.mjs` taken from demo123 @ 911f776 (`git show`), sha256 ea1fa551… matches the producer commit exactly.
- Proof: `diff -rq demo120 vs demo124` shows **ONLY cdp_test3.mjs differs**; game3.js, page3.html, world.js, economy.js, test3.mjs, index.html, lite.html, _built_module3.mjs all **byte-identical** (cmp). `node --check cdp_test3.mjs` clean. Renamed check present ×1, old check name absent ×0. demo124 NF_SHIP_EE:1581 ×1 (UNSTAMPED, inherited) before gates.
- Committed and pushed (see Verdict); ~/nf-repo ff'd to ca4e1be; consumer worktree clean (status 0).

## 3. Gates (gates.out, poll.out, console122.out) — PASS
- Unit on demo124 as landed: **2058/0**, exit 0 (Consumer Gate Standard leg 1 met).
- Jenkins #122 SUCCESS, **265/0**, failure set empty → Consumer Gate Standard (EE 1088) met: no new failure names vs the #119/#120 baseline empty set. Triggered exactly once; not re-triggered.
- Renamed clean-UI leg: `ok clean UI: quest and score lines render by default, sync line is optional, off by default` (console line 155) — PASSED. Console-close resume leg passed (line 248).

## 4. Stamp (stamp.out, shipcommit.out)
- Fresh ship worktree ~/nf-ship-ee1598 (branch ship-ee1598) at ca4e1be; NF_SHIP_EE:1581→1598 and title EE1581→EE1598 in game3.js + page3.html of builds/demo124 in the ship worktree only; `python3 build3.py --lite` showed **"narration: 38 beats embedded, 28 in manifest"** (10 banter takes hooked, 0 unrecognized; "intro film: NOT EMBEDDED" as expected); index.html and lite.html each exactly 1× NF_SHIP_EE:1598; title "Nova Fox (EE1598)"; stamped unit 2058/0. Stamped index.html sha256 463a39b756acba4b0014697cccb63fa28b912ca834d2401d68a04bee1dcc057e, lite.html c056583a833859f1690ca2c89f94151df6706576ef34105f90c389e92b250357.
- Committed and pushed (see Verdict); ~/nf-repo ff'd to 6e271181; ship worktree clean (status 0).

## 5. Stage + verify (stage.out, verify.out)
Staged via hub route to awsbox ~/fox-phext-launch/site/: lite→index.html, full→nova-fox-full.html, assets/1598/ (56 files), cover.jpg. Slot-only patch applied: exactly 1× `"fullUrl": "index.html"` → `"fullUrl": "nova-fox-full.html"` in slot index only; packageUrl resolves to assets/1598/nova-fox.phext.gz. All staged relative URLs resolve in slot.

sha256 both ends AFTER stamping:
- full: hub 463a39b756acba4b0014697cccb63fa28b912ca834d2401d68a04bee1dcc057e == slot 463a39b756acba4b0014697cccb63fa28b912ca834d2401d68a04bee1dcc057e
- index (lite): hub c056583a833859f1690ca2c89f94151df6706576ef34105f90c389e92b250357 → slot b6e63d9873b7d710b442310d13bc7934ba5ab6c28cf1070b706c250fae2ac4d6 (difference is exactly the recorded fullUrl patch)
- phext: 3e5c514b9cfe75bd214025cdf9f6f9625383195c0760bd83af4ddf05efc4eabb (both ends)
- phext.gz: 26d1272e38fa59c802e5c6b605a2269edb67c5eb2954af7e447105330f7a21fd (both ends)
- manifest: 187b071ffd02fd377e53d45546f20eadf71bbe700053b74af206d3571dbb3bb6 (both ends)
- cover: 4509036b850d4d94970b4838e9b61b0a8cef2417e2bc83426f5c6584ce82faeb (both ends)

**Webroot NOT written**: before/after identical (index 9b1944ce…4824f, full 3113f6d4…056e), no assets/1598 in webroot (webroot assets top remains 1581). Final hub state: ~/nf-repo HEAD == origin/exo == ls-remote == 6e2711819975ee156f268f74ce577e1043761aa2, tracked-dirty 0, demo124 NF_SHIP_EE:1598 ×1. Jenkins queue after: 0 items; lastBuild #122, nextBuildNumber 123.

**Will's install step (his sudo step):** run the fixed install.sh on awsbox to install the staged EE 1598 build from ~/fox-phext-launch/site/ into the webroot.

## 6. Queue state after
- **THE MESA (demo116), F-GAME-88 D1 (demo115 delta), F-GAME-77 XS-1 (demo117 delta) — SHIPPED at EE 1598** in consumer build demo124 (land commit ca4e1be, stamp commit 6e271181). Their producers may now CLOSE.
- The EE 1595 harness fix (branch ee1595-harness-d1-fix @ 911f776) is carried in demo124's cdp_test3.mjs and shipped with this build.
- Standing, untouched by this window: QG S2–S10 and XS-2 producer worktrees/trees were not part of this re-gate and were not merged here. Rulings preserved: the Lance stays unruled/dormant, token parameters (n)/(o) keep draft behavior, price is $6 via Gumroad only.

## Evidence files (this directory)
RESULT.md, recon.out, treenum.out, land.out, mergecommit.out, gates.out, poll.out, console.out, console122.out, stamp.out, shipcommit.out, stage.out, verify.out, hub-*.sh, run-*.sh. Hub-side: /tmp/e2e122-console.txt, /tmp/unit-ee1596.log, /tmp/unit-stamped-ee1596.log, /tmp/ship-ee1596-ee.txt (=1598), /tmp/nf-ee1596-build.txt (=122), /tmp/nf-ee1596-queue.txt (queue item 775), /tmp/nf-ee1596-port.txt (=9596).
