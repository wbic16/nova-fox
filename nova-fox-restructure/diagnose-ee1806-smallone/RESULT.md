# Diagnosis EE 1806 (measured hub-side EE 1807) — RESULT: RUN-CONDITION FLAKE

**Item:** The Small One (F-GAME-90 §4 item 4, monster stream, kind `smallone`) — consumer build demo180 blocked at EE 1805 by Jenkins nova-fox-e2e #159's one new failure name. **Diagnosis only this tick: no Jenkins triggered, nothing stamped/staged/pushed/merged, no game tree edited.**

## Verdict headline
**RUN-CONDITION FLAKE — not a real regression in the landed tree.** demo180 is byte-identical to the demo179 tree that passed #158 (diff -rq = 0 differences, full tree, not just key files); the Small One delta (demo178→demo179) does not touch the `contactNoise()` function, its only call site, or the cdp harness at all (`cdp_test3.mjs` is hash-identical across demo178/demo179/demo180); and the failing check is a documented historical flake (its own code comments cite the Jenkins #54 `noises 0 -> 0` race and the #36 ctx-null cluster) that failed under extreme host load (aletheia-core load 46.79 recorded in the same EE 1805 window; load still 27.5–32.9 during this diagnosis on a 16-core box). **Recommended next tick: consumer re-gate — one fresh Jenkins run on demo180; no return to BUILD.**

## 1. Recon (diag.out)
- EE measured hub-side: **1807** at diagnosis start and end (brief was written at EE 1806; the tick executed at 1807 — no discrepancy in substance).
- exo: origin/exo == ls-remote == `482861d2995d2115c9d1b1755922049b24b0e065` — exactly the EE 1805 land commit; head has NOT moved.
- REBASE-NEEDED count in ~/nf-repo top-level *.md: **0**.
- Jenkins (builders token read hub-side, length 34 only, never printed): lastBuild **#159 FAILURE** (duration 381,830 ms), nextBuildNumber **160**. #158 SUCCESS 366,790 ms.
- Hub load at diagnosis: 28.19 / 31.89 / 32.94 at start, 27.54–27.83 at end (16 cores) — the hub was still running at ~1.7–2× cores during diagnosis itself.

## 2. Byte-identity: demo179 vs demo180 (diag.out)
demo180 source: the consumer worktree `~/nf-consumer-ee1805/builds/demo180` (present; no materialization needed).

| file | demo179 sha256 | demo180 sha256 | match |
|---|---|---|---|
| index.html | `884006232af3195ce90bd1cc7050a31098704f7b27918bc7e9471646a34b2c63` | same | ✓ |
| game3.js | `58bdf83c5513e6f3004154a3a0015fbbd1d7569e5a30b642a6c266af185099c5` | same | ✓ |
| world.js | `64dc3b77581966a822a121c24a0e468ddd464195a482de0330bdb0ac00829f56` | same | ✓ |
| test3.mjs | `dabfc0832c645767a0cd0a0a0ec600f12740844b15711bcc157ba83c8f2dd325` | same | ✓ |
| cdp_test3.mjs | `6fb27c14aaeff2223ad8b71beeb30734bb4fe14100b79900c740b014dff7d0ba` | same | ✓ |

- `diff -rq demo179 demo180` = **0 differences across the whole tree** (the filtered run excluding assets/ snapshot dirs is also 0 — there is not even an assets difference to exclude).
- **Conclusion: NO byte differs that could affect the failing check — or any check.** The tree that failed #159 is bit-for-bit the tree that passed #158.

## 3. Check anatomy (cdp_test3.mjs line 1072, demo180; diag.out, diag2.out)
Assertion logic, in order:
1. Find a live `surface`-kind monster in realm `nova` >18 units from (8.5, 8.5); teleport beside it (one block west of centre, inside the contact band) and set yaw to face it (the EE 1453 fix for the front-hemisphere dwell gate).
2. Establish the audio precondition the played way: one real tune note (`key("1")` → playNote → sfx.unlock()), because `sfx.contactNoise()` returns early while `sfx.ctx` is null.
3. Snapshot `noisesBefore = sfxStats().contactNoises` and `hpBefore`; `waitFor("hp < hpBefore", 30000)` — the dwell contact must land.
4. Sample `ctxAtHit = audioState().ctx` and log the damage source.
5. `waitFor("sfxStats().contactNoises > noisesBefore", 10000, "contact noise")` — poll every 250 ms (`waitFor` implementation, cdp_test3.mjs:280).
6. Check passes iff the poll succeeded AND a single post-wait sample `noisesAfter > noisesBefore`. Failure detail format: `ctx=<ctxAtHit> src=<kind>#<id> noises <before> -> <after>`.

Game side (game3.js): `contactNoise()` (line 681) increments `stats.contactNoises` then plays two noise bursts; it early-returns if `!this.ctx || this.muted` — **before** the increment. Its only call site (line 7965) is the dwell-contact pass: after ≥350 ms dwell, `hurtPlayer(...)` runs, the monster steps back, and **only if `state.hp < before`** does a non-guardian landed hit call `sfx.contactNoise()`.

What `ctx=running src=surface#1 noises 1 -> 1` in #159 means: the audio context WAS running when sampled after the hit, the damage source WAS the intended dwell monster (surface #1, at (-9,-24) — identical monster and coordinates to #158), HP DID drop (the preceding check `monster contact drops HP` passed), yet the contact-noise counter never incremented within the full 10 s poll — i.e. the landed hit's contact pass did not execute the increment on that pass, or the increment path early-returned at that instant, despite the same code doing so in #158.

Timing/race/load sensitivity — YES, multiple:
- The check's own comments document this exact failure family: the Jenkins **#54 `noises 0 -> 0` flake** (a single snapshot raced the increment; the 10 s poll is the hardening for it) and the Jenkins **#36** ctx-null cluster (HP dropped, stat never moved). #159 is the same signature with a different starting count (1 -> 1).
- The noise increment is synchronous with one specific dwell-contact pass, gated by dwell time (350 ms), the front-hemisphere gate, invulnerability windows (1200 ms), and the monster's step-back/re-trigger cycle — all frame-timing dependent under a real Chromium client; a starved frame loop under host load (46.79 on 16 cores during the EE 1805 window) stretches exactly these windows.
- `ctxAtHit` is sampled AFTER the HP poll returns, not at the noise call instant — it proves the context was running nearby in time, not that `sfx.ctx` was non-null inside the one contact pass that counted.

Did the Small One delta touch this path? **No.** demo178→demo179 diff grep for `contactNoise` in game3.js AND world.js: **zero lines**. `cdp_test3.mjs` sha256 is identical in demo178, demo179, and demo180 (`6fb27c14…`). The delta's only sound-code touches are additive and kind-gated: a `smallone` branch in the monster-voice switch, `smallone` entries in monsterMorph tone/noise ternaries, and the new `sfx.smallOneVoice()` fired from `syncSmallOne` on a smallone flinch. The failing check exercises a **surface** monster's dwell contact — the smallone code never runs on that path.

## 4. Jenkins evidence: #158 vs #159 (diag.out; consoles fetched hub-side via builders-token REST)
| | #158 (demo179) | #159 (demo180) |
|---|---|---|
| Result | SUCCESS | FAILURE |
| Summary | 265 passed / 0 failed | 264 passed / 1 failed |
| Duration | 366,790 ms | 381,830 ms (+15,040 ms ≈ the burned 10 s contact-noise poll + overhead) |
| Failing check context | `ok … (feedback #24)`, preceded by `ctx: running`, `surface #1 at (-9, -24)` | `FAIL … ctx=running src=surface#1 noises 1 -> 1`, preceded by `.. timeout waiting for: contact noise` (present ONLY in #159), same `ctx: running`, same `surface #1 at (-9, -24)` |
| Other anomalies | `crossHomeToNova attempt 1 … reason=timeout` — present | identical line — present in BOTH (pre-existing, non-failing) |
| Page console errors | none (`ok no page console errors`) | none |

- The two consoles are otherwise line-for-line the same run: same monster, same coordinates, same ctx, every neighbouring check (HP drop, intro, HUD) passing in both. The ONLY divergence is the contact-noise counter not moving in #159.
- Host contention corroboration: the EE 1805 consumer RESULT.md records the same window's stress run charging its harness breaks to the HOST — aletheia-core load **46.79** (>2× its 16 cores) and ashfall-haven 53.82. #159 ran in that window (timestamp 1796085194748, ~18:33 CST). This diagnosis itself ran at load ~28–33, so the hub had not returned to quiet even an epoch later.

## 5. Verdict reasoning
REAL REGRESSION is excluded by construction: a regression requires a code difference on the exercised path, and (a) the failing tree is byte-identical to the passing tree, (b) the delta vs the pre-Small-One tree touches neither `contactNoise()`, its caller, nor the harness, and (c) the exercised monster kind is `surface`, whose path contains no smallone code. What remains is a single-pass timing/audio-gate miss in a check with a documented history of exactly this miss, occurring in the highest-load window on record. **Verdict: RUN-CONDITION FLAKE.**

What a re-gate would/wouldn't prove: a fresh #160 on demo180 passing 265/0 with an empty new-failure set would satisfy the Consumer Gate Standard for this build and confirm the flake diagnosis operationally. It would NOT prove the check can never flake again (it has flaked at #36/#54-class signatures before). Conversely, if a re-gate reproduced the SAME failure name, the flake verdict would need revisiting — two consecutive misses on an identical tree under (presumably) lower load would point at a state-dependent mechanism (e.g. the `noisesBefore=1` starting state) rather than pure load, and the item should then go to BUILD/harness investigation with that named cause, not be re-rolled a third time.

## 6. Recommended next tick
**Consumer re-gate on demo180:** trigger ONE fresh Jenkins nova-fox-e2e run (TREE=builds/demo180, HARNESS=cdp_test3.mjs) via the builders-token REST route; if it passes with no new failure names vs the #158 baseline, proceed with the normal consumer ship sequence (stamp with that tick's EE, stage, per-ship legs). Do NOT return the item to BUILD on current evidence. Note hub load was still ~28–33 at diagnosis — the re-gate runner should record hub load at trigger time so a second failure can be judged against its run conditions.

## Evidence files (this directory)
RESULT.md, diag.out (recon + byte-identity + anatomy + console comparison), diag2.out (contactNoise function/caller, waitFor implementation, delta grep), hub-diag.sh, hub-diag2.sh, runner.sh. Hub-side: /tmp/diag-ee1806-console-158.txt, /tmp/diag-ee1806-console-159.txt.
