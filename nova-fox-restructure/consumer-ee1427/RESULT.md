# Consumer EE1427 (run EE 1426–1428) — RESULT: GATE PASS → SHIPPED TO STAGING

## Verdict
**GATE PASS → SHIPPED.** Unit 1410/0 and Jenkins nova-fox-e2e #79 SUCCESS **265 passed / 0 failed** — no new failure names vs the empty lineage baseline (#75/#76 = 265/0). Stamped NF_SHIP_EE:1427, pushed to exo, staged to awsbox. The `crossHomeToNova` per-attempt logging instrumentation MR ships on this build. Evidence class: read-back / verified hashes.

**EE 1426 contingency — NOT triggered:** `console: slope probe crosses on a standable rise (the carve)` **PASSED** in #79 (console line 237: `ok  console: slope probe crosses on a standable rise (the carve)`) — it did not fail a second consecutive time, so no producer harness-hardening item is mandated by this run. `monster contact drops HP (outside the ward)` also **PASSED** (console line 112). The feature's instrumentation ran: 14 `crossHomeToNova attempt` snapshot lines in #79's console.

## 1. Recon (hub-side, aletheia-core) — PASS (recon.out)
- ~/nf-repo HEAD == origin/exo == ls-remote == `2089be077a71bffba59e3764180f9eddbf68b1ea` (cadence EE 1420), branch exo, tracked-dirty 0 — head unchanged since MR time; no intervening-commit review triggered. Pre-existing untracked only: builds/demo28/, demo74/, demo75/, demo76/, hub-verify-ee1080-readonly.sh.
- REBASE-NEEDED grep: **0** in every top-level *.md (BUILD-QUEUE.md, JOY-BANTER-DRAFT-EMISE.md, JOY-BANTER.md, MR-ENTRY.md, README.md) — no stop triggered.
- `git merge-base --is-ancestor c8e7068 HEAD` → **c8e7068 IS an ancestor of HEAD** (log: 2089be0 → c8e7068 → 500eb1d). Nothing to re-land; no cherry-pick performed.
- builds/demo82/index.html sha256 == `6987b08b5def6b653918c2003f98df9229d49994edf5ee8b0d70a3f98e414990` (expected, match); exactly 1 × NF_SHIP_EE:1414; title "Nova Fox (EE1414)".
- Jenkins nova-fox-e2e idle (busyExecutors 0, queue 0, last build #78, next 79). Ports 9561, 9570–9585 all FREE; **9573 chosen** (9571/9572 were #77/#78's ports; 9573 verified free again at trigger time).
- Awsbox staging BEFORE: site/index.html `4f48df0cf7111b056f8274973f94ed7825c4d714c5efbed19eac343bb3e80047` (EE 1414 build), site/nova-fox-full.html `6987b08b5def6b653918c2003f98df9229d49994edf5ee8b0d70a3f98e414990`, assets top out at 1414. Webroot BEFORE: index `3e58ed8d275c042f06f3afa5d7b4f9f17387e4d191e4e439c6ba00d60dad9dce`, full `3ce145506502c7797a4af1e26e624f83eddb7ca89eea1551e17aa52f82911871` (EE 1405 build live; assets top out at 1405).

## 2. Build tree — demo85 (build.out)
- Tree name choice: demo83 is claimed outside ~/nf-repo — present in ~/nf-accel/builds/demo83, ~/nf-hallname/builds/demo83, and ~/nf-portal52/builds/demo83 (chat-line worktrees); demo84 is present in ~/nf-accel/builds/demo84. **demo85 was absent in ~/nf-repo and in every ~/nf-* worktree checked** (it had been removed after the EE 1424 gate fail), so demo85 was chosen — verified, not assumed.
- Fresh `cp -a builds/demo82 builds/demo85` in ~/nf-repo at head 2089be0, exit 0; `diff -rq` demo82 vs demo85: **identical** (exit 0, no output); demo85/index.html sha256 `6987b08b…4990`, exactly 1 × NF_SHIP_EE:1414 (inherited, pre-stamp).

## 3. Gates (Consumer Gate Standard EE 1088) — PASS (build.out, gates.out, poll.out)
- (a) Unit hub-side, builds/demo85: `node test3.mjs` exit 0 — **1410 passed, 0 failed**.
- (b) E2E via Jenkins ONLY (cdp_test3.mjs never run directly): job **nova-fox-e2e**, build **#79**, queue item **677**, triggered EXACTLY ONCE via REST as builders (token read hub-side from /root/ldap-credentials.txt, never printed/logged, length 34; HTTP 201), params TREE=builds/demo85, HARNESS=cdp_test3.mjs, PORT=9573 (verified free; queue empty pre-trigger). Duration **366,746 ms**, result **SUCCESS**. E2E-SUMMARY: **265 passed, 0 failed**.
- Failed check name set: **NONE** — no new failure names vs the lineage baseline → gate PASSES.
- Named checks: `console: slope probe crosses on a standable rise (the carve)` **PASSED** (console line 237); `monster contact drops HP (outside the ward)` **PASSED** (console line 112). 14 `crossHomeToNova attempt` snapshot lines in #79's console.
- (c) Verdict: **PASS** → ship steps executed (below).

## 4. Ship (stamp.out, commit.out, stage.out, verify.out)
- SHIP_EE = **1427** (computed at stamp time in fresh worktree ~/nf-ship-ee1427 at 2089be0, branch consumer-ee1427).
- builds/demo82: NF_SHIP_EE:1414 → NF_SHIP_EE:1427 and title "Nova Fox (EE1414)" → "Nova Fox (EE1427)" in game3.js + page3.html; `python3 build3.py --lite` exit 0 (assets/1427 = 53 files); index.html and lite.html each contain exactly 1 × NF_SHIP_EE:1427; unit on the stamped tree **1410 passed, 0 failed**.
- Stamp commit: **d115c749dc85e56f16daef5686350e7c5c9846c1** "demo82: stamp NF_SHIP_EE:1427" (58 files: 5 modified + assets/1427/, mirroring the EE 1414 stamp shape).
- Push: 2089be0..d115c74 to exo, never forced; **ls-remote read-back == d115c749dc85e56f16daef5686350e7c5c9846c1**; ~/nf-repo fast-forwarded to d115c74 (tracked-dirty 0 after; the untracked demo85 gate copy was removed in the verify leg so the repo returns to its recon untracked set).
- Staged to awsbox ~/fox-phext-launch/site/ via the hub route (never installed to webroot): lite.html → site/index.html, index.html → site/nova-fox-full.html, assets/1427/ (53 files) → site/assets/1427/, assets/cover.jpg → site/assets/cover.jpg.
- Slot URL verification: every relative URL the staged index.html references RESOLVES inside the slot — assets/cover.jpg, packageUrl assets/1427/nova-fox.phext.gz, full-version link, assets/1427/manifest.json, assets/1427/nova-fox.phext. **Patch recorded:** the built lite index carried `"fullUrl": "index.html"` (exactly 1 occurrence); patched in the slot only to `"fullUrl": "nova-fox-full.html"` (hub/repo untouched), exactly as at EE 1388/1390/1405/1414.
- sha256 verified at BOTH ends AFTER stamping:
  - site/nova-fox-full.html = hub index.html = **0d23dd094c44c61a5e880822b1fc27d1941c97698d8fd86b95bcf03f19cb4e14** (match; also == ~/nf-repo builds/demo82/index.html after the ff).
  - site/index.html = **27308e4e2be4c31c6efa1bd7baa978f3406d1edbc9e99f5c6b33256c035e7941** = hub lite.html (7a8739b2c79ab921eddb61ad46d6c28e542a93f287aa7836ed92ec90e9436549) plus exactly the recorded fullUrl patch.
  - assets/1427/nova-fox.phext **838c9fe625e7750458663c6c694c2594b16a58cc68f2fc801990d9a8bec7e7c0**, .gz **fd3da5e7df16071f02226caf2c4dcb55eb98cb3352522f87f83cdcfa11d42c4c**, manifest.json **350dfafc8b241611e581d1f1c82d26bc70ee1a98e57d5f11179802422fed360e**, assets/cover.jpg **4509036b850d4d94970b4838e9b61b0a8cef2417e2bc83426f5c6584ce82faeb** — all identical hub ↔ awsbox.
  - Staged index.html and nova-fox-full.html each carry exactly 1 × NF_SHIP_EE:1427; full title "Nova Fox (EE1427)".
- Webroot NOT written: read-only before/after identical — /sites/web/fox.phext.io/index.html 3e58ed8d275c042f06f3afa5d7b4f9f17387e4d191e4e439c6ba00d60dad9dce and nova-fox-full.html 3ce145506502c7797a4af1e26e624f83eddb7ca89eea1551e17aa52f82911871; webroot assets/ still has no 1427 directory. Install remains Will's step: **Will runs the fixed install.sh on awsbox (his sudo step)**. (No exact install command text exists in the prior consumer records — they use only this phrasing — so none is invented here.)

## 5. Ship status of the feature — SHIPPED at EE 1427 (staged, not installed)
- `crossHomeToNova` per-attempt logging instrumentation (engine stream; tree builds/demo82, feature commit c8e7068c7b5fbba15d84920d6d798ad897564395 on delta base 500eb1d, delta builds/demo82/cdp_test3.mjs only +15/−2 vs demo81): **SHIPPED** — carried by the EE 1427 staged build, stamp commit d115c74 pushed to exo. Producer may CLOSE next tick.
- Out of scope and untouched this window, per brief: F-GAME-50 MR (e198dd7), F-GAME-52 MR (EE 1424), F-GAME-51 claimed item, player-identity item — all CLAIMED-BY-CHAT, proceeding in their chat line; nothing of theirs was landed, shipped, or touched.

## Evidence files (this directory)
recon.out, build.out, gates.out, poll.out, stamp.out, commit.out, stage.out, verify.out, hub-*.sh, run-*.sh. Hub-side: /tmp/e2e79-console.txt (311 lines), /tmp/unit-ee1427.log, /tmp/unit-stamped-1427.log on aletheia-core.
