# DESIGN research EE ~1409 — new monster grounding in demo80

Evidence class: read-back, hub-side. Source: aletheia-core `~/nf-repo/builds/demo80`,
exo HEAD verified `f753cdc` ("demo80: stamp NF_SHIP_EE:1405") — matches the brief's
`f753cdc1b33c8cbaaf8dc324b685b5ccf8285e4a`. Hub SSH worked (key `~/.ssh/id_ed25519`,
ProxyCommand via hatch-egress-proxy, 100.88.154.1, wbic16). Read-only; nothing edited hub-side.
Files: world.js 4402 lines, game3.js 12699, test3.mjs 8371.

## 1. Existing cast (world.js)

| kind | name (game3 MONSTER_INTROS ~L4633) | native realm | hp (spawnMonster ~L2066) | role |
|---|---|---|---|---|
| surface | THE GLIMMER | every realm (generic scroll spawn) | 3 | hunter, or stalker 1-in-3 (role hash %3) |
| flicker | THE FLICKER | Nova Prime only (`flickerRises` 1-in-5 scroll hash, ~L1200, L3063) | 2 | hunter only; burst 3 ticks / stop 6 (snared stop 10), double pace in burst transit only |
| husk | THE CINDER HUSK | Ashfall only (`huskRises` 1-in-4, ~L1198, L3049) | 4 | hunter only, solitary (no pack share either way), half-step pace via own accumulator |
| guardian | THE KEEPER OF THE DEEP ROOM (the Shadow) | Dungeon / Unexpected Hall only, fixed cell (27,19), spawned once ~L1205 | 6 true strikes behind shuttered-Heart gate (`guardianStrikeDamage` ~L489: unexposed uncharged strikes deal 0) | boss state machine (guard/stalk/telegraph/slam…) |
| wisp | THE TRAINING WISP | set once by game3.js L173 in Nova at cell (9,6) | 2 | none — never moves, never hunts, no actions, no morph, always visible |

Fight clock (world.js L439–460, A2-MONSTER block L423+):
- FIGHT_STAGE_TICKS: surface [4,14], husk [12,28], flicker [5,15], guardian [10,24], wisp [].
- FIGHT_STAGE_NAMES: surface [Glimpse-true, Kindled, Unbound], husk [Banked, Cracked, Molten],
  flicker [Still, Stirred, Alight], guardian [Keeper, Woken, Heart-Bared], wisp [Pale].
- MONSTER_ACTIONS: surface [lunge, spit, guard], husk [spit, lunge, brace], flicker [lunge, spit, guard],
  guardian [shadow-spit, roar], wisp [].
- FIGHT_ACTION_BASE_TICKS: surface 5, husk 7, guardian 6, flicker 5, wisp 0.
  Interval = max(3, base − stage); damage = base + stage; RECOIL_TICKS 2.
  guard/brace action sets guardTicks=3; one landed strike glances off and spends it (strikeMonster ~L2130).
  Tracked strikes (lunge/spit/shadow-spit) gated by ±60° heading arc (MONSTER_STRIKE_ARC_RAD, F-GAME-41);
  heading turn cap 25°/tick (fox orbit at sword range sweeps 48.7°/tick — circle-strafe law in code).
- Cap/despawn: REALM_SURFACE_CAP 32 per realm (surface+husk+flicker count, _realmSurfaceCount ~L1924);
  local hunt spawn capped at 5 (~L1770); PURSUIT_CAP_CELLS 2 steps/tick; haunt = FAMILIAR_RANGE_CELLS 24;
  DISENGAGE_TICKS 10, REENGAGE_TICKS 30; rested-unwatched monsters sink back (v5 despawn), dead records
  reaped ~1 min after diedAt; neither happens near the player.
- Drops: **there is NO drop system.** Death (strikeMonster ~L2170s) leaves exactly one thing: a scar —
  BLOCK.SCAR override at the monster's cell + a "scar" log line (husk/flicker carried scars name the native realm).
- Snare (flute, SNARE_TICKS 6, SNARE_FACTOR 0.5, ~L3021): slows every kind EXCEPT husk (deaf, explicit
  `kind !== "husk"` ~L1568). Flicker snare lengthens its stop instead. Wisp never moves so snare is moot.
- Carriable (carryMonster ~L2090): surface, husk, flicker YES (nativeRealmId preserved); wisp, guardian NO.

## 2. REALMS (world.js L86–110 approx; REALMS array)

All 12 records carry `open: true`: nova (Nova Prime), ashfall (Ashfall Haven), ni-knight (Ni-Knight),
logos (Logos Prime), elven (Elven Path), orchid (Orchid Flow), halycon (Halycon Vector), delta (Delta Wood),
willow (Best Willow), plain (Plain View), trust (Trust Fall), workshop (The Workshop — 168-portal realm,
not in game3 PORTAL_ORDER, not one of the eleven offered).
Native-kind coverage: nova → flicker (+wisp set-piece, +guardian in its dungeon); ashfall → husk.
**No native kind yet (generic glimmer/surface only): ni-knight, logos, elven, orchid, halycon, delta,
willow, plain, trust, workshop.**

## 3. Hot files for a new monster

- world.js: REALMS (~L86–110); scroll-spawn rise-kind selection in _createScroll (~L1164–1206);
  fight-clock tables FIGHT_STAGE_TICKS / FIGHT_STAGE_NAMES / MONSTER_ACTIONS / FIGHT_ACTION_BASE_TICKS (L439–460);
  spawnMonster hp + role ternaries (~L2066–2075); monsterVisible (~L2108); strikeMonster kind-name strings
  (~L2130–2185); _fightTick repertoire handling (~L2195–2260); hunt step dispatch by kind (~L1588–1740);
  _realmSurfaceCount kind list (~L1924); snare split (~L1568, L3013–3045); rise-hash helpers huskRises/flickerRises
  (L3049–3065); REALM_GEN terrain records (~L760–775).
- game3.js: wisp set-piece spawn (L173); monsterHurt/monsterMorph sound branches (~L324–347);
  buildMonsterMesh kind branches (~L4529–4631); MONSTER_INTROS + introKindKey (~L4633–4666);
  syncMonsterMeshes / monsterWorldPos (~L4721–4810); fight-event application (drainFightEvents consumers).
- test3.mjs: world.js import list (L24, L40 — new exports must be added); per-kind sections patterned on
  Item #6 husk section (~L5563+) and the flicker section: rise-hash determinism/rate, realm exclusivity,
  cap counting, hp/strike counts, snare behavior, fight-clock pins.

## 4. Recommendation — THE BRACEHOLD (terrace thing, Ni-Knight / Logos Prime)

Best-supported of the EE1364 amendment's three recorded candidates. Why not the others, on demo80 mechanics:
- Gravity-bound (Trust Fall): gravity is real (per-realm realmGravity, flipGravity/gravityOf ~L2361–2400,
  CEIL_Y vault) but it acts on the fox/blocks — monsters step in subspace cell space on heightAt ground and
  never integrate gravity. A gravity-bound monster needs new physics coupling; highest risk.
- Fleeing pale thing (Halycon): no flee verb exists anywhere in the hunt (modes are hunt/search/drift-home);
  a fleeing target also fights Will's EE1365 targetability constraint head-on.
- Bracing terrace thing: the `brace` verb, guardTicks glance mechanism, and terrace terrain all already
  exist and are generic across kinds. Lowest-risk, fully supported.

Design:
- **Name:** THE BRACEHOLD — a glimmer that learned to stand its ground the way the terraces do: in steps.
- **Realm:** native to Ni-Knight AND Logos Prime (the two terrace realms — REALM_GEN mode "terrace",
  step 3 for ni-knight / step 2 for logos, world.js ~L759–761). One kind serving both sister realms.
- **Shape:** brick-built dark-thing body, squat and wide, planted on a flat terrace-step plinth of its
  realm's stone; studs in a level row like a terrace edge; eyes low and steady (no strobe, no steady
  PointLight — the husk owns the low light, the flicker owns the blink; the bracehold owns stillness).
- **Behavior:** the slowest hunter in the cast. It hunts on the ordinary pursuit discipline (never above
  PURSUIT_CAP_CELLS), and its fight is built around brace: it plants, turns the fox's blow, and spits
  from its planted ground. Solitary like the husk (a terrace holds one thing per step — proposal: no pack
  share either way; DESIGN tick to confirm). It does not burst, jink, or re-aim mid-action.
- **Teaching:** patience and the glance rule — a braced thing cannot be hurt, so the player learns to
  strike on the unbraced beat (after its spit, or by circling behind its ±60° strike arc while it is
  planted), the counterpart lesson to the flicker's approach-timing.
- **Drops/scar:** scar-only, exactly as every kind — BLOCK.SCAR override + log line; if carried and killed
  abroad, the scar line names Ni-Knight/Logos Prime as native realm (existing husk/flicker idiom).
- **hp:** 4 (with the husk: the hard tier — but where the husk's hardness is pace and deafness, the
  bracehold's is the glance; Lance damage 2 fells it in two true strikes).
- **Fight clock proposal:** FIGHT_STAGE_TICKS [8, 20]; names [Settled, Rooted, Entrenched];
  MONSTER_ACTIONS [brace, spit, lunge] (brace first — its identity verb leads the cycle; all three verbs
  already implemented in _fightTick); FIGHT_ACTION_BASE_TICKS 6 (between glimmer 5 and husk 7;
  interval floor max(3, 6−stage)).
- **Spawn rule proposal:** mirror flickerRises/huskRises exactly — `braceholdRises(seed, sx, sy)`,
  hash % 4 === 0 (1-in-4) on the scroll's own identity, consulted in _createScroll only when
  realmId is "ni-knight" or "logos"; counts toward REALM_SURFACE_CAP like surface/husk/flicker;
  role always "hunter"; carriable (surface/husk/flicker precedent), snare-able (it is NOT deaf —
  the snare halving its already-slow steps is a legitimate player tool; husk keeps deafness exclusively).
- **Targetability note (Will EE1365):** the design is the constraint's friend, not its exception — it is
  the most stationary fighting thing in the cast: brace windows are 3 ticks of planted stillness,
  heading turns at the shared 25°/tick cap so a circling fox out-turns it, its strikes take the shared
  ±60° arc gate, and it gains no transit speed anywhere (no burst, in or out of the fight).
