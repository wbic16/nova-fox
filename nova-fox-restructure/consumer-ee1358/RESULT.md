# Consumer EE1358 — RESULT: GATE BLOCKED (no ship, no stage)

- Recon PASS: origin/exo == HEAD == f8edfcdb26f454953335c2c23695323317648f8f, tracked-clean (2 pre-existing untracked only); ~/nf-partnames b2e8cffea2326c287881227b7f26a25d255c922c parent f8edfcd, diff ONLY builds/demo73/build3.py PART_NAMES (+collectibles, +xfactor); no REBASE-NEEDED.
- LAND: cherry-pick of b2e8cff onto f8edfcd in ~/nf-repo -> new commit 2f91e33ffa27e9b2ee5b52c7121aed2744e348fa (same delta, 1 file, +2/-1). Pushed f8edfcd..2f91e33 to exo, never forced. ls-remote read-back = 2f91e33ffa27e9b2ee5b52c7121aed2744e348fa.
- Unit gate: node test3.mjs on landed tree = 1266 passed, 0 failed, exit 0.
- Jenkins e2e: job nova-fox-e2e, build #56 (queue 631), TREE=builds/demo73 PORT=9531, duration 366858 ms, result FAILURE. E2E-SUMMARY: 262 passed, 3 failed.
- Failed names verbatim:
  1. ladder: ten conversions through the panel mint ten credits
  2. ladder: buying the pip through its button charges 5, once, and records the rung
  3. ladder: a Beat 2 rung is refused through the shop's own path, purse untouched
- Gate verdict (EE 1088): BLOCKED. Baseline EE1356 #55 was 265/0 (empty failure set) on f8edfcd; these 3 ladder names are NEW vs that baseline. Per consumer instructions, new failure names block the ship and are charged to the BUILD, not the merged features. (Note for coordinator: this is the same ladder trio seen in Jenkins #52, diagnosed at EE 1333 as a harness absolute-balance flake; the PART_NAMES delta touches only build3.py Lite names. No re-run was performed — this run's instructions made new names a hard block.)
- SHIP/STAGE: NOT performed. No NF_SHIP_EE stamp, no stamp commit, no push beyond the land, no awsbox staging. Awsbox staging remains the EE 1333 build (recon: site/index.html sha256 7ed3141fe6b3abc69e9ce1a673ec559fe90e796a9f6d6e13423af2e12e7c7415, site/nova-fox-full.html sha256 19a7593991412cb56ddfade68b5b976d0617b16bcaf1afa744c8876761aa2631, NF_SHIP_EE:1333). Webroot never touched.
- The six EE 1352 legs + PART_NAMES fix are landed on exo at 2f91e33 but remain NOT shipped / NOT closed.
- Evidence files in this directory: recon.out, land.out, trigger.out, poll.out, hub-*.sh, run-*.sh.
