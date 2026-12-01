# HARVEST verification — EE 1407–1408 (read-only)

Tick: EE 1407 at hub snapshot 2026-11-28 20:04:02 CST (EE_NOW=1407); verification completed ~EE 1408.
Scope honoured: no DEV-LOOP-LOG.md edit, no game-tree edit, no commit/push/merge/stamp/stage,
no Jenkins trigger, no credential file read. Evidence class: read-back.
Files in this directory: hub-harvest.sh, run-harvest.sh, recon.out,
gw-ideas.txt, gw-board.txt, gw-ledger.txt, gw-purchase.txt, dated-note-scan.txt, RESULT.md.

## Verdicts (one line per priority)

- **Priority (1) REBASE-NEEDED: does NOT fire — open flag count = 0.**
- **Priority (2) pending MRs / consumer: does NOT fire — no MERGE REQUEST remains pending/unlanded.**
- Therefore the next tick is HARVEST + CHOOSE, exactly as EE 1407 CLOSE named.
- **Hub: HEAD == origin/exo == ls-remote == f753cdc1b33c8cbaaf8dc324b685b5ccf8285e4a, branch exo, tracked dirty 0, next free tree demo81.**
- **Ideas/board/ledger: ideas scroll CHANGED vs EE 1392 but explained (EE 1395 OG registry dispatch, still 0 IDEA| lines); board and ledger UNCHANGED; no new player idea anywhere.**
- **Jenkins: lastBuild #73 SUCCESS (on-disk), as expected from the EE 1405 ship.**

## 1. Hub state (aletheia-core, ~/nf-repo, via fleet-ssh.sh; script scp'd then invoked by bare path)

- fetch origin exo: exit 0.
- HEAD == origin/exo == ls-remote exo == `f753cdc1b33c8cbaaf8dc324b685b5ccf8285e4a`
  ("demo80: stamp NF_SHIP_EE:1405") — all three equal, unchanged from EE 1407 CLOSE.
- Branch: `exo`. Tracked dirty: **0**. Untracked: 5 (known): builds/demo28/, builds/demo74/,
  builds/demo75/, builds/demo76/, hub-verify-ee1080-readonly.sh.
- Log -3: f753cdc (stamp EE 1405) / 05bce49 (demo80 consumer build tree) / db210fb (Workshop landing).
- Builds on disk: builds/demo through builds/demo80 present (demo67 absent from the listing);
  highest numbered tree is demo80, so **next free demo tree = demo81**.

## 2. REBASE-NEEDED check — explicit count 0 (open)

- Hub-side this tick (recon.out): grep total **0** in ~/nf-repo top-level *.md (5 files, each 0),
  **0** in hub home ~/*.md, **0** in ~/nf-repo/builds/demo80/*.md, **0** in ~/nf-repo/docs/*.md.
- Local log tail: EE 1407 CLOSE (2026-11-28 20:01 CST) states priority (1) no REBASE-NEEDED open,
  (2) no MR pending ahead of CLOSE, and names next tick HARVEST + CHOOSE. Consistent with hub grep.

## 3. Pending MR check (local DEV-LOOP-LOG tail, EE 1404–1407)

- EE 1404–1406 CONSUMER re-gate shipped both pending MRs at EE 1405: portal code 168: The Workshop
  (EE 1395 MR, landing db210fb) and #24 harness hardening (EE 1400–1401 MR, carried by demo80 build
  05bce49); gates PASS (unit 1373/0, Jenkins nova-fox-e2e #73 265/0); stamp f753cdc pushed to exo; staged.
- EE 1407 CLOSE closed both as SHIPPED at EE 1405 (demo80, staged not installed — Will's install step remains).
- **No MERGE REQUEST remains pending/unlanded.** Consumer does not fire.
- CLAIMED-BY-CHAT items — status only, not touched:
  - **Player identity** (holographic auto-ID + home coordinate): CLAIMED-BY-CHAT at EE 1372, stays at
    BUILD, halted pending Will's plain go-ahead relay (per EE 1404–1406 and EE 1407 entries). Untouched.
  - Other CLAIMED-BY-CHAT entries in the tail (Workshop — now shipped/closed; X-factor / giveaway gateway
    events EE 1401/1403) are not loop-choosable items and were not touched.

## 4. Gateway public reads (phext.tech /api/v2/select?p=nova-phox-world, GET)

- **Ideas 1.1.1/1.1.7/1.1.1: HTTP 200, 125,946 bytes, 1,235 lines, IDEA| lines = 0,
  sha256 d7892cd781a679382814e391ee04cf76f60f233cd8ce2fb8766b2165e11b0eeb.**
  **CHANGED vs EE 1392** (was 125,825 bytes, sha cb88bf4119ffe9cf7275d5189e0f0152cce11c9d35765e0b5d5f1edf35623686):
  diff vs the EE 1392 raw file is exactly 4 lines — header `mutual-registry|1232|ee1340` → `ee1395`,
  plus the 3 person rows amended by the EE 1395 X-factor rewards dispatch recorded in DEV-LOOP-LOG.md
  (3392532640, 1683868614670311424, 1809255843952840704 — identifiers copied from the log/gateway read-back).
  Content is still the mutual registry (header + policy + fields + 1,232 person| lines).
  **Still zero player ideas at this coordinate.**
- Board 1.1.1/1.1.2/1.1.1: HTTP 200, 3,524 bytes, 78 lines, IDEA| = 0, sha256
  304225cb303c85ef92edeb0ce9580f61f3ce78e47db29dd46cea8aaa09e792df — **UNCHANGED vs EE 1392**
  (304225cb…). Probe traffic dated 2026-11-27 only. No new player intake.
- Ledger 1.1.1/1.1.4/1.1.1: HTTP 200, 362 bytes, 6 lines, IDEA| = 0, sha256
  b98fa544c8ee8290a4de443209725e3ca199becbe03067dd140fd55632e2b67f — **UNCHANGED vs EE 1392**
  (b98fa544…). Only the known S2 test records. No new player intake.
- Purchase 1.1.1/1.1.3/1.1.1: HTTP 200, 65 bytes, 2 lines, IDEA| = 0, sha256
  cf5562d4bcd1bcb91153386972e15ef21c65b8aa404caeae1e6714f256be0df1. Content: two TESTBUYER-S2 /
  TESTBUYER-S2B gift records only (raw in gw-purchase.txt). No new player intake. (No EE 1392 baseline
  for this coordinate was supplied in the task.)

## 5. Dated note scan (~/memory/2026-11-28.md; full grep in dated-note-scan.txt)

- The EE 1405 SHIP line is at file line 5360. After it (to EOF, 5,387 lines): **no `idea` or
  player-submitted-idea hit at all** — remaining entries are the EE 1406 watchdog, site-watch,
  ranch uplink, Crazy Wisdom summary, and QTS watch.
- File-wide `idea` grep (27 hits): all are non-player-idea uses (Wavelet 4 close-out, doodle/world-model
  method, phext.io "Five small ideas", demo71 panel list, Nielsen principle, etc.). **No new unshipped
  player idea appears today that is not already in the log.**

## 6. Jenkins (nova-fox-e2e)

- On-disk (hub /var/lib/jenkins/jobs/nova-fox-e2e): lastBuild **#73, result SUCCESS**,
  duration 366,695 ms, nextBuildNumber 74 — exactly the EE 1405 consumer gate build expected.
  No build has run since. Nothing was triggered this tick.

## Bottom line

Priorities (1) and (2) both do not fire; hub/exo are exactly as EE 1407 CLOSE left them
(f753cdc, demo80 / EE 1405 staged); the ideas scroll still holds zero player ideas (its only
change since EE 1392 is the recorded EE 1395 OG registry amendment). HARVEST is complete
with the facts above for the parent's CHOOSE step; the player-idea stream again yields
nothing to choose.
