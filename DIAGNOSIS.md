# M1 DIAGNOSIS — signatureVoice extension (EE 2818) — demo302 (copy of demo300, pre-edit)

## Baseline
`node test3.mjs` on demo302 as copied: first run FAILED to start (ENOENT `assets/2523/manifest.json` — the generated package is not in the tree). Environment completion, no code change: `cp -r ~/nf-ship-ee2523/builds/demo300/assets/2523 builds/demo302/assets/2523`. Re-run: **3703 passed, 0 failed** (matches the EE 2816 record).

## The code as it stands (game3.js, demo302)
- `sfx.signatureVoice(kind, bearingDeg)` (line ~1110) routes: guardian→captainHeldNote, surface→honeybearHum, pillar→longearsTick, mesa→princeBranchSnap(bearing), smallone→smallOneVoice, husk→huskCrackle, moss→mossCreak. Nothing else; its comment says "Kinds not named here keep their existing voices; no call."
- Fired from `syncMonsterMeshes` (~line 8136) inside the scent-reveal block (`scentHex !== null`): `if (!voiceRevealed.has(m.id)) { voiceRevealed.add(m.id); ...; sfx.signatureVoice(m.kind, bearingDeg); }`. Only mesa computes a bearing there.
- `voiceRevealed` (line ~7622) is a `Set` of monster ids → once per monster.
- Flicker: `scentPad` is skipped for him (`if (m.kind !== "flicker") sfx.scentPad`), and `sfx.whistlerWhistle()` fires from the glimpse block (~line 8036) for `m.kind === "flicker"`, once per 9 s cycle per id, at his first glimpse. signatureVoice has no flicker branch (exempt per EE 2462).
- Kit primitives: `tone(freq,{type,peak,decay,slide,delay})`, `noise({peak,decay,freq,type,delay})`. Existing own-recipe precedent: huskCrackle (lowpass noise bursts + sawtooth body), mossCreak (sawtooth strain + lowpass noise), both derived from the kind's `monsterMorph` strain Hz and noise freq.
- Morph strain Hz / noise freq today (monsterMorph, ~line 936): bracehold 82/220, undercut 96/350, stratum 104/380, thicket 112/460, withe 128/520, bloom 144/580, pale 148/610, reach 152/640 (pillar 118/490, mesa 136/550).

## Kind → voice, as the code stands
| kind | direct signature voice today? |
|---|---|
| bracehold, undercut, stratum, thicket, withe, bloom, pale, reach | **NO** — 8 kinds lack a direct voice (only the shared hurt/morph sounds) |
| pillar | yes — longearsTick (EE 2462; also fires on its own cycle ~line 7864) |
| mesa | yes — princeBranchSnap(bearing) |
| flicker | exempt from signatureVoice; his whistle (whistlerWhistle) is his direct voice, fired at glimpse |

Correction to the brief's framing: of the 11 kinds, **2 (pillar, mesa) are already direct** and need guard pins only; **8 need new voices**; **1 (flicker) exempt**.

## Plan (row → kind → voice)
The EE 2635 re-score document is not in the repo or the ship worktrees; row numbers are mapped to kinds by the brief's own positional order (rows 16,20,25,34,36,38,39,40,41,42,48 ↔ bracehold, undercut, stratum, thicket, withe, bloom, pale, pillar, mesa, reach, flicker). That mapping is UNVERIFIED against the re-score.

| row | kind | plan | new function |
|---|---|---|---|
| 16 | bracehold | NEW — timber brace groaning under load: 82 Hz sawtooth strain + two lowpass-220 knocks | braceholdGroan |
| 20 | undercut | NEW — a scrape: 96 Hz sawtooth falling slide + bandpass-350 noise sweep | undercutScrape |
| 25 | stratum | NEW — stone layers grinding: stacked 104 Hz/156 Hz triangle + lowpass-380 noise | stratumGrind |
| 34 | thicket | NEW — rustle: three short bandpass-460 bursts over a 112 Hz triangle | thicketRustle |
| 36 | withe | NEW — whip-creak: quick 128 Hz sine rising slide + bandpass-520 noise | witheCreak |
| 38 | bloom | NEW — soft opening: 144 Hz + 216 Hz sines swelling (delayed second), faint bandpass-580 | bloomOpen |
| 39 | pale | NEW — hollow breath: slow 148 Hz sine + long bandpass-610 noise | paleBreath |
| 40 | pillar | ALREADY DIRECT — guard pin (routing + longearsTick exists) | — |
| 41 | mesa | ALREADY DIRECT — guard pin (routing + princeBranchSnap exists) | — |
| 42 | reach | NEW — rising reach: 152 Hz triangle rising slide + bandpass-640 | reachCall |
| 48 | flicker | EXEMPT from signatureVoice — audio leg direct through whistlerWhistle at glimpse (guard pin on that path and on the EE 2462 V5 exemption). Caveat stated plainly: his whistle is gated by the glimpse cycle, not by `voiceRevealed`; in the reveal block it is the same frame the kind is first seen. Not voiced a second time. |

Each new voice: own stats counter, `if (!this.ctx || this.muted) return;`, kit primitives only, no assets, no deps. Fixed recipe (no randomness) so repeated hearing teaches the kind. No panning (the kit's tone/noise have none; only the prince pans by his own method).
