# Consumer EE1466 (run EE 1466–1468) — RESULT: GATE PASS → SHIPPED TO STAGING

## Verdict
**GATE PASS → SHIPPED.** The single pending MR — THE STRATUM (monster stream), tree builds/demo92 — was verified already landed in exo head `6131851` (feature commits 6773936 + cleanup 6131851 on delta base b313975, EE 1458 stamp), so landing was a verification, not a copy. Gate copy builds/demo93: unit **1644/0** and Jenkins nova-fox-e2e **#89 SUCCESS 265 passed / 0 failed** — no new failure names vs the lineage baseline (#88, 265/0, empty set). Stamped **NF_SHIP_EE:1467**, pushed to exo, staged to awsbox. Evidence class: read-back / verified hashes.

## 1. Recon (hub-side, aletheia-core) — PASS (recon.out)
- ~/nf-repo HEAD == origin/exo == ls-remote == `613185187a4939273710bc6f79c08d1fd0461ac8` (expected), branch exo, tracked-dirty 0. Pre-existing untracked only: builds/demo28/, demo74/, demo75/, demo76/, hub-verify-ee1080-readonly.sh.
- REBASE-NEEDED grep: **0** in every top-level *.md (BUILD-QUEUE.md, JOY-BANTER-DRAFT-EMISE.md, JOY-BANTER.md, MR-ENTRY.md, README.md).
- builds/demo92/index.html sha256 == `eacd0525b6cc90981115a8e9bae9539a4253635fdc3ea421d9e40a456502e725` (expected, match); exactly 1 × NF_SHIP_EE:1458; title "Nova Fox (EE1458)".
- Jenkins nova-fox-e2e idle (busyExecutors 0, queue 0, last build #88, next 89). Port **9582 verified FREE** (9578–9586 all free) and chosen. demo93 absent in ~/nf-repo and in every ~/nf-* worktree checked.
- Awsbox staging BEFORE: site/index.html `701872441fb2bf2cbebe7123b65ef814df8c8438851bc1c78db067a472a06b33`, site/nova-fox-full.html `0589816ffcf0bda7ab6e79867a14b58a7ac3ac97844f776c87567d48bd8910e7` (EE 1458 build; assets top out at 1458). Webroot BEFORE: index.html `bccecf3ebd14eeabe1ba46c6b810f86056dfea80486e10293d3f5495d8e2bde4`, nova-fox-full.html `10bb5078493db367a87332b7456c2f287b51ffe0df519333defb71a67ba0f735` (EE 1440 build live; assets top out at 1440).

## 2. Gate copy — demo93 (build.out)
- Fresh `cp -a builds/demo92 builds/demo93` in ~/nf-repo at head 6131851, exit 0; `diff -rq` demo92 vs demo93: **identical** (exit 0, no output); demo93/index.html sha256 `eacd0525…2e725`, exactly 1 × NF_SHIP_EE:1458 (inherited, pre-stamp).

## 3. Gates (Consumer Gate Standard EE 1088) — PASS (build.out, gates.out, poll.out)
- (a) Unit hub-side, builds/demo93: `node test3.mjs` exit 0 — **1644 passed, 0 failed** (matches expected; includes the 37 stratum checks).
- (b) E2E via Jenkins ONLY (cdp_test3.mjs never run directly): job **nova-fox-e2e**, build **#89**, queue item **699**, triggered EXACTLY ONCE via REST as builders (token read hub-side from /root/ldap-credentials.txt, never printed/logged, length 34; HTTP 201), params TREE=builds/demo93, HARNESS=cdp_test3.mjs, PORT=9582 (verified free; queue empty pre-trigger). Duration **396,702 ms**, result **SUCCESS**. E2E-SUMMARY: **265 passed, 0 failed**.
- Failed check name set: **NONE** — no new failure names vs the baseline (#88, 265/0, empty set) → gate PASSES.

## 4. Ship (stamp.out, commit.out, stage.out, verify.out)
- SHIP_EE = **1467** (computed at stamp time in fresh worktree ~/nf-ship-ee1466 at 6131851, branch consumer-ee1466).
- builds/demo92: NF_SHIP_EE:1458 → NF_SHIP_EE:1467 and title "Nova Fox (EE1458)" → "Nova Fox (EE1467)" in game3.js + page3.html; `python3 build3.py --lite` exit 0 — **narration: 35 beats embedded, 25 in manifest, 10 banter takes hooked as JOY-###, 0 unrecognized** (not degraded); assets/1467 = 53 files; index.html and lite.html each contain exactly 1 × NF_SHIP_EE:1467; unit on the stamped tree **1644 passed, 0 failed**.
- Stamp commit: **8b141318e70ed36cd82b3763e3b708e862e7df91** "demo92: stamp NF_SHIP_EE:1467" (58 files: 5 modified + assets/1467/, mirroring prior stamp shape).
- Push: 6131851..8b14131 to exo, never forced; **ls-remote read-back == 8b141318e70ed36cd82b3763e3b708e862e7df91**; ~/nf-repo fast-forwarded to 8b14131 (tracked-dirty 0 after; the untracked demo93 gate copy was removed in the verify leg so the repo returns to its recon untracked set).
- Staged to awsbox ~/fox-phext-launch/site/ via the hub route (never installed to webroot): lite.html → site/index.html, index.html → site/nova-fox-full.html, assets/1467/ (53 files) → site/assets/1467/, assets/cover.jpg → site/assets/cover.jpg.
- Slot URL verification: every relative URL the staged index.html references RESOLVES inside the slot — assets/cover.jpg, packageUrl assets/1467/nova-fox.phext.gz, full-version link, assets/1467/manifest.json, assets/1467/nova-fox.phext. **Patch recorded:** the built lite index carried `"fullUrl": "index.html"` (exactly 1 occurrence); patched in the slot only to `"fullUrl": "nova-fox-full.html"` (hub/repo untouched), exactly as at EE 1388/1390/1405/1414/1427/1456.
- sha256 verified at BOTH ends AFTER stamping:
  - site/nova-fox-full.html = hub index.html = **4c72a82de74d3efe4dfa55b335048089698e0242dde4363cbe8c427d68b8c4fa** (match; also == ~/nf-repo builds/demo92/index.html after the ff).
  - site/index.html = **3933e21e8430659458db164005252b64ae6f0620b3a09ecb88b3bd071a74db75** = hub lite.html (7f296ef3f2517dcd44265ad744c1d41488303db728b8c3e308f5da22c69a22dc) plus exactly the recorded fullUrl patch.
  - assets/1467/nova-fox.phext **9447b57752ca66254d0217a57b0140fbac324d0ab09e4b4d002a2fc1bcf07090**, .gz **bd500d6942337c165d687e85e83178f7c2ed13bee97371601eab7c3b51dac65c**, manifest.json **c8ed04490c1d2ff46a79d482accd7af2dc04620199107f62c967073418ec0787**, assets/cover.jpg **4509036b850d4d94970b4838e9b61b0a8cef2417e2bc83426f5c6584ce82faeb** — all identical hub ↔ awsbox.
  - Staged index.html and nova-fox-full.html each carry exactly 1 × NF_SHIP_EE:1467; full title "Nova Fox (EE1467)".
- Webroot NOT written: read-only before/after identical — /sites/web/fox.phext.io/index.html bccecf3ebd14eeabe1ba46c6b810f86056dfea80486e10293d3f5495d8e2bde4 and nova-fox-full.html 10bb5078493db367a87332b7456c2f287b51ffe0df519333defb71a67ba0f735; webroot assets/ still has no 1467 directory. Install remains Will's step: **Will runs the fixed install.sh on awsbox (his sudo step)**.

## 5. Ship status
- THE STRATUM (monster stream; demo92 build 6773936 + cleanup 6131851, delta base b313975): **SHIPPED at EE 1467** (staged, not installed); its producer may CLOSE.

## Evidence files (this directory)
recon.out, build.out, gates.out, poll.out, stamp.out, commit.out, stage.out, verify.out, hub-*.sh, run-*.sh. Hub-side: /tmp/e2e89-console.txt (311 lines), /tmp/unit-ee1466.log, /tmp/unit-stamped-1466.log on aletheia-core.
