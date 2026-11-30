# Portal Fix — rifts trigger on the disc they draw, grounded on the ring's own ground

**EE 966 · 2026-11-26 ~16:35 CST.** Fix build for PORTAL-DIAGNOSIS.md
(EE 953). Not staged, not deployed.

## Deliverable

- Fresh tree `~/workspace/nova-fox/demo7/`, copied from demo5 after
  verifying demo5's `index.html` at sha256
  `98207789e35e62b1b3399d60180b03fea223d9c488311332c60f1e4cf15a8f40`.
  demo5 and demo6 were never edited. (demo5's build was also
  reproduced in a scratch copy — identical hash — so the +470-byte
  delta to demo7 is exactly the edits below.)
- [demo7/index.html](sandbox://workspace/nova-fox/demo7/index.html) —
  **4,932,373 bytes, sha256
  `6e93ad2cf33717804c0c9c5b5c92f3ef425aacb095c44e262dd2e46f7747aa2e`**.
- The `NF_SHIP_EE` stamp token stands exactly once in the built
  file, value unchanged (`NF_SHIP_EE:950`); staging rewrites it, as
  before.

## What changed

All in `demo7/game3.js` (the diagnosis's fix sketch, §6.1–6.2):

1. **Height gate anchored at the ring** (defect 2) — `openRift`,
   lines 2507–2511: the explicit `state.pos.y - 1.01` argument to
   `riftEnd` is dropped, so the near end's `feetY` is computed from
   the ring's own position (`heightAt` at the ring's x,z), the path
   `riftEnd` already took when the argument was undefined. The ring
   mesh (`end.feetY + 1.65`) now also sits on the ring's terrain.
2. **Monster wander-through trigger = the disc** (defect 1, same
   pattern) — `riftStep`, line 2605: `mdx*mdx + mdz*mdz < 1.25` →
   `< r.geo.disc * r.geo.disc`.
3. **Player crossing trigger = the disc** (defect 1) — `riftStep`,
   lines 2615–2619: `dist2 < 1.25` →
   `dist2 < r.geo.disc * r.geo.disc`. The ±2.4 height tolerance is
   unchanged, now measured against the ring-local ground per fix 1.
   `r.geo` was already stored on `state.rift` by `showRiftEnd`.

In `demo7/cdp_test3.mjs` (the harness):

4. URL repointed demo5 → demo7 (the per-tree convention; demo6's
   harness points at demo6 the same way).
5. **Regression legs** (line 532 ff., after THE DOOR STANDS, before
   REPEATED DIGITS; 7 checks): (a) the veer — open on the Arrival
   meadow, yaw += 0.37 rad (~21°), hold W, assert the realm changed,
   then cross back through the same door; (b) the slope — block
   (10, 29) facing −z, where Nova's ground climbs 13 → 14 → 15 → 16
   so the ring stands 3 blocks above the opener (rise 3 > the 2.4
   tolerance the old gate refused by construction), assert the
   setup's rise, assert the opened rift's `feetY` equals the ring's
   ground, walk through, cross back. Both legs wait for a **fresh
   linkId** before sampling, so a stale standing rift can never
   satisfy them.
6. **Touch probe-point repair** (diagnosis §6.3): a `worldPoint`
   helper (line 880) probes fractions of the canvas rect and
   accepts only a point `elementFromPoint` returns the canvas for,
   in its upper reaches, clear of #bottombar; a check pins that
   such a point exists (line 892). The world yaw drag and the
   flute drag start at probed points; the drawn triangle is
   anchored with its apex on the probed point (line 948) instead
   of the old fixed vertices low in #bottombar's band. Button taps
   and the stick leg were not touched.

Nothing else changed: economy, ladder, $6 copy, arming, leash,
chord path, `crossThroughRift`/`doCross` all identical to demo5
(source diff of `game3.js` is exactly edits 1–3; `world.js`,
`economy.js`, `page3.html` byte-identical).

## Tests

**Unit: 210 passed, 0 failed** (`node test3.mjs`) — the demo5
baseline of 210, fully green.

**Focused probes against the demo7 build** (real CDP key/touch
input, fresh pages — the diagnosis's own method):

- *Walk probe, diagnosis scenarios D and B replicated.* Veer
  (+0.37 rad after opening at spawn): **crossed** to Ashfall
  (demo5: no crossing, closest approach 1.219). Slope (opener
  ground 13, ring ground 16): **crossed**; the opened rift's
  `feetY` measured **16 — the ring's own ground**, where the old
  anchor would have written 13 and the fox's feet at the ring
  would have stood ~3 above it, outside the 2.4 gate.
- *Trigger-geometry probe* (fox placed at controlled offsets
  from a standing ring's center, on its ground): offset **1.30 →
  crossed**; **1.45 → crossed**; **1.60 → no crossing**. Disc
  radius 1.4667, old trigger 1.118: the trigger is now exactly
  the visible disc, neither smaller nor larger.
- *Touch probe* (fresh page, touch emulation on): a 3×3
  `elementFromPoint` grid shows the canvas owns its upper
  reaches (fy 0.15 and 0.30 rows all CANVAS; a `DIV.who` band
  covers fy ≈ 0.45). The repaired `worldPoint` found (390, 133).
  The yaw drag from there **turned the fox, yaw 0 → 0.624** (the
  old center-start drag: 0 → 0). The anchored triangle: draw
  armed, **rift opened, arming spent** — the exact assertions of
  the e2e touch legs, passing in clean conditions.

**E2E full suite — no valid calm-window run obtained; the suite
gate is still open.** Nine attempts over ~90 minutes were
defeated by box contention from a concurrent agent's Chrome
test storms (1-minute load peaked at 32 on this 1.5-CPU box;
free RAM fell under 200 MB): five runs died mid-suite when the
page's devtools socket closed under the renderer (Node exit 13,
unsettled top-level await), and a control probe showed the
**unmodified demo5 build wedging identically** under a minimal
CDP driver — the failure mode is environmental, not in this
fix. Two runs completed, both in timing collapse (the fox
covering 3.06 blocks in a 16-second walk window; the guide
stuck at its "move" beat):

- Run A: 61 passed / 42 failed, aborted at the ladder section
  on a cascade null-click (log since overwritten).
- Run B (final; log at `work-logs/cdp-demo7.log`): **106 passed
  / 35 failed of 141 checks, 0 console errors** (demo5's suite
  had 133 checks; +7 regression, +1 probe-point). The 35
  failures are the timing cascade plus the touch family — the
  same legs that fail in every timing-collapsed run, including
  pre-existing ones ("walking covers ground", the original
  dead-center crossing, the guide chain). Regression legs in
  run B: veer opens ✓ · veer cross ✗ / veer return ✗ (the
  outbound crossing landed *between* the two windows — the
  return check found the realm already Ashfall) · slope setup
  ✗ (the leg ran in Ashfall because the veer return timed
  out, and `surfaceY` is realm-relative: sampled rise −4
  there, so the controlled Nova setup never obtained) ·
  slope opens-on-ring-ground ✓ · **slope uphill cross ✓** ·
  slope return ✓. Touch legs in run B: the probe-point check
  failed *in-suite* (no canvas-owned point among the probed
  fractions in the suite's page state at that moment — a fresh
  page has them at fy ≤ 0.30, per the touch probe above; what
  covers the upper canvas mid-suite is unresolved), the yaw
  drag fell back to the old center point and failed with it,
  and jump / flip / ceiling / draw / triangle / flute failed —
  the baseline's known touch family, in a run whose timing was
  collapsed from the first walk.

**Outstanding, in order:** one calm-window full-suite run of
demo7's `cdp_test3.mjs` to (1) pass the regression legs
in-suite under their controlled setups, (2) settle the touch
repair in-suite, including what covers the upper canvas at
that point in the suite, and (3) establish demo7's true e2e
baseline counts against demo5's 126 passed / 7 failed. The
fix's correctness rests on the unit suite and the three
probes above; the suite confirmation is owed, not waived.
