# Consumer EE1456 (run EE 1456–1458) — RESULT: GATE PASS → SHIPPED TO STAGING

## Verdict
**GATE PASS → SHIPPED.** Re-gate of the EE 1450–1452 six-MR stack plus the EE 1453–1454 contact-noise fix (demo91, head c6cd3b2). Unit 1607/0 and Jenkins nova-fox-e2e #87 SUCCESS **265 passed / 0 failed** — no new failure names vs the lineage baseline (#82/#84/#86 = 265/0, empty set); the EE 1450 gate failure `the landed hit sounds the contact noise, not a voice (feedback #24)` now **PASSES** (console line 115). Stamped NF_SHIP_EE:1458, pushed to exo, staged to awsbox. Evidence class: read-back / verified hashes.

## 1. Recon (hub-side, aletheia-core) — PASS (recon.out)
- ~/nf-repo HEAD == `c6cd3b2cc183ea1c5d1d475af540444ef7c0081a` (expected), origin/exo == ls-remote == `d80111da4e06dc61d92b0033f3c1f063c6542b24` (expected), branch exo, tracked-dirty 0. Pre-existing untracked only: builds/demo28/, demo74/, demo75/, demo76/, hub-verify-ee1080-readonly.sh.
- REBASE-NEEDED grep: **0** in every top-level *.md (BUILD-QUEUE.md, JOY-BANTER-DRAFT-EMISE.md, JOY-BANTER.md, MR-ENTRY.md, README.md).
- builds/demo91/index.html sha256 == `50fb247b49b297c197646831ca6438442bec95d7cf3f3736f2767f363353c052` (expected, match); exactly 1 × NF_SHIP_EE:1440; title "Nova Fox (EE1440)".
- Jenkins nova-fox-e2e idle (busyExecutors 0, queue 0, last build #86, next 87). Port **9582 verified FREE** (9578–9586 all free) and chosen. demo92 absent in ~/nf-repo and in every ~/nf-* worktree checked.
- Awsbox staging BEFORE: site/index.html `bccecf3ebd14eeabe1ba46c6b810f86056dfea80486e10293d3f5495d8e2bde4`, site/nova-fox-full.html `10bb5078493db367a87332b7456c2f287b51ffe0df519333defb71a67ba0f735` (EE 1440 build; assets top out at 1440). Webroot BEFORE: identical hashes (EE 1440 build live there too; assets top out at 1440).

## 2. Gate copy — demo92 (build.out)
- Fresh `cp -a builds/demo91 builds/demo92` in ~/nf-repo at head c6cd3b2, exit 0; `diff -rq` demo91 vs demo92: **identical** (exit 0, no output); demo92/index.html sha256 `50fb247b…3c052`, exactly 1 × NF_SHIP_EE:1440 (inherited, pre-stamp).

## 3. Gates (Consumer Gate Standard EE 1088) — PASS (build.out, gates.out, poll.out)
- (a) Unit hub-side, builds/demo92: `node test3.mjs` exit 0 — **1607 passed, 0 failed**.
- (b) E2E via Jenkins ONLY (cdp_test3.mjs never run directly): job **nova-fox-e2e**, build **#87**, queue item **693**, triggered EXACTLY ONCE via REST as builders (token read hub-side from /root/ldap-credentials.txt, never printed/logged, length 34; HTTP 201), params TREE=builds/demo92, HARNESS=cdp_test3.mjs, PORT=9582 (verified free; queue empty pre-trigger). Duration **396,713 ms**, result **SUCCESS**. E2E-SUMMARY: **265 passed, 0 failed**.
- Failed check name set: **NONE** — no new failure names vs the baseline → gate PASSES. Named check: `the landed hit sounds the contact noise, not a voice (feedback #24)` **PASSED** (console line 115).

## 4. Ship (stamp.out, commit.out, stage.out, verify.out)
- SHIP_EE = **1458** (computed at stamp time in fresh worktree ~/nf-ship-ee1456 at c6cd3b2, branch consumer-ee1456).
- builds/demo91: NF_SHIP_EE:1440 → NF_SHIP_EE:1458 and title "Nova Fox (EE1440)" → "Nova Fox (EE1458)" in game3.js + page3.html; `python3 build3.py --lite` exit 0 — **narration: 35 beats embedded, 25 in manifest, 10 banter takes hooked as JOY-###, 0 unrecognized** (not degraded); assets/1458 = 53 files; index.html and lite.html each contain exactly 1 × NF_SHIP_EE:1458; unit on the stamped tree **1607 passed, 0 failed**.
- Stamp commit: **b31397578673e0af4bd6ffa24adb063d79b65166** "demo91: stamp NF_SHIP_EE:1458" (58 files: 5 modified + assets/1458/, mirroring prior stamp shape).
- Push: d80111d..b313975 to exo (carrying the hub-local stack 0b32d02 + c6cd3b2 with it), never forced; **ls-remote read-back == b31397578673e0af4bd6ffa24adb063d79b65166**; ~/nf-repo fast-forwarded to b313975 (tracked-dirty 0 after; the untracked demo92 gate copy was removed in the verify leg so the repo returns to its recon untracked set).
- Staged to awsbox ~/fox-phext-launch/site/ via the hub route (never installed to webroot): lite.html → site/index.html, index.html → site/nova-fox-full.html, assets/1458/ (53 files) → site/assets/1458/, assets/cover.jpg → site/assets/cover.jpg.
- Slot URL verification: every relative URL the staged index.html references RESOLVES inside the slot — assets/cover.jpg, packageUrl assets/1458/nova-fox.phext.gz, full-version link, assets/1458/manifest.json, assets/1458/nova-fox.phext. **Patch recorded:** the built lite index carried `"fullUrl": "index.html"` (exactly 1 occurrence); patched in the slot only to `"fullUrl": "nova-fox-full.html"` (hub/repo untouched), exactly as at EE 1388/1390/1405/1414/1427.
- sha256 verified at BOTH ends AFTER stamping:
  - site/nova-fox-full.html = hub index.html = **0589816ffcf0bda7ab6e79867a14b58a7ac3ac97844f776c87567d48bd8910e7** (match; also == ~/nf-repo builds/demo91/index.html after the ff).
  - site/index.html = **701872441fb2bf2cbebe7123b65ef814df8c8438851bc1c78db067a472a06b33** = hub lite.html (ef9b7cd2fe9ab6908b129153cbb7c9f8f2a7b42c73e701854a0f1cb9c166f6ca) plus exactly the recorded fullUrl patch.
  - assets/1458/nova-fox.phext **edca5de6128e170fe675320928c50d4d693f35c7d667ae127a084adb7e7ba771**, .gz **ff13c73ef590a8860b8c2b356e6c0554e676a792cd84ce739ae4ec9d3e1b3bac**, manifest.json **d5b879bc3d50ffd1b45e6551f845a16a36128715cfd1287a529f7949a472de86**, assets/cover.jpg **4509036b850d4d94970b4838e9b61b0a8cef2417e2bc83426f5c6584ce82faeb** — all identical hub ↔ awsbox.
  - Staged index.html and nova-fox-full.html each carry exactly 1 × NF_SHIP_EE:1458; full title "Nova Fox (EE1458)".
- Webroot NOT written: read-only before/after identical — /sites/web/fox.phext.io/index.html bccecf3ebd14eeabe1ba46c6b810f86056dfea80486e10293d3f5495d8e2bde4 and nova-fox-full.html 10bb5078493db367a87332b7456c2f287b51ffe0df519333defb71a67ba0f735; webroot assets/ still has no 1458 directory. Install remains Will's step: **Will runs the fixed install.sh on awsbox (his sudo step)**.

## 5. Ship status — ALL SHIPPED at EE 1458 (staged, not installed); producers may CLOSE
- PLAYER IDENTITY stack (F-GAME-45/46/54/55/56/57/58): **SHIPPED**.
- F-GAME-60: **SHIPPED**.
- F-GAME-61: **SHIPPED**.
- F-GAME-62: **SHIPPED**.
- F-GAME-44: **SHIPPED**.
- Slope-probe harness hardening: **SHIPPED**.
- Contact-noise fix (EE 1453–1454, demo91 c6cd3b2 — the fix for the EE 1450 gate failure, feedback #24): **SHIPPED** — carried by the EE 1458 staged build, stamp commit b313975 pushed to exo.

## Evidence files (this directory)
recon.out, build.out, gates.out, poll.out, stamp.out, commit.out, stage.out, verify.out, hub-*.sh, run-*.sh. Hub-side: /tmp/e2e87-console.txt (311 lines), /tmp/unit-ee1456.log, /tmp/unit-stamped-1456.log on aletheia-core.
