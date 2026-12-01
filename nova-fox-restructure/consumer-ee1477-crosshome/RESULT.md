# Consumer EE1477 (run EE 1476–1478) — RESULT: GATE PASS → SHIPPED TO STAGING

## Verdict
**GATE PASS → SHIPPED.** The single pending MR — `crossHomeToNova` second-call-site timeout follow-up (engine stream), tree builds/demo93 — was verified already landed in exo head `039e1b9` (probe commit 2783839 + fix commit 039e1b9 on delta base 8b14131; the fix commit's own delta vs the probe commit is exactly 1 file, `M builds/demo93/cdp_test3.mjs`, +22), so landing was a verification, not a copy. Gate copy builds/demo94: unit **1644/0** and Jenkins nova-fox-e2e **#92 SUCCESS 265 passed / 0 failed** — no new failure names vs the empty lineage baseline. Stamped **NF_SHIP_EE:1477**, pushed to exo, staged to awsbox. Evidence class: read-back / verified hashes.

## 1. Recon (hub-side, aletheia-core) — PASS (recon.out)
- ~/nf-repo HEAD == origin/exo == ls-remote == `039e1b995a7ad11b436679f67ffdaca5c56eaaf1` (expected), branch exo, tracked-dirty 0. Pre-existing untracked only: builds/demo28/, demo74/, demo75/, demo76/, hub-verify-ee1080-readonly.sh.
- REBASE-NEEDED grep: **0** in every top-level *.md (BUILD-QUEUE.md, JOY-BANTER-DRAFT-EMISE.md, JOY-BANTER.md, MR-ENTRY.md, README.md).
- builds/demo93/index.html sha256 == `4c72a82de74d3efe4dfa55b335048089698e0242dde4363cbe8c427d68b8c4fa` (expected prefix match); exactly 1 × NF_SHIP_EE:1467; title "Nova Fox (EE1467)". builds/demo93/cdp_test3.mjs sha256 == `dda24d3ef12d0c3ad768fbe95be52126a6cc6b412e808d562aece6793968aa4a` (expected prefix match).
- Jenkins nova-fox-e2e idle (busyExecutors 0, queue 0, last build #91, next 92). Port **9578 verified FREE** (9578–9586 all free) and chosen. demo94 absent in ~/nf-repo and in every ~/nf-* worktree checked.
- Awsbox staging BEFORE: site/index.html `3933e21e8430659458db164005252b64ae6f0620b3a09ecb88b3bd071a74db75`, site/nova-fox-full.html `4c72a82de74d3efe4dfa55b335048089698e0242dde4363cbe8c427d68b8c4fa` (EE 1467 build; assets top out at 1467). Webroot BEFORE: index.html `bccecf3ebd14eeabe1ba46c6b810f86056dfea80486e10293d3f5495d8e2bde4`, nova-fox-full.html `10bb5078493db367a87332b7456c2f287b51ffe0df519333defb71a67ba0f735` (EE 1440 build live; assets top out at 1440).

## 2. Gate copy — demo94 (build.out)
- Fresh `cp -a builds/demo93 builds/demo94` in ~/nf-repo at head 039e1b9, exit 0; `diff -rq` demo93 vs demo94: **identical** (exit 0, no output); demo94/index.html sha256 `4c72a82d…c4fa`, exactly 1 × NF_SHIP_EE:1467 (inherited, pre-stamp).

## 3. Gates (Consumer Gate Standard EE 1088) — PASS (build.out, gates.out, poll.out)
- (a) Unit hub-side, builds/demo94: `node test3.mjs` exit 0 — **1644 passed, 0 failed** (matches expected).
- (b) E2E via Jenkins ONLY (cdp_test3.mjs never run directly): job **nova-fox-e2e**, build **#92**, queue item **705**, triggered EXACTLY ONCE via REST as builders (token read hub-side from /root/ldap-credentials.txt, never printed/logged, length 34; HTTP 201), params TREE=builds/demo94, HARNESS=cdp_test3.mjs, PORT=9578 (verified free; queue empty pre-trigger). Duration **321,710 ms**, result **SUCCESS**. E2E-SUMMARY: **265 passed, 0 failed**.
- Failed check name set: **NONE** — no new failure names vs the lineage baseline (265/0, empty set) → gate PASSES.

## 4. Ship (stamp.out, commit.out, stage.out, verify.out)
- SHIP_EE = **1477** (computed at stamp time in fresh worktree ~/nf-ship-ee1477 at 039e1b9, branch consumer-ee1477).
- builds/demo93: NF_SHIP_EE:1467 → NF_SHIP_EE:1477 and title "Nova Fox (EE1467)" → "Nova Fox (EE1477)" in game3.js + page3.html; `python3 build3.py --lite` exit 0 — **narration: 35 beats embedded, 25 in manifest, 10 banter takes hooked as JOY-###, 0 unrecognized** (not degraded); assets/1477 = 53 files; index.html and lite.html each contain exactly 1 × NF_SHIP_EE:1477; unit on the stamped tree **1644 passed, 0 failed**.
- Stamp commit: **bbd9f323ef4240afae909982fa662651f3235e8e** "demo93: stamp NF_SHIP_EE:1477" (58 files: 5 modified + assets/1477/, mirroring prior stamp shape).
- Push: 039e1b9..bbd9f32 to exo, never forced; **ls-remote read-back == bbd9f323ef4240afae909982fa662651f3235e8e**; ~/nf-repo fast-forwarded to bbd9f32 (tracked-dirty 0 after; the untracked demo94 gate copy was removed in the verify leg so the repo returns to its recon untracked set).
- Staged to awsbox ~/fox-phext-launch/site/ via the hub route (never installed to webroot): lite.html → site/index.html, index.html → site/nova-fox-full.html, assets/1477/ (53 files) → site/assets/1477/, assets/cover.jpg → site/assets/cover.jpg.
- Slot URL verification: every relative URL the staged index.html references RESOLVES inside the slot — assets/cover.jpg, packageUrl assets/1477/nova-fox.phext.gz, full-version link, assets/1477/manifest.json, assets/1477/nova-fox.phext. **Patch recorded:** the built lite index carried `"fullUrl": "index.html"` (exactly 1 occurrence); patched in the slot only to `"fullUrl": "nova-fox-full.html"` (hub/repo untouched), exactly as at EE 1388/1390/1405/1414/1427/1456/1466.
- sha256 verified at BOTH ends AFTER stamping:
  - site/nova-fox-full.html = hub index.html = **bfaf6c0126859a1cb54ffa76ab6968b74b0cf65a4952a3e9732b362255658603** (match; also == ~/nf-repo builds/demo93/index.html after the ff).
  - site/index.html = **04c1281a64e7d7989ad0f4e1d098ee5aaa3554e5dbaf07f99065eb057ada73b6** = hub lite.html (2da31443e4b5e4ee46ab4632a38778a480b5ea1b52218168f48cdac256df56f8) plus exactly the recorded fullUrl patch.
  - assets/1477/nova-fox.phext **abbbb72590e1f3e74d616c451a0d500f095599c5e43143f63da80beffa635d00**, .gz **6e52a53a2fc445e0c4cdf8d018a6ae964bec9256540a9342e1f52d330e8fae6d**, manifest.json **b1152ddd89ce6c1304eb290c9ebd1a7165579ea2e8e7349878ee6c8301af56fa**, assets/cover.jpg **4509036b850d4d94970b4838e9b61b0a8cef2417e2bc83426f5c6584ce82faeb** — all identical hub ↔ awsbox.
  - Staged index.html and nova-fox-full.html each carry exactly 1 × NF_SHIP_EE:1477; full title "Nova Fox (EE1477)".
- Webroot NOT written: read-only before/after identical — /sites/web/fox.phext.io/index.html bccecf3ebd14eeabe1ba46c6b810f86056dfea80486e10293d3f5495d8e2bde4 and nova-fox-full.html 10bb5078493db367a87332b7456c2f287b51ffe0df519333defb71a67ba0f735; webroot assets/ still has no 1477 directory. Install remains Will's step: **Will runs the fixed install.sh on awsbox (his sudo step)**.

## 5. Ship status
- `crossHomeToNova` second-call-site timeout follow-up (engine stream; demo93 probe 2783839 + fix 039e1b9, delta base 8b14131): **SHIPPED at EE 1477** (staged, not installed); its producer may CLOSE.

## Evidence files (this directory)
recon.out, build.out, gates.out, poll.out, stamp.out, commit.out, stage.out, verify.out, hub-*.sh, run-*.sh. Hub-side: /tmp/e2e92-console.txt (316 lines), /tmp/unit-ee1477.log, /tmp/unit-stamped-1477.log on aletheia-core.
