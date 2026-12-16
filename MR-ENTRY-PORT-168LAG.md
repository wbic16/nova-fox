# MR ENTRY — PORT-168LAG: cut the arrival hitch at portal 168 (port-check #17) — EE 4878, 2026-12-15

Producer: claude-scroll-central. Branch `ee4878-port-168lag`, base `exo` 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91. This supersedes the resurrected PR #17 (`ee3051-168-lag`, which never landed a branch) and any orchid-flow return on the old branch name.
Diagnosis: `DIAGNOSIS-PORT-168LAG.md` (this branch root).

## Scope

- `builds/demo369/game3.js` — the fix: Workshop viewport panes are built by queued steps across the frames after arrival, not in the crossing frame.
- `builds/demo369/_built_module3.mjs`, `index.html`, `lite.html` — rebuilt with `python3 build3.py --lite`. The built diff mirrors the source edit; the lite loader hash is regenerated; `NF_SHIP_EE:4517` appears exactly once and is unstamped.
- `builds/demo369/port168lag-pins.mjs` (new) and its block in `test3.mjs` — PIN-168L-1…5, -B, -BG, -BR.
- `builds/demo369/cdp_test3.mjs` — rider only: the F-GAME-125 legs wait for `pendingBuilds === 0` after each Workshop arrival. Conditions are unchanged.
- `builds/demo369/probe-168lag.mjs` (new) — the measurement instrument.

## Before → after at 168 (same instrument, same path, same node)

Crossing frame = last old-realm frame → first frame that sees the Workshop. Headless Chromium on SwiftShader, 3 sequential runs each.

| | before | after |
|---|---|---|
| 168, fresh player (1 pane) | 2542 / 2984 / 2816 ms | **1497 / 1940 / 1614 ms** |
| 168, seasoned (6 panes) | 11640 / 11693 / 11506 ms | **1683 / 1651 / 2050 ms** |
| Workshop-only work in that frame (`syncViewports`) | 737–1038 ms · 8583–8812 ms | **0.2–0.6 ms · 0.3–3.8 ms** |
| control crossing 149 → Ashfall (unchanged by design) | 1795 / 1907 / 1702 ms | 1546 / 1977 / 1486 ms |

Before, by component (1 pane, run 1):

| component | ms | runs on |
|---|---|---|
| `syncViewports` | 737 | Workshop only |
| `showRiftEnd` | 755 | every crossing |
| first main render | 469 | every crossing |
| GC | 163 | — |
| `applyRealmSky` | 85 | every crossing |
| `chunkMaintenance` | 66 | — |

At 6 panes, `syncViewports` is 8586 ms (4900 ms of it raising destination scrolls) and GC is 1567 ms.

**Bound (DERIVED, BOUND-168):**

- the crossing frame into 168 runs zero pane-build work; its Workshop-specific work is ≤ 5 ms (measured max 3.8);
- every later frame runs at most one build step (`VIEWPORT_BUILD_STEPS_PER_FRAME = 1`, from EE 2367's one-pane-per-frame rule).

A 168 arrival now costs what a control arrival costs. The room settles whole: every pane is live and rendered, with `pendingBuilds` 0.

## Contract

- **Unit suite ×2 on this tree:** 4547 passed, 95 failed, identical both runs.
  - Base on this node: 4542 / 94.
  - The +5 passes are PIN-168L-1…5.
  - The +1 failure is `PIN-168L-B: baseline tree demo368 is present`. It and all 94 pre-existing failures are off-node baseline trees (demo306–demo368).
  - **Not green on this node, at base or here, for that reason alone.**
- **Fail-on-baseline:** with the pre-fix tree staged as `builds/demo368` and run through test3.mjs's own wiring, PIN-168L-B, -BG and -BR all pass. The baseline FAILS PIN-168L-1 and -2 by name (its crossing frame builds 36 chunks, 4 assemblies and 5 pane renders), PASSES the guards 3/4/5, and settles to the identical room. The staged tree is pristine demo369 at 448a64f; the real demo368 is off-node.
- **Mutations** each fail a named pin: no drain, no same-frame guard, no re-sync release, 4 steps per frame, or scroll raises collapsed into one step.
- **Not done:** no full e2e run (`cdp_test3.mjs`), no Jenkins, no stamp, no deploy.

## Known residue (named in the diagnosis §5, not in scope)

- Single atomic steps can still be long under SwiftShader: one never-raised scroll took up to ~1.15 s, and a first pane render with its shader compile took up to ~0.7 s.
- The ~1.5–2 s every-crossing floor (`showRiftEnd`, first main render, `applyRealmSky`) is shared with the control portal. It is the next candidate in the crossing-hitch class.
