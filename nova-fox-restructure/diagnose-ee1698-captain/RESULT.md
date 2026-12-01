# Instrumented diagnostic EE 1698–1700 — Jenkins nova-fox-e2e re-run of the #138 "guardian encounter again" timeout, with 250 ms sampler + rAF heartbeat

## Verdict: (b) CONFIRMED as far as a re-run can confirm it — harness/browser timing (environmental). The Captain artifact is exonerated as a deterministic regression. Routing: the consumer re-presents the landed Captain build (demo160 @ exo f2c3285) for its gates, with the #138 failure name recorded as harness-environmental.

Evidence class: Jenkins-only e2e (builders-token REST trigger, hub-side) with an instrumented full-suite harness; sampler data read back from the Jenkins console log of build #140. No game code was changed, nothing was committed or pushed, nothing stamped or staged; exo is unmoved at `f2c3285284351088af06b7a8952410ea4abfa7bd`.

## The decisive run — Jenkins nova-fox-e2e #140: SUCCESS, 265 passed / 0 failed

- **Job / build:** nova-fox-e2e **#140**, queue item **817**, result **SUCCESS**, duration **336,753 ms** (build.xml timestamp 1796040507368).
- **Parameters:** TREE=builds/demo160, HARNESS=diag-captain-reentry.mjs, PORT=9596 (verified free at trigger; same port as #138). Triggered once via the builders-token REST path hub-side (token read from /root/ldap-credentials.txt on aletheia-core, never printed/logged/recorded; length 34 only). HTTP 201.
- **Counts:** `E2E-SUMMARY: 265 passed, 0 failed` — identical to baseline #137. **Failure-name set: empty.** The #138 failure name "strike hint: re-entering the encounter raises the cap again" did NOT recur.
- **Artifact identity:** demo160 materialized into ~/nf-repo from the consumer worktree ~/nf-consumer-ee1693/builds/demo160 by the consumer's own mechanism (untracked copy; the Jenkins job runs from the nf-repo worktree — no exo checkout, so **no commit was needed or made**). Materialized demo160/index.html sha256 `12bc44fe20cec0647004eccd0905191619b2ef1c3be700dba4a751fd3aabf594` — byte-identical to demo159 / the #137–#138 artifact. The materialized copy was removed after the run; nf-repo tracked-dirty 0 at final verify.

## The diag harness

`diag-captain-reentry.mjs` (in the consumer worktree's builds/demo160, following the tree's diag-*.mjs naming idiom) is a byte copy of the full `cdp_test3.mjs` suite — all 265 checks, no check, timeout, or game file changed — with exactly two additions around the re-entry wait:

1. Immediately after the second `meetShadow()` returns true, an eval installs a self-rescheduling `requestAnimationFrame` heartbeat (`window.__rafN`) and a 250 ms sampler recording: encounter latch, guardian px/py/gx/gy, alive, engaged, boss state, phase (via `NOVA_FOX3.bossState()`), dist² between `monsterWorldPos(guardian)` (recomputed with game3's own formula) and the fox position, fox hp/dead/realm/pos.
2. Immediately after the re-entry `waitFor` resolves, the sampler is stopped and every sample is dumped to the harness console as `DIAG-SAMPLE` lines plus one `DIAG-SUMMARY` line — which the Jenkins runner cats into the build console (verified: the runner script cats the harness log; consoleText carries the lines).

## Sampler headline data (build #140 console, verbatim)

```
DIAG-SAMPLE {"t":0,"raf":0,"enc":false,"g":{"px":27,"py":19,"gx":27,"gy":19,"alive":true,"engaged":true,"boss":"guard","phase":1,"d2":0},"fox":{"hp":18,"dead":false,"realm":"nova","x":55.5,"y":5.01,"z":39.5}}
DIAG-SAMPLE {"t":251,"raf":2,"enc":true,"g":{"px":27,"py":19,"gx":27,"gy":19,"alive":true,"engaged":true,"boss":"guard","phase":1,"d2":0},"fox":{"hp":18,"dead":false,"realm":"nova","x":55.5,"y":5.01,"z":39.5}}
DIAG-SAMPLE {"t":548,"raf":6,"enc":true,"g":{"px":27,"py":19,"gx":27,"gy":19,"alive":true,"engaged":true,"boss":"stalk","phase":1,"d2":0},"fox":{"hp":18,"dead":false,"realm":"nova","x":55.5,"y":5,"z":39.5}}
DIAG-SUMMARY samples=3 rafFirst=0 rafLast=6 encLatchMs=251 d2min=0 d2max=0 d2last=0 bossSeen=guard,stalk
```

Reading it against the diagnosis's outcome map:

- **Encounter latched promptly:** `enc` false at t=0, **true at t=251 ms** — the first sample after install. The waitFor resolved on its first poll cycle; only 3 samples exist because the wait ended almost immediately (the sampler stops when the wait resolves).
- **Heartbeat running:** rAF counter advanced 0 → 2 → 6 across the window (~11 fps at sample instants in headless swiftshader; the counter never froze). The frame loop — the encounter latch's only carrier — was alive.
- **dist² = 0 at every sample** (min = max = last = 0): the fox sat exactly on the guardian's continuous position (guardian at its post, px=gx=27, py=gy=19; fox at 55.5, 39.5 = the derived cell). No approach-geometry stand-off; the contact band was satisfied with maximal margin.
- **Boss wheel advancing:** guard → stalk within the window; guardian alive, engaged=true throughout; fox alive (hp 18, dead=false), realm "nova" — every latch precondition from the EE 1695 static pass observed satisfied live.

None of the failure signatures appeared: no frozen heartbeat, no dist² pinned ≥ 1.5, no sub-1.5 dist² with a false latch.

## What this proves, and what it does not

- **Proves:** the identical artifact that failed in #138 passes the full suite 265/0 in an instrumented run, and in that run the re-entry encounter latches within ≤251 ms with a live frame loop and perfect contact geometry. There is no deterministic re-entry regression in the Captain build, no approach-geometry defect, and no latch gate on this path. Per the EE 1695 outcome map, a 265/0 pass with prompt sampler latch is the (b)/flake exoneration branch.
- **Does not prove:** what physically happened inside #138's 30 s window — that window remains unobserved and cannot be instrumented retroactively. This run does not by itself distinguish a rAF stall from another transient environmental stall (hub load, Chromium hiccup) as #138's specific mechanism. The (b) verdict rests on this run PLUS the EE 1695 elimination evidence (Captain delta contains no logic capable of blocking re-entry; deterministic world-side simulation passes in all 30 configurations; #138's duration delta vs #137 was exactly the one 30 s timeout; wait-timeouts are a recurring sporadic pattern in this job's history). Stated plainly: (b) is the supported verdict, with #138's micro-mechanism named as unobserved, not invented.

## First attempt — build #139, named plainly (my harness defect, not evidence)

The first trigger (queue item 815, PORT=9596) produced **#139 FAILURE, 113 passed / 1 failed, duration 141,776 ms**, failure name "harness error: page exception: SyntaxError: Invalid or unexpected token". Cause: my dump snippet's `lines.join("\n")` — the literal newline inside the eval'd string was a page-side SyntaxError, which aborted the harness just after the strike-hint section. Two facts from #139, for the record: (i) the re-entry check itself **passed** in #139 as well ("ok strike hint: re-entering the encounter raises the cap again" is in its console), and (ii) #139 yielded **no sampler data** and is an incomplete run — it is not gate evidence for anything. The defect was fixed (`String.fromCharCode(10)`, no escape sequences in eval strings), the harness re-verified with `node --check`, re-materialized, and re-run once as #140 above. Original cdp_test3.mjs untouched throughout (sha256 `6fb27c14aaeff2223ad8b71beeb30734bb4fe14100b79900c740b014dff7d0ba`).

## Routing recommendation

**(b) branch: the consumer window re-presents the landed Captain build.** The Captain MR (land dfe186c + consumer build f2c3285, demo160) stays landed-not-shipped; the next consumer window re-runs its gates on demo160 with the #138 failure name carried on the record as harness-environmental per this diagnostic. No producer item on contact-band/bubble geometry is warranted (dist² was 0, latch ≤251 ms), and no Captain fix is to be written (unchanged from EE 1695: no mechanism implicates the delta). The Captain producer still may not CLOSE until a consumer build carrying the feature actually ships.

## State after

- exo == ls-remote == `f2c3285284351088af06b7a8952410ea4abfa7bd` (unmoved; no commit, no push by this diagnostic).
- Jenkins: lastBuild #140 SUCCESS, nextBuildNumber 141. Builds of record: #139 (FAILURE 113/1, diag-harness defect, named above), #140 (SUCCESS 265/0, the decisive instrumented run).
- nf-repo: materialized demo160 copy removed, tracked-dirty 0. The diag harness file remains in the consumer worktree ~/nf-consumer-ee1693/builds/demo160/diag-captain-reentry.mjs (untracked there, as demo160 itself is) for any future re-run.
- Nothing stamped (demo160 still carries NF_SHIP_EE:1685), nothing staged, awsbox untouched, demo159 and all staged/live trees untouched.
- EE stamp: this RESULT completed at **EE 1700** (computed floor((1796040880−1795327200)/420)+1 at finalize).

## Files

- This RESULT.md; hub scripts in this directory: hub-recon.sh … hub-recon5.sh, hub-mkdiag.sh (harness construction), hub-fixdump.sh, hub-trigger.sh, hub-poll.sh, hub-inspect139.sh, hub-finalize.sh, runner.sh, and their .out captures.
- Hub-side: /tmp/e2e-ee1698-console.txt (the #140 console of record; note /tmp on the hub also held the #139 console under the same name earlier — the current file is #140's), /tmp/nf-ee1698-{build,queue,port}.txt (140 / 817 / 9596 — the #139 values 139 / 815 were overwritten by the second trigger and are recorded in this RESULT and in trigger.out history), /var/lib/jenkins/jobs/nova-fox-e2e/builds/{139,140}/.
- Sources: ~/workspace/nova-fox-restructure/diagnose-ee1695-captain/RESULT.md (the diagnosis + outcome map), ~/workspace/nova-fox-restructure/consumer-ee1693-captain/RESULT.md + hub-gates.sh/hub-poll.sh (the trigger/poll mechanism followed exactly).
