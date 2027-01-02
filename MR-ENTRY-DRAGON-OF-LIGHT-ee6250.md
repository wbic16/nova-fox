# DRAGON-OF-LIGHT (EE 6250): the Dec 25 daily world boss

Base: exo @ 5535839765c06de2d8c0d3c8bc343a29775f2596, merged up to exo @ 6cea87ec0445e2274097f5a30995db1c59c5c5d9 (conflicts so far only in 1.3.48 of nova-fox.phext, both edits kept).
Source: Heart Quest design v10, section 5, "Harmony (the Christmas tier)": the daily phrase, the discord storms, the harmony bar, the solo echo voices.
Left out on purpose: roles, the prism feather, the day archive, and everything else in tier 1.

## What a player meets

- From 2026-12-25 (Chicago midnight) a dragon of light stands in Nova Prime, southwest of Arrival, over a ring of light. One line of text says so once the guide is done and nothing else is on screen, and again every ten minutes until the fox has been there that day.
- In the ring it sings the day's phrase: five or six notes over eight beats, one phrase a day, the same for everyone. The fox plays it back on the numbered instrument.
- Four voices make the chord. A lone fox's good passes stay as echoes and sing along, so five faultless passes win alone. Two foxes win in four, four foxes in three.
- Discord storms cross the ring in pairs of waves. Where the waves meet they cancel: that still light is safe. A wave costs two hearts and scatters the line being sung. Storms come only to a fox who has tried a line.
- When the bar fills, the dragon bows, hearts are restored, the day is recorded and `sub.dragonKilled` is set, which opens the gravity dial's full range as it already did.
- While a fox sings, nothing hunts it in the ring, its notes open no rift, and the realm's music steps back.

## Where it lives

New components in module 6.9 Bosses (zero-length source spans): 6.9.3 dragonSong (the pure rules), 6.9.4 dragonOfLight (the glue), 6.9.5 dragonView (the drawing), 6.9.6 dragonHandles (`NOVA_FOX3.dragonState()`, `dragonSummon(day)`).
Edited shipped scrolls: 3.10.11 (playNote asks the dragon first), 1.3.48 (the frame step), 5.8.25 (music duck), 6.1.7 (new game clears the days), 10.6.12 and 10.8.7 (the days ride in a saved copy).
A summoned dragon is a rehearsal for before Dec 25: `NOVA_FOX3.dragonSummon(33)`. It writes no record and no flag.

## Numbers ledger (all DERIVED, none is a ruling)

| what | value |
|---|---|
| phrase / answer / breath | 8 / 8 / 4 beats at 72, 76, 80 or 84 to the minute |
| a note lands | from 170 ms before its beat to 350 ms after |
| harmony for 1, 2, 3, 4 voices on a beat | 1, 3, 6, 10 |
| the bar | 30 x the phrase's notes (five faultless solo passes) |
| wrong note / unanswered phrase | -2 / the bar fades by a tenth |
| storm speed, width by thirds | 4.5, 2.4 / 6, 2.2 / 6, 2.4 and two axes |
| a wave hurts | discord above 0.6, for 4 hp |
| ring / dragon | (-40, 47) radius 14 / (-40, 29) |
| away before the song restarts / rest after a win | 30 s / 30 s |

## Evidence

- `node redesign/dragon-pins.mjs --mutants`: 30 pins pass, 58 mutants killed, 0 lived. The same pins on the base build: 0 pass, 30 fail.
- The whole assembled game, booted in Node with a stub renderer and played by a key-pressing bot: solo wins in five passes on four different days, in both key schemes and in the phone layout, with notes up to 0.24 s late, 0 exceptions. A bot that never moves is struck each phrase and does not win.
- Two whole games on the real clock, joined through `design/mp1-gateway/mp_relay.py`: each took its own voice, heard the other, and both won on the same pass: the fourth when joined from the start, the fifth when joined a phrase late.

## Named open

- MEDIUM CHECK OWED: nobody has seen or heard this in a browser. The look was judged from a software render only, and the sound not at all.
- E2E is Jenkins's and has not run.
- `mp_relay.py` in this repository passes the action tag through unchanged. Whether the live gateway runs that same file is not checked.
- PLAN.md section 2.8 holds Will's Nov 24 rulings for a different dragon (40 foxes, a two-minute clock, gear lost to a hoard). This one follows the newer harmony design. Which stands is Will's to rule.
- The name stays `dragonKilled`, and its log line and the dial's text still speak of killing. Renaming is Will's ruling.
- A peer's frames are trusted, as every MP-1 frame is. A forged frame can fill the bar; the day is recorded only for a fox that landed notes of its own.
- AGENTS.md puts rendering and timing in Rust/WASM and cross-module traffic on Kernel 1.8 lanes. The assembled game carries neither yet, so this is JS that calls directly, like the scrolls around it. The rules half takes its clock and record as arguments so it can move.
- AGENTS.md asks 10 to 20 KB per module stage; these four components are about 40 KB together.
- On exo `b923f0a` and `6cea87e` the unit gate fails two legs without this change: F9 (board name escaping, since PR #179) and F10 (residue, since PR #112). This change neither causes nor repairs them.
