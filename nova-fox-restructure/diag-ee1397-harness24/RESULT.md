# PRODUCER DIAGNOSIS EE 1397 — Jenkins #70 touch/flip 5-name set on builds/demo78 (#24 harness hardening)

Diagnosis ONLY. No code edits, no commits, no pushes, no Jenkins triggers, no staging, no stamps.
All execution hub-side on aletheia-core (~/nf-repo) via fleet-ssh.sh pattern scripts in this dir:
hub-diag1.sh…hub-diag4.sh / run-diag*.sh, outputs diag1.out…diag4.out.
Local prior evidence read: test-ee1395-harness24/RESULT.md + console-detail.out / poll.out / trigger.out; DEV-LOOP-LOG.md EE 1376–1378, EE 1379, EE 1388–1390 (#69), EE 1394, EE 1395.

## Verdict: (b) HARNESS FIX NEEDED — harness/pacing artifact, NOT a real game regression; a clean re-gate on identical code is NOT justified as the next step

The 5 names are ONE failure plus a four-name cascade, the same shape as EE 1376–1378 — but
established here on THIS run's evidence, and with a materially new fact the EE 1376 diagnosis
did not have: **the EE 1379 Arrival-meadow fix is present in demo78 and still failed — all
3 attempts — in #70.** EE 1379's own build record set the reopen condition verbatim: "if the
crossing still times out from the controlled Arrival start, the diagnosis reopens at
RESULT.md §5's instrumented experiment." That condition has now fired. See §5 for the fix shape.

## 1. What #70's console actually shows (evidence: console — on-disk Jenkins log, hub-side)

Source: /var/lib/jenkins/jobs/nova-fox-e2e/builds/70/log (305 lines; identical to the
/tmp/nf1395-70-console.txt copy used at EE 1395). The local console-detail.out was partial
(it only excerpted lines 105–125); the full touch section is lines 168–187 of the on-disk log:

```
168  .. touch crossing attempt 1 failed; retrying
169  .. touch crossing attempt 2 failed; retrying
170  .. touch crossing attempt 3 failed; retrying
171  .. timeout waiting for: touch crossing
172  FAIL  the touch tests cross to Ashfall (a fresh realm for the flip button) nova
173–177  ok  touch: probe point / first touch / stick walks / drag turns / jump button jumps
178  .. timeout waiting for: touch flip
179  FAIL  touch: the flip button turns down upside down
180  .. timeout waiting for: ceiling landing (touch)
181  FAIL  touch: the fox lands on the new ceiling 17.0001
182  FAIL  touch: the correction window stands open … {"dir":1,"known":4,"allowed":false,"correction":false}
183  FAIL  touch: a second flip is refused … (demo10) {"dir":1,"known":4,"allowed":false,"correction":false}
184–187  ok  touch: draw button / drawn triangle opens the bridge rift / flute button / upward drag sounds the flute
```

- The crossing check's detail is `nova`: after 3 attempts + a final 15 s waitFor
  ("touch crossing", cdp_test3.mjs:1432–1434), `state.realm` was still `nova`. The fox never left Nova.
- The four flip legs then ran in Nova, where the payload proves the game behaved CORRECTLY:
  `gravityState() = {"dir":1,"known":4,"allowed":false,"correction":false}` — Nova's shift is
  already spent for today, no correction window stands (there was no fresh shift to correct).
  That is exactly why the preamble crosses to Ashfall. The flip tap in Nova was correctly
  refused (gravDir never went −1 → "touch flip" waitFor timed out at 20 s), and the ceiling
  detail `17.0001` is the fox's upright Nova ground height, not a ceiling.
- Timing caveat (evidence limit): Jenkins' timestamp decorator stamps every harness line
  00:50:36.537/.538Z — the harness output is buffered and flushed at pipeline end, so
  per-attempt wall durations CANNOT be extracted from the console. What is known:
  build #70 duration 501,772 ms (build.xml / poll.out) vs #69's 411,702 ms — a +90,070 ms
  delta consistent with (not proof of) one extra crossing attempt plus the three cascade
  waitFor timeouts that #69 never paid (15 s crossing + 20 s flip + 20 s ceiling = 55 s).

## 2. Same-run proof the game machinery works (evidence: console, #70 log)

In the SAME failing run, minutes earlier in suite order, every system the cascade accuses passed:
- L57 `ok walking through the rift crosses to Ashfall Haven` (walkThroughRift, same rift machinery)
- L74 `ok G flips the realm's gravity (per-world memory, feedback #25)`
- L77 `ok the fox lands on the new ceiling` (keyboard leg)
- L79 `ok F-2 correction: the window stands open over the fox's own fresh shift`
- L94 `ok crossing through the standing door reaches Ashfall`
- And AFTER the cascade, in Nova: the touch draw-triangle leg opened the bridge rift (L185).

A real rift/flip/gravity regression cannot coexist with those passes on identical game code.

## 3. Delta verification — touch legs are byte-identical to the 265/0 tree (evidence: diff, hub-side)

- `git show 9268242 --stat`: commit 9268242 adds the whole demo78 tree (copied from demo77);
  the meaningful comparison is the tree-to-tree diff, below.
- `diff -rq builds/demo77 builds/demo78`: **exactly one file differs — cdp_test3.mjs.**
  game3.js (7050181e…), world.js (c81cb0f2…), test3.mjs (4f97e63e…), index.html (38eebf39…),
  lite.html, page3.html: sha256 identical at both ends (diag4.out).
- `diff -u demo77/cdp_test3.mjs demo78/cdp_test3.mjs` (diag1.out): 45 diff lines, two hunks
  ONLY — @@ -946,13 +946,16 @@ and @@ -971,9 +974,21 @@ — both inside the #24 leg
  (dwell-monster capture; damage-source log line; waitFor poll of contactNoises; new detail string).
  **The touch section (≈L1393–1540, including the EE 1379 Arrival-meadow retry loop at
  L1407–1431) is byte-identical to demo77's**, which passed 265/0 in Jenkins #69.
  Therefore #70's touch failures cannot be charged to demo78's delta, and cannot be a game
  regression introduced by demo78 — there is no game delta at all.

## 4. Crossing-attempt history — the EE 1379 fix reduced, but did not eliminate, the fragility (evidence: console, on-disk logs #57–#70)

Failed-attempt log lines before the crossing check, per build (diag3.out):
- Pre-fix harness (#60–#63): crossing failed outright (no retry lines existed in that harness).
- Post-fix: #64: 0 failed attempts, PASS · #65: 0, PASS · #66: 1, PASS · #67: 0, PASS ·
  #68: 0, PASS · **#69: 1, PASS** · **#70: 3, FAIL** (first 3/3 failure post-fix).

So the crossing from the controlled Arrival start is still intermittent, with a worsening
tail: two of the last five runs needed a retry, and #70 exhausted all three attempts.
This is not the EE 1376 uncontrolled-position mechanism recurring unchanged (the fox now
starts every attempt teleported to Nova's Arrival meadow (8,8)) — it is the same leg's
residual fragility, and the harness logs NO per-attempt state (no pos / yaw / rift /
transit / dead), so the precise micro-mechanism of a failed attempt is NOT established
on this run's evidence either. Two uncontrolled variables are visible in the code
(evidence: read-back, cdp_test3.mjs L1407–1431 + game3.js L6542):
- The touch loop never sets the fox's heading. openRift plants the rift "a few steps ahead
  of the fox" (heading-relative), and W walks the current facing; the loop inherits yaw
  from the preceding hidden-tab/visibility sections. Other legs set yaw explicitly before
  walking (e.g. L840, L867, and the touch section itself at L1439 — but only AFTER crossing).
  crossHomeToNova shares this shape, so yaw is a candidate, not a proven cause.
- Per-attempt patience is ~30 s with a 4–10 s early-abort window (!rift && !transit),
  vs walkThroughRift's 60 s poll for the same transit elsewhere in the same file
  (the A2-HARNESS comment at L148–155 records that under SwiftShader pace a shorter
  hold "can expire mid-bore" — the crossing is position-driven and pace-dependent).

## 5. Recommended next step — (b) one harness fix item, no game change, no assertion change

Producer BUILD (harness-only, cdp_test3.mjs touch preamble ≈L1407–1434), in this order:
1. **Instrument first (the EE 1376 §5 experiment, now triggered):** on each attempt, log
   at start and at abort/exit: realm, pos, yaw, !!rift, !!transit, dead, gravDir.
   One Jenkins run on the instrumented harness decides the micro-mechanism; without it
   any further fix is guessing, as it was pre-EE 1376.
2. **Control the heading:** after `teleportTo(8, 8)`, set `state.yaw`/`state.pitch` to the
   same known heading the post-crossing code uses (yaw = 0) before playing 1-4-9, so the
   rift's heading-relative placement and the W walk are deterministic per attempt.
3. **Align patience with the file's own proven pattern:** raise the per-attempt poll to
   walkThroughRift's 60 s, and make the early abort fire only when no rift ever armed
   during the attempt (not on a mid-window !rift sample).
Then TEST via Jenkins only. If the instrumented run contradicts 2/3, the instrumented
evidence governs — record it and re-diagnose before shipping any fix.
Explicitly NOT recommended: (a) a clean re-gate of identical demo78 — #69 needed a retry
and #70 exhausted all attempts; the trend says a re-gate is a coin flip that, if it passes,
ships a gate that will keep firing on future consumer builds; (c) any game-code change —
§2/§3 exclude a game regression; (d) is not needed for the classification (harness artifact
is established), only for the micro-mechanism, which step 1 is designed to close.

## 6. The detail-string question — ANSWERED (evidence: read-back + diff)

- The detail string EXISTS in demo78's built check code (diag1.out, second diff hunk):
  check("the landed hit sounds the contact noise, not a voice (feedback #24)",
        noiseLanded && noisesAfter > noisesBefore,
        `ctx=${ctxAtHit} src=${dwellMonster ? kind+"#"+id : "none"} noises ${noisesBefore} -> ${noisesAfter}`)
- It appears nowhere in #70's console because **the harness prints check details ONLY on
  failure.** check() is defined at cdp_test3.mjs top (diag1.out):
  `function check(name, cond, extra = "") { if (cond) { pass++; console.log("  ok  " + name); }
    else { fail++; console.log("FAIL  " + name + " " + extra); } }`
  A passing check logs its name alone; `extra` is discarded. The #24 leg PASSED in #70
  (console L115), so its detail was computed and thrown away by design of check().
  The separate `.. fight #24: damage source: dwell contact with surface #1 at (-9, -24)
  ctx: running` line (L114) IS in the console — it is an unconditional console.log added
  by the same hardening, not the check detail.
- Consequence: the `noises X -> Y` / `src=...` evidence can only ever surface in Jenkins
  output when the leg FAILS. If the loop wants the passing value on record, that is a
  separate one-line harness change (log the detail unconditionally, like the
  damage-source line) — a producer call, not part of this diagnosis, and not a defect
  in the EE 1394 build, which implemented the EE 1393 design as written.

## Evidence index (all in this dir)
- diag1.out — git show 9268242 --stat; demo77↔demo78 cdp diff (both hunks, #24 only);
  diff -rq (one file); sha256s; check() and waitFor definitions. [diff / read-back]
- diag2.out — touch-leg grep map + full touch section; #70 on-disk log touch/timeout
  lines; #69 comparison lines. [console / read-back]
- diag3.out — walkThroughRift/crossHomeToNova/waitFor code; #70 lines 145–190 raw;
  attempt history #57–#70; build durations. [console / read-back]
- diag4.out — teleportTo/yaw sites; rift-ahead code comment; per-file sha256
  demo77 vs demo78 (all game files identical). [diff / read-back]
- Hub scripts: hub-diag1.sh…hub-diag4.sh, run-diag1.sh…run-diag4.sh.
