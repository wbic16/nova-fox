# DESIGN recon EE 1461 — new monster grounding in demo91 (read-only)

Evidence class: read-back, hub-side only. Hub: aletheia-core (100.88.154.1, wbic16) via
`~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash -s < script`.
Scripts + verbatim output in this dir: `hub-recon.sh`→`recon.out` (2199 lines),
`hub-recon2.sh`→`recon2.out` (1403), `hub-recon3.sh`→`recon3.out` (432),
`hub-recon4.sh`→`recon4.out` (379), `hub-recon5.sh`→`recon5.out` (325),
`hub-recon6.sh`→`recon6.out` (247), `hub-recon7.sh`→`recon7.out`.
Nothing edited, built, tested, staged or pushed hub-side; DEV-LOOP-LOG.md not modified.
Snapshot: Sun 2026-11-29 02:21 CST, EE 1461 (hub and local agree:
EE = floor((unix−1795327200)/420)+1).
Files: builds/demo91/world.js 4786 lines, game3.js 13192, test3.mjs 10150, build3.py 562.
Context: EE 1460 HARVEST+CHOOSE picked a new monster (monster stream). Previous monsters:
THE BRACEHOLD (terrace realms ni-knight/logos, EE 1409 design) and THE UNDERCUT
(Delta Wood channel, EE 1430 design, shipped EE 1440) — both are in this lineage.
Rulings preserved throughout: the Lance stays unruled/dormant, token parameters
(n)/(o) keep draft behavior, price is $6 via Gumroad only.

## 1. Hub state — matches expectation exactly

- HEAD == origin/exo == ls-remote exo == `b31397578673e0af4bd6ffa24adb063d79b65166`
  ("demo91: stamp NF_SHIP_EE:1458"), branch `exo`, fetch exit 0. Log-3: b313975 /
  c6cd3b2 (demo91 contact-noise fix, EE 1453) / 0b32d02 (demo90 regen, consumer EE 1450).
- Tracked dirty: **0**. Untracked (known): builds/demo28/, demo74/, demo75/, demo76/,
  hub-verify-ee1080-readonly.sh.
- Highest tree in ~/nf-repo/builds/: **demo91** (demo83/84/87/89 absent in-repo).
  Fleet-wide highest anywhere: **demo91** → **next free tree = demo92**.
- REBASE-NEEDED in top-level *.md: **0 total** (BUILD-QUEUE 0, JOY-BANTER-DRAFT-EMISE 0,
  JOY-BANTER 0, MR-ENTRY 0, README 0).

## 2. Existing cast (demo91, world.js unless noted)

Fight-clock tables at world.js L510–537 (verbatim in recon.out / recon4.out):

```
FIGHT_STAGE_TICKS  surface [4,14]  husk [12,28]  flicker [5,15]  bracehold [8,20]  undercut [4,14]  guardian [10,24]  wisp []
FIGHT_STAGE_NAMES  surface [Glimpse-true,Kindled,Unbound]  husk [Banked,Cracked,Molten]
                   flicker [Still,Stirred,Alight]  bracehold [Settled,Rooted,Entrenched]
                   undercut [Scored,Carved,Hollowed]  guardian [Keeper,Woken,Heart-Bared]  wisp [Pale]
MONSTER_ACTIONS    surface [lunge,spit,guard]  husk [spit,lunge,brace]  flicker [lunge,spit,guard]
                   bracehold [brace,spit,lunge]  undercut [spit,guard,lunge]
                   guardian [shadow-spit,roar]  wisp []
FIGHT_ACTION_BASE_TICKS  surface 5, husk 7, flicker 5, bracehold 6, undercut 5, guardian 6, wisp 0
```

| kind | name (game3 MONSTER_INTROS L4749) | native realm(s) | hp (spawnMonster L2341) | spawn rule | role | actions / base | traits |
|---|---|---|---|---|---|---|---|
| surface | THE GLIMMER | every realm (generic scroll spawn + local hunt rise) | 3 | default rise kind on scroll open | hunter, or **stalker 1-in-3** (`hash(role\|seq)%3==0`, L2343ff) | [lunge,spit,guard] / 5 | pack: strike share (PACK_SHARE_CELLS 8) + `_noteSeen` pack memory (only surface/flicker/undercut share); visible only phase 0; normal pace; snare-able; carriable; cap-counted |
| flicker | THE FLICKER | Nova Prime only | 2 | `flickerRises`: `hash(seed\|flicker\|sx,sy)%5==0` (1-in-5, L3380), _createScroll L1341 | hunter only | [lunge,spit,guard] / 5 | burst 3 ticks / stop 6 (snared stop 10), double pace in burst transit only, no burst within strike reach (Chebyshev ≤2); visibility inverted while bursting (phase 2 only), always visible at rest; pack shares like surface; snare lengthens stop; accel 2.0; carriable; cap-counted. **Changed since EE 1430:** F-GAME-44 put flicker in the disengage/re-engage lists (it engaged but could never let go by distance) |
| husk | THE CINDER HUSK | Ashfall only | 4 | `huskRises`: `%4==0` (1-in-4, L3366), _createScroll L1339 | hunter only | [spit,lunge,brace] / 7; spit range 9 (others 11) | **solitary** — no pack share either way, no _noteSeen; **deaf to snare** (`kind!=="husk"` L1713); half pace (×0.5 factor; `huskSteps` helper retained) + accel 0.5; visible phase≠2; carriable; cap-counted |
| bracehold | THE BRACEHOLD | **Ni-Knight + Logos Prime** (both terrace) | 4 | `braceholdRises`: `%4==0` (1-in-4, L3398), _createScroll L1345 | hunter only | [brace,spit,lunge] / 6 | slowest hunter: half pace, snare splits again (×0.25 snared — it hears the flute); accel 0.5; brace glance is **frontal-only** — rear-arc strike lands true and does not spend guardTicks (strikeMonster L2410ff); de-facto solitary (not in pack-share or _noteSeen lists); visible phase≠2; carriable; cap-counted |
| undercut | THE UNDERCUT | **Delta Wood only** (the channel realm) | 3 | `undercutRises`: `%4==0` (1-in-4, L3405), _createScroll L1343 | hunter only | [spit,guard,lunge] / 5; spit range 11 | **pack kind** — strike share + its own `_noteSeen` call-site (L1874), cold-trail search on the surface path; normal pace; **no MONSTER_ACCEL entry — defaults to 1.0** (the precedent that a new kind needs no accel entry); snare-able normally; visible phase 0 via the surface default (no kind branch); carriable; cap-counted. Shipped EE 1440 |
| guardian | THE KEEPER OF THE DEEP ROOM (the Shadow) | Dungeon / Unexpected Hall, Nova — fixed cell (27,19), spawned once at scroll creation L1350 | **30** (was 6 — **F-GAME-61, EE 1443**: hp 6→30, "fight was far too easy"; phases at the thirds) | set-piece, not a rise hash | boss state machine: guard→stalk→telegraph→slam→exposed→(wind→rush phase≥2) (_guardianTick L2569) | [shadow-spit,roar] / 6; shadow-spit base dmg 2, range 12 | Heart gate (`guardianStrikeDamage` L566): shuttered+uncharged = 0 dmg, shuttered+charged = 1, exposed = weapon dmg (+1 charged); `guardianPhase` (L482): phase 2 at hp ≤20 (learns rush), phase 3 at hp ≤10 (telegraph 1 tick, exposed 2); slam is own-cell 3×3 AoE, exempt from arc gate; NOT carriable, NOT in surface cap |
| wisp | THE TRAINING WISP | Nova set-piece, game3.js: `spawnMonster("nova",9,6,"wisp")` | 2 | set once by the view | none — never moves/hunts, skipped in monster tick | [] / 0 — no actions, no morph | always visible; exempt from aggro/fight clock; NOT carriable |

All fighting kinds count toward the cap except guardian/wisp: `_realmSurfaceCount` (L2188)
counts surface+husk+flicker+bracehold+undercut.

## 3. REALMS (world.js REALMS L86–123; REALM_GEN L880–907)

**14 records now** (was 12 at EE 1430), all `open:true`: the 11 portal realms in game3
PORTAL_ORDER L10185 (trust, ashfall, logos, willow, elven, delta, halycon, ni-knight,
orchid, plain, nova) plus workshop (168 tune), blade-guide (666 tune, F-GAME-52) and
jenny-codex (867/539 tunes, F-GAME-52) — the last three are NOT in PORTAL_ORDER.

| realm | REALM_GEN mode / notes | native monster kind |
|---|---|---|
| nova (Nova Prime) | roll, meadow | flicker (+ wisp & guardian set-pieces) |
| ashfall (Ashfall Haven) | ridge, strata period 11, amp 13 | husk |
| ni-knight | **terrace**, step 3, flags/pillar | bracehold |
| logos (Logos Prime) | **terrace**, step 2, sand | bracehold |
| delta (Delta Wood) | **channel** — `deltaRiver` carve −3 mid-stream | **undercut** |
| elven (Elven Path) | roll, meadow, **density 0.02 (densest)**, trunk 4, lushT 0.45 | — generic glimmer only |
| orchid (Orchid Flow) | roll, meadow, amp 3 (gentle), lushT 0.75 (lushest) | — generic only |
| halycon (Halycon Vector) | roll, pale mix, density 0, amp 2 (flattest lived realm) | — generic only |
| willow (Best Willow) | roll, meadow, willow canopy (unique canopy), amp 8 | — generic only |
| plain (Plain View) | roll, meadow, amp 1.2 (near-flat) | — generic only |
| trust (Trust Fall) | **ridge, strata period 9, amp 17 (most rugged in the world)** | — generic only |
| workshop (The Workshop) | roll, flat (amp 0), density 0, gen guards keep features out; **monster seeding explicitly guarded out** in _createScroll (L1305) and the local rise (L1919) | — none; set-piece realm, not a hunting ground |
| blade-guide (The Blade Guide) | terrace, step 3, flags, density 0; **monster seeding explicitly guarded out**, same guards as workshop — "an audience, not a hunting ground" | — none, by explicit guard |
| jenny-codex (The Jenny Codex) | terrace, step 2, meadow canopy, density 0.005 — the general law DOES populate it (no seed guard; "it sleeps and wakes, not a steward's audience") | — generic only; tune-only realm, not in PORTAL_ORDER |

**Realms with no native kind: elven, orchid, halycon, willow, plain, trust,
workshop, blade-guide, jenny-codex.**
Hunting-ground candidates (portal realms): elven, orchid, halycon, willow, plain, trust.
Distinct unused terrain among those: trust's ridge/strata at period 9 / amp 17 is the
superlative ground in the world (ashfall shares the ridge mode name but at period 11 /
amp 13 — trust's bands are its own); every other candidate realm is generic roll/meadow.
Note: gummy bears (not monsters — no hp/fight) already have GUMMY_REALMS = nova, elven,
orchid, delta, willow, plain (L735); a separate creature system, does not fill the gap.

## 4. Fight-clock mechanics (as in code, demo91)

- Interval: `monsterActionInterval(kind,stage) = max(3, base − stage)` (L550).
  Damage: `monsterActionDamage(m,base) = base + stage` (L546). Stages from
  FIGHT_STAGE_TICKS thresholds; stage ≥2 also adds +1 pursuit step (composing under the cap).
- Actions fire on a deterministic cycle `rep[actionSeq % rep.length]` in `_fightTick`
  (L2481ff), only while engaged/aggro, after movement. RECOIL_TICKS 2 on a landed strike.
- guard/brace: sets `guardTicks = 3`; one landed strike glances off (0 dmg, no recoil)
  and spends it — except the bracehold, whose glance is frontal-only (rear-arc exception, §2).
- Tracked strikes (lunge/spit/shadow-spit) gated by ±60° heading arc:
  `MONSTER_STRIKE_ARC_RAD = π/3` (L439); lunge range Chebyshev ≤2, spit range 11
  (husk 9, guardian shadow-spit 12, _fightTick L2523). Roar: no damage.
  Guardian slam exempt (own-cell AoE in the view).
- Heading: born facing the fox on engage; turn cap `MONSTER_TURN_RAD_PER_TICK = 25°/tick`
  (L383; fox orbit at sword range sweeps 48.7°/tick, so a circling fox out-turns every monster).
- Movement (F-GAME-51, since EE 1430): continuous position/velocity — desired velocity
  bounded by bounded acceleration `MONSTER_ACCEL` (L391: surface 1.0, flicker 2.0,
  husk 0.5, bracehold 0.5, guardian 1.0; **undercut has no entry → `?? 1.0` default**)
  and by the speed ceiling (EE 1427/1429: 65% of the fox's normal run+swift =
  1.939275 cells/tick normal; PURSUIT_CAP_CELLS 2 stands as the composed cap).
  The old step-split accumulators (snaredSteps/huskSteps/braceholdSteps) survive as
  exported pure functions / pace factors (×0.5 each, composing multiplicatively).
- Cap: `REALM_SURFACE_CAP = 32` per realm (L442); local hunt rise capped at 5 nearby;
  haunt/engage radius FAMILIAR_RANGE_CELLS 24; rise lands 56–66 cells out (RISE_MIN_CELLS 56).
- Disengage/re-engage: DISENGAGE_TICKS 10 consecutive in-realm ticks beyond radius
  (or instantly beyond 1.5× radius, DISENGAGE_HARD_MULT) → `_disengage` clears latch +
  fight clock + pack memory, sets REENGAGE_TICKS 30 hysteresis (cleared early if fox
  closes inside REENGAGE_CLOSE_CELLS 18). Applies to surface/husk/flicker/bracehold/
  undercut (flicker added by F-GAME-44). AGGRO_TICKS 300. Rested-unwatched monsters
  sink back (v5 despawn); dead records reaped ~1 min after diedAt; neither near the player.
- Snare (flute): SNARE_TICKS 6, SNARE_FACTOR 0.5 as a pace factor; husk explicitly deaf
  (L1713); flicker snare lengthens its stop instead of splitting transit;
  bracehold snared pace ×0.25 (half by nature × half by snare).
- **Drops: there is NO drop system.** Death in strikeMonster (L2466) leaves exactly one
  thing: a BLOCK.SCAR override at the monster's cell + a "scar" log line
  (husk/flicker/bracehold/undercut carried scars name the native realm). No loot, no
  items from any kind. A new kind's scar line must be added to that kind list to name
  its native realm when carried abroad.

## 5. Implemented verbs & reusable mechanics — no-new-verbs check CONFIRMED

Complete monster action repertoire in code: **lunge, spit, guard, brace** (generic kinds),
**shadow-spit, roar** (guardian only), plus the guardian's boss-only slam/rush/telegraph
(state machine, not repertoire verbs) and **morph** (stage event, all kinds). No other
action verb exists in `_fightTick`. A new kind using only [lunge/spit/guard/brace] in any
order needs zero new verbs — the flicker/bracehold/undercut table comments all state
"no new verbs" / "all three verbs already exist".

Reusable mechanics a new kind can take WITHOUT new physics/verbs (all kind-keyed
branches / list memberships / table values that already exist as patterns):
- Rise-hash spawn idiom: `hash(seed|kind|sx,sy) % N == 0` in _createScroll
  (husk %4, flicker %5, bracehold %4, undercut %4).
- Role: hunter-only, or **stalker as a kind identity** — the stalker behaviour already
  exists whole (surface's role ternary: run while far, +1 step beyond 6 cells, under
  the shared cap/ceiling); no kind yet is stalker by nature, every native kind is
  hunter-only. Extending the role ternary is the same one-line pattern as the
  hunter lines for husk/flicker/bracehold/undercut.
- Pack behaviour: in the surface/flicker/undercut lists (strike share within 8 cells +
  `_noteSeen` pack memory/search) or out of them (husk/bracehold solitary-by-omission).
- Pace: normal, half-pace factor (husk/bracehold pattern), or flicker burst/stop cycle
  (kind-specific clock — reusing it for a second kind is new kind-branch code, not a
  new verb/physics). Accel: table entry or the 1.0 default (undercut precedent).
- Snare: normal factor, deaf (husk), or stop-lengthening (flicker).
- Visibility: phase 0 only (surface/undercut — the default, no branch), phase≠2
  (husk/bracehold), flicker inverted-while-bursting, always (wisp).
- Spit range 9/11, base ticks 5/6/7, hp 2/3/4, stage thresholds/names — all table values.
  **Lead-verb note:** lunge-first (surface/flicker), spit-first (husk/undercut) and
  brace-first (bracehold) are taken; **guard-first is the one lead position no kind uses**.
- Terrain that already moves monster ground via heightAt: terrace steps, delta channel
  carve (−3), ridge/strata — monsters step in subspace cell space on heightAt ground.
- Portals/carry: every non-wisp/guardian kind is carriable through rifts with
  nativeRealmId preserved.

NOT available (rejected for cause, grounded):
- **Gravity-bound monster**: gravity is real (`gravityOf`/`flipGravity` L2688ff,
  per-realm realmGravity) but acts on the fox/blocks/scrolls; monsters never integrate
  it — they move on heightAt ground through _monsterMove. Coupling a monster to it
  is new physics. (Same rejection as EE 1409 / EE 1430.)
- **Fleeing monster**: no flee verb/behaviour exists. `grep -i flee` in world.js =
  2 hits, both about a *fleeing fox* in disengage comments (L1661, L1763); hunt modes
  are hunt / search (last-known) / drift-home only. The EE 1450 commit phrase "flicker
  flee law" is F-GAME-44's *disengage* change (the fox fleeing ends a flicker fight) —
  it is not a monster flee behaviour. A flee mode is new behaviour code and fights
  the targetability constraint.
- **Water/river-swimming monster**: there is no water — grep for WATER/water in
  world.js+game3.js finds no water medium; delta's "river" is a terrain carve
  (height −3, sandstone bed dress), not a medium.
- **Workshop / Blade Guide native**: both realms' monster seeding is explicitly
  guarded out in code (L1305, L1919) — set-piece / audience ground, not hunting
  grounds; a native kind there contradicts the guards' recorded reason.
- **Jenny Codex native**: tune-only realm, not in PORTAL_ORDER, and its terrace
  (step 2) ground duplicates the bracehold's — a kind there would be a terrace
  re-skin on ground players do not reach from the realm map.

## 6. Hot files for adding a kind (demo91 line refs)

- **world.js**: REALMS L86; REALM_GEN L880; _createScroll rise-kind selection
  L1305–1346 (riseKind chain L1339–1346; workshop/blade-guide seed guard L1305);
  fight-clock tables L510–537; spawnMonster hp+role ternaries L2341–2351 (plus any
  kind-specific record fields, cf. `_flickerClock`/`_braceAcc`); monsterVisible L2385ff;
  carryMonster exclusion L2367; strikeMonster kind-name strings + glance + pack-share
  list L2403–2470 (share list L2445, scar kind list L2468); _fightTick L2481ff;
  _realmSurfaceCount kind list L2188; _noteSeen recipient list L2201ff; hunt-tick kind
  lists (engage L1746, disengage L1779, pace factors L1861–1864, _noteSeen call-sites
  L1873–1874, local-rise/reaping lists); snare L1713 + L3338–3356; rise helpers
  huskRises L3366 / flickerRises L3380 / braceholdRises L3398 / undercutRises L3405 —
  a new kind adds its own `<kind>Rises` beside them; MONSTER_ACCEL L391 (entry
  optional — undercut ships without one).
- **game3.js**: wisp-style set-piece spawn only if applicable; MONSTER_INTROS +
  introKindKey L4749–4785; buildMonsterMesh L4616ff (eye colour/flare per kind
  ~L4649, husk/bracehold/flicker/undercut branches following); monsterHurt/
  monsterMorph sound branches; syncMonsterMeshes; rift-carry view lists
  (computeCarried + blunder-cross — undercut precedent).
- **test3.mjs**: import list L24 (new `<kind>Rises` export must be added — the
  undercut/bracehold exports ride the SNARE_TICKS line); per-kind section patterned
  on the **bracehold section (L6099ff)** and **undercut section (L6315ff)**: rise-hash
  determinism/rate, realm exclusivity, cap counting, hp/strike counts (bare + Lance),
  glance/snare behaviour, fight-clock table pins, intro-card source pins.
- **build3.py**: no kind-specific code — it strips `export` from world.js etc. and
  regenerates `_built_module3.mjs`, `index.html` (Full) and, with `--lite`, `lite.html`
  + assets; NF_SHIP_EE stamp is consumer-only (producers never stamp).

## 7. Candidate evaluation (only implemented mechanics)

**A — RECOMMENDED: a Trust Fall ridge kind — the first native STALKER (guard-led, solitary).**
Trust is the most rugged ground in the world (ridge, strata period 9, amp 17) and the
only portal realm whose terrain is superlative rather than generic roll/meadow; its
period-9 strata bands are its own (ashfall's ridge runs period 11). Two implemented
mechanics no native kind yet claims combine into its identity, with zero new
verbs/physics:
(1) **Stalker by nature** — the stalker behaviour exists whole in the surface role
ternary (it runs to cut the fox off: +1 step beyond 6 cells, composed under
PURSUIT_CAP / the 65% ceiling, no intercept — it aims at the fox's current cell
through the capped heading like every hunter). On the glimmer it is a silent 1-in-3,
invisible as a lesson; as a kind's *nature* (role ternary extension, the husk-line
pattern) every specimen does it, so the teaching becomes legible: *this thing does
not come at you, it comes at where you are going — break its line, change direction,
or use the disengage hysteresis (10 ticks beyond 24 cells, 30-tick re-engage window)
that F-GAME-42 built.* Broken, banded ground is exactly where a cutoff line is
readable — the strata give the player visible bands to break the line across.
(2) **Guard-first cycle** — [guard, lunge, spit] is the one lead position no kind
uses; its guard is the shared guardTicks glance (no frontal-only exception — that
stays the bracehold's alone), so its fight teaches the second glance lesson from
the other side: it guards *before* it lunges, so the opening beat is never free.
Solitary by omission (husk/bracehold precedent — not in strike-share or _noteSeen
lists either way): a cutoff hunter that also summoned a pack would muddle both
lessons. Full numbers in the recommendation box below.

**B — Viable second: an Elven Path pack kind (guard-led, pack-sharing).**
Elven is the densest realm (density 0.02, trunk 4, lushT 0.45) with no native kind.
Design from existing parts: rise %4 elven only; hunter; **pack-sharing like
surface/flicker/undercut** (strike share + _noteSeen); actions [guard, spit, lunge]
base 5; hp 3; stages [5,15]; visible phase 0; snare-able; carriable; cap-counted.
Teaching: pack discipline under dense canopy — striking one answers all, in the
realm where trees most often hide the others. Weaker than A only because elven's
roll/meadow terrain is shared with four other realms (no terrain identity of its
own) and its pack lesson is the undercut's lesson transplanted, whereas A claims
two mechanics (native stalker, Trust's superlative ground) the cast entirely lacks.

**C — REJECTED, for cause:**
- **A Halycon pale/fleeing kind** — no flee behaviour exists (§5); the pale/flat
  identity would have to be invented as new behaviour code.
- **A Trust Fall gravity kind** — gravity never acts on monsters (§5). (Candidate A
  is Trust's *ground* kind, not a gravity kind: it walks the strata like every
  monster walks heightAt ground.)
- **A Workshop or Blade Guide kind** — monster seeding is explicitly guarded out
  of both realms in code (§5); **a Jenny Codex kind** — tune-only, off the realm
  map, terrace duplicate of the bracehold's ground (§5).
- **A second roll/meadow re-skin for plain/willow/orchid** — those realms' terrain
  is generic roll/meadow, so a kind there with no unclaimed mechanic would be a
  re-skin with nothing the cast lacks, against the stream's
  one-kind-per-distinct-ground pattern (ridge→husk, terrace→bracehold,
  channel→undercut, nova→flicker). Willow's unique willow canopy and orchid's
  lushness are dressing, not ground mechanics.

Recommendation: **A (Trust Fall stalker kind)** — the last superlative terrain gets
its native, and the cast gains its first stalker-by-nature, using only the role
ternary, table values, the rise-hash idiom, and the shared guard/glance mechanics.

### Recommendation box — A, in the world's terms (for the DESIGN tick to word/name finally)

- **Name suggestion:** THE STRATUM — a glimmer that learned the bands of Trust Fall:
  it does not chase, it *cuts across the strata* to where the fox is going.
  (Kind id suggestion: `stratum`.)
- **Realm:** Trust Fall only (ridge, strata period 9, amp 17).
- **Shape:** a dark-thing body stacked in visible strata bands — layered slabs like
  the realm's own strata, band edges catching the light at each morph; eyes set in
  the top band, steady. No PointLight of its own (the husk owns the low light).
- **Behavior:** hunter discipline, **stalker by nature** — runs while the fox is far
  (+1 step beyond 6 cells, under the shared cap/ceiling), aims at the fox's current
  cell through the 25°/tick capped heading (no intercept); guard-led fight cycle;
  solitary (no pack share, no pack memory either way); shared haunt/disengage/
  re-engage discipline with no exemption.
- **Teaching:** the cutoff lesson — direction changes and the disengage hysteresis
  beat a thing that runs at your future; and the guard-first lesson — its opening
  beat is a guard, so the first strike is never free (strike on the lunge/spit beats).
- **Drops:** scar-only, exactly as every kind — BLOCK.SCAR override + log line; if
  carried and killed abroad, the scar line names Trust Fall (add `stratum` to the
  strikeMonster scar kind list, L2468).
- **Numbers:** hp **3** (sword/paw ×3, Lance ×2 — its hardness is its line, not bulk);
  FIGHT_STAGE_TICKS **[8, 20]**; stage names **[Layered, Faulted, Sheer]**;
  MONSTER_ACTIONS **[guard, lunge, spit]**; FIGHT_ACTION_BASE_TICKS **6**
  (interval max(3, 6−stage)); **spit range 11** (standard, via the generic range);
  spawn **`stratumRises`: `hash(seed|stratum|sx,sy) % 4 === 0`** (1-in-4), Trust Fall
  scrolls only, in _createScroll's riseKind chain; **pack-or-solitary: solitary**;
  **snare: normal** (hears the flute, pace ×0.5 while snared); pace normal, accel
  default 1.0 (no MONSTER_ACCEL entry — undercut precedent);
  **visibility: phase 0 only** (the surface default — no kind branch needed);
  **carriable: yes** (nativeRealmId preserved); **cap-counted: yes**
  (add to _realmSurfaceCount list).

**Hot files (one line, for the DESIGN tick):** world.js (REALM_GEN/REALMS read-only;
_createScroll riseKind L1339–1346, fight tables L510–537, spawnMonster L2341–2351,
monsterVisible L2385, strikeMonster L2403–2470, _fightTick L2481, _realmSurfaceCount
L2188, _noteSeen L2201, hunt/engage/disengage lists L1733–1874, snare L1713,
`<kind>Rises` beside L3366–3407), game3.js (MONSTER_INTROS/introKindKey L4749–4785,
buildMonsterMesh L4616ff, hurt/morph sounds, carry view lists), test3.mjs (import
L24; new per-kind section after bracehold L6099 / undercut L6315); build3.py untouched.
