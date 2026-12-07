# DESIGN-GUARDIAN-DORMANCY-ee3049 — the Hall Guardian acts before the fox comes

**Item:** GUARDIAN-DORMANCY (Wave 3, EE 3049). Producer: claude-logos-prime (console reported Sonnet 5.5, not Opus — noted per the brief). Tree `builds/demo330` (copy of demo324). Branch `ee3049-guardian-dormancy`.
**Ruling carried (Will, 2026-12-06, verbatim):** "don't substitute inaction for action - 'stillness' isn't something to aspire to - strike it from anything we do - it is NOT singular".
**Rule 15:** `STILLNESS-SWEEP.md` is not on exo (`enhancement-pass-ee3044/` did not exist at `f32b318`); the sweep's facts quoted in the brief (world.js "guard — it keeps its post by the stone, asleep to the fox"; the wheel "sleeps back to guard"; Harvest 2 CAND-FH2-7) were re-verified in the shipped tree and are all this design needs. Nothing was invented from the sweep. (This directory is created by this branch.)

## 0. Verified scope — which entity the dormancy drives
The dormancy is `Subspace._guardianTick`'s `guard` state (world.js, formerly ~4830): `if (b.state === "guard") { wake at distC<=6 … else drift back to hx,hy }`. It drives **exactly one entity: the Hall Guardian** (`kind === "guardian"`, spawned once at `DUNGEON.guardianCell` (27,19) of Nova Prime scroll (0,0)) — the tick routes only `m.kind === "guardian"` to `_guardianTick`. Not the Whistler, not the wisp (its "waits where it was set" is separate and out of scope), not the generic hunters' `guard` *action* (a fight verb, unrelated). The guardian is not in `NOCTURNAL_KINDS`, so no second (day-sleep) dormancy applies to him. **This item changes his pre-engagement behaviour and nothing else's** (pinned by a line-exact world.js diff and by identical tracks for a husk, a surface thing and a bouncer on baseline vs this tree).

## 1. The behaviour: his rounds (all DERIVED)
In the world's terms: the Shadow keeps the Hall — and a keeper tends his hall. Before the fox comes he walks one loop of the Hall's open aisles, in this order, on this ground (offsets in Life cells from his post (27,19); the Hall interior is cells x 21..30, y 14..21, with pillar cells at (22,15), (26,15), (22,20), (26,20) and the Deep Stone's pedestal on the east wall at (30,16..18) — mapped from the shipped `_guardianBodyClearAt`):
1. **The Stone's approach** (29,17): he walks up to the Deep Stone and *tends it* — faces the pedestal, pause 4 ticks.
2. **North-east corner** (29,14): pause 2.
3. **Along the north aisle to its west end by the shaft** (21,14): pause 2 (a sweep of the head).
4. **Down the west wall to the south-west corner** (21,21): pause 2.
5. **Along the south aisle to its east end** (29,21): pause 2.
6. **Home to the post** (27,19): pause 2 — then the loop repeats.
A full loop is ~58 ticks (~38 s at the shipped 650 ms tick); every leg runs on aisles clear of the pillars. What a new player sees from the shaft, the aisle, or the surface-facing view: a heavy limping keeper (the shipped Captain stride rides `_monsterMove`) walking his hall, stopping to look at the Stone, working his way round — a living guard at his work, never a statue waiting for a switch. Waypoints are offsets from his post, so the rounds follow him wherever the subspace seated him.
**The pause bound (named):** `GUARDIAN_PATROL_PAUSE_MAX_TICKS = 4` (~2.6 s). No waypoint's dwell exceeds it (the Stone's is the 4; the rest are 2); a pause is never inaction — the body settles but his head works (faces the Stone / sweeps ±0.4 rad per tick, under the 25° turn cap). A leg the ground refuses is abandoned after `GUARDIAN_PATROL_LEG_MAX_TICKS = 24` so no push against geometry becomes a stand. Other DERIVED parameters: `GUARDIAN_PATROL_PACE = 0.8` cells/tick (heavy and deliberate; the stalk is 1–2), `GUARDIAN_PATROL_ARRIVE_CELLS = 0.8`.

## 2. State wheel
`guard` (the dormant state) is **renamed `patrol`** and now carries `{ wp, dwell, leg }`. The wheel is `patrol → stalk → telegraph → slam → exposed` (+ `wind`/`rush` in phase 2+) and back to `patrol` when the fox leaves the Hall's reach (`distC > 8` in stalk) — it no longer "sleeps back". No state of the pre-engagement wheel is a sleep/dormant state. Hand-staged records lacking the new fields are tolerated (fields default).

## 3. What survives, exactly
- **Engagement and the fight as shipped.** The wake condition is the shipped expression, byte-for-byte: `distC <= 6` (Chebyshev, Life cells) measured from his **current** cell — which is the post when he is at the post, as shipped, and the patrol cell otherwise; the wake body (`stalk`, `engaged = true`, heading born facing the fox, the log line) is unchanged, as are `_fightTick`, the slam/telegraph/exposed machinery, phases, the shuttered Heart and the disengage at `distC > 8`. Fight clocks (`fightTicks`) run only while `engaged || aggro`, exactly as shipped.
- **Proximity auto-attack (shipped default ON).** game3.js is unchanged except one line (the Heart-glow default state name `"guard"` → `"patrol"`); `proximityTarget`, `stepProximityAuto`, `strikeTarget`, `tryStrike` are byte-identical (pinned). Weapon reach (4.4 blocks = 2.2 cells) is always inside the attach radius (6 cells), so attach precedes reach wherever his rounds have taken him — the auto-attack fires on attach as on baseline.
- **The Deep Stone stays proximity-only.** `checkQuest` is byte-identical and never names the guardian; the guardian's death does not gate it and this item invents no gate. D-SLIDE-2 remains open and untouched.
- **His presence legs:** S-METAL scent (#d07000 — `SCENT_COLORS.guardian`), the M6 silhouette key, the signature voice: no line touched (PIN-GUARDIAN-9 + the one-line game3.js diff). His row stays FULLY PRESENT.

## 4. Honest consequences and limits (to read before merging)
- **The patrol only runs while the fox is in Nova Prime** (every monster ticks only with the player in its realm — shipped). A fox elsewhere sees a frozen Hall; this is not new.
- **Trigger geometry now travels with him.** Because the wake distance is measured from where he *is*, a fox who drops down the shaft (cell (22,15), 5 cells from the post) can find him already awake, as before, or meet him mid-round — the effective trigger zone is the union of his rounds. The shipped condition is unchanged; the ground it covers is not.
- Not played: the sounds/feel of the walk; the played pin (below) saw him move but not the hall's own lighting/limp up close.

## 5. Hot files
`builds/demo330/world.js` (guardian rounds: constants after `DUNGEON`, `_guardianPatrol`, the `patrol` branch of `_guardianTick`, the wheel comments), `game3.js` (one line), `test3.mjs`, `grain-pins.mjs`, `ba3-pins.mjs` (named re-pins of the world.js byte-identity pins), regenerated `index.html`/`lite.html`. Not touched: build3.py, music.js, producers, the Whistler, `checkQuest`.

## 6. Pins (pre-registered; as built)
- **PIN-GUARDIAN-1 (played-path):** run on the played path through the nova-fox-mcp tools only (see the MR for the rows): on the real demo330 build he is observed in motion across sampled ticks with the fox standing at the arrival, never engaged, fight clocks 0. A unit proxy, PIN-GUARDIAN-1u, rides in-suite.
- **PIN-GUARDIAN-2:** engagement on the shipped conditions (wakes at 6 not 7, born facing the fox; stalk→telegraph→slam→exposed; fight clocks from engagement).
- **PIN-GUARDIAN-3:** proximity auto-attack interplay unchanged (game3.js one-line diff; the four function bodies byte-identical; attach precedes reach on a scripted run).
- **PIN-GUARDIAN-4:** the Deep Stone collects by proximity with him alive and unengaged.
- **PIN-GUARDIAN-5:** no sleep/dormant state in his pre-engagement wheel (every state ever written is in the allowed set; none is `guard`; no "asleep/dormant" wording survives in the wheel's comments).
- **PIN-GUARDIAN-6:** this whole section runs in-suite and is green before merge-ready. Additional pins: -7 (the named pause bound and the never-still run), -8/-8b (scope: line-exact world.js diff, other kinds' tracks identical, rounds inside the Hall on body-clear ground), -9 (presence legs untouched).
