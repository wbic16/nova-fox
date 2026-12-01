# Diagnosis EE 1445 — Jenkins nova-fox-e2e #83 (demo88, slope-probe harness hardening) — 7 new failures

## Verdict: HARNESS / ENVIRONMENT CASCADE ARTIFACT — ESTABLISHED. Real regression — EXCLUDED.

**Recommended next step: item returns to TEST for ONE re-run** (one Jenkins trigger, per TEST-stage discipline). No BUILD item, no game-code change, no park. This is the item's first TEST failure; if the re-run fails on merits a second time, the report-to-Will condition (same item fails TEST twice) fires — that is the coordinator's call at that point, not this diagnosis's.

Diagnosis only, read-only hub-side: no Jenkins trigger, no re-run, no code edit, no commit/push/stamp/stage, no DEV-LOOP-LOG or memory edit. Evidence class: read-back (hub files, Jenkins #83 console, `diff` demo86 vs demo88, harness source). Scripts/outputs in this directory: `hub-diag1.sh`…`hub-diag4.sh`, `run-diag*.sh`, `hub-diag1.out`…`hub-diag4.out`. Prior evidence read: `test-ee1443-slopeprobe/RESULT.md` (TEST EE 1443, unit 1503/0, #83 FAILURE 258/7), `diagnosis-ee1426-slope-probe/RESULT.md`, `diagnosis-ee1434-slope-probe/RESULT.md`, `diag-ee1403-e2e72/RESULT.md` (the #72 cascade).

**One-sentence finding:** #83 is the EE 1401–1402 / Jenkins #72 crossHomeToNova-exhaustion cascade, replayed almost line-for-line — all three `crossHomeToNova()` normalization calls in the run exhausted 3/3 attempts (9 failed attempts, the joint-highest on record, matched only by #72), leaving the fox in Ashfall for the fox-vision, veer, and slope sections, whose premises all require Nova. Every one of the 7 failures follows deterministically from that single precursor, on game code byte-identical to the #82 265/0 baseline.

## 0. Hub recon (hub-diag1.out; hub time 2026-11-29T00:37:08-06:00, EE_NOW=1446)
- HEAD == origin/exo == ls-remote == `d80111da4e06dc61d92b0033f3c1f063c6542b24` ✓ (parent `cb394e9 demo86: stamp NF_SHIP_EE:1440`)
- Branch `exo`; tracked-dirty count **0**
- Console sources agree: `/tmp/nf1443-console.txt` and `/var/lib/jenkins/jobs/nova-fox-e2e/builds/83/log` both **332 lines** (30,011 bytes hub copy)
- #83: TREE=builds/demo88, HARNESS=cdp_test3.mjs, PORT=9577, duration 456,765 ms, `E2E-SUMMARY: 258 passed, 7 failed` (console L320–321)
- Cross-run context (hub-diag4.out, grep over all saved hub consoles): **#83 failed crossHome attempts = 9**; #72 also **9** (198/8, with an additional CDP-timeout abort #83 does not have); every passing 265/0 run on record has **3–5** (e.g. #82-lineage `/tmp/e2e1438-console.txt` 265/0 with 5). Failed crossHome attempts are background noise in every run; 9 = all three calls exhausted, which has happened exactly twice: #72 and #83 — and both times produced this same failure-name shape.

## A. Fox-vision ×4 — ESTABLISHED: the #72 crossHome-exhaustion cascade, verbatim

What preceded the section (console, in order):
- L168–169 touch crossing succeeds Nova→Ashfall:
  - `.. touch crossing attempt 1 start: {"realm":"nova","pos":{"x":8.5,"y":18,"z":8.5},…}`
  - `.. touch crossing attempt 1 exit crossed=true riftArmed=true: {"realm":"ashfall",…}`
- L170 `ok the touch tests cross to Ashfall (a fresh realm for the flip button)` — the touch/form sections then run in Ashfall and never return (by design; the fox-vision section's own A2-HARNESS comment, cdp_test3.mjs L1711–1717, says exactly this and calls `crossHomeToNova()` at L1717 to fix it).
- **The fox-vision entry crossHome exhausts all 3 attempts** (L196–204), snapshots verbatim:
  - L196 `.. crossHomeToNova attempt 1 start: {"realm":"ashfall","pos":{"x":8.5,"y":16,"z":8.5},"yaw":0.624,…,"rift":true,…}`
  - L197 `.. crossHomeToNova attempt 1 exit crossed=false reason=timeout: {"realm":"ashfall","pos":{"x":-97.7,"y":20,"z":-354.7},…}`
  - L198 `.. crossHomeToNova attempt 1 failed; retrying`
  - L200 `.. crossHomeToNova attempt 2 exit crossed=false reason=dead: {"realm":"ashfall",…,"transit":true,"dead":true,…}`
  - L203 `.. crossHomeToNova attempt 3 exit crossed=false reason=folded: {"realm":"ashfall",…,"rift":false,…}`
  - L204 `.. crossHomeToNova attempt 3 failed; retrying`
  - Three distinct failure reasons in one call — timeout, dead, folded — i.e. three different attempt-level events, not one repeated game assertion.
- The caller ignores the return value (`await crossHomeToNova();` L1717, no branch on the boolean), so the section runs anyway, in Ashfall. `teleportTo(8, 8)` (L1718) does not change realm.

Why the four checks then fail deterministically (code-proven, hub-diag4.out): `inHall` is `state.realm === "nova" && inDungeon(bx, bz)` (game3.js L1857; same at L6464, L7347, L12380; `foxVisionState` L12590–12591). In Ashfall it can never become true. Console:
- L205 `ok fox vision: Arrival is not the Hall` and L206 `ok fox vision: N outside the Hall switches nothing on` (the two checks that do not presuppose entry — both pass, exactly as in #72)
- L207 `.. timeout waiting for: hall entry` → L208 `FAIL fox vision: the deep room is the Hall`
- L209 `ok fox vision: out of phase, the Keeper is not seen the ordinary way` (vacuous pass, as #72)
- L210 `FAIL fox vision: N inside the Hall wakes the sense`
- L211 `FAIL fox vision: the Keeper stands revealed in a dark phase` (the guardian is spawned into the *nova* subspace while the fox's view is in Ashfall)
- L212 `.. timeout waiting for: keeper lit` → L213 `FAIL fox vision: the revealed Keeper lights up in the view`
- L214–216 the three non-entry-presupposing checks pass.

Comparison to #72 (diag-ee1403 §1–2): identical structure — crossHome 3/3 at fox-vision entry, `hall entry` timeout, same 4 FAILs in the same order, same 3 vacuous/non-presupposing passes. **A = ESTABLISHED cascade; not a different cascade, not independent failures.** (Difference from #72: #83 has no terminal CDP timeout — the run completes all 265 checks, 258+7.)

## B. Veer probe — ESTABLISHED: fox started the leg in Ashfall; the crossing inverted

- The veer leg's normalization is the second crossHome call (cdp L1875, inside `if (realm !== "nova")`). Console L227–235: all 3 attempts `crossed=false reason=folded`, fox at `{"realm":"ashfall","pos":{"x":8.5,"y":16,"z":8.5},…}` at every start and exit — the rift folded before any walk in each attempt.
- The code then re-runs the terrain search *where the fox actually stands* (the search is centred on `st.pos` in `state.realm`) and adopts its flat stance if found — i.e. an Ashfall stance, measured on Ashfall ground. The leg's own A2-HARNESS comment (cdp L1868–1874 region, hub-diag3.out) documents this exact failure mode in advance: *"in the full run that is Ashfall ground, where the same probe crosses and the leg inverts. Normalize first…"* — the normalization was attempted and failed 3/3.
- Result, console L236–239:
  - L236 `ok console: veer probe measures a real closest approach`
  - L237 `FAIL console: veer probe crosses to Ashfall Haven (the carve)   PASS  crossed to Nova Prime in 5.4s; closest approach 0.778 of a 1.467 disc.`
  - L238–239 closest-approach and no-pre-carve-story checks pass.
- The check asserts `/PASS\s+crossed to Ashfall/` (cdp L1923–1926 region); the probe *did* cross — Ashfall→Nova, the only direction available from where it stood. A crossing from Ashfall to Nova is only possible if the fox started in Ashfall. **B = ESTABLISHED** (direct snapshot evidence L227–235 + the probe's own direction line L237; not inference alone). Consequence: the veer crossing left the fox in **Nova**, which is why the straight leg needed no crossHome (no snapshot block between L239 and L240) and passed: L240 `ok console: straight probe crosses dead-center on flat ground` — crossing Nova→Ashfall, which sets up §C.

## C. Slope pair — ESTABLISHED: probe ran in Ashfall on an Ashfall-measured stance; the #72 / EE 1051 explanation holds

- The slope leg's normalization is the third crossHome call (cdp L1996, same `if (realm !== "nova")` pattern). It fires after the straight probe has crossed the fox to Ashfall. Console L241–249: all 3 attempts `crossed=false reason=timeout`, every snapshot `{"realm":"ashfall","pos":{"x":8.5,"y":16,"z":8.5},"yaw":0.873,…,"rift":true,…}` — the fox never moved from the teleport point and never left Ashfall.
- As with veer, the return value is not branched on: the slope terrain search then re-runs centred on the fox's actual (Ashfall) position, and `if (slopeTerrain && slopeTerrain.steep) terrain.steep = slopeTerrain.steep;` adopts an **Ashfall-measured steep stance**; `teleportTo(terrain.steep.x, terrain.steep.z)` moves within Ashfall only. This is exactly the mechanism EE 1051's diagnosis (cited in diag-ee1403 §2 for #72) established — a Nova-premise leg measured/executed in the wrong realm because the cross-back failed.
- Full slope transcript, console L250–258 (the hardening working as designed — see §D):
  - L250 `ok console: slope probe runs on a real rise`
  - L251 `ok console: slope probe's ring stands on the ring's own ground (anchoring regression)`
  - L252 `FAIL console: slope probe crosses on a standable rise (the carve) > rift-slope`
  - L253 `rift-slope: the steepest rise within one rift's reach of where you stand, opened uphill, walked dead-center.`
  - L254 `steepest rise from here, measured off heightAt: 3.00 blocks across the 3.4-block gap (ground 14 → 17).`
  - L255 `ring feetY is 17.00 — the ground at the ring itself is 17. walking…`
  - L256 `FAIL  no crossing in 12.0s — closest approach 2.200 against a trigger radius of 1.118 and a visible disc of 1.467; |dy| at closest 3.01 against a gate of 2.4.`
  - L257 `the two gates, measured: distance 2.200 vs trigger 1.118 — NOT met · height |dy| 3.01 vs 2.4 — NOT met.`
  - L258 `FAIL console: slope probe tells no pre-carve story (height gate met, no anchoring story)   the two gates, measured: distance 2.200 vs trigger 1.118 — NOT met · height |dy| 3.01 vs 2.4 — NOT met.`
- Reading of the transcript: the stance/terrain *was* measured consistently in the realm the fox was actually in — L254–255 are internally coherent (rise 3.00, ring feetY 17.00 = ground at the ring 17, anchoring check L251 passes) — but that realm is Ashfall, not the Nova standable rise the leg asserts. The branch is the generic `no crossing in 12.0s` branch of `nfWalkFailLine` (not dead, not folded), with both gates unmet.
- **Decisive corroboration:** the measured values are *identical to #72's slope failure* — distance **2.200** vs 1.118, |dy| **3.01** vs 2.4 (diag-ee1403 §1: "both with the identical gate detail `distance 2.200 vs trigger 1.118 — NOT met · height |dy| 3.01 vs 2.4 — NOT met`"). Same wrong-realm stance, same deterministic Ashfall terrain, same numbers, on a different tree (demo80 then, demo88 now) whose common factor is the failed cross-back — not the tree's delta (see §D). The second slope FAIL (L258) is the same `slopeOut` re-asserted by the no-pre-carve-story check, whose condition (`!/height \|dy\| … — NOT met/.test(slopeOut) && …`, cdp L2048–2051) fails *because* the walk's gates line says NOT met — a dependent re-assertion, not an independent failure.
- **C = ESTABLISHED.** The wrong-realm explanation fully accounts for both slope failures; no additional slope/carve mechanism needs to be posited, and the EE 1426/1434 check-shape analysis (gates are sampled walk minima, not the crossing event) is not even needed here — in #83, unlike #78/#80, the gates were genuinely unmet because the walk was on the wrong realm's ground.

## D. Delta causation — EXCLUDED

Hub diff (hub-diag1.out):
- `diff -rq builds/demo86 builds/demo88`: **only `builds/demo86/cdp_test3.mjs` and `builds/demo88/cdp_test3.mjs` differ.** All other files identical, sha256-verified: `index.html` 10bb5078… (both), `game3.js` feea491e… (both), `world.js` 4a423916… (both), `test3.mjs` f79b00d4… (both). No game code changed.
- Full cdp diff is one hunk at L2047:
  ```
  @@ -2044,7 +2044,7 @@
       check("console: slope probe crosses on a standable rise (the carve)",
         /PASS\s+crossed/.test(slopeOut),
  -      slopeOut.trim().split("\n").pop());
  +      slopeOut.trim());
  ```
  Check name and condition (`/PASS\s+crossed/.test(slopeOut)`) byte-identical; only the third argument — the failure *detail* — changed.
- `check()` semantics (cdp L29–32): `function check(name, cond, extra = "") { if (cond) { pass++; console.log(\`  ok  ${name}\`); } else { fail++; console.log(\`FAIL  ${name} ${extra}\`); } }` — `extra` is used only as interpolated text in the FAIL log line, after `cond` is already evaluated. It cannot affect the pass/fail of its own check, any other check, or any game state.
- Temporal impossibility for the other failures: the changed expression sits at L2047, inside the slope leg — it is first evaluated *after* the fox-vision section (L1717–1766), the veer leg (L1914–1932), the straight leg, and the slope walk itself (`conRun("rift-slope")`, L2028) have all already run. An expression evaluated at L2047 cannot causally reach backwards to sections that completed before it existed in execution.
- The delta demonstrably *worked* in #83: because the detail is now the full `slopeOut.trim()`, the console carries the complete transcript at L252–257, including the branch-naming line L256 (`no crossing in 12.0s — …`) that the old last-line-only detail would have discarded (the EE 1426 evidence limit). That fuller evidence is what makes §C establishable in this run.
- **D = delta causation EXCLUDED for all 7 names** (fox-vision ×4, veer, slope-crosses, slope-no-pre-carve-story — the last two share the unchanged conditions analysed in §C).

## E. Same-run counter-evidence — crossing machinery worked throughout #83

Passing crossing/portal checks in #83 (console lines, hub-diag2.out):
- L53–57 bridge tune opens a rift (not a jump-cut); live far-side view; `walking through the rift crosses to Ashfall Haven`
- L61 `the same tune's rift carries you home to Nova Prime`
- L84–85 drawn triangle opens the bridge rift; `walking through the drawn rift crosses the realm`
- L88 `keys still cross home after the gesture (through the rift)`
- L89–99 standing door: reports its span, `crossing through the standing door reaches Ashfall`, `the same door takes you home — no tune replayed`, `one link, two crossings`
- L101–107 portal regression, all ok: veer rift opens; `a ~20° veer through the disc crosses (defect 1)`; veer door takes the fox home; `the slope leg's ground really rises 3 to the ring`; `the slope rift opens on the ring's own ground`; `an uphill walk-through crosses (defect 2)`; slope door takes the fox home
- L108–110 tune 2-2-2 pocket rift opens with live far-side view
- L168–170 touch crossing attempt 1 `crossed=true` to Ashfall (instrumented snapshots)
- L223–226 console geometry/bridge checks pass against the live functions; L226 terrain (flat + steep) found
- L236–239 veer leg: measures a real closest approach, closest approach inside the disc, no-pre-carve-story — and the probe itself crossed (inverted, §B)
- L240 `console: straight probe crosses dead-center on flat ground`
- L250–251 slope leg: runs on a real rise; ring anchoring regression passes
- L259–261 runall / Backquote / play-resumes all ok; L318 `no page console errors`; the run completes all sections (menu, speedrun, idea door, roadmap all ok, L262–317) — no truncation, no harness abort.

**E = ESTABLISHED:** the rift/transit/carve machinery crossed repeatedly in-run, in both directions, including the portal-regression slope leg on its own ground (L104–107). The only crossings that failed were the three `crossHomeToNova` normalization calls — a harness helper with a documented flake history (failed attempts in every saved run; §0), not the game's crossing path used by players or by the in-page probes.

## F. Overall verdict and warranted next step

Per-question verdicts:
| Q | Verdict |
|---|---|
| A. Fox-vision ×4 | **ESTABLISHED** — #72 crossHome-exhaustion cascade (snapshots L196–204, all 3 attempts failed: timeout / dead / folded; section ran in Ashfall; `inHall` requires Nova) |
| B. Veer inversion | **ESTABLISHED** — fox started in Ashfall (snapshots L227–235, folded ×3); probe crossed Ashfall→Nova (L237), the documented inversion |
| C. Slope pair | **ESTABLISHED** — cross-back failed timeout ×3 (L241–249); stance re-measured and probe run in Ashfall; transcript L252–258 internally coherent for Ashfall; gate values byte-identical to #72's wrong-realm slope failure (2.200 / 3.01) |
| D. Delta causation | **EXCLUDED** — single-line detail-expression diff, evaluated only on failure, after all accused sections ran; `check()` uses it only as log text; all game files sha-identical to the 265/0 baseline tree |
| E. Counter-evidence | **ESTABLISHED** — crossing machinery passed throughout the same run (list in §E) |
| F. Classification | **Harness/environment cascade artifact — ESTABLISHED. Real regression — EXCLUDED. Unproven residue: none material** (the micro-reasons individual crossHome attempts timed out / folded / died vary per attempt and are already snapshot-recorded; none of them is a game assertion, and none needs resolving to classify, per the EE 1403 precedent) |

**Next step: return the item to TEST for ONE re-run** — the precedent discipline of EE 1426 (§7), EE 1434 (§7), and EE 1403 (§6): a diagnosed crossHome-cascade name set is not charged to the feature or the build; the item re-runs its TEST gate once (unit already 1503/0 green on this exact commit; one Jenkins nova-fox-e2e trigger, TREE=builds/demo88). Notes for the coordinator:
- The slope-probe hardening itself is *proven* by this run (§D): the FAIL detail carried the full transcript and the branch-naming line. A re-run pass ships that evidence with it; a re-run in which crossHome succeeds but the slope check still fails on its own Nova stance would be a genuinely new evidentiary situation.
- This was the item's **first** TEST failure. A second TEST failure triggers the report-to-Will condition — flag it as such if the re-run fails.
- Standing follow-up (already named at EE 1403 §6, not a gate blocker and not this item's charge): `crossHomeToNova` remains a live flake — 9/9 exhaustion has now occurred twice (#72, #83) against a 3–5 failed-attempt background in passing runs. Its per-attempt snapshot logging (shipped EE 1427) is what made this diagnosis establishable from the console alone.

## Evidence index (this directory)
- `hub-diag1.out` — hub recon (HEAD/origin/ls-remote), `diff -rq` demo86 vs demo88, per-file sha256, full cdp diff, `check()` source, slope-check source both trees, console file agreement
- `hub-diag2.out` — full #83 console, numbered (332 lines) — all console line citations above are to this numbering
- `hub-diag3.out` — `crossHomeToNova`/`crossHomeSnap` source, call sites (L1717/1875/1944/1996), veer/straight/slope normalization code verbatim
- `hub-diag4.out` — fox-vision section source (L1700–1780), `inHall` definitions in game3.js, crossHome failed-attempt counts across all saved hub consoles (#72: 9, #83: 9, passing 265/0 runs: 3–5)
- Scripts: `hub-diag1.sh`…`hub-diag4.sh`, `run-diag1.sh`…`run-diag4.sh`

Hard limits observed: read-only diagnosis only — no Jenkins trigger, no e2e/unit re-run, no code edits, no commit/push, no stamp, no staging, no DEV-LOOP-LOG.md or memory-file edits. (Hub `git fetch origin exo` in recon is read-only ref refresh, as in prior diagnosis ticks.)
