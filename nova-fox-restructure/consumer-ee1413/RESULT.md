# Consumer EE1413 (run EE 1413–1414) — RESULT: GATE PASS → SHIPPED TO STAGING

## Verdict
**GATE PASS → SHIPPED.** Unit 1410/0 and Jenkins nova-fox-e2e #75 SUCCESS 265/0 — no new failure names vs the empty (265/0) lineage baseline. Stamped NF_SHIP_EE:1414, pushed to exo, staged to awsbox. THE BRACEHOLD ships on this build. Evidence class: read-back / verified hashes.

## 1. Recon (hub-side, aletheia-core) — PASS (recon.out)
- ~/nf-repo HEAD == origin/exo == ls-remote == `a8e152aba2ff0eb12135f1845c8b96f059cd914c` ("demo81: THE BRACEHOLD — new monster kind", parent f753cdc "demo80: stamp NF_SHIP_EE:1405"), tracked-dirty 0. The pending MR feature is already the exo head — nothing to merge; the head carries exactly the demo81 tree delta over f753cdc (whole new builds/demo81 tree, incl. world.js, game3.js, test3.mjs + regenerated build outputs).
- builds/demo81/index.html sha256 == `ad232f8bfb3e8bd77300a4cfa6b69b1d4bf236ce14475d87bd21044680949600` (expected, match); exactly 1 × NF_SHIP_EE:1405 (inherited stamp); title "Nova Fox (EE1405)".
- Jenkins nova-fox-e2e idle (busyExecutors 0, queue 0, last build #74, next 75). Ports 9569–9580 all FREE; 9570 chosen (9569 was #74's port).
- Awsbox staging BEFORE: site/index.html 3e58ed8d275c042f06f3afa5d7b4f9f17387e4d191e4e439c6ba00d60dad9dce (EE 1405), site/nova-fox-full.html 3ce145506502c7797a4af1e26e624f83eddb7ca89eea1551e17aa52f82911871, assets top out at 1405. Webroot BEFORE identical to staging BEFORE (the EE 1405 build is installed live): index 3e58ed8d275c042f06f3afa5d7b4f9f17387e4d191e4e439c6ba00d60dad9dce, full 3ce145506502c7797a4af1e26e624f83eddb7ca89eea1551e17aa52f82911871.

## 2. Gates (Consumer Gate Standard EE 1088) — PASS (gates.out, poll.out)
- (a) Unit hub-side, builds/demo81: `node test3.mjs` exit 0 — **1410 passed, 0 failed**.
- (b) E2E via Jenkins ONLY (cdp_test3.mjs never run directly): job **nova-fox-e2e**, build **#75**, queue item **669**, triggered EXACTLY ONCE via REST as builders (token read hub-side from /root/ldap-credentials.txt, never printed/logged, length 34; HTTP 201), params TREE=builds/demo81, HARNESS=cdp_test3.mjs, PORT=9570. Duration **381,703 ms**, result **SUCCESS**. E2E-SUMMARY: **265 passed, 0 failed**. Failed check names: **NONE**.
- Note: 4 crossHomeToNova failed attempts appear in #75's console (the known flake background) but no call exhausted and no check failed — same pattern as #73/#74.
- (c) Verdict: **PASS**.

## 3. Ship (stamp.out, commit.out, stage.out)
- SHIP_EE = **1414** (computed at stamp time in fresh worktree ~/nf-ship-ee1413 at a8e152a, branch consumer-ee1413).
- builds/demo81: NF_SHIP_EE:1405 → NF_SHIP_EE:1414 and title "Nova Fox (EE1405)" → "Nova Fox (EE1414)" in game3.js + page3.html; `python3 build3.py --lite` exit 0 (no PART_NAMES defect; assets/1414 = 53 files); index.html and lite.html each contain exactly 1 × NF_SHIP_EE:1414; unit on the stamped tree **1410 passed, 0 failed**.
- Stamp commit: **500eb1da36b48722630f509918dc7f1a8032369f** "demo81: stamp NF_SHIP_EE:1414" (58 files: 5 modified + assets/1414/, mirroring the EE 1405 stamp shape).
- Push: a8e152a..500eb1d to exo, never forced; **ls-remote read-back == 500eb1da36b48722630f509918dc7f1a8032369f**; ~/nf-repo fast-forwarded to 500eb1d.
- Staged to awsbox ~/fox-phext-launch/site/ via the hub route (never installed to webroot): lite.html → site/index.html, index.html → site/nova-fox-full.html, assets/1414/ (53 files) → site/assets/1414/, assets/cover.jpg → site/assets/cover.jpg.
- Slot URL verification: every relative URL the staged index.html references RESOLVES inside the slot — assets/cover.jpg, packageUrl assets/1414/nova-fox.phext.gz, full-version link, assets/1414/manifest.json, assets/1414/nova-fox.phext. **Patch recorded:** the built lite index carried `"fullUrl": "index.html"` (exactly 1 occurrence); patched in the slot only to `"fullUrl": "nova-fox-full.html"` (hub/repo untouched), exactly as at EE 1388/1390/1405.
- sha256 verified at BOTH ends AFTER stamping:
  - site/nova-fox-full.html = hub index.html = **6987b08b5def6b653918c2003f98df9229d49994edf5ee8b0d70a3f98e414990** (match)
  - site/index.html = **4f48df0cf7111b056f8274973f94ed7825c4d714c5efbed19eac343bb3e80047** = hub lite.html (bccd546a12db7f86fcb099e6ddd5f6def29ede956e09b15efc5562679a3908b2) plus exactly the recorded fullUrl patch.
  - assets/1414/nova-fox.phext **c82ce764e6a12b812a250b83503538ed6a82330957b99f448d327f7bf93d6269**, .gz **5f70cd6262cc8ebb3f12852160955c3c6d33f5d152e75c0b3790690d9c19d30a**, manifest.json **daf61d5a4875fc7ba8e785053415c4d6b83c0a8d76ad6c209a0f34f2dceabe30**, assets/cover.jpg **4509036b850d4d94970b4838e9b61b0a8cef2417e2bc83426f5c6584ce82faeb** — all identical hub ↔ awsbox.
  - Staged index.html and nova-fox-full.html each carry exactly 1 × NF_SHIP_EE:1414; full title "Nova Fox (EE1414)".
  - Note on stage.out: the mkdir_exit=1 value is the exit code of a trailing `grep -v` filter, not a transfer failure — transfer success is proven by the hash equality above (same artifact as EE 1388/1405).
- Webroot NOT written: read-only before/after identical — /sites/web/fox.phext.io/index.html 3e58ed8d275c042f06f3afa5d7b4f9f17387e4d191e4e439c6ba00d60dad9dce and nova-fox-full.html 3ce145506502c7797a4af1e26e624f83eddb7ca89eea1551e17aa52f82911871; webroot assets/ still has no 1414 directory. Install remains Will's step: **Will runs the fixed install.sh on awsbox (his sudo step)**. (No exact install command text exists in consumer-ee1404/RESULT.md or the DEV-LOOP-LOG EE 1404–1406 entry — both use only this phrasing — so none is invented here.)

## 4. Ship status of the feature — SHIPPED at EE 1414 (staged, not installed)
- THE BRACEHOLD (monster stream; tree builds/demo81, feature commit a8e152a on delta base f753cdc): **SHIPPED** — carried by the EE 1414 staged build, stamp commit 500eb1d pushed to exo. Producer may CLOSE next tick.

## Evidence files (this directory)
recon.out, gates.out, poll.out, stamp.out, commit.out, stage.out, hub-*.sh, run-*.sh. Hub-side: /tmp/e2e75-console.txt, /tmp/unit-ee1413.log, /tmp/unit-stamped-1413.log on aletheia-core.
