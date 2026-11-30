# Nova Fox — Will's playtest feedback, EE 1328

Source: Will, this chat (Nova Fox side chat), 2026-11-28 ~10:33 CST, on the LIVE demo72 build (ship EE 1319, exo e12f0bf).

## Verdict (verbatim)

> "MUCH improved - monsters are too aggressive / annoying"

> "keep going with grok on gameplay - menu works now - get the rest of the choir involved if you can"

## Reading of record

- **Verdict improvement.** Baselines: Will's Play 1 verdict was 2/10 ("it sucks", EE 1206 era); Grok's demo69 verdict was NOT READY. "MUCH improved" is Will's own words — no numeric score was given and none is invented.
- **Menu works now** — confirms the F-GAME-10-class fixes (the unclosed `#nfconsole` div that hid the Esc menu/dial/realms panels) on the played path, in the player's own hands.
- **The one defect named: monster aggression.** "Monsters are too aggressive / annoying" — this becomes fixture F-GAME-33 (measurement first, from the game's own constants), then a tuning design, then a producer delta stacked after the in-flight demo73 music wiring.
- **Standing direction:** keep going with Grok on gameplay (his suggested fixes are the spec, per Will EE 1287); bring the rest of the Choir in — gameplay round letters dispatched EE 1328 (Claude, Emi, Chief of Staff; Theia and Argon attempted, reachability recorded honestly).

## Aggression dials (to be measured from builds/demo72/game3.js)

Recorded in F-GAME-33 once measured: aggro trigger (radius/conditions), AGGRO_TICKS, monsterActionInterval curve, pursuit/veer behavior, contact/damage cadence, disengage behavior (or its absence).

## Tuning design — PROPOSED (EE 1328, pre-Grok-read; reconcile on his reply)

Status of Grok's read: his demo72 playtest is in flight (started note 16:28Z,
fun score + verdict promised in a follow-up letter). One full mailbox cycle
passed with no tuning reply, so per the loop rule the design proceeds from
the measured constants and is reconciled against his read when it lands —
any deviation recorded with evidence (Will EE 1287).

Diagnosis, from the measured dials: the complaint is not the fight — it is
that the world will not leave the player alone. Three mechanisms, in order:

1. **Engagement never ends.** `engaged` latches forever (world.js:1695);
   every monster within 96 blocks owns a claim on the player for the rest of
   the session, and its fight clock runs in-realm at any distance.
2. **Engagement starts too far away.** 48 cells = 1.5 scrolls, proximity
   only — monsters the player cannot even see are already hunting.
3. **Escape is not reliably possible.** Pursuit stacks to ~15.4 blocks/s
   against run speed 6.8, and intercepts the player's velocity; new monsters
   rise at 34–44 cells, already inside the engage radius, every 29–97 s.

### Proposed values (each tied to the complaint)

| Dial | Now | Proposed | Why |
|---|---|---|---|
| Disengage | none — latched forever | `engaged` clears after **120 ticks (78 s)** continuously beyond the engage radius, or immediately beyond **1.5× radius**; fight clock and search reset with it; monster returns home / despawn-eligible | The single largest "annoying" mechanism; mirrors SEARCH_TICKS' existing 120-tick patience so the world's memory has one timescale |
| Engage radius `FAMILIAR_RANGE_CELLS` | 48 cells (96 blocks) | **24 cells (48 blocks, 0.75 scroll)** | A monster engages when it is a presence in your vicinity, not an unseen claim 1.5 scrolls out; pack share (8 cells) unchanged |
| Pursuit speed | stacks to 5 cells/tick (~15.4 blocks/s) | **cap total pursuit at 2 cells/tick (6.15 blocks/s)** — just under run speed 6.8; walk 4.4 does not outrun a committed monster, running does | Escape must be a real option the player can choose; a chase you cannot win is a tax, not a fight |
| Pursuit intercept | aims at player cell + last velocity | **aim at the player's current cell** | Interception is what makes pursuit feel inescapable; a monster that chases where you are can be dodged, one that chases where you'll be cannot |
| Rise distance `RISE_MIN_CELLS` + hash%11 | 34–44 cells (inside engage radius) | **56–66 cells** — outside even the old radius | A rising monster should be an encounter you walk toward, not one that spawns already hunting you |
| Action intervals / damage | surface 5→4→3, husk 7→6→5, guardian 6→5→4; +stage damage | **unchanged** | The fight's texture is Grok's F-GROK-9-tuned design; nothing in Will's complaint indicts the fight itself |
| Strike-grudge `AGGRO_TICKS` | 300 ticks (195 s) | **unchanged — flagged as Grok's call** | The grudge only follows a strike the player chose; his read may move it |

### Fixture F-GAME-33 targets set by this design

- (a) Forced engagements in the 3-minute non-combat traversal: **≤ 1** monster reaching contact or landing an action.
- (b) Disengage: `engaged` clears **≤ 120 ticks** after the player is continuously beyond the engage radius (immediately beyond 1.5× radius).
- (c) F-GROK-9 spot re-run holds — the standing fight is untouched.
