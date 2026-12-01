# DESIGN recon EE 1481 — new monster grounding in demo93 (read-only)

Evidence class: read-back, hub-side only. Hub: aletheia-core (100.88.154.1, wbic16) via
`~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash -s < script`.
Scripts + verbatim output in this dir: `hub-recon.sh`→`recon.out` (1719 lines),
`hub-recon2.sh`→`recon2.out`. Nothing edited, built, tested, staged, pushed or
triggered hub-side; DEV-LOOP-LOG.md not modified; no game code touched.
Snapshot: Sun 2026-11-29 04:33–04:37 CST, EE 1480/1481 boundary (hub clock read
EE 1480 at 04:33:43 CST; this is the EE 1481 DESIGN tick per the EE 1480
HARVEST+CHOOSE entry in DEV-LOOP-LOG.md).
Files: builds/demo93/world.js 4799 lines, game3.js 13215, test3.mjs 10399, build3.py 562.
Context: EE 1480 chose "a new monster type (monster stream)", next tick DESIGN.
Prior monsters: THE BRACEHOLD (EE 1408–1414), THE UNDERCUT (EE 1430–1440, shipped
EE 1440), THE STRATUM (EE 1461–1467, shipped EE 1467). Previous recon:
~/workspace/nova-fox-restructure/design-ee1461-monster/RESULT.md (demo91).
Rulings preserved: the Lance stays unruled/dormant, token parameters (n)/(o) keep
draft behavior, price is $6 via Gumroad only.
Forbidden re-proposals honoured: stratum/Trust, bracehold, undercut, flicker,
husk, surface, guardian, wisp — none re-proposed below.

## 1. Hub state — matches expectation exactly

- HEAD == origin/exo == ls-remote exo == `bbd9f323ef4240afae909982fa662651f3235e8e`
  ("demo93: stamp NF_SHIP_EE:1477"), branch `exo`, fetch exit 0. Log-3: bbd9f32 /
  039e1b9 (demo93 crossHomeToNova console-close fix, EE 1471) / 2783839 (demo93 probe).
  Prior: 8b14131 (demo92 stamp NF_SHIP_EE:1467), 6773936 (demo92: THE STRATUM).
- Tracked dirty: **0**. Untracked (known): builds/demo28/, demo74/, demo75/,
  demo76/, hub-verify-ee1080-readonly.sh.
- demo93/index.html sha256 `bfaf6c0126859a1cb54ffa76ab6968b74b0cf65a4952a3e9732b362255658603`,
  exactly 1 × `NF_SHIP_EE:1477`.
- Highest tree in ~/nf-repo/builds/: **demo93**. **demo94 does NOT exist**
  (`ls builds/demo94` → No such file or directory — the EE 1480 note that demo94
  was a removed consumer gate copy is confirmed; the slot is free) →
  **next free tree = demo94**.
- REBASE-NEEDED in top-level *.md: **0 total** (BUILD-QUEUE 0, JOY-BANTER-DRAFT-EMISE 0,
  JOY-BANTER 0, MR-ENTRY 0, README 0).
- Jenkins `nova-fox-e2e` (read-only REST as builders, token loaded hub-side from
  /root/ldap-credentials.txt via sudo, never printed; base http://100.88.154.1:8080):
  **lastBuild #92, result SUCCESS, building false** — matches expectation.
  (The job-level tree query returned empty and failed JSON parsing; the direct
  lastBuild query succeeded and is the evidence. Nothing was triggered.)

## 2. Existing cast (demo93, world.js unless noted)

Fight-clock tables at world.js L510–540 (verbatim in recon.out):

```
FIGHT_STAGE_TICKS  surface [4,14]  husk [12,28]  flicker [5,15]  bracehold [8,20]
                   undercut [4,14]  stratum [8,20]  guardian [10,24]  wisp []
FIGHT_STAGE_NAMES  surface [Glimpse-true,Kindled,Unbound]  husk [Banked,Cracked,Molten]
                   flicker [Still,Stirred,Alight]  bracehold [Settled,Rooted,Entrenched]
                   undercut [Scored,Carved,Hollowed]  stratum [Layered,Faulted,Sheer]
                   guardian [Keeper,Woken,Heart-Bared]  wisp [Pale]
MONSTER_ACTIONS    surface [lunge,spit,guard]  husk [spit,lunge,brace]
                   flicker [lunge,spit,guard]  bracehold [brace,spit,lunge]
                   undercut [spit,guard,lunge]  stratum [guard,lunge,spit]
                   guardian [shadow-spit,roar]  wisp []
FIGHT_ACTION_BASE_TICKS  surface 5, husk 7, flicker 5, bracehold 6, undercut 5, stratum 6, guardian 6, wisp 0
MONSTER_ACCEL (L391)   surface 1.0, flicker 2.0, husk 0.5, bracehold 0.5, guardian 1.0
                       — undercut AND stratum have no entry → `?? 1.0` default
```

| kind | name (game3 MONSTER_INTROS L4770ff) | native realm(s) | hp (spawnMonster L2346) | role (L2350ff) | spawn rule | traits |
|---|---|---|---|---|---|---|
| surface | THE GLIMMER | every realm (generic + local hunt rise, L1943ff — local rise spawns `"surface"` only) | 3 | hunter, or **stalker 1-in-3** (`hash(role\|seq)%3==0`) | default rise kind | **pack**: strike-share + `_noteSeen` (lists: surface/flicker/undercut only); visible phase 0 only; normal pace; snare-able; carriable; cap-counted |
| flicker | THE FLICKER | Nova Prime only | 2 | hunter only | `flickerRises`: `hash(seed\|flicker\|sx,sy)%5==0` (1-in-5, L3386) | burst 3 / stop 6 (snared stop 10), double pace in burst transit; visibility inverted while bursting; pack shares; accel 2.0; carriable; cap-counted |
| husk | THE CINDER HUSK | Ashfall only | 4 | hunter only | `huskRises`: `%4==0` (1-in-4, L3372) | **solitary**; **deaf to snare** (`m.kind !== "husk"` gate, hunt tick); half pace + accel 0.5; spit range **9** (others 11); visible phase≠2; carriable; cap-counted |
| bracehold | THE BRACEHOLD | Ni-Knight + Logos Prime (terrace) | 4 | hunter only | `braceholdRises`: `%4==0` (L3404) | half pace, snared ×0.25; accel 0.5; brace glance **frontal-only** (rear-arc exception — its alone); de-facto solitary; visible phase≠2; carriable; cap-counted |
| undercut | THE UNDERCUT | Delta Wood only (channel) | 3 | hunter only | `undercutRises`: `%4==0` (L3411) | **pack** (strike-share + own `_noteSeen` call-site); normal pace; no accel entry (1.0); snare-able; visible phase 0; carriable; cap-counted. Shipped EE 1440 |
| stratum | THE STRATUM | **Trust Fall only** (ridge, strata period 9, amp 17) | 3 | **stalker only** (L2356) | `stratumRises`: `hash(seed\|stratum\|sx,sy)%4==0` (1-in-4, L3418), riseKind chain L1348 | **solitary** (in neither pack list — recon2.out strike-share/_noteSeen lists are surface/flicker/undercut only); guard-led [guard,lunge,spit] base 6, shared guard glance (no frontal-only exception — test3 pins rear glance too); normal pace, no accel entry; snare normal; visible phase 0; carriable; cap-counted. Shipped EE 1467 |
| guardian | THE KEEPER OF THE DEEP ROOM | Dungeon / Unexpected Hall, Nova — fixed set-piece | **30** | boss state machine | spawned once at scroll creation | [shadow-spit,roar] / 6, shadow-spit range 12, dmg base 2; Heart gate; NOT carriable, NOT cap-counted |
| wisp | THE TRAINING WISP | Nova set-piece (game3 spawn) | 2 | none — never moves/hunts | set once by the view | [] / 0; always visible; NOT carriable, NOT cap-counted |

Cap: `_realmSurfaceCount` (L2193ff) counts surface+husk+flicker+bracehold+undercut+**stratum**;
`REALM_SURFACE_CAP = 32` (L442); local hunt rise capped at 5 nearby, lands 56–66 cells out.
Scar list (strikeMonster, L2474): husk/flicker/bracehold/undercut/**stratum** — a carried
native killed abroad names its native realm in the scar line. **Drops: scar-only for every
kind — there is no drop/loot system in code** (death = BLOCK.SCAR override + log line).

## 3. REALMS (world.js REALMS L86–123; REALM_GEN L883ff)

14 records, all `open:true`; PORTAL_ORDER (game3) = trust, ashfall, logos, willow,
elven, delta, halycon, ni-knight, orchid, plain, nova; workshop (168), blade-guide
(666), jenny-codex (867/539) are NOT in PORTAL_ORDER.

| realm | REALM_GEN | native kind in demo93 |
|---|---|---|
| nova | roll, meadow | flicker (+ wisp & guardian set-pieces) |
| ashfall | ridge, strata period 11, amp 13 | husk |
| ni-knight / logos | terrace step 3 / step 2 | bracehold |
| delta | channel (deltaRiver carve) | undercut |
| trust | ridge, strata period 9, amp 17 | **stratum (new since EE 1461 recon)** |
| **elven** | roll, meadow, **density 0.02 (densest in the world)**, trunk 4, lushT 0.45 | — generic glimmer only |
| orchid | roll, meadow, amp 3, lushT 0.75 (lushest) | — generic only |
| halycon | roll, pale, density 0, amp 2 (flattest lived realm) | — generic only |
| willow | roll, meadow, unique willow canopy, amp 8 | — generic only |
| plain | roll, meadow, amp 1.2 (near-flat) | — generic only |
| workshop / blade-guide | flat / terrace; **monster seeding explicitly guarded out** in _createScroll (L1308ff: `realmId !== "workshop" && realmId !== "blade-guide"`) | — none, by explicit guard |
| jenny-codex | terrace step 2, density 0.005; general law populates it (no seed guard) | — generic only; tune-only, off the realm map |

**Realms with no native kind now: elven, orchid, halycon, willow, plain,
workshop (guarded out), blade-guide (guarded out), jenny-codex.**
Hunting-ground candidates (portal realms): elven, orchid, halycon, willow, plain.
Gummy bears (not monsters — no hp/fight) already list GUMMY_REALMS = nova, elven,
orchid, delta, willow, plain (L738); a separate creature system, does not fill the gap.

## 4. What changed since the EE 1461 (demo91) recon — and its effect on candidate choice

1. **THE STRATUM shipped exactly as designed at EE 1461** (demo92, commit 6773936;
   demo93 is demo92 + the crossHomeToNova engine fix only — no monster changes
   between demo92 and demo93 in the log). It consumed: Trust Fall, the
   stalker-by-nature role, the guard-first lead, stage pair [8,20], base ticks 6,
   and the solitary slot on ridge ground. Trust/stalker/guard-lunge-spit are
   therefore all **claimed** — this is why the EE 1461 Candidate A cannot recur.
2. **The EE 1461 Candidate B (Elven Path pack kind) survives intact, with one
   adjustment:** B proposed actions [guard, spit, lunge]. Stratum took
   [guard, **lunge, spit**] — B's exact sequence [guard, **spit, lunge**] is
   still used by **no kind** (verified against the demo93 MONSTER_ACTIONS table
   above: the six generic sequences are lunge/spit/guard ×2, spit/lunge/brace,
   brace/spit/lunge, spit/guard/lunge, guard/lunge/spit). B's pack membership,
   Elven realm, and 1-in-4 rise are likewise still unclaimed there.
3. Everything else is unchanged from demo91: same verbs (lunge, spit, guard,
   brace; guardian-only shadow-spit/roar; morph as stage event), same snare law
   (SNARE_TICKS 6, SNARE_FACTOR 0.5, husk alone deaf), same pack lists
   (surface/flicker/undercut in both strike-share L2455ff and _noteSeen L2206ff),
   same visibility branches (phase 0 default / phase≠2 husk+bracehold / flicker
   inverted-burst / wisp always), same cap, scar-only drops, same seed guards
   for workshop/blade-guide. No new verb, physics, flee, or water appeared.

## 5. Implemented verbs & reusable mechanics — no-new-verbs check CONFIRMED (demo93)

A new kind using only [lunge/spit/guard/brace] in any order needs zero new verbs.
Reusable without new physics: rise-hash idiom (`hash(seed|kind|sx,sy)%N==0` in
_createScroll's riseKind chain, L1342–1351); hunter or stalker role ternary
(L2350ff); pack membership (add kind to both surface/flicker/undercut lists +
its own `_noteSeen` call-site in the hunt tick, the undercut precedent) or
solitary-by-omission; pace normal / half (husk/bracehold factor) / flicker
burst-stop (kind-branch — not reused here); accel table entry or the 1.0 default
(undercut + stratum precedents); snare normal / deaf (husk) / stop-lengthening
(flicker); visibility phase 0 (default, no branch) / phase≠2 / flicker-inverted;
spit range 9/11 (guardian 12); hp 2/3/4; stage thresholds/names and base ticks
5/6/7 as table values; scar-list membership; cap-list membership; carriable by
default (carryMonster L2377ff excludes only wisp/guardian).
**Lead-position audit (demo93):** lunge-first (surface, flicker), spit-first
(husk, undercut), brace-first (bracehold), guard-first-with-lunge-second
(stratum) are taken. **guard-first-with-spit-second — [guard, spit, lunge] —
is the one remaining unused generic sequence.**
NOT available (rejected for cause, as at EE 1461 and still true in demo93):
gravity-coupled monster (gravity acts on fox/blocks/scrolls, never on monsters,
which move on heightAt ground); fleeing monster (no flee behaviour — hunt modes
are hunt/search/drift-home only); water/river monster (no water medium; delta's
river is a terrain carve); workshop/blade-guide native (seeding guarded out in
code); jenny-codex native (tune-only, off PORTAL_ORDER, terrace duplicate of
bracehold ground).

## 6. Candidate evaluation (only implemented mechanics)

**A — RECOMMENDED: an Elven Path pack kind (guard-led) — the EE 1461 Candidate B,
re-verified against demo93.** Elven Path is the densest ground in the world
(density 0.02 — nearly double the next lived realm — trunk 4, lushT 0.45) and
the last portal realm with a superlative terrain measure that has no native
kind. Three implemented mechanics combine, none of them stratum's:
(1) **Pack by nature in dense canopy** — pack sharing exists (surface/flicker/
undercut) but no *native* pack kind owns a realm: the undercut shares the pack
in Delta's open channel, where the pack is visible; in Elven's density the pack
is the lesson itself — strike one and kin within PACK_SHARE_CELLS 8 answer,
sightings propagate through `_noteSeen`, and the canopy hides how many answered.
(2) **[guard, spit, lunge]** — the last unused generic action sequence; its
guard is the shared guardTicks glance (no frontal-only exception — that stays
bracehold's alone), and unlike stratum's guard→lunge it answers the glance
window with a *ranged* spit, teaching the player to close distance during the
spit beat and strike on the lunge beat. (3) **Hunter, normal pace, phase-0
visibility** — the glimmer's own discipline, so the kind reads as Elven's
glimmer-kin rather than a transplanted special mechanic. Full numbers below.

**B — Viable second: a Willow canopy kind.** Willow has the world's only
willow canopy (REALM_GEN canopy:"willow", trunk 4, amp 8). Same pack/guard-led
shape as A would work mechanically, but willow's density (0.011) is Nova's own
measure and its canopy is dressing, not a ground/density superlative — the pack
lesson lands weaker than in Elven's 0.02 thicket. Held as fallback only.

**C — REJECTED, for cause:** a Halycon fleeing/pale kind (no flee behaviour
exists); an Orchid or Plain re-skin (generic roll/meadow, lushT/amp are
dressing measures — no unclaimed mechanic pairs with them, against the stream's
one-kind-per-distinct-ground pattern: ridge→husk, terrace→bracehold,
channel→undercut, nova→flicker, trust-ridge→stratum); a Workshop/Blade Guide
kind (seeding explicitly guarded out); a Jenny Codex kind (tune-only, off the
realm map, terrace duplicate); any gravity/flee/water kind (§5).

### Recommendation box — A, in the world's terms (for the DESIGN tick to word/name finally)

- **Name:** THE THICKET — a glimmer that learned the thicket of the Elven Path:
  it is never alone in the dense wood, and its kin are nearer than the trees
  let you see. (Kind id: `thicket`.)
- **Realm:** Elven Path only (roll/meadow, density 0.02, trunk 4, lushT 0.45).
- **Shape:** a dark-thing body broken into close vertical strokes like stems in
  a thicket — it reads as one more stem-cluster until it moves; eyes low in the
  stems. No PointLight of its own (the husk owns the low light).
- **Behavior:** hunter only (never stalker — stratum/surface own that);
  **pack kind** — striking one wakes living thickets (and pack kin) within
  PACK_SHARE_CELLS 8, its sightings are told to the pack via `_noteSeen` and
  pack sightings are told to it, cold-trail search on the shared path;
  guard-led fight cycle; shared haunt/disengage/re-engage discipline
  (FAMILIAR_RANGE 24, DISENGAGE_TICKS 10, REENGAGE_TICKS 30) with no exemption.
- **Teaching:** pack discipline under dense canopy — never strike the first
  thicket you see until you know its kin; its opening beat is a guard, so the
  first strike glances — close on the spit beat, strike true on the lunge
  beat; and the flute thins the pack's pace as it thins any hunter's.
- **Drops:** scar-only, exactly as every kind — BLOCK.SCAR override + log line;
  if carried and killed abroad, the scar line names Elven Path (add `thicket`
  to the strikeMonster scar kind list).
- **Numbers:** hp **3** (sword/paw ×3, Lance ×2 — its hardness is its kin, not
  bulk); FIGHT_STAGE_TICKS **[6, 16]** (a pair no kind uses — between the
  glimmer's [4,14] and the bracehold/stratum [8,20]); stage names
  **[Shaded, Canopied, Crowned]** (no collision with any existing stage name);
  MONSTER_ACTIONS **[guard, spit, lunge]**; FIGHT_ACTION_BASE_TICKS **5**
  (interval max(3, 5−stage) = 5/4/3); **spit range 11** (standard, via the
  generic range in _fightTick); spawn **`thicketRises`:
  `hash(seed|thicket|sx,sy) % 4 === 0`** (1-in-4), Elven Path scrolls only, in
  _createScroll's riseKind chain; local hunt rise unchanged (spawns surface
  only — every native kind's precedent); **pack-or-solitary: pack**;
  **snare: normal** (hears the flute, pace ×0.5 while snared; only the husk
  is deaf); pace normal, accel default 1.0 (no MONSTER_ACCEL entry — undercut
  + stratum precedents); **visibility: phase 0 only** (the surface default —
  no kind branch needed); **carriable: yes** (nativeRealmId preserved);
  **cap-counted: yes** (add to _realmSurfaceCount list).

**Hot files (one line):** world.js (REALMS/REALM_GEN read-only; _createScroll riseKind chain L1342–1351 + seed guard L1308, fight tables L510–540, MONSTER_ACCEL L391 (no entry), spawnMonster hp/role L2346–2358, monsterVisible L2391 (no branch), carryMonster L2377, strikeMonster share/scar lists L2455–2475, _fightTick L2488ff, _realmSurfaceCount L2193, _noteSeen recipient list L2206 + hunt-tick call-sites, engage/disengage/local-rise kind lists L1738–1966, snare gate in hunt tick, `thicketRises` beside husk/flicker/bracehold/undercut/stratumRises L3372–3420), game3.js (MONSTER_INTROS/introKindKey L4770–4808, buildMonsterMesh L4616ff incl. eye colour/flare L4653, hurt/morph sound branches L337/L360, rift-carry view lists L7237/L7511), test3.mjs (import list L24 — add `thicketRises` to the SNARE_TICKS line; new per-kind section patterned on undercut/stratum sections, stratum at L6568ff); build3.py untouched.
