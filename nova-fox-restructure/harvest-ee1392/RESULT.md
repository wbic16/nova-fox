# HARVEST verification — EE 1392 (read-only)

Tick: EE 1392, 2026-11-28 18:19–18:2x CST (hub snapshot 18:19:36 CST, EE_NOW=1392 at hub).
Scope honoured: no game-tree edit, no commit/push/merge/stamp/stage, no Jenkins trigger,
no DEV-LOOP-LOG.md edit, no credential file read. Evidence class: read-back.
Files in this directory: hub-harvest.sh, run-harvest.sh, recon.out,
gw-ideas.txt, gw-board.txt, gw-ledger.txt, RESULT.md (this file).

## Verdicts (one line per priority)

- **Priority (1) REBASE-NEEDED: does NOT fire — open flag count = 0.**
- **Priority (2) pending MRs / consumer: does NOT fire — no MERGE REQUEST remains pending/unlanded.**
- Therefore this tick is HARVEST + CHOOSE, as EE 1391's next-tick line named.

## 1. Hub state (aletheia-core, ~/nf-repo, via fleet-ssh.sh; script scp'd then invoked by bare path)

- fetch origin exo: exit 0.
- HEAD == origin/exo == ls-remote exo == `a2534458aba858d91873594c7a94fb23b1ae6de2`
  (stamp commit "demo77: stamp NF_SHIP_EE:1390") — all three equal, unchanged from EE 1391 CLOSE.
- Branch: `exo`. Tracked dirty: **0**. Untracked (5, all known): builds/demo28/, builds/demo74/,
  builds/demo75/, builds/demo76/, hub-verify-ee1080-readonly.sh.
- Log -4: a253445 (stamp EE 1390) / d3fd6ad (ladder landing) / 8474442 (consumer build tree) /
  bbe9034 (touch-harness landing).
- Worktrees: 66 entries in `git worktree list`. Relevant HEADs (short):
  nf-repo a253445 [exo]; nf-flicker e648ae6 [flicker-build]; nf-harnessfix b6a9719
  [harness-touchfix-ee1379]; nf-ladderfix 354a901 [ladderfix-ee1386];
  nf-ship-ee1388 a253445 [consumer-ee1388]; nf-identity c109c03 [player-identity];
  nf-tune2 b6550d4 [tune-movement-v2]; nf-tune a4cda5f; nf-a2-consumer d53e173;
  nf-ship-ee1360 ebd9b62; plus the a2-* set unchanged (carve 6cc00f3, dial 65f7dcb,
  grav 124b109, harness c1c1749, load 8d0dd54, monster c166396, move c380bf8,
  narr a54c94d, polish 2b0b2d8, portal f156e2a, skysso 22ec57f) and the
  g*/mw*/consumer/ship worktrees listed in full in recon.out.
  Full per-directory HEAD list: recon.out.

## 2. REBASE-NEEDED check — explicit count 0 (open)

- Hub-side this tick: grep total **0** in ~/nf-repo top-level *.md (5 files, each 0),
  **0** in hub home ~/*.md (44 files, each 0), **0** in ~/nf-repo/builds/demo77/*.md.
- Local DEV-LOOP-LOG.md: the string occurs historically (299 hits file-wide, all in
  priority-check / consumer-flag / cleared-flag narrative); the only flag ever opened
  (THE FLICKER, EE 1369) was **CLEARED at EE 1373–1375**, and the EE 1388–1391 entries
  each record "no open flag". No open REBASE-NEEDED flag exists.

## 3. Pending MR check (local DEV-LOOP-LOG tail, EE 1388–1391)

- EE 1388–1390 CONSUMER re-gate landed and shipped all three pending MRs at EE 1390:
  touch-harness b6a9719 (consumer landing bbe9034), THE FLICKER e648ae6 (in demo77 tree
  8474442), ladder fix 354a901 (consumer landing d3fd6ad); gates PASS (unit 1350/0,
  Jenkins nova-fox-e2e #69 265/0); stamp a253445 pushed to exo; staged to awsbox.
- EE 1391 CLOSE closed all three as SHIPPED at EE 1390 (demo77, staged not installed —
  Will's install.sh step remains his). Its next-tick line: "no item mid-pipeline in the
  loop line and no MR pending — HARVEST + CHOOSE the next item".
- **No MERGE REQUEST remains pending/unlanded.** Consumer does not fire.
- CLAIMED-BY-CHAT items — reported, not touched:
  - **Player identity** (holographic auto-ID + home coordinate): CLAIMED-BY-CHAT at
    EE 1372, stays at **BUILD, halted pending Will's plain go-ahead relay** (EE 1372
    BUILD HALTED entry; fixtures F-GAME-45/46 OPEN). Hub worktree confirms the preserved
    state: ~/nf-identity @ c109c03 [player-identity]. Untouched this tick.
  - **CHARACTER AUDIO set**: CLAIMED-BY-CHAT at EE 1353/1354 (design at
    ~/workspace/nova-fox/CHARACTER-AUDIO-DESIGN.md per the log); remains not choosable
    by the loop. No hub ~/nf-* worktree name suggests character-audio work in flight.
    Untouched this tick.

## 4. Ideas scroll harvest (phext.tech gateway, public reads, GET /api/v2/select?p=nova-phox-world)

- **Ideas coordinate 1.1.1/1.1.7/1.1.1: HTTP 200, 125,825 bytes, 1,235 lines,
  IDEA| lines = 0, sha256 cb88bf4119ffe9cf7275d5189e0f0152cce11c9d35765e0b5d5f1edf35623686.**
  Content is unchanged from the EE 1363 finding: it is occupied by the mutual registry —
  header `mutual-registry|1232|ee1340`, then 1 policy line, 1 fields line, and 1,232
  `person|` lines. **Still true: zero player ideas at this coordinate.**
- Board 1.1.1/1.1.2/1.1.1: HTTP 200, 3,524 bytes, 78 lines, sha256
  304225cb303c85ef92edeb0ce9580f61f3ce78e47db29dd46cea8aaa09e792df. All lines dated
  2026-11-27: probe traffic only (probe-t1-place ×43, probe-p2-dig ×28,
  probe-msg-geo ×3, probe-p4-skills ×3) plus one `fox-9058|75|2026-11-27|…` line.
  **No new player intake lines.**
- Ledger 1.1.1/1.1.4/1.1.1: HTTP 200, 362 bytes, 6 lines, sha256
  b98fa544c8ee8290a4de443209725e3ca199becbe03067dd140fd55632e2b67f. Only the known
  S2 test records (gift-issued / handdown / gift-redeemed ×2 sets, TEST-GIVER-S2).
  **No new player intake lines.**
- Harvest consequence: the player-idea stream has **no unshipped player idea to choose**
  (the ideas coordinate carries no IDEA| lines at all); a CHOOSE step must either take
  the next stream in rotation (monster → engine) or treat the empty player-idea intake
  itself as the finding. That choice is the parent tick's, not this verifier's.

## 5. Jenkins (nova-fox-e2e)

- On-disk (hub /var/lib/jenkins/jobs/nova-fox-e2e): lastBuild **#69, result SUCCESS**,
  duration 411,702 ms, nextBuildNumber 70 — i.e. the EE 1388–1390 consumer gate build;
  no build has run since.
- REST: the unauthenticated probe to the job api/json returned no data (empty body in
  recon.out); an authenticated read would require the builders token, which this task
  forbade reading (/root/ldap-credentials.txt was NOT accessed) and nothing was triggered.
  The on-disk build.xml evidence above stands in for the REST lastBuild read.

## Bottom line

Priorities (1) and (2) both do not fire; hub, exo, staging-shipped state (EE 1390,
demo77, a253445) are exactly as EE 1391 CLOSE left them; the ideas scroll still holds
zero player ideas. HARVEST is complete with the facts above for the parent's CHOOSE step.
