# DESIGN — BOSS-IMMUNITY (EE 3051) — claude-rock-mountain

Branch `ee3051-boss-immunity` · tree `builds/demo335` (copy of `builds/demo326`, exo `7450f5c`).
Feedback (Will, played EE 3046, verbatim): "first boss was annoying, not difficult - don't make him immune for long periods of time".
Rule 12: the feedback is the authorization. The defect is **waiting**, not difficulty. The guardian's hp (30), his
attacks (slam, shadow-spit, rush, roar), their damage, his pace and every tick count of his wheel are unchanged.

## 1. What "immune" means in this code (measured, demo326)

There is exactly one immunity mechanism: the Heart gate `guardianStrikeDamage` (world.js). In every boss state
except `exposed` the Heart is **shuttered**: an uncharged blow deals **0** ("its heart is shuttered", a grey word
and a clang), and a charged blow cracks it for **1**. In `exposed`, a blow deals the weapon's damage (+1 charged).
The guardian has no `guard`/`brace` action (his repertoire is `shadow-spit`, `roar`), so `guardTicks` never
shields him; the player's own invulnerability (`state.invulnUntil`) is the fox's, not his.

The wheel (`_guardianTick`, one step per `MONSTER_TICK_MS` = 650 ms):

| state | trigger | duration | Heart before |
|---|---|---|---|
| guard | asleep at his post; the fox > 8 cells away resets him here | until the fox is within 6 | shuttered (pre-engagement — GUARDIAN-DORMANCY's, not this item's) |
| stalk | wakes (fox ≤ 6) / after a rush's exposure / after a slam's exposure in phase 1 | **unbounded** — until the fox stands within 1 cell | shuttered |
| telegraph | stalk reaches the fox | 2 ticks (1 in phase 3) | shuttered |
| slam | telegraph ends | 1 tick | shuttered |
| exposed | after a slam / after a rush | 3 ticks (2 in phase 3) | **open** |
| wind | after a slam's exposure, phase 2+ | 1 tick | shuttered |
| rush | wind ends | until 4 cells travelled or blocked (≈ 1–3 ticks) | shuttered |

## 2. Before-numbers (instrumented fights, scratch harness on the real `Subspace.tick` / `guardianStrikeDamage` / `strikeMonster` paths)

Immune tick = a tick (sampled after `tick()`, wake → kill) on which an uncharged blow deals 0.

- **Reference fight A** — the shipped F-GAME-61 reference pattern (test3.mjs): Star Lance, the fox holds the adjacent cell
  all fight, one charged strike per open window. TTK **65 ticks** (42.3 s), 10 strikes.
  **10 immune windows, lengths 4,4,4,4,4,5,4,4,4,4 ticks; longest 5 ticks = 3250 ms; total immune 41 / 66 ticks = 62 %.**
  State ticks: stalk 10, telegraph 12, slam 7, exposed 25, wind 3, rush 9.
- **Fight B** — the taught dodge (the fox steps 2 cells back in the telegraph, back to adjacent for the exposure):
  TTK 59; immune windows 4,4,4,4,4,4,3,3,2,3; longest 4 ticks = 2600 ms; **immune 35 / 60 = 58 %**.
- **Fight C** — a fox that keeps 3 cells off (inside the leash, outside slam reach): **the stalk never ends — 60 / 60
  ticks shuttered (39 s) and still counting**. This is the "immune for long periods": the stalk is the only
  unbounded window, and in played fights (the fox moving, re-closing, backing off) it is where the waiting lives.

Recurrence: in A every one of the 10 between-exposure gaps is fully shuttered; the fox may land a true blow on
only 25 of 66 fight ticks.

## 3. The new bounds (DERIVED)

- **GUARDIAN_IMMUNE_MAX_TICKS = 3** — no single immune interval exceeds **3 ticks = 1950 ms** (the length of one exposure;
  never longer than the fox's own opening).
- **GUARDIAN_IMMUNE_SHARE_MAX = 0.40** — total immune time ≤ **40 %** of the reference fight (wake → kill).

## 4. Mechanism

The gate changes; the wheel does not. `guardianShuttered(m)` (new, pure, world.js) names the armoured beats:

- **slam** (1 tick) — shuttered. He is falling; the blow cannot find the Heart.
- **wind + the first `GUARDIAN_RUSH_SHUTTER_TICKS` = 2 rush ticks** — shuttered (1 + 2 = 3 ticks max). A rush that
  runs longer opens on its third tick: the armour is the charge's launch, not the whole charge.
- **guard** — shuttered as shipped (asleep at his post; pre-engagement belongs to GUARDIAN-DORMANCY).
- **stalk, telegraph** — **open, guarded**: a blow deals the weapon's damage; the charged +1 stays the exposure's prize.
- **exposed** — unchanged: the weapon's damage, +1 charged.

`guardianStrikeDamage`: exposed → base (+1 charged); shuttered → charged 1, else 0 (unchanged); otherwise → base.

## 5. What each surviving window is FOR (the rhythm), and its tell (PIN-BOSS-3)

| window | for | tell (before or at window start) |
|---|---|---|
| slam (1 tick) | the punish beat: a fox who stayed to trade through the rear takes the slam; the Heart is behind his fall | the **rear** (shipped): body lifts 0.22 and swells ×1.07, eyes flare ×2.2, the Heart gathers, log "the Shadow rears"; at the slam the gold ring + `sfx.slam()` |
| wind + rush (≤ 3 ticks) | the dodge-the-line beat: he locks a line and charges; get off it, then strike his spent exposure | the **crouch** (new, view-only): on `wind` the body drops 0.18 and stretches long, eyes flare ×1.8, and the Heart goes **dark** (shutter closed, 0.16) through the shuttered rush ticks |

The Heart's glow now reads the gate truthfully: open beats (stalk, telegraph, exposed) show it lit (stalk 0.5,
telegraph 0.9 as shipped, exposed full and breathing); shuttered beats show it dark. Shipped wind 0.7 / rush 0.85
— a lit Heart on a shuttered state — is the misread this item removes.

Difficulty stays in the fight: the telegraph is now a risk/reward choice (strike the rearing Heart, then you
must still get out of the slam), the rush still has to be dodged, the spits and slam still hurt exactly as much.

## 6. After-numbers (target, verified in the build by the pins)

Measured on demo335 by the in-suite instrumented fights (`boss-immunity-pins.mjs`):

| fight | immune windows (ticks) | longest | immune share | TTK |
|---|---|---|---|---|
| A before → after | 4,4,4,4,4,5,4,4,4,4 → 1,1,1,3,1,3,1,3,1,3,1 | 5 (3250 ms) → **3 (1950 ms)** | 41/66 = 62 % → **19/72 = 26 %** | 65 → 71 ticks (10 → 12 strikes) |
| B before → after | 4,4,4,4,4,4,3,3,2,3 → 1,1,1,3,1,3,1,2,1,2 | 4 → **3** | 58 % → **27 %** | 59 → 58 |
| C before → after | 60 (unbounded) → none | 60+ → **0** | 100 % → **0 %** | — (never strikes) |

TTK under reference A does not fall: the charged +1 is now kept for the exposure, so open-but-guarded blows land
for the weapon's damage alone. He is not weaker. The fox simply stops waiting.

## 7. Pins (pre-registered, restated)

- **PIN-BOSS-1:** in the instrumented reference fights (A, B, C), no single immune interval exceeds
  `GUARDIAN_IMMUNE_MAX_TICKS` = 3 ticks. (Fails on demo326: A 5, B 4, C 60.)
- **PIN-BOSS-2:** total immune ticks ≤ `GUARDIAN_IMMUNE_SHARE_MAX` (0.40) × reference fight A's wake→kill duration.
  (Fails on demo326: 0.62.)
- **PIN-BOSS-3:** every shuttered beat is telegraphed: `slam` only ever follows `telegraph` (the rear: view source
  carries the lift/swell/eye flare), and a shuttered `rush` only ever follows `wind`, whose view carries the
  crouch tell (body drop + eye flare) and a dark Heart. Fails on demo326 (no crouch tell; wind/rush Heart lit).
- **PIN-BOSS-4:** the fight completes end to end on the real tick: the guardian wakes (engageable), dies under
  reference A (killable, hp 30 unchanged), and `checkQuest` at the Deep Stone then returns true (Heart piece reachable).
- **PIN-BOSS-5:** this item's unit section (`== EE 3051 BOSS-IMMUNITY ==`) is green in-suite before merge-ready.

## 8. Interplay

- GUARDIAN-DORMANCY (ee3049, claude-logos-prime) owns pre-engagement (`guard`, the wake). This item does not touch
  `_guardianTick` at all — only the pure gate `guardianStrikeDamage` (+ the new `guardianShuttered` beside it) and
  the view `syncGuardianHeart`. The `guard` state stays shuttered exactly as shipped. Any line overlap is named in the MR.
- Nothing here depends on a death-triggered slide (SLIDE-ON-PICKUP).
