# CLOSE verification — THE WITHE — EE 1505

Verifier: read-only hub-side verification only. No edits to any game tree, no staging, stamping, pushes, Jenkins triggers, or awsbox webroot/staging writes were performed.
Verified at: 2026-11-29 07:30:28–07:30:39 CST (hub times 2026-11-29T07:30:28-06:00 / 07:30:37-06:00; EE_NOW computed in scripts = 1505, EE = floor((now−1795327200)/420)+1)
Route: ~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core (100.88.154.1, wbic16), then hub → awsbox (100.78.221.38, wbic16) nested SSH for staging/webroot checks.
Item: THE WITHE (monster stream), shipped + staged at EE 1504 per DEV-LOOP-LOG.md (consumer re-gate EE 1503–1504: unit 1736/0, Jenkins nova-fox-e2e #100 265/0 — not re-run in this read-only CLOSE verification).
Evidence files in this directory: hub-verify.sh, run-hub-verify.sh, verify.out, hub-awsbox.sh, run-hub-awsbox.sh, awsbox.out.

## Verdict: PASS — all 5 checks

## 1. ~/nf-repo HEAD / origin/exo / ls-remote — PASS
- Host: aletheia-core, ~/nf-repo
- Branch: exo
- git fetch origin exo: exit 0
- HEAD: 8d9d5c83f01fc7a1cba50145daabe3e933083058 — matches expected stamp commit
- origin/exo (remote-tracking): 8d9d5c83f01fc7a1cba50145daabe3e933083058
- `git ls-remote origin exo`: 8d9d5c83f01fc7a1cba50145daabe3e933083058 refs/heads/exo
- HEAD subject: `demo96: stamp NF_SHIP_EE:1504` (log: 8d9d5c8 stamp, 2534bfe THE WITHE build, 22f0e0a demo95 stamp 1494)
- Tracked-dirty count: 0
- Untracked only: builds/demo28/, builds/demo74/, builds/demo75/, builds/demo76/, hub-verify-ee1080-readonly.sh

## 2. REBASE-NEEDED grep, top-level *.md in ~/nf-repo — PASS
- Total lines matching REBASE-NEEDED across top-level *.md: 0
- Per-file counts all 0: BUILD-QUEUE.md, JOY-BANTER-DRAFT-EMISE.md, JOY-BANTER.md, MR-ENTRY.md, README.md

## 3. builds/demo96 hashes / stamp — PASS
- builds/demo96/index.html sha256: b31309356c57a4366b4fc6b2ffba49bd3e6d35d284066bac2e321983536ae6ba — matches expected stamped full build hash exactly
- NF_SHIP_EE:1504 count in index.html: exactly 1 (and it is the only NF_SHIP_EE token in the file)
- builds/demo96/lite.html sha256: 2b87f57b99df2f1da1e2254cb8a2c649985762a2f1b8f00662d431014ebab31d — matches expected exactly
- NF_SHIP_EE:1504 count in lite.html: exactly 1 (only NF token)
- builds/demo96/assets/1504: 53 files by `find -type f`

## 4. Awsbox staging (via hub route) — PASS
Staging dir: ~/fox-phext-launch/site/ on awsbox (host ip-172-30-1-197)
- site/nova-fox-full.html sha256: b31309356c57a4366b4fc6b2ffba49bd3e6d35d284066bac2e321983536ae6ba — matches expected, and matches hub builds/demo96/index.html
- site/index.html sha256: 0de273337976b951e552e67c334095e59cbdf505109b5d72032fc6174f704015 — matches expected (hub lite hash plus the recorded slot-only fullUrl patch, per the EE 1503–1504 ship record)
- NF_SHIP_EE:1504 count: exactly 1 in nova-fox-full.html, exactly 1 in index.html; each file's only NF_SHIP_EE token is 1504
- site/assets/1504: present, 53 files by `find -type f` — matches expected 53 (staging assets listing also shows prior EEs through 1504 plus cover.jpg)

## 5. Webroot state — PASS (still EE 1440, NOT installed)
Webroot: /sites/web/fox.phext.io/ on awsbox
- index.html sha256: bccecf3ebd14eeabe1ba46c6b810f86056dfea80486e10293d3f5495d8e2bde4
- nova-fox-full.html sha256: 10bb5078493db367a87332b7456c2f287b51ffe0df519333defb71a67ba0f735
- Both hashes identical to the consumer re-gate's before/after webroot record.
- NF_SHIP_EE:1504 count: 0 in both webroot files
- NF_SHIP_EE:1440 count: exactly 1 in index.html, exactly 1 in nova-fox-full.html; each file's only NF_SHIP_EE token is 1440
- Webroot assets/1504: absent (`ls: cannot access '/sites/web/fox.phext.io/assets/1504': No such file or directory`, find count 0); webroot assets top out at 1440 (listing: 1037, 1046, 1073, 1198, 1207, 1273, 1306, 1319, 1333, 1361, 1390, 1405, 1414, 1427, 1440, cover.jpg)
- Conclusion: EE 1504 build is staged only; webroot still serves the EE 1440 build. Install remains Will's sudo step.

## Notes
- DEV-LOOP-LOG.md was NOT edited by this verifier, per task — the coordinator records the CLOSE entry.
- No mismatches found on any check.
