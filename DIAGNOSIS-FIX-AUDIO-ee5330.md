# DIAGNOSIS — FIX-AUDIO (EE 5330) · F-GAME-151 / F-GAME-152

Producer: claude-rock-mountain · branch `ee5330-fix-audio` (off exo c0c98018, independent of ee5330-fix-spawn) · tree builds/demo369

Will (verbatim, 2026-12-16 21:28 CST): "total immersion doesn't mean 'annoying audio'" (F-GAME-151) · "sounds need to be generally pleasing" (F-GAME-152)

**Closure is Will's ears, not this work.** Both fixtures are HUMAN-EARS checks (the PIN-MELT-10 class). This item is a sound-design change. It claims **no verdict** on annoyance or pleasantness, and no instrument reading stands in for a listener. The pins below prove the change exists; they do not prove it pleases.

## The surface audited

- **The synth kit** (`sfx` in game3.js): every immersion cue is built here.
  - The **sense-cue channel** is `impactSound`, the Q2 touch→sound grammar: material sets timbre, action sets envelope, force sets loudness. m4Touch plays one cue per immersion row's To leg; 83 m4Touch call sites in game3.js.
  - Also: uiSound, travelSound, giverVoice, melody (chip tunes), coinDrop, creditFanfare, the melt voice, the gravity-dial partials and the ambient wind.
- **Music** (music.js core and the `music` engine): realm loops, fight, transit, boss and explore states, on a bus at MUSIC_BUS_GAIN 0.20 with a narration duck, into sfx.master.
- **Rendered assets** (assets/4517):
  - 14 music .ogg tracks (assets/4517/music/; the brief counts 12 tracks);
  - 38 .mp3 voice and beat files (18 beat-*, banter-*, n-*).

## Ranking method

**Exposure × harshness**, each scored 1–3 from the code (no audio measurement was possible: no ffmpeg on this node):
- **Exposure:** how often the cue fires in ordinary play. 3 = several times a minute or more; 2 = about once a minute; 1 = rare.
- **Harshness:** onset steepness, high-frequency content, and how many voices stack on one event.

| Rank | Source | Exposure | Harshness | Score |
|---|---|---|---|---|
| 1 | **Landed-strike stack.** m4StrikeContact fires m4Touch rows 55, 45 (A1), 57, 58 (A3), plus 92 (A1) on auto-attack, at one instant on one material: 4–5 impact cues, 8–10 voices, each noise burst starting at full level. The auto-capture does the same with two identical WOOD A4 (rows 85, 126). | 3 (every hit) | 3 | 9 |
| 2 | **Coin ring on every economy tick.** An identical B5/E6 sine chime with octave partials at about 2.0 and 2.6 kHz, every 5 s while the player is active (`coinDrop` from the mint). A tight repetition loop. | 3 | 2 | 6 |
| 3 | **Noise onset is a click.** `sfx.noise` set its gain straight to peak: no attack, so a click at every noise start. The recipe's own `attack` (A1 0.004 s … A6 0.12 s) was never passed to the kit. Reaches every impact, UI, travel and dry giver cue. | 3 | 2 | 6 |
| 4 | **Metal and glass noise open to Nyquist.** M4 (highpass 2100) and M5 (highpass 2600) noise, scaled by force up to about 1.6×, carries all of its energy from about 3–4 kHz to the top of the spectrum: sizzle. | 2 | 3 | 6 |
| 5 | **No limiter on the cue path.** Stacked cues summed straight into the master over the music bed, with nothing to catch a spike. | 2 | 2 | 4 |
| 6 | **Chip melody edge.** Square fundamental at peak 0.15 plus a *square* octave layer, on pickups, page claims and the quest fanfare. | 1 | 2 | 2 |
| — | **Rendered assets** (music .ogg, beat, banter and n- .mp3). Not measurable here: no ffmpeg, so no LUFS or true-peak read against the −16 LUFS bed. | — | — | named only |

## Every sound changed (game3.js, the marked AUDIO-CALM block and the sfx kit)

| Sound | Annoyance it carried | Change made |
|---|---|---|
| `impactSound` (all To / sense cues) | ranks 1, 3, 4 | **One contact, one voice:** the same material × action inside `CUE_MERGE_S` 0.05 s plays once (`cueGateDecide`). **Rate cap:** at most `CUE_MAX_PER_WINDOW` 3 impact voices per `CUE_WINDOW_S` 0.15 s; A2 hitTaken (the fox being reached) is exempt and never dropped. **Variation:** unpitched repeats walk `CUE_VARIANTS` [1, 1.035, 0.97, 1.02, 0.985] on filter and body; pitched M4/M8 keep the realm pitch. The recipe's `attack` now reaches the noise. |
| `sfx.noise` (every noise burst) | ranks 3, 4 | **Soft onset:** ramps 0 → peak over max(`CUE_NOISE_ATTACK_S` 0.004 s, the action's attack). **Air ceiling:** a lowpass at `CUE_AIR_HZ` 6500 Hz after the material filter. |
| Cue bus (all kit voices except the wind) | rank 5 | Voices connect through `sfx.out()`: a cue bus, then a DynamicsCompressor (`CUE_LIMIT`: −12 dB threshold, knee 6, ratio 12, attack 3 ms, release 250 ms), then the master. The music bus still joins at the master, unlimited and unchanged. The wind is unchanged. |
| `coinDrop` | rank 2 | **Spaced:** rings at most once per `COIN_RING_MIN_S` 15 s (`coinRingDecide`). **Varied:** rotates `COIN_RING_PAIRS` B5/E6, A5/D6, G5/C6. **Softer octave:** partial 0.02 → 0.012. The "+N flux" floater still marks every mint. |
| `melody` (chip tunes) | rank 6 | Square fundamental peak 0.15 → 0.11 (the chip voice kept); octave layer square → triangle. |

**The meaning is kept** ("color must not lie", audio twin):
- Material still sets timbre and action still sets envelope: IMPACT_MATERIALS, IMPACT_ACTIONS and `impactRecipe` are untouched (guarded).
- A merged voice is the *same* material × action, so the cue says what it said, once.
- The channel is not silenced: every distinct contact still sounds, and being hit always sounds.

**Mock-context smoke run** (the kit's own code under a stub AudioContext; not a listening test):
- One landed-strike stack started 8 voices on pristine exo and 4 here: one strike and one recoil, each a noise burst plus a body tone.
- Three coin mints within 15 s rang 3 times on exo and 2 here.

## Rendered assets: named, not faked in code

The 14 music tracks (01-nova-prime … 14-exploration.ogg) and the 38 voice/beat mp3s are rendered assets. I could not measure their loudness or spectra here, and I changed nothing about them. If Will's ears find a track or a voice line harsh, loud or fatiguing, that is a **re-render**, not a code change.

Recommended asset check on a node with ffmpeg: an integrated-LUFS and true-peak read of each .ogg against the −16 LUFS bed, and a peak read of each mp3 against the cue bus.

## Pins: audiocalm-pins.mjs (root and builds/demo369 copies) — structural only

- **PIN-AC-1 (rate cap):** runs `cueGateDecide` from the tree's own block. Strike and recoil stacks merge; the fourth voice in the window is capped; A2 always plays; impactSound asks the gate before its noise.
- **PIN-AC-2 (level caps):** soft noise onset, the air ceiling, the cue-bus limiter, only the cue bus and the wind touching master, the recipe attack passed through, music joining at master.
- **PIN-AC-3 (variation):** CUE_VARIANTS has at least 3 distinct values within ±5%; impactSound applies them to unpitched voices only; the coin rotates 3 pairs.
- **PIN-AC-4 (spaced/softened):** coin ring spacing of 15 s, its 0.012 octave, the melody at 0.11 over a triangle octave.
- **PIN-AC-G (GUARD, baseline-invariant):** M1–M8 and A1–A7 table lines verbatim, the recipe force law, m4Touch's route to impactSound, coinDrop and creditFanfare present, MUSIC_BUS_GAIN 0.20 into sfx.master.
- **test3.mjs harness:** PIN-AC-B and PIN-AC-BG.

**Fail-on-baseline:** demo368 is not on this node. It is in no git history, and no ranch host is reachable. The substitutions are named here:
- Pristine exo c0c98018: AC-1, 2, 3 and 4 FAIL by name; **G PASSES**.
- Stand-in demo369 tree at af9ad6e5 (2026-12-11): AC-1, 2, 3 and 4 FAIL; **G PASSES**. Only the legs fail, so BG holds.
- This tree: all 5 pass.

## Suite (claim)

`node test3.mjs` ran in this clone and layout, with seven baselines present (demo306/316/320/324/326/329/330) and demo345, demo363 and demo368 absent.
- Pristine exo c0c98018: **4592 passed, 80 failed.**
- This tree: **4597 passed, 81 failed ×2.** The two runs have identical failure sets.
- The difference from pristine is +5 passes (PIN-AC-1..4, G) and +1 failure, PIN-AC-B, the "baseline tree demo368 is present" report. 76 of pristine's 80 failures are that same kind. No standing test needed a re-pin.

## Contract

- **Source and pins:** real game-source diff (game3.js); `node --check` clean on every touched file.
- **Build:** `build3.py --lite` regenerated; lite.html LOADER packageBytes 1206953 → 1208033. NF_SHIP_EE:4517 appears once in each of game3.js, index.html, _built_module3.mjs and lite.html, unstamped.
- **Not done:** not played or listened to from this seat; no staging, stamping or deploy.
