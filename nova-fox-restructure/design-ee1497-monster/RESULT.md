# DESIGN recon EE 1497 — new monster grounding in demo95 (read-only)

Evidence class: read-back, hub-side only. Hub: aletheia-core (100.88.154.1, wbic16) via
`~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash -s < script`.
Scripts + verbatim output in this dir: `hub-recon.sh`→`recon.out` (1884 lines),
`hub-recon2.sh`→`recon2.out` (840 lines). Nothing edited, built, tested, staged,
pushed or triggered hub-side; DEV-LOOP-LOG.md not modified; no game code touched.
Snapshot: Sun 2026-11-29 06:26 CST (hub clock read EE 1496 by formula at 06:26:08 CST;
this is the EE 1497 DESIGN tick per the EE 1496 HARVEST+CHOOSE entry in DEV-LOOP-LOG.md,
which chose "a new monster type (monster stream)" and named this tick DESIGN).
Files: builds/demo95/world.js 4813 lines, game3.js 13268, test3.mjs 10726, build3.py 562.
Context: EE 1496 chose a new monster (monster stream), following THE BRACEHOLD
(EE 1408–1414), THE UNDERCUT (EE 1430–1440), THE STRATUM (EE 1461–1467) and
THE THICKET (EE 1481–1487, shipped EE 1487 in demo94).
Rulings preserved: the Lance stays unruled/dormant, token parameters (n)/(o) keep
draft behavior, price is $6 via Gumroad only.
Forbidden re-proposals honoured: surface/glimmer, flicker, husk, bracehold, undercut,
stratum, thicket, guardian, wisp — none re-proposed below.

## 1. Hub state — matches expectation exactly

- HEAD == origin/exo == ls-remote exo == `22f0e0ac5a1eb22bbf8cf9b61c479067d8c43461`
  ("demo95: stamp NF_SHIP_EE:1494"), branch `exo`, fetch exit 0. Log-4: 22f0e0a /
  f4afc59 (demo95 classifyStroke seam fix, EE 1491) / b658c76 (demo94 stamp
  NF_SHIP_EE:1487) / 1593c00 (demo94: THE THICKET, unit 1683/0).
- Tracked dirty: **0**. Untracked (known): builds/demo28/, demo74/, demo75/,
  demo76/, hub-verify-ee1080-readonly.sh.
- demo95/index.html sha256 `4e5a596c6ca51efc95f2cc78a38ace967e4263882216de310575a137d085a168`,
  exactly 1 × `NF_SHIP_EE:1494`.
- Highest tree in ~/nf-repo/builds/: **demo95**; **demo96 does NOT exist**
  (`ls builds/demo96` → No such file or directory — the EE 1494 consumer used
  demo96 only as a removed gate copy) → **next free tree = demo96**.
- REBASE-NEEDED in top-level *.md: **0 total** (BUILD-QUEUE 0, JOY-BANTER-DRAFT-EMISE 0,
  JOY-BANTER 0, MR-ENTRY 0, README 0).
- Jenkins `nova-fox-e2e` (read-only REST as builders, token loaded hub-side from
  /root/ldap-credentials.txt via sudo, never printed; base http://100.88.154.1:8080):
  **lastBuild #97, result SUCCESS, building false** — matches the EE 1494 consumer
  record. (The job-level tree query returned non-JSON and failed parsing; the direct
  lastBuild query succeeded and is the evidence. Nothing was triggered.)

## 2. Existing cast (demo95, world.js unless noted)

Fight-clock tables at world.js L510–543 (verbatim in recon.out):

```
FIGHT_STAGE_TICKS  surface [4,14]  husk [12,28]  flicker [5,15]  bracehold [8,20]
                   undercut [4,14]  stratum [8,20]  thicket [6,16]  guardian [10,24]  wisp []
FIGHT_STAGE_NAMES  surface [Glimpse-true,Kindled,Unbound]  husk [Banked,Cracked,Molten]
                   flicker [Still,Stirred,Alight]  bracehold [Settled,Rooted,Entrenched]
                   undercut [Scored,Carved,Hollowed]  stratum [Layered,Faulted,Sheer]
                   thicket [Shaded,Canopied,Crowned]  guardian [Keeper,Woken,Heart-Bared]  wisp [Pale]
MONSTER_ACTIONS    surface [lunge,spit,guard]  husk [spit,lunge,brace]
                   flicker [lunge,spit,guard]  bracehold [brace,spit,lunge]
                   undercut [spit,guard,lunge]  stratum [guard,lunge,spit]
                   thicket [guard,spit,lunge]  guardian [shadow-spit,roar]  wisp []
FIGHT_ACTION_BASE_TICKS  surface 5, husk 7, flicker 5, bracehold 6, undercut 5, stratum 6, thicket 5, guardian 6, wisp 0
MONSTER_ACCEL (L391)   surface 1.0, flicker 2.0, husk 0.5, bracehold 0.5, guardian 1.0
                       — undercut, stratum AND thicket have no entry → `?? 1.0` default
```

| kind | name (game3 MONSTER_INTROS L4791ff) | native realm(s) | hp (spawnMonster ~L2352) | role (~L2356ff) | spawn rule | traits |
|---|---|---|---|---|---|---|
| surface | THE GLIMMER | every realm (generic + local hunt rise — local rise spawns `"surface"` only) | 3 | hunter, or **stalker 1-in-3** (`hash(role\|seq)%3==0`) | default rise kind | **pack**: strike-share + `_noteSeen` (lists: surface/flicker/undercut/thicket); visible phase 0 only; normal pace; snare-able; carriable; cap-counted |
| flicker | THE FLICKER | Nova Prime only | 2 | hunter only | `flickerRises`: `hash(seed\|flicker\|sx,sy)%5==0` (1-in-5) | burst 3 / stop 6 (snared stop 10), double pace in burst transit; visibility inverted while bursting; pack shares; accel 2.0; carriable; cap-counted |
| husk | THE CINDER HUSK | Ashfall only | 4 | hunter only | `huskRises`: `%4==0` (1-in-4, L3379) | **solitary**; **deaf to snare**; half pace + accel 0.5; spit range **9** (others 11); visible phase≠2; carriable; cap-counted |
| bracehold | THE BRACEHOLD | Ni-Knight + Logos Prime (terrace) | 4 | hunter only | `braceholdRises`: `%4==0` | half pace, snared ×0.25; accel 0.5; brace glance **frontal-only** (rear-arc exception — its alone, strikeMonster ~L2427); de-facto solitary; visible phase≠2; carriable; cap-counted |
| undercut | THE UNDERCUT | Delta Wood only (channel) | 3 | hunter only | `undercutRises`: `%4==0` | **pack** (strike-share + own `_noteSeen` call-site); normal pace; no accel entry (1.0); snare-able; visible phase 0; carriable; cap-counted. Shipped EE 1440 |
| stratum | THE STRATUM | Trust Fall only (ridge, strata period 9, amp 17) | 3 | **stalker only** | `stratumRises`: `%4==0` (1-in-4, L3425), riseKind chain L1345ff | **solitary**; guard-led [guard,lunge,spit] base 6, shared guard glance (rear strikes glance too); normal pace, no accel entry; snare normal; visible phase 0; carriable; cap-counted. Shipped EE 1467 |
| thicket | THE THICKET | **Elven Path only** (roll/meadow, density 0.02, trunk 4, lushT 0.45) | 3 | hunter only | `thicketRises`: `hash(seed\|thicket\|sx,sy)%4==0` (1-in-4, L3432), riseKind chain L1353 | **pack** (strike-share list L2458 + `_noteSeen` recipient list L2217 + own call-site L1885); [guard,spit,lunge] base 5, stages [6,16]; normal pace, no accel entry; snare normal; visible phase 0; carriable; cap-counted. Shipped EE 1487 (demo94) |
| guardian | THE KEEPER OF THE DEEP ROOM | Dungeon / Unexpected Hall, Nova — fixed set-piece | **30** | boss state machine | spawned once at scroll creation | [shadow-spit,roar] / 6, shadow-spit range 12, dmg base 2; Heart gate; NOT carriable, NOT cap-counted |
| wisp | THE TRAINING WISP | Nova set-piece (game3 spawn) | 2 | none — never moves/hunts | set once by the view | [] / 0; always visible; NOT carriable, NOT cap-counted |

Cap: `_realmSurfaceCount` (L2202) counts surface+husk+flicker+bracehold+undercut+
stratum+**thicket**; `REALM_SURFACE_CAP = 32` (L442); local hunt rise capped at 5
nearby, lands 56–66 cells out.
Scar list (strikeMonster, L2481): husk/flicker/bracehold/undercut/stratum/**thicket** —
a carried native killed abroad names its native realm in the scar line. **Drops:
scar-only for every kind — there is no drop/loot system in code** (death = BLOCK.SCAR
override + log line).

## 3. REALMS (world.js REALMS L86–123; REALM_GEN L886ff)

14 records, all `open:true`; PORTAL_ORDER (game3 L10231) = trust, ashfall, logos,
willow, elven, delta, halycon, ni-knight, orchid, plain, nova; workshop (168),
blade-guide (666), jenny-codex (867/539) are NOT in PORTAL_ORDER.

| realm | REALM_GEN | native kind in demo95 |
|---|---|---|
| nova | roll, meadow | flicker (+ wisp & guardian set-pieces) |
| ashfall | ridge, strata period 11, amp 13 | husk |
| ni-knight / logos | terrace step 3 / step 2 | bracehold |
| delta | channel (deltaRiver carve) | undercut |
| trust | ridge, strata period 9, amp 17 | stratum |
| elven | roll, meadow, density 0.02 (densest), trunk 4, lushT 0.45 | **thicket (new since EE 1481 recon)** |
| **willow** | roll, meadow, **unique willow canopy**, trunk 4, **amp 8 (largest roll amp)**, density 0.011, lushT 0.55 | — generic glimmer only |
| orchid | roll, meadow, amp 3, lushT 0.75 (lushest), density 0.005 | — generic only |
| halycon | roll, pale, density 0, amp 2 (flattest lived realm) | — generic only |
| plain | roll, meadow, amp 1.2 (near-flat), density 0.003 | — generic only |
| workshop / blade-guide | flat / terrace; **monster seeding explicitly guarded out** in _createScroll (L1316: `realmId !== "workshop" && realmId !== "blade-guide"`) | — none, by explicit guard |
| jenny-codex | terrace step 2, density 0.005; general law populates it (no seed guard) | — generic only; tune-only, off the realm map |

**Realms with no native kind now: orchid, halycon, willow, plain,
workshop (guarded out), blade-guide (guarded out), jenny-codex.**
Hunting-ground candidates (portal realms): orchid, halycon, willow, plain.
Gummy bears (not monsters — no hp/fight) already list GUMMY_REALMS = nova, elven,
orchid, delta, willow, plain (L741); a separate creature system, does not fill the gap.

## 4. What changed since the EE 1481 (demo93) recon

1. **THE THICKET shipped exactly as designed at EE 1481** (demo94, commit 1593c00;
   stamp b658c76, EE 1487). It consumed: Elven Path, the pack-native slot, the
   **[guard, spit, lunge] sequence — the last unused guard-led generic sequence**,
   stage pair [6,16] / names [Shaded, Canopied, Crowned], base ticks 5, and the
   fourth pack-list seat (strike-share L2458, `_noteSeen` recipients L2217,
   call-site L1885). **Consequence: the EE 1481 Candidate B (Willow pack kind,
   [guard, spit, lunge]) is dead as designed** — its sequence, pack shape and
   base ticks are now the thicket's. Any Willow kind must be a different
   combination (§6).
2. **demo95 = the classifyStroke closing-segment seam fix (engine stream)**,
   shipped EE 1494 (stamp 22f0e0a): cyclic corner walk in game3.js classifyStroke —
   firstDir captured, forced closing sample, seam turn counted; 14 new unit seam
   pins; unit 1697/0, Jenkins #96/#97 265/0. **No monster-table, spawn, hunt or
   fight code changed** — the cast above is demo94's cast verbatim; only the
   gesture engine moved.
3. Everything else is unchanged from demo93: same verbs (lunge, spit, guard,
   brace; guardian-only shadow-spit/roar; morph as stage event), same snare law
   (SNARE_TICKS 6, SNARE_FACTOR 0.5, husk alone deaf, bracehold alone ×0.25),
   same visibility branches, same cap, scar-only drops, same seed guards.
   No new verb, physics, flee, or water appeared.

## 5. Unused-mechanic audit (demo95, verbatim tables above)

**Action sequences.** All 6 permutations of [lunge, spit, guard]:
`[lunge,spit,guard]` surface+flicker · `[spit,guard,lunge]` undercut ·
`[guard,lunge,spit]` stratum · `[guard,spit,lunge]` thicket ·
**`[lunge,guard,spit]` UNUSED** · **`[spit,lunge,guard]` UNUSED**.
Brace-containing triples (18 permutations of brace + two of lunge/spit/guard):
only `[spit,lunge,brace]` (husk) and `[brace,spit,lunge]` (bracehold) are used —
but every brace-led or brace-second sequence borrows the bracehold's/husk's
identity verb; the audit's clean finds are the two brace-free permutations above.
Guardian-only [shadow-spit, roar] is not available to a generic kind.

**Stage-tick pairs used:** [4,14]×2, [5,15], [6,16], [8,20]×2, [10,24], [12,28].
**Unused pairs** in the established grain: **[7,18]**, [7,17], [6,18], [9,22],
[10,20] — [7,18] sits cleanly between thicket's [6,16] and bracehold/stratum's
[8,20]. Stage names: all 26 in use are listed in §2; any new triple must not
collide (the recommendation's [Hung, Loosed, Fallen] does not).

**Base ticks used:** 5 (×4 kinds), 6 (×3), 7 (husk alone), 0 (wisp). No unused
value exists in the 5–7 grain — a new kind reuses one; **6** pairs with the
recommendation (interval max(3, 6−stage) = 6/5/4).

**HP used:** 2 (flicker, wisp), 3 (×4), 4 (husk, bracehold — both solitary,
both half-pace), 30 (guardian). No unused value in the established 2–4 grain;
**hp 4 has never been paired with normal pace or with a fast accel** — noted,
not used below (the recommendation keeps hp 3; its hardness is tempo + range).

**Spit ranges (in `_fightTick`):** 11 standard, **9 husk alone**, 12 guardian
(shadow-spit). Range is a kind-keyed ternary (`kind === "husk" ? 9 : 11`) —
extending it to a second kind is the same one-branch pattern as every other
kind branch. **A non-husk kind with spit range 9 is an unclaimed pairing.**

**Rise moduli used:** %4 (husk, bracehold, undercut, stratum, thicket),
%5 (flicker alone). %3 and %6 are unused, but both were considered and set
aside: %3 would make a realm's native share denser than any precedent with no
design need, and %5's rarity is the flicker's own identity. The recommendation
keeps the standard **%4**.

**Accel (MONSTER_ACCEL L391):** 1.0 (surface, guardian + the `?? 1.0` default
kinds), **2.0 flicker alone**, 0.5 (husk, bracehold — both also half-pace by
the hunt-tick pace branches). **Accel 2.0 has never existed without the
flicker's burst/stop clock and inverted visibility** — a kind that spools at
2.0 with ordinary continuous movement is an unclaimed pairing (a table entry
only; `monsterAccelFor` already reads the table).

**Pace factors (hunt tick L1871ff):** normal (×1), half-by-nature (husk,
bracehold — kind branches), flicker burst transit ×2. **Visibility:**
phase 0 (default — surface, undercut, stratum, thicket), phase≠2 (husk,
bracehold), flicker inverted-while-bursting, always (wisp) — every branch is
claimed; the recommendation takes the default, needing no branch.
**Snare:** normal (×0.5 pace), deaf (husk alone), ×0.25 composed (bracehold
alone), stop-lengthening (flicker alone) — all claimed individually.
**Flicker burst-stop reuse:** the burst 3 / stop 6 clock (FLICKER_BURST_TICKS /
FLICKER_STOP_TICKS L3387ff, `_flickerClock` record fields) is kind-branched in
the hunt tick; reusing it for a second kind is new kind-branch code, not a new
verb — available in principle, but it is the flicker's whole identity, and a
second burst kind would dilute the cast's clearest tempo lesson. Not used.
**Brace frontal-only:** bracehold's alone (rear-arc exception); the shared
guard/brace glance (guardTicks 3, rear strikes glance too — pinned for stratum
and thicket in test3) is the reusable form. Not used below (the recommendation's
guard is the shared glance, second in its cycle).

NOT available (rejected for cause, still true in demo95): gravity-coupled
monster (gravity acts on fox/blocks/scrolls, never on monsters); fleeing
monster (no flee behaviour — hunt modes are hunt/search/drift-home only);
water/river monster (no water medium); workshop/blade-guide native (seeding
guarded out in code); jenny-codex native (tune-only, off PORTAL_ORDER).

## 6. Candidate evaluation (only implemented mechanics)

**A — RECOMMENDED: a Best Willow kind on the fast-spool / short-spit pairing.**
Willow is the strongest remaining realm: the world's only willow canopy
(REALM_GEN canopy:"willow"), trunk 4 (shared only with elven), and amp 8 —
the largest roll amp of any lived realm. Three implemented mechanics, each
owned today by exactly one other kind and never combined, form its identity:
(1) **[lunge, guard, spit]** — one of only two unused brace-free permutations
(§5), and the only unused one that *leads with the lunge*: every existing
lunge-led kind is [lunge,spit,guard] (surface/flicker), so a lunge-led cycle
whose second beat is a guard is a new fight shape — it closes first, then
covers, then spits. (2) **Spit range 9** — the husk's short range on a kind
that is not slow, not solitary-by-bulk and not deaf: standing at 10–11 cells
is spit-safe against it in a way it never is against the standard 11, a
readable range lesson. (3) **MONSTER_ACCEL 2.0 without the burst clock** —
the flicker's spool on a continuously-moving hunter: it reaches its (normal,
capped) pace twice as fast as a glimmer, so it is *on* the fox sooner after
every turn and disengage, while its top pace stays the shared ceiling.
Solitary by omission (stratum/husk precedent) — under the willow canopy a
pack would repeat the thicket's lesson one realm later. Full numbers below.

**B — Viable second: an Orchid Flow kind on the other unused permutation.**
[spit, lunge, guard] is genuinely unused, and orchid is the lushest realm
(lushT 0.75). But spit-first is already the undercut's and husk's lead
identity, orchid's measures (amp 3, density 0.005) are mid-table on every
axis, and no second mechanic pairs with it as cleanly as willow's range +
spool pairing. Held as fallback only.

**C — REJECTED, for cause:** a Halycon fleeing/pale kind (no flee behaviour
exists — §5); a Plain View kind (amp 1.2 near-flat, density 0.003 — no
superlative on any axis and no unclaimed mechanic left that pairs with
flatness; a kind there would be the dressing-only re-skin prior recons
rejected); a second burst/stop kind in any realm (dilutes the flicker's
tempo identity — §5); a brace-variant kind (every brace sequence borrows
the bracehold's or husk's identity verb, and the frontal-only exception
stays the bracehold's alone); a Workshop/Blade Guide kind (seeding
explicitly guarded out); a Jenny Codex kind (tune-only, off the realm map,
terrace duplicate); any gravity/flee/water kind (§5).

### Recommendation box — A, in the world's terms (for the DESIGN tick to word/name finally)

- **Name:** THE WITHE — a glimmer that learned the willow: it hangs in the
  long strands of Best Willow and comes down them fast; its spit falls
  short, but it is already close when it spits. (Kind id: `withe`.)
  (A *withe* is a willow shoot — the flexible strand the tree is named by.)
- **Realm:** Best Willow only (roll/meadow, willow canopy, trunk 4, amp 8,
  density 0.011, lushT 0.55).
- **Shape:** a dark-thing body drawn out into long hanging strands like
  willow withes — it reads as one more strand-curtain until it moves;
  eyes low in the strands. No PointLight of its own (the husk owns the
  low light).
- **Behavior:** hunter only (never stalker — stratum/surface own that);
  **solitary** (in neither pack list — no strike-share, no `_noteSeen`
  either way); lunge-led fight cycle; fast spool (accel 2.0) under the
  shared speed ceiling and PURSUIT_CAP; shared haunt/disengage/re-engage
  discipline (FAMILIAR_RANGE 24, DISENGAGE_TICKS 10, REENGAGE_TICKS 30)
  with no exemption.
- **Teaching:** the range-and-tempo lesson — it is on you faster than its
  pace promises (accel 2.0), so break its heading early; its spit falls
  short (range 9), so the 10–11-cell band that is dangerous against every
  other spitter is safe footing against the withe; and its cycle lunges
  first and guards second — never spend your strike on its guard beat;
  strike on the spit beat, when it is committed and close.
- **Drops:** scar-only, exactly as every kind — BLOCK.SCAR override + log
  line; if carried and killed abroad, the scar line names Best Willow
  (add `withe` to the strikeMonster scar kind list).
- **Numbers:** hp **3** (sword/paw ×3, Lance ×2 — its hardness is its
  tempo, not bulk); FIGHT_STAGE_TICKS **[7, 18]** (a pair no kind uses —
  between thicket's [6,16] and bracehold/stratum's [8,20]); stage names
  **[Hung, Loosed, Fallen]** (no collision with any existing stage name);
  MONSTER_ACTIONS **[lunge, guard, spit]** (one of the two unused
  brace-free permutations, and the only unused lunge-led one);
  FIGHT_ACTION_BASE_TICKS **6** (interval max(3, 6−stage) = 6/5/4);
  **spit range 9** (the husk's short range — extend the `_fightTick`
  range ternary to `husk || withe`); spawn **`witheRises`:
  `hash(seed|withe|sx,sy) % 4 === 0`** (1-in-4, the standard native
  modulus), Best Willow scrolls only, in _createScroll's riseKind chain;
  local hunt rise unchanged (spawns surface only — every native kind's
  precedent); **pack-or-solitary: solitary**; **snare: normal** (hears
  the flute, pace ×0.5 while snared; only the husk is deaf);
  pace normal (no hunt-tick pace branch), **accel 2.0** (add the
  MONSTER_ACCEL entry — the flicker's spool value, without its burst
  clock); **visibility: phase 0 only** (the surface default — no kind
  branch needed); **carriable: yes** (nativeRealmId preserved);
  **cap-counted: yes** (add to _realmSurfaceCount list).

**Hot files (one line):** world.js (REALMS/REALM_GEN read-only; _createScroll seed guard L1316 + riseKind chain L1345–1357, fight tables L510–543, MONSTER_ACCEL L391 (add `withe: 2.0`), spawnMonster hp/role L2352–2364, monsterVisible L2398 (no branch), carryMonster (no change), strikeMonster glance/scar lists L2425–2485, _fightTick L2494ff (spit-range ternary), _realmSurfaceCount L2202, hunt-tick kind lists L1743–1972 (engage/disengage/local-rise; NO _noteSeen call-site — solitary), snare gate in hunt tick (no branch), `witheRises` beside husk/flicker/bracehold/undercut/stratum/thicketRises L3379–3434), game3.js (MONSTER_INTROS/introKindKey L4791–4831, buildMonsterMesh L4616ff incl. eye colour/flare L4657 and the thicket branch L4760 as pattern, hurt/morph sound branches L341/L364, rift-carry view lists L7260/L7534), test3.mjs (import list L24 — add `witheRises` to the SNARE_TICKS line; new per-kind section patterned on the thicket section L6815–7033); build3.py untouched.
