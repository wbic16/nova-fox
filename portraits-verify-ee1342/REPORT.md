# G-12 Portraits — Independent Verification (rendered evidence)

- Subject: branch `portraits-g12` @ `46cad88`, hub worktree `~/nf-portraits`, tree `builds/demo73` (producer leg commit `14940eb`).
- Method: build served on the hub (python http.server 127.0.0.1:18073), driven in headless Chromium over CDP on private port 9455 (the demo73 harness's own port; registry areas end at 9438, 9455 was free). Real input (ArrowUp splash dismiss, guide button, note keys 1-4-9 + held forward key through the rift bore). Pixel samples are `getImageData` reads of the live portrait canvases during play; screenshots are CDP captures of the played path.
- Runs: run1 (EE 1343, partial — intros at spawn missed, palettes() key bug in my harness), run2 (EE 1344, main), run3 (EE 1344–45, wisp/glimmer cards re-armed via the exposed `state.introduced` set so the cards could be captured on screen post-dismiss; at natural spawn both kinds stand within 30 blocks of Arrival and their cards fire behind the splash).
- Verified EE 1343–1345. Evidence in this folder: PNGs, `results.json` (run2), `run2-main.log`, `run3-wisp-glimmer.log`, harness scripts.

## Per-item verdicts (§8 of PORTRAITS-DESIGN.md)

| Item | Verdict | Evidence |
|---|---|---|
| Setup: default boot, extras off, HUD fox 72×72 (F-GROK-12 re-check) | PASS | `#portrait` display block, 72×72 at (29,25), extras=false, hat=false. `01-boot-full.png`, `02-fox-nohat.png` |
| Fox geometry + colors (§4.1/§5.3) | PASS | fur (36,30) & ear (24,22) `#2f7fe0`; muzzle (36,55) `#d8f1ff`; eyes (27,40)/(45,40) & nose (36,50) `#04101e` — all exact |
| Fox no hat before quest | PASS | crown (36,10) and band (36,18) sampled alpha 0 (transparent — no hat shapes drawn) |
| Fox hat (brim/crown/band) | PASS* | crown (36,10) `#00a3ff`, band (36,18) `#005f8f`, brim (20,23) `#00a3ff`. *State set via the exposed `NOVA_FOX3.sub.hatGranted` + the game's own redraw path, not by completing the Deep Stone quest in-session |
| Fox worn form | PASS | `formApply` of the game's own example form: plate `#0d1526` at (3,3)/(3,60)/(36,71), 4714 plate px; screenshot shows the full-body form frame bottom-aligned on the plate, no fox-face shapes (the form's own art is a full-body fox silhouette — not the HUD face). `08-fox-wornform.png` |
| Joy guide 56px, quiet | PASS | rect 56×56 beside "Joy — your aperture shift"; core (36,24) `#fff3c4`, heart (36,36) `#ffffff`, ring (62,36) `#00d9ff`; cyan ring bbox x 8–63, y 24–47 (rx≈26, ry≈11 per §4.2). `03c-guide-joy-quiet.png` |
| Joy speaking | PASS | captured during narration N-01 (run1): core (36,24) whitened to `#ffffff`; cyan ring bbox x 6–65, y 20–51 (rx≈28, ry≈15 — ring opened vs quiet). `04-guide-joy-speaking.png` |
| Joy banter mini 28px + clears | PASS | `#banter-portrait` 28×28, display inline-block while the line shows (via the game's `banter.say` hook); after the line's timer: portrait display none, line opacity 0. `05-banter.png` |
| Joy flare | PASS (lesser fight) / UNVERIFIED (guardian variant) | lesser fight: core (36,24) `#f9dd74` gold, ring stays `#00d9ff` — sampled twice (Nova spawn-area engagement; Ashfall husk engagement). Guardian-encounter gold+teal (`#2fae94` ring) not reached — §8 marks this optional; reported UNVERIFIED, not passed. `10-joy-flare.png` |
| Wisp intro card | PASS | card on screen above "THE TRAINING WISP", portrait offset 96×96; body (36,50) `#d6ecff`, studs (25,17)/(47,17)/(25,24) `#f2faff`, eyes (29,42)/(43,42) `#bfe8ff`, plate `#020202`, frame `#111111`. `06-intro-wisp*.png` + run3 log |
| Glimmer intro card | PASS | body (36,50) `#0a1230`, stud (25,17) `#101c44`, eyes `#ff7a00` both, plate/frame as above; visual: dark block, blue studs, orange eyes. `06-intro-surface.png` |
| Keeper intro card + Heart shuttered ≈0.16 | PASS | natural approach (boss at nova 27,19): largest body (36,50)-region `#0a1230`, stud (23,13) `#101c44`, eyes (27,38)/(45,38) `#ff9500`; Heart visible dim on chest (screenshot); heart-rim pixel (38,49) rgb(48,51,59) vs body (10,18,48) → implied alpha 0.159 / 0.163 / 0.162 across channels vs the gold strand `#f9dd74` ≈ **0.16**. `06-intro-guardian.png` |
| Husk intro card | PASS | in Ashfall: body (20,55) `#0b0908`, stud (24,15) `#2a1408`, seam (51,35) `#ff5500`, eyes `#ff5a00` both. `06-intro-husk.png` |
| Intro portrait display size 96px | PASS | offsetWidth/Height 96×96 on guardian/surface/husk (bounding rect 92.16 at capture = the card's `introin` scale animation mid-flight, not a size defect) |
| Palette discipline across a rift | PASS | walked the bore Nova → Ashfall (tune 1-4-9, held forward). Fox identical: `#2f7fe0`/`#d8f1ff`/`#04101e`. Joy ring identical `#00d9ff`; Joy plate changed `#020202` → `#1b1b02` = `paletteFor(ashfall).fog` (build read-back fog 1776386 = #1b1b02 ✓). Husk (met in Ashfall) character colors identical to table; its plate `#1b1b02`, frame (1,1) `#aaaa11` = Ashfall accent. Nova plate/frame `#020202`/`#111111` = Nova fog/accent ✓. `09-ashfall-full.png` |
| No new assets for portraits | PASS | Network/resource log (13 resources): only music .ogg (pre-existing), favicon, analytics/version calls, and 3 `data:image/svg+xml` loads — those are the pre-existing worn-form system's own form SVGs, triggered by my formApply. Zero image files loaded for portraits; `portrait-fox-288.png` never requested (appears only in assets/textures QC scripts, unwired) |
| F-GROK-12 fixture re-run | PASS | fixture's current check (default boot, extras off: portrait on screen) — display block, 72×72 at (29,25). Matches its EE 1291 PASS; no regression |
| Regression: unit + Jenkins e2e green | UNVERIFIED (report-only) | not independently re-run in this leg; producer commit `14940eb` reports unit 1206/0. No portrait-surface regression was observed in play |

## Notes / deviations

- Run2's first "speaking" poll raced a state where a spawn-area glimmer had engaged (battleOn) as narration N-02 ended; the gold-core sample from that moment is flare evidence, and the clean speaking evidence is run1's N-01 capture.
- Wisp/glimmer intros fire naturally behind the splash at spawn (both kinds within 30 blocks of Arrival) — pre-existing game timing, not a G-12 defect; run3 re-armed them through the exposed introduced-set handle to capture the cards on screen.
- The Keeper was met by natural approach to its real position; the Husk was spawned in Ashfall via the game's own `sub.spawnMonster` (its natural Nova intro would have pre-empted the palette-discipline leg).

## Overall: READY
