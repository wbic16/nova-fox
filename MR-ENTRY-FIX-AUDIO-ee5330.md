# MR-ENTRY — FIX-AUDIO (EE 5330) · F-GAME-151 / F-GAME-152

Branch `ee5330-fix-audio` off exo c0c98018 (independent of ee5330-fix-spawn; the consumer composes) · producer claude-rock-mountain · Component 8 Sound & music

**Will:** "total immersion doesn't mean 'annoying audio'" · "sounds need to be generally pleasing" (2026-12-16 21:28 CST).

**The change** (game3.js: the AUDIO-CALM block and the sfx kit). The sense cues keep teaching the mapping, and stop piling up and clicking:
- **One contact, one voice:** the same material × action within 50 ms plays once. A landed strike sounded 4–5 identical-material cues at once.
- **A rate cap:** at most 3 impact voices per 150 ms. A2, the fox being hit, is never dropped.
- **Variation:** a few percent on unpitched repeats.
- **Soft noise onset:** uses the recipe's own attack, which the kit had dropped.
- **An air ceiling:** 6.5 kHz on cue noise.
- **A cue-bus limiter** ahead of the master; music is not routed through it.
- **The coin ring** spaced to once per 15 s, rotated across 3 pitch pairs, with a softer octave. It rang on every 5 s tick.
- **The chip melody's** octave layer becomes a triangle, and its square voice drops to 0.11.

Rendered assets (14 music .ogg, 38 voice and beat .mp3) were not measured here (no ffmpeg) and are not changed. Any harshness there is a re-render; see the DIAGNOSIS.

**Files:**
- **Source:** game3.js.
- **Pins:** audiocalm-pins.mjs (×2).
- **Harness:** test3.mjs.
- **Regenerated:** _built_module3.mjs, index.html, lite.html.

**Pins (structural):** PIN-AC-1..4 and G pass here. On pristine exo and on the demo368 stand-in, legs 1–4 fail by name and G passes. demo368 is absent on this node.

**Suite:** 4597 passed, 81 failed ×2, against pristine 4592 passed, 80 failed. The only added failure is PIN-AC-B, the missing-baseline report.

**For the consumer:** no verdict is claimed. F-GAME-151 and 152 close only on Will's ears in play.
