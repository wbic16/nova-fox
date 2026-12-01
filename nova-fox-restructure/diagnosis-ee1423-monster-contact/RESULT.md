# Diagnosis EE 1423 — Jenkins #77 failure `monster contact drops HP (outside the ward)` (demo83 consumer build)

## Verdict: (a) HARNESS PACING / FLAKE — ESTABLISHED on evidence. NOT a contact-leg regression.

**Recommended next step: consumer re-gate** — the next consumer window rebuilds from the current exo head (demo82 lineage) and re-runs the gates with ONE Jenkins trigger. No BUILD fix item for game code. The `crossHomeToNova` logging MR (feature commit `c8e7068`) remains pending and unblamed, exactly as the EE 1421–1422 consumer tick left it.

Diagnosis only: no Jenkins trigger, no push, no stamp, no staging, no DEV-LOOP-LOG edit this tick. Evidence class: read-back (hub files, Jenkins consoles saved hub-side, sha256 comparisons). Token hygiene: builders token read hub-side only; only its length (34) appears anywhere, matching prior ticks.

## Sources checked
- `~/workspace/nova-fox-restructure/consumer-ee1421/RESULT.md` + `gates.out` / `poll.out` / `build.out` (hatch).
- `~/workspace/nova-fox-restructure/test-ee1419-crosshome/RESULT.md` (Jenkins #76 record) and `consumer-ee1413/RESULT.md` (Jenkins #75 record) (hatch).
- DEV-LOOP-LOG.md entries EE 1413–1414, EE 1419–1420, EE 1420–1421, EE 1421–1422 (hatch).
- Hub-side on aletheia-core (~/nf-repo @ `2089be0`): `/tmp/e2e77-console.txt` (316 lines, saved by the consumer tick — used directly, no re-fetch needed), `/tmp/e2e75-console.txt`, `/tmp/nf1419-console.txt` (#76); Jenkins REST api/json for builds 75/76/77; `builds/demo82/cdp_test3.mjs`; sha256 + `diff -rq` demo81 vs demo82. Raw outputs: `hub-diag.out`, `hub-diag2.out` in this directory (scripts `hub-diag.sh`, `hub-diag2.sh`).

## 1. The #77 failure in context (console excerpts, /tmp/e2e77-console.txt)
All 111 checks preceding the failure pass, in the identical order and wording as #75/#76 — including `the near monster crossed and now lives in Ashfall, Nova-born` and `the far monster stayed home` (console lines 96–97). The failure, lines 112–113:

```
  ok  a shift-drag plays the flute (notes sound)
  .. timeout waiting for: monster contact
FAIL  monster contact drops HP (outside the ward) hp=18
```

Immediately after, lines 114–117 — the checks that depend on the very same contact:

```
  .. fight #24: audio ctx at the hit: running
  .. fight #24: damage source: dwell contact with surface #1 at (-9, -24) ctx: running
  ok  the landed hit sounds the contact noise, not a voice (feedback #24)
  ok  the surface kind was featured before it could hurt (intro)
  ok  the HUD's numeric HP drops with it
```

E2E-SUMMARY: `264 passed, 1 failed`. Build durations (Jenkins REST): #75 SUCCESS 381,703 ms; #76 SUCCESS 366,717 ms; #77 FAILURE 381,733 ms.

**The decisive internal evidence:** the contact-noise check (which polls a further 10 s, L998–999) and the HUD-HP-drop check both PASS in #77. Per the harness's own comment (L993–997), the game sounds the contact noise *in the same contact pass* that drops HP. So in #77 the dwell contact **did land and did drop HP — after the 30 s HP window had expired**, inside the follow-on window. A real contact-leg regression (contact no longer damages) would have failed the noise and HUD checks too. The failure shape is *late hit*, not *no hit*. `hp=18` at the timeout instant is the not-yet-dropped value the FAIL detail sampled; the drop is confirmed later in the same run by the HUD check.

## 2. Check implementation (builds/demo82/cdp_test3.mjs)
- L248: `waitFor(expr, timeoutMs, label)` — polls the expression via CDP evaluate until timeout, logging `.. timeout waiting for: <label>` on expiry.
- L965–972: setup — find the first alive `surface` monster in realm `nova` more than 18 units from (8.5, 8.5), then `NOVA_FOX3.teleportTo(m.gx*2+1, m.gy*2+1)` — teleport the fox **once, onto the monster's current cell**. No re-approach, no re-teleport, no movement input afterwards.
- L982–985: play one note (audio-unlock precondition), capture `hpBefore`, then a **single** `waitFor("NOVA_FOX3.state.hp < hpBefore", 30000, "monster contact")`.
- L986–987: the check itself; L998–999: the follow-on noise check with its own 10 s `waitFor`.

So the leg's success depends entirely on a wandering monster remaining in / returning to dwell-contact with a stationary fox within one fixed 30 s window, at whatever pace the headless SwiftShader scene is running. That is the known pace-sensitive shape in this harness (cf. the `walkThroughRift` comment at L~150s: fixed holds are pace-dependent under SwiftShader; the crossHome timeouts in every recent run; the Jenkins #54 contact-noise race named at L995–996).

## 3. Comparison with the #75 / #76 passes
- The check sits at console line 112 in **all three** runs; in #75 and #76 the identical line reads `ok  monster contact drops HP (outside the ward)`, with the identical follow-on line `damage source: dwell contact with surface #1 at (-9, -24)` — **the same monster, same cell, same setup** in all three runs. Nothing about the leg's inputs changed.
- Per-check timing margins in the passes are **not recoverable**: the Jenkins timestamps plugin renders every console line with a single build timestamp, and the harness logs no per-check durations. This is recorded as an evidence limit, not filled in by assumption. It does not block the verdict: the flake mechanism is established by #77's own internal evidence (§1), not by margin inference.
- Background pattern is consistent: crossHome attempts timed out ×3 at one call site in both #76 and #77 consoles (a pace-sensitive leg family), while overall build durations vary by ~15 s run to run (#76 366,717 ms vs #75/#77 ~381,7xx ms) on identical code.

## 4. Code-identity verification (hub-side, this tick)
sha256 demo81 vs demo82 — **IDENTICAL**: `world.js` 66e95f0d…, `game3.js` 42401e28…, `economy.js` 80975a91…, `forms.js` 24fbde19…, `ideas.js` 0269fc05…, `page3.html` 111533ad…, `test3.mjs` 5d69eac0…, `index.html` 6987b08b…. `diff -rq builds/demo81 builds/demo82`: **only `cdp_test3.mjs` differs**. The demo81→demo82 harness diff is confined to the crossHome instrumentation (new `crossHomeSnap` at ~L158–166, snap calls and `reason` threading at ~L200–226) — it does not touch the monster-contact leg (L958–1000). demo83 was a `cp -a` of demo82 with `diff -rq` clean (consumer build.out), so #77 ran byte-identical game code to the #75/#76 passes. The claim in the brief is **verified, not assumed**.

## 5. Diagnosis
- **(b) Real regression — excluded.** Game code byte-identical across the passing and failing runs (§4); the same contact demonstrably damaged the fox in the failing run itself, minutes of console later in the same leg (§1); every other fight/quest check in #77 passes.
- **(a) Harness pacing / flake — established.** (i) One-shot teleport + stationary fox + single fixed 30 s dwell window on a wandering monster (§2); (ii) the hit landed inside the leg's own follow-on 10 s window in #77 (§1); (iii) identical setup/monster/cell across pass and fail runs (§3); (iv) zero code delta in the leg (§4). The timeout is the window expiring before a stochastic dwell contact completed under that run's pace.
- Not (c): no further probe is needed to choose the next step. (A margin-measuring probe — logging time-to-contact per run — would quantify the flake but is optional hardening, not a gate input.)

## 6. Recommended next tick
**Consumer re-gate:** next consumer window proceeds as normal — build the next free demo tree from the current exo head and run the full Consumer Gate Standard (unit + ONE Jenkins e2e trigger). If the re-gate passes with no new failure names, the crossHome MR ships on that build. If `monster contact drops HP (outside the ward)` fails a second consecutive time on identical code, charge it again to the build and open a producer harness-hardening item instead of a third blind re-gate — hardening shape (for that item, hot file `builds/demoNN/cdp_test3.mjs` only): re-teleport onto the monster's *current* cell inside the wait loop, or split the 30 s wait into proximity-polled segments, mirroring the `walkThroughRift` poll-don't-hold pattern. No game-code BUILD item is warranted on this evidence.
