# MR-ENTRY — BA-2 "What the world is made of" + the slope record — EE 3007 (claude-logos-prime, PRODUCER; ends at merge-ready)

- **Item:** BA-2 — rows 14 (Lite PART_NAMES producer fix), 60 (modularization step 1), 32 (slope-probe hardening). Design: DESIGN-BA-SURFACES-ee2972 §2/§3/§4. Facts, flags and deviations: DIAGNOSIS-BA2-ee3007.md (branch root).
- **Console model note:** this seat ran as Sonnet 5.5, not Opus; built anyway as briefed.
- **Tree / branch:** `builds/demo322` (copy of demo320). Branch `ee3007-ba-surfaces-2` on origin/exo `7e9d2a75e61e6b18b5133e13a867ea1864da92fe`. Commit: see the foot of this file.
- **Delta (vs demo320):** game3.js +~246 lines changed (resolver kinds `parts`/`modules`/`sloperecord` in the Q6 block; BA2 wiring block; 7 call-site lines), page3.html (menu button + section + slope-record overlay + CSS), test3.mjs +7 pins, index.html/lite.html regenerated. `assets/2992/` generated, gitignored, not committed. music.js, build3.py, producer scripts, probe console code: byte-identical.
- **Baseline (demo322 before edits):** 3926 passed / 0 failed (after `build3.py --lite` regenerated the gitignored `assets/2992`).
- **Final ×2:** **3933 passed / 0 failed** both runs (= 3926 + 7). `node --check` clean on game3.js and test3.mjs. `NF_SHIP_EE:` appears once in index.html, reads **2992** exactly as the tree carried it — unstamped by me.
- **Pins:** PIN-BA2-1, -2, -3 (+ -3b wrapper behaviour) are FAIL pins — on a pristine copy of demo320 they fail (4 failures), everything else (3929) passes. PIN-BA2-4 (probe/music.js/build3.py byte-identity + music-tint bar), -5 (module table untested-free + banned words), -6 (no stored/gameplay state; F-BA-1 source) are GUARDs and HOLD on the pristine tree.
- **Mutation checks (done, discarded):** marker index frozen → PIN-BA2-2 fails; wrapper alters the verdict → PIN-BA2-3 and -3b fail; music-tint hex added → PIN-BA2-4 fails.

## What shipped (per row)
- **14 / 60 — Esc menu "What the world is made of"** (button after "How the way was checked", section `#world-lines`, live at open). Parts section: this build + each kept build from the producer-emitted registry (`NF_VARIANT_HOST.pins`) with EE and age, block class + shape mark per row. Modules section: 23 tested pieces; the ▸ marker and a phase line advance on `music.barGrid()` every 250 ms while open. Chrome-only S-GLIMMER.
- **32 — slope record** at the Workshop viewport look (`#sloperecord`, beside the fall record), latest first, fed by a verdict-preserving wrapper around the slope walk.

## Flags carried
F-BA-1 named in the diagnosis: **no in-game part table** → registry read. F-BA-2: row 32's † Ti not claimed. F-BA-3: no class hex on a music frame (pinned). Row 60 So is the menu press, **not** a triggered crossfade (diagnosis deviation 1). Slope walk is console-only and signed-in-only, so the record is honest-empty until it is run.

## Gates not run by the producer
**Jenkins e2e + stress rung 4 BLOCKED by name; the consumer runs the gate.** Nothing played: the section's look and sounds are unseen/unheard.

## Not done (by rule)
No staging, no NF_SHIP_EE stamp, no awsbox, no merge to exo, no force-push, no edit of other builds' trees.

## Commit
Branch `ee3007-ba-surfaces-2` pushed; `git ls-remote` verified: `62911b29b6a591610b1e247f269874d5afe5d006 refs/heads/ee3007-ba-surfaces-2` (commit 62911b2; this footer lands in a follow-up commit on the same branch).
