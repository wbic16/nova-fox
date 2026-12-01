# Diagnosis EE 1426 (computed EE 1425 at writing) — Jenkins #78 failure `console: slope probe crosses on a standable rise (the carve)` (demo85 consumer build)

## Verdict: (a) HARNESS / CHECK-SHAPE ARTIFACT — ESTABLISHED on evidence. NOT a carve regression.

**Recommended next step: consumer re-gate** — the next consumer window rebuilds from the current exo head (demo82 lineage) and re-runs the gates with ONE Jenkins trigger. No game-code BUILD item. The `crossHomeToNova` logging MR remains pending and unblamed. (Contingency, mirroring EE 1423: if this same check fails a second consecutive time on identical code, charge it to that build again and open the producer harness-hardening item named in §6 instead of a third blind re-gate.)

Diagnosis only: no Jenkins trigger, no push, no stamp, no staging, no DEV-LOOP-LOG edit this tick. Evidence class: read-back (hub files, Jenkins consoles saved/fetched hub-side, sha256 comparisons). Token hygiene: builders token read hub-side only; only its length (34) appears anywhere.

## Sources checked
- `~/workspace/nova-fox-restructure/consumer-ee1424/RESULT.md` (hatch) and `diagnosis-ee1423-monster-contact/RESULT.md` (shape).
- Hub-side on aletheia-core (~/nf-repo @ `2089be0`): `/tmp/e2e78-console.txt` (312 lines, saved by the consumer tick — used directly), `/tmp/e2e75-console.txt`, `/tmp/nf1419-console.txt` (#76), `/tmp/e2e77-console.txt`, plus fresh REST fetches of all four consoles (identical line counts) and api/json for builds 75–78; `builds/demo82/cdp_test3.mjs`, `builds/demo82/game3.js`; sha256 + `diff` demo81 vs demo82. Raw outputs: `hub-diag.out` … `hub-diag8.out` in this directory (scripts `hub-diag.sh` … `hub-diag8.sh`, runners `run-diag*.sh`).

## 1. The #78 failure in context
Console line 237 (the only FAIL in #78; E2E-SUMMARY `264 passed, 1 failed`; `no page console errors` passes at line 298):

```
FAIL  console: slope probe crosses on a standable rise (the carve)   the two gates, measured: distance 0.010 vs trigger 1.118 — met · height |dy| 0.01 vs 2.4 — met.
```

Neighbours pass: line 235 `slope probe runs on a real rise`, line 236 `slope probe's ring stands on the ring's own ground (anchoring regression)`, line 238 `slope probe tells no pre-carve story`. The crossing machinery demonstrably worked elsewhere in #78 itself: line 222 `veer probe crosses to Ashfall Haven (the carve)` ok, `straight probe crosses dead-center on flat ground` ok, and the separate portal-regression slope leg (lines 104–107: ground rises 3 to the ring / rift opens / door takes the fox home) all ok. Build durations (REST): #75 SUCCESS 381,703 ms; #76 SUCCESS 366,717 ms; #77 FAILURE 381,733 ms (monster-contact flake, EE 1423); #78 FAILURE 351,723 ms.

**The `console:` prefix is not a console-error assertion.** It names the in-game test-console section of `cdp_test3.mjs` (section header comment L1768–1779; checks driven through `NOVA_FOX3.nfConsole.run(...)` via `conRun`, L1780–1784). Page console errors are a separate check (`no page console errors`, L2498–2499), which passed in #78.

## 2. What the check actually asserts — and why "both gates met" is the expected failure shape
Harness (`builds/demo82/cdp_test3.mjs`):
- L2028: `const slopeOut = await conRun("rift-slope")` — captures the in-page probe's printed output.
- L2045–2047: `check("console: slope probe crosses on a standable rise (the carve)", /PASS\s+crossed/.test(slopeOut), slopeOut.trim().split("\n").pop())` — the assertion is that the probe output contains a `PASS crossed` line; the detail shown on failure is **only the last line** of the probe output.

In-page probe (`builds/demo82/game3.js`, `nfLegSlope` L11827–11850):
- On crossing (L11843–11846): prints `PASS crossed to <realm> in …s up a …-block rise; closest approach …, |dy| there …` and returns `"pass"` — **no gates line is printed on the pass path**.
- On non-crossing (L11847–11849): prints `nfWalkFailLine(w, …)` and **then** the dim diagnostic line `the two gates, measured: distance … vs trigger … · height |dy| … vs 2.4 …` and returns `"fail"`.

So the gates line exists **only on the failure path**, as a post-hoc diagnostic of the walk's sampled measurements. Its presence as the FAIL detail is automatic, and "both gates met" in it does not contradict the failure — the gates are not the crossing condition (see §3). Worse, the harness detail (last line only) **discards the decisive line**: `nfWalkFailLine` (L11761–11765) is the second-to-last line of `slopeOut` and names the actual termination branch — fox dead, rift folded (leash), or no crossing in 12 s with closest-approach/disc commentary. That line appears nowhere in the Jenkins console (verified by grep across #78's full console: the only match for the probe's vocabulary is line 237 itself). **Which of the three branches fired in #78 is therefore not recoverable from the evidence** — recorded as an evidence limit in §5, not filled in by assumption.

## 3. The third conditions the two reported gates do not capture
The walk (`nfWalkProbe`, game3.js L11721–11760) resolves `crossed` only when, within its 12,000 ms window (L11841), it observes `state.realm !== startRealm` or `state.riftLink.crosses > crosses0` (L11744–11745); it terminates early on rift folded, fox dead, or timeout (L11747). Its `minD`/`dyAtMin` (L11743) are sampled minima over the walk — measurements, not the crossing event. The actual crossing test in `riftStep` (L7263–7301) has conditions beyond distance+height at closest approach:
- **Arming gate (L7289–7294):** a crossing arms only once the fox has stepped clear of the ring — `if (!r.armed) { if (dist2 > 4) r.armed = true; return; }`. While unarmed, `riftStep` returns before the crossing test runs at all. The probe's sampled gates know nothing about `r.armed`.
- **Trigger is the disc, not 1.118 (L7296–7300):** the live test is `dist2 < r.geo.disc * r.geo.disc && Math.abs(dy) < 2.4` → `beginTransit()`. The gates line's "trigger 1.118" is `sqrt(NF_TRIGGER2)` with `NF_TRIGGER2 = 1.25` (L11557–11561), whose own comment describes the pre-carve test (`dist2 < 1.25`); the EE 954 portal fix replaced it with the disc in `riftStep`. The printed gate is a stale-constant diagnostic, not riftStep's literal condition.
- **Transit completion:** `beginTransit()` (L7072) starts a tunnel transit; the probe only counts the crossing when the realm change / `crosses` increment lands inside its 12 s window — under headless SwiftShader pace, a fired-but-uncompleted transit at window end reads as no crossing.
- **Leash fold (L7271–7278):** `dist2 > RIFT_RANGE²` (RIFT_RANGE = 30, L6702) folds the rift mid-walk.

In #78 the fox demonstrably reached the ring: minD 0.010 and |dy| 0.01 at closest approach. What the evidence cannot distinguish is which event-level condition (arming, fold, death, or transit-not-completed-in-window) prevented the observed crossing. Every one of those is a probe/walk-event condition, not a carve-geometry condition — and the carve geometry checks around it (real rise, anchoring, height gate, veer carve, straight carve, portal-regression slope crossing) all passed in the same run.

## 4. Comparison with #75 / #76 / #77
The identical check name passes in all three prior runs, with no values logged on the pass path (the harness prints only the check name on `ok`):
- #75 (demo81): console line 227 `ok console: slope probe crosses on a standable rise (the carve)`; summary 265/0.
- #76 (demo82): console line 237 `ok …` — the same console line number as #78's FAIL; summary 265/0.
- #77 (demo85-lineage/demo83, byte-identical game code): console line 241 `ok …`; summary 264/1 (the unrelated monster-contact flake).
Per-check margins/timings in the passes are **not recoverable**: passing runs surface no probe output at all in the Jenkins console, and the timestamps plugin stamps one build timestamp per line. Recorded as an evidence limit; the verdict does not depend on margin inference.

## 5. Code-identity verification (hub-side, this tick)
sha256 demo81 vs demo82 — **IDENTICAL**: `world.js` 66e95f0d…, `game3.js` 42401e28…, `economy.js` 80975a91…, `forms.js` 24fbde19…, `ideas.js` 0269fc05…, `page3.html` 111533ad…, `test3.mjs` 5d69eac0…, `index.html` 6987b08b…. `diff -rq builds/demo81 builds/demo82`: **only `cdp_test3.mjs` differs**, and its full diff (26 diff lines) is confined to the crossHome instrumentation (`crossHomeSnap` ~L158–166, snap calls and `reason` threading ~L200–226) — `grep slope` over the diff: **no slope lines**; the slope check (L2030–2051) and the in-page slope leg are untouched. `diff` of `game3.js` and of `world.js` demo81 vs demo82: empty. demo85 was a verified `cp -a` of demo82 with clean `diff -rq` (consumer-ee1424 build.out) and was removed after the gate fail (confirmed absent this tick), so #78 ran byte-identical game code to the #75/#76/#77 passes of this very check. The brief's claim is **verified, not assumed**.

## 6. Diagnosis
- **(b) Real carve regression — excluded.** Zero game-code delta across the passing and failing runs (§5); the check passed three consecutive prior runs on this code (§4); and in #78 itself the same `riftStep`/`beginTransit` machinery crossed on the veer, straight, and portal-regression slope legs (§1).
- **(a) Harness / check-shape artifact — established.** (i) The check asserts an event (`PASS crossed` in probe output), while its failure detail surfaces a diagnostic line that is printed only on the failure path and reports sampled walk minima, not the crossing condition (§2); (ii) the real crossing condition carries event-level terms the two gates do not capture — arming, disc trigger, transit completion inside a fixed 12 s frame-paced window, leash fold (§3); (iii) identical code, identical check, pass/pass/pass/fail sequence with the fox measured at the ring's center at ring height in the failing run (§§1, 4, 5).
- **Branch-level limit (not a (c) verdict):** which termination branch (dead / folded / timeout-with-transit-incomplete) fired in #78 is inconclusive on current evidence, because the harness detail discards the `nfWalkFailLine` line that names it. This does not block the next step: every candidate branch is a probe-event outcome on identical code, and none warrants a game-code change. Naming the branch is a hardening improvement, not a gate input.

## 7. Recommended next tick
**Consumer re-gate (primary and only recommendation):** next consumer window proceeds as normal — build the next free demo tree from the current exo head and run the full Consumer Gate Standard (unit + ONE Jenkins e2e trigger). If the re-gate passes with no new failure names, the crossHome MR ships on that build. If `console: slope probe crosses on a standable rise (the carve)` fails a second consecutive time on identical code, charge it to that build and open a producer harness-hardening item instead of a third blind re-gate — hardening shape (for that item; hot files `builds/demoNN/cdp_test3.mjs` L2045–2047 and, in-page, `builds/demoNN/game3.js` `nfLegSlope` L11847–11849): make the check's detail carry the full `slopeOut` (or at least its `nfWalkFailLine` line) instead of only the last line, so a recurrence names its branch (dead / folded / timeout, armed state, transit state) in the Jenkins console. No game-code BUILD item is warranted on this evidence.
