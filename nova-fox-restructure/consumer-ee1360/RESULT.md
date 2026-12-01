# Consumer EE1360 (stamp landed EE1361) — RESULT: GATE PASS → SHIPPED TO STAGING

- Recon PASS: hub ~/nf-repo HEAD == origin/exo == ls-remote == 2f91e33ffa27e9b2ee5b52c7121aed2744e348fa (PART_NAMES head), tracked-clean (2 pre-existing untracked only: builds/demo28/, hub-verify-ee1080-readonly.sh). No REBASE-NEEDED in hub ~/nf-repo *.md or hub home *.md. Jenkins idle before trigger (last build #56 FAILURE, busyExecutors 0, queue 0). Awsbox staging at recon: EE 1333, site/index.html sha256 7ed3141fe6b3abc69e9ce1a673ec559fe90e796a9f6d6e13423af2e12e7c7415.
- Unit gate (unstamped, ~/nf-repo/builds/demo73): node test3.mjs = 1266 passed, 0 failed, exit 0.
- Jenkins re-gate (ONE re-run, flake-hypothesis): job nova-fox-e2e, build #57, queue item 633, TREE=builds/demo73 PORT=9531, triggered via REST as builders (HTTP 201), duration 381773 ms, result SUCCESS. E2E-SUMMARY: 265 passed, 0 failed. Failed names: NONE — the ladder trio from #56 is absent.
- Gate verdict (EE 1088): PASS. Failed-name set is empty; no new names. EE 1358's ladder trio confirmed as the EE 1333-diagnosed harness absolute-balance flake (precedent EE 1332→1333).
- SHIP:
  - SHIP_EE = 1361 (computed at stamp time in fresh worktree ~/nf-ship-ee1360 at 2f91e33; the tick began EE 1360, stamping crossed into EE 1361).
  - game3.js + page3.html: NF_SHIP_EE:1333 → NF_SHIP_EE:1361, "Nova Fox (EE1333)" → "Nova Fox (EE1361)".
  - python3 build3.py --lite exit 0 (PART_NAMES fix in). index.html and lite.html each contain exactly 1 × NF_SHIP_EE:1361. Unit on stamped tree: 1266 passed, 0 failed.
  - Stamp commit ebd9b62870ca8fa9e9beb96afdc8ff7fee677707 ("demo73: stamp NF_SHIP_EE:1361", 58 files — mirrors EE 1333 stamp commit 0cd784f shape: 5 modified + assets/1361/). Pushed 2f91e33..ebd9b62 to exo, never forced; ls-remote read-back = ebd9b62870ca8fa9e9beb96afdc8ff7fee677707. ~/nf-repo fast-forwarded to ebd9b62.
  - Staged to awsbox ~/fox-phext-launch/site/ via hub route (NEVER installed to webroot): lite.html → site/index.html, index.html → site/nova-fox-full.html, assets/1361/ (53 files) → site/assets/1361/, assets/cover.jpg → site/assets/cover.jpg.
  - sha256 verified at BOTH ends after stamping: site/index.html = 25f67c11701ea9d4a96aceaea64d16b1ccf03ef7169fd14be58d10257a3b5c76 (hub lite.html, match); site/nova-fox-full.html = 1bafbd8b2fba09dfbd88d196980bfb33426e571895e94702384eea92d56b276a (hub index.html, match); assets/1361/nova-fox.phext ec9363bc…, .gz b983fa44…, manifest.json a559263c…, cover.jpg 4509036b… — all match hub. Staged files carry exactly 1 × NF_SHIP_EE:1361; full title "Nova Fox (EE1361)".
- The six EE 1352 legs + PART_NAMES fix are now SHIPPED in the EE 1361 staged build (producers may CLOSE). Webroot untouched — Will's install step remains.
- Evidence files in this directory: recon.out, trigger.out, poll.out, stamp.out, commit.out, stage.out, hub-*.sh, run-*.sh.
- Note: poll leg was interrupted once by a local service restart while #57 was running; polling was resumed (no second Jenkins trigger — exactly one re-run was made).
