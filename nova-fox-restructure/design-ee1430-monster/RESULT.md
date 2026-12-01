# DESIGN recon EE 1430 — new monster grounding in demo82 (read-only)

Evidence class: read-back, hub-side only. Hub: aletheia-core (100.88.154.1, wbic16) via
`~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash -s < script`
(same pattern as close-ee1429 / harvest-ee1430). Scripts + verbatim output in this dir:
`hub-recon.sh`→`recon.out` (2080 lines), `hub-recon2.sh`→`recon2.out` (1109), `hub-recon3.sh`→`recon3.out`.
Nothing edited, built, tested, staged or pushed hub-side. Snapshot: Sat 2026-11-28 22:44 CST, EE 1430
(hub and local agree: EE = floor((unix−1795327200)/420)+1).
Files: builds/demo82/world.js 4439 lines, game3.js 12719, test3.mjs 8588, build3.py 559.

## 1. Hub state — matches expectation exactly

- HEAD == origin/exo == ls-remote exo == `d115c749dc85e56f16daef5686350e7c5c9846c1`
  ("demo82: stamp NF_SHIP_EE:1427"), branch `exo`. Log-3: d115c74 / 2089be0 (cadence EE 1420) /
  c8e7068 (demo82 crossHome). Log also shows a8e152a "demo81: THE BRACEHOLD — new monster kind" —
  **the bracehold is already shipped in this lineage** (see §2).
- Tracked dirty: **0**. Untracked (known): builds/demo28/, demo74/, demo75/, demo76/, hub-verify-ee1080-readonly.sh.
- Highest tree in ~/nf-repo/builds/: **demo82** (demo67 absent). (Fleet-wide demo83/demo84 exist in
  chat-line worktrees per harvest-ee1430; next free = demo85 — unchanged.)
- REBASE-NEEDED in top-level *.md: **0 total** (BUILD-QUEUE 0, JOY-BANTER-DRAFT-EMISE 0, JOY-BANTER 0,
  MR-ENTRY 0, README 0).

## 2. Existing cast (demo82, world.js unless noted)

Fight-clock tables at world.js L439–463 (verbatim in recon.out):

```
FIGHT_STAGE_TICKS  surface [4,14]  husk [12,28]  flicker [5,15]  bracehold [8,20]  guardian [10,24]  wisp []
FIGHT_STAGE_NAMES  surface [Glimpse-true,Kindled,Unbound]  husk [Banked,Cracked,Molten]
                   flicker [Still,Stirred,Alight]  bracehold [Settled,Rooted,Entrenched]
                   guardian [Keeper,Woken,Heart-Bared]  wisp [Pale]
MONSTER_ACTIONS    surface [lunge,spit,guard]  husk [spit,lunge,brace]  flicker [lunge,spit,guard]
                   bracehold [brace,spit,lunge]  guardian [shadow-spit,roar]  wisp []
FIGHT_ACTION_BASE_TICKS  surface 5, husk 7, flicker 5, bracehold 6, guardian 6, wisp 0
```

| kind | name (game3 MONSTER_INTROS L4651) | native realm(s) | hp (spawnMonster L2074) | spawn rule | role | actions / base | traits |
|---|---|---|---|---|---|---|---|
| surface | THE GLIMMER | every realm (generic scroll spawn + local hunt rise L1784) | 3 | default rise kind on scroll open | hunter, or **stalker 1-in-3** (`hash(role|seq)%3==0`, L2079) | [lunge,spit,guard] / 5 | pack: `_noteSeen` pack memory + strike share (PACK_SHARE_CELLS 8, only surface+flicker share, L2171ff); visible only phase 0; snare-able; carriable |
| flicker | THE FLICKER | Nova Prime only | 2 | `flickerRises`: `hash(seed\|flicker\|sx,sy)%5==0` (1-in-5, L3082) in _createScroll L1203 | hunter only | [lunge,spit,guard] / 5 | burst 3 ticks / stop 6 (snared stop 10), double pace in burst transit only, no burst within strike reach (Chebyshev ≤2); visibility inverted while bursting (phase 2 only); pack shares like surface; snare lengthens stop; carriable |
| husk | THE CINDER HUSK | Ashfall only | 4 | `huskRises`: `%4==0` (1-in-4, L3068), _createScroll L1201 | hunter only | [spit,lunge,brace] / 7; spit range 9 (others 11) | **solitary** — no pack share either way, no _noteSeen; **deaf to snare** (`kind!=="husk"` L1568-ish); half-step pace via own `huskSteps` accumulator; visible phase≠2; carriable |
| bracehold | THE BRACEHOLD | **Ni-Knight + Logos Prime** (both terrace) | 4 | `braceholdRises`: `%4==0` (1-in-4, L3100), _createScroll L1205 | hunter only | [brace,spit,lunge] / 6 | slowest hunter: half-step via own `braceholdSteps` (`_braceAcc`), snare splits again (it hears the flute); brace glance is **frontal-only** — rear-arc strike lands true and does not spend guardTicks (strikeMonster L2146); de-facto solitary (not in pack-share or _noteSeen lists); visible phase≠2; carriable |
| guardian | THE KEEPER OF THE DEEP ROOM (the Shadow) | Dungeon / Unexpected Hall, Nova — fixed cell (27,19), spawned once at scroll creation L1210 | 6 true strikes | set-piece, not a rise hash | boss state machine: guard→stalk→telegraph→slam→exposed→(wind→rush phase≥2) (_guardianTick L2300) | [shadow-spit,roar] / 6; shadow-spit base dmg 2, range 12 | Heart gate (`guardianStrikeDamage` L492): shuttered+uncharged = 0 dmg, shuttered+charged = 1, exposed = weapon dmg (+1 charged); slam is own-cell 3×3 AoE, exempt from arc gate; NOT carriable, NOT in surface cap |
| wisp | THE TRAINING WISP | Nova set-piece, game3.js L173: `spawnMonster("nova",9,6,"wisp")` | 2 | set once by the view | none — never moves/hunts, skipped in monster tick | [] / 0 — no actions, no morph | always visible; exempt from aggro/fight clock; NOT carriable |

All fighting kinds count toward the cap except guardian/wisp: `_realmSurfaceCount` (L1928) counts
surface+husk+flicker+bracehold.

## 3. REALMS (world.js REALMS L86–110; REALM_GEN L759–775)

12 records, all `open:true`: nova, ashfall, ni-knight, logos, elven, orchid, halycon, delta, willow,
plain, trust, workshop (Workshop: 168-portal realm, flat `roll` amp 0, NOT in game3 PORTAL_ORDER).

| realm | REALM_GEN mode / notes | native monster kind |
|---|---|---|
| nova (Nova Prime) | roll, meadow | flicker (+ wisp & guardian set-pieces) |
| ashfall (Ashfall Haven) | ridge, strata period 11 | husk |
| ni-knight | **terrace**, step 3, flags/pillar | bracehold |
| logos (Logos Prime) | **terrace**, step 2, sand | bracehold |
| elven (Elven Path) | roll, meadow, **density 0.02 (densest)**, lushT 0.45 | — generic glimmer only |
| orchid (Orchid Flow) | roll, meadow, amp 3 (gentle), lushT 0.75 | — generic only |
| halycon (Halycon Vector) | roll, pale mix, density 0, amp 2 (flattest lived realm) | — generic only |
| delta (Delta Wood) | **channel — the only channel realm**: `deltaRiver` (L830) carves −3 mid-stream (vnoise band 0.60–0.68) in heightAt/baseBlockAt | — generic only |
| willow (Best Willow) | roll, meadow, willow canopy | — generic only |
| plain (Plain View) | roll, meadow, amp 1.2 (near-flat) | — generic only |
| trust (Trust Fall) | ridge, strata period 9, amp 17 (most rugged) | — generic only |
| workshop (The Workshop) | roll, flat (amp 0), density 0, gen guards keep features out | — none; set-piece realm, not a hunting ground |

**Realms with no native kind: elven, orchid, halycon, delta, willow, plain, trust, workshop.**
Distinct unused terrain: delta's channel/river carve is the only gen mode with no native kind;
trust's ridge/strata is the other unused mode (ashfall shares ridge but trust has its own period-9 bands).
Note: gummy bears (not monsters — no hp/fight) already have GUMMY_REALMS = nova, elven, orchid, delta,
willow, plain (L614); that is a separate creature system and does not fill the monster gap.

## 4. Fight-clock mechanics (as in code)

- Interval: `monsterActionInterval(kind,stage) = max(3, base − stage)` (L476). Damage:
  `monsterActionDamage(m,base) = base + stage` (L471). Stages from FIGHT_STAGE_TICKS thresholds;
  stage ≥2 also adds +1 pursuit step (composing under the cap).
- Actions fire on a deterministic cycle `rep[actionSeq % rep.length]` in `_fightTick` (L2213ff),
  only while engaged/aggro, after movement. RECOIL_TICKS 2 on a landed strike.
- guard/brace: sets `guardTicks = 3`; one landed strike glances off (0 dmg, no recoil) and spends it —
  except the bracehold, whose glance is frontal-only (rear-arc exception, §2).
- Tracked strikes (lunge/spit/shadow-spit) gated by ±60° heading arc: `MONSTER_STRIKE_ARC_RAD = π/3`
  (L369); lunge range Chebyshev ≤2, spit range 11 (husk 9, guardian shadow-spit 12). Roar: no damage.
  Guardian slam exempt (own-cell AoE in the view).
- Heading: born facing the fox on engage; turn cap `MONSTER_TURN_RAD_PER_TICK = 25°/tick` (L368;
  code comment: fox orbit at sword range sweeps 48.7°/tick, so a circling fox out-turns every monster).
- Cap: `REALM_SURFACE_CAP = 32` per realm (L372); local hunt rise capped at 5 nearby (L1773ff);
  PURSUIT_CAP_CELLS 2 steps/tick total; haunt/engage radius FAMILIAR_RANGE_CELLS 24.
- Disengage/re-engage: DISENGAGE_TICKS 10 consecutive in-realm ticks beyond radius (or instantly beyond
  1.5× radius, DISENGAGE_HARD_MULT) → `_disengage` clears latch + fight clock + pack memory, sets
  REENGAGE_TICKS 30 hysteresis (cleared early if fox closes inside REENGAGE_CLOSE_CELLS 18).
  Applies to surface/husk/bracehold (flicker/guardian follow their own paths in code).
  AGGRO_TICKS 300. Rested-unwatched monsters sink back (v5 despawn); dead records reaped ~1 min after
  diedAt; neither near the player.
- Snare (flute): SNARE_TICKS 6, SNARE_FACTOR 0.5 via step-split accumulator; husk explicitly deaf;
  flicker snare lengthens its stop instead of splitting transit.
- **Drops: there is NO drop system.** Death in strikeMonster leaves exactly one thing: a BLOCK.SCAR
  override at the monster's cell + a "scar" log line (husk/flicker/bracehold carried scars name the
  native realm). No loot, no items from any kind.

## 5. Implemented verbs & reusable mechanics — no-new-verbs check CONFIRMED

Complete monster action repertoire in code: **lunge, spit, guard, brace** (generic kinds),
**shadow-spit, roar** (guardian only), plus the guardian's boss-only slam/rush/telegraph (state machine,
not repertoire verbs) and **morph** (stage event, all kinds). No other action verb exists in `_fightTick`.
A new kind using only [lunge/spit/guard/brace] in any order needs zero new verbs — the
flicker/bracehold precedent ("no new verbs" is stated in their table comments).

Reusable mechanics a new kind can take WITHOUT new physics/verbs (all kind-keyed branches that
already exist as patterns):
- Rise-hash spawn idiom: `hash(seed|kind|sx,sy) % N == 0` in _createScroll (husk %4, flicker %5, bracehold %4).
- Role: hunter-only, or surface's stalker 1-in-3 (role ternary in spawnMonster; stalker = +1 step beyond 6 cells).
- Pack behaviour: in the surface/flicker lists (strike share within 8 cells + `_noteSeen` pack memory/search)
  or out of them (husk/bracehold solitary-by-omission).
- Pace: normal, half-step own-accumulator (huskSteps/braceholdSteps pattern), or flicker burst/stop cycle
  (kind-specific clock — reusing it for a second kind is new kind-branch code, not a new verb/physics).
- Snare: normal split, deaf (husk), or stop-lengthening (flicker).
- Visibility: phase 0 only (surface), phase≠2 (husk/bracehold), flicker inverted-while-bursting, always (wisp).
- Spit range 9/11, base ticks 5/6/7, hp 2/3/4, stages — all table values.
- Terrain that already moves monster ground via heightAt: terrace steps, delta channel carve (−3),
  ridge/strata — monsters step in subspace cell space on heightAt ground.
- Portals/carry: every non-wisp/guardian kind is carriable through rifts with nativeRealmId preserved.

NOT available (rejected for cause, grounded):
- **Gravity-bound monster**: gravity is real (`gravityOf`/`flipGravity`, per-realm realmGravity) but acts
  on the fox/blocks/scrolls; monsters never integrate it — they step on heightAt ground. Coupling a
  monster to it is new physics. (Same rejection as EE 1409.)
- **Fleeing monster**: no flee verb/behaviour exists; hunt modes are hunt / search (last-known) /
  drift-home only. A flee mode is new behaviour code and fights the targetability constraint.
- **Water/river-swimming monster**: there is no water — grep for WATER/water in world.js+game3.js is
  empty; delta's "river" is a terrain carve (height −3, sandstone bed dress), not a medium. A delta
  kind may *live on* the carved channel ground, but may not swim.
- **Workshop native**: flat set-piece realm, gen guards keep features out, not in PORTAL_ORDER — a
  hunting kind there contradicts the realm's recorded nature.

## 6. Hot files for adding a kind (demo82 line refs)

- **world.js**: REALMS L86; REALM_GEN L759; _createScroll rise-kind selection L1200–1207;
  fight-clock tables L439–463; spawnMonster hp+role ternaries L2074–2083 (plus any kind-specific
  record fields, cf. `_flickerClock`/`_braceAcc`); monsterVisible L2118ff; carryMonster exclusion L2101;
  strikeMonster kind-name strings + brace/glance + pack-share lists L2135–2200; _fightTick L2213ff;
  hunt tick kind branches (engage/disengage lists, pace splits L1707–1710, _noteSeen list);
  _realmSurfaceCount kind list L1932; snare split L1568 + L3033–3110 (snaredSteps/huskSteps/braceholdSteps
  + rise helpers huskRises L3068 / flickerRises L3082 / braceholdRises L3100 — new kind adds its own
  `<kind>Rises` and, if half-paced, its own steps helper + accumulator field).
- **game3.js**: wisp-style set-piece spawn only if applicable (L173); MONSTER_INTROS + introKindKey
  L4651–4666; buildMonsterMesh kind branches L4533ff (eye colour/flare per kind at ~L4565, husk L4595,
  bracehold L4613, flicker L4627 sections); monsterHurt/monsterMorph sound branches; syncMonsterMeshes.
- **test3.mjs**: import list L24/L40 (new exports must be added — the bracehold exports ride the
  SNARE_TICKS line); per-kind section patterned on the **bracehold section (~L5925–6030)** and husk
  section (~L5563+): rise-hash determinism/rate, realm exclusivity, cap counting, hp/strike counts
  (bare + Lance), glance/snare behaviour, fight-clock table pins.
- **build3.py**: no kind-specific code — it strips `export` from world.js etc. and regenerates
  `_built_module3.mjs`, `index.html` (Full) and, with `--lite`, `lite.html` + assets; NF_SHIP_EE stamp
  is consumer-only (producers never stamp).

## 7. Candidate evaluation (only implemented mechanics)

**A — RECOMMENDED: a Delta Wood channel kind (pack hunter, spit-led).**
Delta is the only realm whose gen mode (channel, river carve −3) has no native kind, and the carve
already shapes the ground monsters walk — no new physics, no swimming claim. Design entirely from
existing parts: rise hash %4 in delta only (husk/bracehold idiom); hunter; **pack-sharing like
surface/flicker** (strike share + _noteSeen — no current native kind teaches the pack lesson outside
the generic glimmer, and a spit-led pack kind makes "striking one is striking the group" legible at
range); actions [spit, guard, lunge] base 5; spit range 11 (standard); hp 3; stages [4,14] names in
the world's terms (design tick to word); visible phase 0 like surface; snare-able normally; carriable;
counts toward cap; scar-only on death. Teaching: ranged pack discipline — the counterpart to the
bracehold's melee glance lesson. Every element above is a value or a list-membership, not a mechanism.

**B — Viable second: an Elven Path stalker kind.**
Elven is the densest realm (0.02) with no native kind. Reuse surface's stalker role as the kind's
identity (role ternary extension — the same one-line pattern as the hunter lines for husk/flicker/
bracehold): it runs to cut the fox off (+1 step beyond 6 cells, under the shared cap). Actions
[lunge, guard, spit] base 5, hp 3, pack-sharing, snare-able, carriable, rise %4 elven only.
Weaker than A only because stalker-vs-hunter is invisible until it moves (the glimmer already mixes
stalkers silently), so its teaching is less legible, and elven's roll/meadow terrain is shared with
four other realms — no terrain identity of its own.

**C — REJECTED: a Halycon pale/fleeing kind** (no flee behaviour exists; §5) **and a Trust Fall
gravity kind** (gravity never touches monsters; §5). Also rejected: a Workshop kind (set-piece realm)
and a second terrace/ridge duplicate for plain/willow/orchid — those realms' terrain is generic
roll/meadow, so a kind there would be a re-skin with no mechanic or terrain the cast lacks, against
the stream's one-kind-per-distinct-ground pattern (ridge→husk, terrace→bracehold, nova→flicker).

Recommendation: **A (Delta channel pack kind)** — the last distinct terrain mode gets its native,
using only table values, the rise-hash idiom, and existing pack/spit/guard mechanics.
