# Consumer classifyStroke (run EE 1493–1494) — RESULT: GATE PASS → SHIPPED TO STAGING

## Verdict
**GATE PASS → SHIPPED.** The single pending MR — `classifyStroke` closing-segment seam fix (engine stream), tree builds/demo95, feature commit f4afc5951f2bc48752dacc995a801d423e654f30, delta base b658c761656a4a56e5546e9dc10b6938c31a7686 (EE 1487 stamp) — was verified already landed as the exo head, so landing was a verification, not a copy/merge. Gate copy builds/demo96: unit **1697/0** and Jenkins nova-fox-e2e **#97 SUCCESS 265 passed / 0 failed** — no new failure names vs the empty lineage baseline. Stamped **NF_SHIP_EE:1494**, pushed to exo, staged to awsbox. Evidence class: read-back / verified hashes.

## 1. Recon (hub-side, aletheia-core) — PASS (recon.out)
- ~/nf-repo HEAD == origin/exo == ls-remote == `f4afc5951f2bc48752dacc995a801d423e654f30` (expected), branch exo, tracked-dirty 0. Pre-existing untracked only: builds/demo28/, demo74/, demo75/, demo76/, hub-verify-ee1080-readonly.sh.
- REBASE-NEEDED grep: **0** total across top-level *.md.
- builds/demo95/index.html sha256 == `1fda39a6e93aa2d718ed7ced410845eb418497bf33fd372f393c987868d9d765` (expected), size 6,263,786, exactly 1 × NF_SHIP_EE:1487; title "Nova Fox (EE1487)".
- Jenkins nova-fox-e2e idle (busyExecutors 0, queue 0, last build #96 SUCCESS, next 97). Port **9596 verified FREE** (9596–9603 all free) and chosen. builds/demo96 absent in ~/nf-repo and in every ~/nf-* worktree checked.
- Awsbox staging BEFORE: site/index.html `364f0e8b82b5c67de172cc3fd0469ba37c15dafa9788c4a2a3b4ef7853a39de9`, site/nova-fox-full.html `bc62c63f8b46d439ad236004e1afb58e30051faf44dafa50dc5b46baa4eb688b`, cover `4509036b850d4d94970b4838e9b61b0a8cef2417e2bc83426f5c6584ce82faeb` (EE 1487 build; assets top out at 1487). Webroot BEFORE: index.html `bccecf3ebd14eeabe1ba46c6b810f86056dfea80486e10293d3f5495d8e2bde4`, nova-fox-full.html `10bb5078493db367a87332b7456c2f287b51ffe0df519333defb71a67ba0f735` (assets top out at 1440).

## 2. Gate copy — demo96 (build.out)
- Fresh `cp -a builds/demo95 builds/demo96` in ~/nf-repo at head f4afc59, exit 0; `diff -rq` demo95 vs demo96: **identical** (exit 0, no output); demo96/index.html sha256 `1fda39a6…d765`, exactly 1 × NF_SHIP_EE:1487 (inherited, pre-stamp).

## 3. Gates (Consumer Gate Standard EE 1088) — PASS (build.out, gates.out, poll.out)
- (a) Unit hub-side, builds/demo96: `node test3.mjs` exit 0 — **1697 passed, 0 failed** (matches expected / MR evidence).
- (b) E2E via Jenkins ONLY (cdp_test3.mjs never run directly): job **nova-fox-e2e**, build **#97**, queue item **715**, triggered EXACTLY ONCE via REST as builders (token read hub-side from /root/ldap-credentials.txt, never printed/logged, length 34; HTTP 201), params TREE=builds/demo96, HARNESS=cdp_test3.mjs, PORT=9596 (verified free; queue empty pre-trigger). Duration **291,696 ms**, result **SUCCESS**. E2E-SUMMARY: **265 passed, 0 failed**.
- Failed check name set: **NONE** — no new failure names vs the lineage baseline (265/0, empty set) → gate PASSES.

## 4. Ship (stamp.out, commit.out, stage.out, verify.out)
- SHIP_EE = **1494** (computed at stamp time in fresh worktree ~/nf-ship-ee1494 at f4afc59, branch consumer-ee1494).
- builds/demo95: NF_SHIP_EE:1487 → NF_SHIP_EE:1494 and title "Nova Fox (EE1487)" → "Nova Fox (EE1494)" in game3.js + page3.html; `python3 build3.py --lite` exit 0 — **narration: 35 beats embedded, 25 in manifest, 10 banter takes hooked as JOY-###, 0 unrecognized** (not degraded); assets/1494 = 53 files; index.html and lite.html each contain exactly 1 × NF_SHIP_EE:1494; unit on the stamped tree **1697 passed, 0 failed**.
- Stamp commit: **22f0e0ac5a1eb22bbf8cf9b61c479067d8c43461** "demo95: stamp NF_SHIP_EE:1494" (58 files: 5 modified + assets/1494/).
- Push: f4afc59..22f0e0a to exo, never forced; **ls-remote read-back == 22f0e0ac5a1eb22bbf8cf9b61c479067d8c43461**; ~/nf-repo fast-forwarded to 22f0e0a (tracked-dirty 0 after; the untracked demo96 gate copy was removed in the verify leg).
- Staged to awsbox ~/fox-phext-launch/site/ via the hub route (never installed to webroot): lite.html → site/index.html, index.html → site/nova-fox-full.html, assets/1494/ (53 files) → site/assets/1494/, assets/cover.jpg → site/assets/cover.jpg.
- Slot URL verification: every relative URL the staged index.html references RESOLVES inside the slot — assets/cover.jpg, packageUrl assets/1494/nova-fox.phext.gz, full-version link, assets/1494/manifest.json, assets/1494/nova-fox.phext. **Patch recorded:** the built lite index carried `"fullUrl": "index.html"` (exactly 1 occurrence); patched in the slot only to `"fullUrl": "nova-fox-full.html"` (hub/repo untouched), exactly as in prior consumer ships.
- sha256 verified at BOTH ends AFTER stamping:
  - site/nova-fox-full.html = hub index.html = **4e5a596c6ca51efc95f2cc78a38ace967e4263882216de310575a137d085a168** (match; also == ~/nf-repo builds/demo95/index.html after the ff).
  - site/index.html = **8299d68674963acf7389e8221ff8253d8663e5a2728c9bb5941507cd99e7f4ed** = hub lite.html (0a8e8a98881da08c38b31c289f355ee2fd11653c2428746e4ac112f1b613277d) plus exactly the recorded fullUrl patch.
  - assets/1494/nova-fox.phext **009093ed40dfcf4bcb32361d4a1e9feffc49cf31077ca47bb420420a4b5b4f20**, .gz **e24504721c04fab715f56995720bf06a8345bd60eadd5f902e0ee071a212f91e**, manifest.json **4917f4bfb87314ffa8219ace3b4bc0e80912ae2fb20d0893f696aa5901264cd7**, assets/cover.jpg **4509036b850d4d94970b4838e9b61b0a8cef2417e2bc83426f5c6584ce82faeb** — all identical hub ↔ awsbox.
  - Staged index.html and nova-fox-full.html each carry exactly 1 × NF_SHIP_EE:1494; full title "Nova Fox (EE1494)".
- Webroot NOT written: read-only before/after identical — /sites/web/fox.phext.io/index.html bccecf3ebd14eeabe1ba46c6b810f86056dfea80486e10293d3f5495d8e2bde4 and nova-fox-full.html 10bb5078493db367a87332b7456c2f287b51ffe0df519333defb71a67ba0f735; webroot assets/ still has no 1494 directory. Install remains Will's step: **Will runs the fixed install.sh on awsbox (his sudo step)**.

## 5. Ship status
- `classifyStroke` closing-segment seam fix (engine stream; demo95 feature f4afc59, delta base b658c76): **SHIPPED at EE 1494** (staged, not installed); its producer may CLOSE.

## Evidence files (this directory)
recon.out, build.out, gates.out, poll.out, stamp.out, commit.out, stage.out, verify.out, hub-*.sh, run-*.sh. Hub-side: /tmp/e2e97-console.txt, /tmp/unit-classify.log, /tmp/unit-stamped-classify.log on aletheia-core.
