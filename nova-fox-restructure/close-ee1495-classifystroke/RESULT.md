# CLOSE verification — classifyStroke closing-segment seam fix — EE 1495

Verifier: read-only hub-side verification only. No edits, commits, pushes, staging, Jenkins triggers, or awsbox writes were performed.
Verified at: Sun 2026-11-29 12:17–12:18 UTC / 06:17–06:18 CST (EE 1495, computed EE = floor((now−1795327200)/420)+1 = 1495)
Route: ~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core (100.88.154.1, wbic16), then hub → awsbox (100.78.221.38, wbic16) nested SSH for staging/webroot checks.
Item: `classifyStroke` closing-segment seam fix (engine stream), shipped + staged at EE 1494 per DEV-LOOP-LOG.md.
Expected ship record: tree builds/demo95, feature commit f4afc5951f2bc48752dacc995a801d423e654f30, stamp commit 22f0e0ac5a1eb22bbf8cf9b61c479067d8c43461, unit 1697/0, Jenkins nova-fox-e2e #97 SUCCESS 265/0 (per consumer RESULT at ~/workspace/nova-fox-restructure/consumer-classifystroke/RESULT.md — not re-run in this read-only CLOSE verification).

## Verdict: PASS — all 5 checks

## 1. ~/nf-repo HEAD / origin/exo / ls-remote — PASS
- Host: aletheia-core, ~/nf-repo
- Branch: exo
- HEAD: 22f0e0ac5a1eb22bbf8cf9b61c479067d8c43461 — matches expected stamp commit
- origin/exo (remote-tracking): 22f0e0ac5a1eb22bbf8cf9b61c479067d8c43461
- `git ls-remote origin exo`: 22f0e0ac5a1eb22bbf8cf9b61c479067d8c43461 refs/heads/exo
- Tracked-dirty count: 0
- Untracked only (pre-existing, as in consumer recon): builds/demo28/, builds/demo74/, builds/demo75/, builds/demo76/, hub-verify-ee1080-readonly.sh

## 2. REBASE-NEEDED grep, top-level *.md in ~/nf-repo — PASS
- Total lines matching REBASE-NEEDED across top-level *.md: 0 (expected 0)
- Per-file counts all 0: BUILD-QUEUE.md, JOY-BANTER-DRAFT-EMISE.md, JOY-BANTER.md, MR-ENTRY.md, README.md
- grep -l returned no files (exit 1 = no match)

## 3. builds/demo95 hashes / stamp — PASS
- builds/demo95/index.html sha256: 4e5a596c6ca51efc95f2cc78a38ace967e4263882216de310575a137d085a168 — matches expected staged full hash exactly
- NF_SHIP_EE:1494 count in index.html: exactly 1 (and it is the only NF_SHIP_EE token in the file)
- builds/demo95/lite.html sha256: 0a8e8a98881da08c38b31c289f355ee2fd11653c2428746e4ac112f1b613277d
- NF_SHIP_EE:1494 count in lite.html: exactly 1
- builds/demo95/assets/1494: present, 53 files by `find -type f` (41 top-level entries by `ls`, remainder in subdirectories) — matches expected 53

## 4. Awsbox staging (via hub route) — PASS
Staging dir: ~/fox-phext-launch/site/ on awsbox (host ip-172-30-1-197)
- site/nova-fox-full.html sha256: 4e5a596c6ca51efc95f2cc78a38ace967e4263882216de310575a137d085a168 — matches expected, and matches hub builds/demo95/index.html
- site/index.html sha256: 8299d68674963acf7389e8221ff8253d8663e5a2728c9bb5941507cd99e7f4ed — matches expected (hub lite.html + recorded fullUrl patch, per consumer RESULT)
- NF_SHIP_EE:1494 count: exactly 1 in nova-fox-full.html, exactly 1 in index.html; each file's only NF_SHIP_EE token is 1494
- site/assets/1494: present, 53 files by `find -type f` (41 top-level by `ls`) — matches expected 53

## 5. Webroot state — PASS (still EE 1440, NOT installed)
Webroot: /sites/web/fox.phext.io/ on awsbox
- index.html sha256: bccecf3ebd14eeabe1ba46c6b810f86056dfea80486e10293d3f5495d8e2bde4
- nova-fox-full.html sha256: 10bb5078493db367a87332b7456c2f287b51ffe0df519333defb71a67ba0f735
- Both hashes identical to the consumer's before/after webroot record.
- NF_SHIP_EE:1440 count: exactly 1 in index.html, exactly 1 in nova-fox-full.html; each file's only NF_SHIP_EE token is 1440
- NF_SHIP_EE:1494 count: 0 in both webroot files
- Webroot assets/1494: absent (`ls: cannot access 'assets/1494': No such file or directory`); webroot assets top out at 1440 (listing: 1037, 1046, 1073, 1198, 1207, 1273, 1306, 1319, 1333, 1361, 1390, 1405, 1414, 1427, 1440, cover.jpg)
- Conclusion: EE 1494 build is staged only; webroot still serves the EE 1440 build. Install remains Will's sudo step.

## Notes
- DEV-LOOP-LOG.md was NOT edited by this verifier, per task — the coordinator records the CLOSE entry.
- No mismatches found on any check.
