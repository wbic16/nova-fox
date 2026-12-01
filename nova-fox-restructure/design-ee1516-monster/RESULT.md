# DESIGN recon EE 1516 — new monster grounding in demo97 (read-only)

Evidence class: read-back, hub-side only. Hub: aletheia-core (100.88.154.1, wbic16) via
fleet-ssh.sh; scripts scp'd to /tmp and invoked by bare path. Scripts + verbatim output
in this dir: `hub-recon.sh`→`recon.out` (1498 lines), `hub-recon2.sh`→`recon2.out`
(659 lines), `hub-recon3.sh`→`recon3.out` (747 lines), `run-hub.sh`. Nothing edited,
built, tested, staged, pushed, merged, stamped or triggered hub-side; DEV-LOOP-LOG.md
not modified; no game code touched. Snapshot: Sun 2026-11-29 08:47 CST — hub EE formula
reads **1516** (recon.out head), agreeing with the sequential tick label.
Context: EE 1515 HARVEST+CHOOSE chose a new monster type (monster stream), following
THE STRATUM (EE 1461), THE THICKET (EE 1481), THE WITHE (EE 1497) and THE BLOOM
(EE 1507, shipped EE 1513 in demo97).
Rulings preserved: the Lance stays unruled/dormant, token parameters (n)/(o) keep
draft behavior, price is $6 via Gumroad only.
Files: builds/demo97/world.js (4840 lines), game3.js (13318), test3.mjs (11173).

## 1. Recon verdicts — hub state verified; one item not readily available

- HEAD == origin/exo == ls-remote exo == `97d43ad9e7f92dd8f9e55dd5b453d48e41289b9a`
  ("demo97: stamp NF_SHIP_EE:1513"), branch `exo`, fetch exit 0. Log: 97d43ad /
  fc375ad (demo97: THE BLOOM, unit 1775/0) / 8d9d5c8 (demo96 stamp EE 1504).
  This is exactly the head EE 1515 named.
- Tracked dirty: **0** (untracked known only: builds/demo28/, demo74/, demo75/,
  demo76/, hub-verify-ee1080-readonly.sh).
- REBASE-NEEDED in top-level *.md in ~/nf-repo: **total 0** (BUILD-QUEUE 0,
  JOY-BANTER-DRAFT-EMISE 0, JOY-BANTER 0, MR-ENTRY 0, README 0).
- demo97/index.html: exactly **1 × NF_SHIP_EE:1513**; sha256
  `662f7fa0e98c8a11c4d6ed60f006e749fc939fd46dffc9b54eb1507627f13d8e`, 6,270,275 bytes.
- Highest tree: **demo97**; **demo98 absent** (`ls builds/demo98` → No such file or
  directory, recon.out) → next free tree = demo98.
- Jenkins nova-fox-e2e lastBuild: **NOT verified this tick.** ~/hub-japi.sh exists
  hub-side but is configured for job `nova-fox-e2e-p2dig-probe` (not nova-fox-e2e)
  and the read-only GET attempt returned an unparseable/empty body ("Expecting
  value: line 1 column 1", recon2.out / recon3.out tail). Nothing was triggered.
  The last Jenkins result in the pipeline record is #102 SUCCESS (EE 1511–1513
  consumer gates, DEV-LOOP-LOG) — cited as log record, not as this tick's evidence.

## 2. Existing cast (demo97, world.js unless noted)

Fight-clock tables, world.js L510–549 (verbatim in recon3.out):

```
FIGHT_STAGE_TICKS  surface [4,14]  husk [12,28]  flicker [5,15]  bracehold [8,20]
                   undercut [4,14]  stratum [8,20]  thicket [6,16]  withe [7,18]
                   bloom [9,22]  guardian [10,24]  wisp []
FIGHT_STAGE_NAMES  surface [Glimpse-true,Kindled,Unbound]  husk [Banked,Cracked,Molten]
                   flicker [Still,Stirred,Alight]  bracehold [Settled,Rooted,Entrenched]
                   undercut [Scored,Carved,Hollowed]  stratum [Layered,Faulted,Sheer]
                   thicket [Shaded,Canopied,Crowned]  withe [Hung,Loosed,Fallen]
                   bloom [Budded,Bloomed,Overblown]  guardian [Keeper,Woken,Heart-Bared]
                   wisp [Pale]
MONSTER_ACTIONS    surface [lunge,spit,guard]  husk [spit,lunge,brace]
                   flicker [lunge,spit,guard]  bracehold [brace,spit,lunge]
                   undercut [spit,guard,lunge]  stratum [guard,lunge,spit]
                   thicket [guard,spit,lunge]  withe [lunge,guard,spit]
                   bloom [spit,lunge,guard]  guardian [shadow-spit,roar]  wisp []
FIGHT_ACTION_BASE_TICKS  surface 5, husk 7, flicker 5, bracehold 6, undercut 5,
                   stratum 6, thicket 5, withe 6, bloom 6, guardian 6, wisp 0   (L549)
MONSTER_ACCEL (L391)  surface 1.0, flicker 2.0, husk 0.5, bracehold 0.5,
                   guardian 1.0, withe 2.0 — undercut/stratum/thicket/bloom: no entry → 1.0
```

| kind | name | native realm(s) | hp (spawnMonster L2362) | role | spawn rule | traits |
|---|---|---|---|---|---|---|
| surface | THE GLIMMER | every realm (generic + local hunt rise, surface only) | 3 | hunter, or stalker 1-in-3 | default rise kind | pack (strike-share + `_noteSeen`); phase 0 only; accel 1.0; snare normal; carriable; cap-counted |
| flicker | THE FLICKER | Nova Prime only | 2 | hunter | `flickerRises` %5 (1-in-5) | burst 3 / stop 6 clock; visibility inverted while bursting; pack; accel 2.0; carriable; cap-counted |
| husk | THE CINDER HUSK | Ashfall only | 4 | hunter | `huskRises` %4 (L3392) | solitary; snare-deaf; half pace, accel 0.5; spit range 9; visible phase≠2; own PointLight; carriable; cap-counted |
| bracehold | THE BRACEHOLD | Ni-Knight + Logos (terrace) | 4 | hunter | `braceholdRises` %4 (L3424) | half pace, snared ×0.25 composed; accel 0.5; brace glance frontal-only (its alone); de-facto solitary; visible phase≠2; carriable; cap-counted |
| undercut | THE UNDERCUT | Delta Wood (channel) | 3 | hunter | `undercutRises` %4 (L3431) | pack; [spit,guard,lunge] base 5; spit 11; no accel entry; snare normal; phase 0; carriable; cap-counted |
| stratum | THE STRATUM | Trust Fall (ridge, strata period 9, amp 17) | 3 | stalker only | `stratumRises` %4 (L3438) | solitary; [guard,lunge,spit] base 6; spit 11; snare normal; phase 0; carriable; cap-counted |
| thicket | THE THICKET | Elven Path (density 0.02 densest, trunk 4, lushT 0.45) | 3 | hunter | `thicketRises` %4 (L3445) | pack; [guard,spit,lunge] base 5; stages [6,16]; spit 11; snare normal; phase 0; carriable; cap-counted |
| withe | THE WITHE | Best Willow (canopy "willow", trunk 4, amp 8) | 3 | hunter | `witheRises` %4 (L3452) | solitary; [lunge,guard,spit] base 6; stages [7,18]; accel 2.0, NO burst clock; spit range 9; snare normal; phase 0; carriable; cap-counted. Shipped EE 1504 |
| bloom | THE BLOOM | Orchid Flow (lushT 0.75, lushest) | 3 | hunter | `bloomRises` %4 (L3459), riseKind chain L1363–1364 | solitary; [spit,lunge,guard] base 6; stages [9,22] Budded/Bloomed/Overblown; accel default 1.0 (no entry); spit range 11 (ternary NOT extended); visible phase≠2 at normal pace; snare normal; carriable; cap-counted. Shipped EE 1513 |
| guardian | THE KEEPER | Dungeon/Hall, Nova — set-piece | 30 | boss state machine | spawned once at scroll creation | [shadow-spit,roar] base 6, shadow-spit range 12; Heart gate; NOT carriable, NOT cap-counted |
| wisp | TRAINING WISP | Nova set-piece | 2 | none — never hunts | set by the view | [] / 0; always visible; NOT carriable, NOT cap-counted |

Shared discipline for every hunting kind (kind lists at world.js L1753, L1766,
L1799, L1951, L1982, L2212, L2270 — all now include bloom): FAMILIAR_RANGE 24,
DISENGAGE_TICKS 10, REENGAGE_TICKS 30, PURSUIT_CAP 2 cells, strike arc ±60°,
turn cap 25°/tick, accel-bounded movement (F-GAME-51). Cap: `_realmSurfaceCount`
(L2212) counts surface+husk+flicker+bracehold+undercut+stratum+thicket+withe+bloom
toward REALM_SURFACE_CAP 32. Scar list (strikeMonster L2492–2496) names the native
realm for husk/bracehold/undercut/stratum/thicket/withe/bloom carried kills
(flicker is the fall-through name in that ternary).
**Drops: scar-only for every kind — no drop/loot system exists in code**
(death = BLOCK.SCAR override + log line). Snare law: SNARE_TICKS 6,
SNARE_FACTOR 0.5; husk alone deaf, bracehold alone ×0.25 composed, flicker alone
stop-lengthened. Pace branches (hunt tick, recon3.out): husk half-by-nature,
bracehold half and halved again when snared; all other kinds normal, snared ×0.5.
Pack seats (strike-share / `_noteSeen`, hunt tick): surface and flicker call
`_noteSeen` at the site shown in recon3.out; undercut/thicket pack membership is
by their EE 1481/EE 1430 precedents in the same lists. Solitary kinds are in
neither list.
Visibility (monsterVisible, world.js L2410ff, verbatim in recon3.out): wisp
always; engaged always; husk phase≠2; bracehold phase≠2; **bloom phase≠2**;
flicker inverted while bursting (phase 2 only while bursting, otherwise shown);
default phase 0 only.

**Remaining realms with no native kind** (REALMS L86–123; REALM_GEN L900ff,
verbatim in recon.out/recon3.out): **halycon, plain** (portal realms, PORTAL_ORDER
game3.js L10281–10282: trust, ashfall, logos, willow, elven, delta, halycon,
ni-knight, orchid, plain, nova) — workshop (guarded out in seeding) and
blade-guide (guarded out) and jenny-codex (tune-only, off PORTAL_ORDER) excluded
for cause, as before.
- halycon / Halycon Vector: roll, base 12, amp 2, amp2 1, s1 34, s2 10,
  density 0, trunk 3, canopy "none", mix "pale". No lushT/dryT at all.
- plain / Plain View: roll, base 12, **amp 1.2 / amp2 0.6 — the flattest portal
  realm** (halycon amp 2 is next; only the guarded workshop at amp 0 is flatter),
  **s1 40 / s2 12 — the widest wavelength in REALM_GEN**, density 0.003,
  trunk 3, canopy "oak", mix "meadow", lushT 0.62, **dryT 0.80 — the driest
  meadow in the world** (every other meadow record is dryT 0.66). Plain is also
  a GUMMY_REALMS realm (world.js, recon2.out) — a separate creature system
  (no hp/fight), which does not fill the native-kind gap — and test3.mjs's P-3
  section already treats "a level run in the plains" as the realm's defining
  test (recon3.out tail: `check("P-3: found a level run in the plains", …)`).

## 3. Unused-mechanic audit (demo97)

**Action sequences — the brace-free space is now EXHAUSTED (verified).** All 6
permutations of [lunge, spit, guard] are used: `[lunge,spit,guard]` surface+flicker ·
`[spit,guard,lunge]` undercut · `[guard,lunge,spit]` stratum · `[guard,spit,lunge]`
thicket · `[lunge,guard,spit]` withe · `[spit,lunge,guard]` bloom. The task's
expectation is confirmed in code: BLOOM took the last one. **Any new kind must
either reuse a brace-free permutation (precedent: surface and flicker already
share one) or take a brace permutation.** Brace-containing triples: only
`[spit,lunge,brace]` (husk) and `[brace,spit,lunge]` (bracehold) are used of 18 —
but every remaining brace sequence borrows the husk's or bracehold's identity
verb, and the frontal-only brace exception is bracehold's alone (see Rejected).
Guardian-only [shadow-spit, roar] is not available to a generic kind.

**Stage-tick pairs used:** [4,14]×2, [5,15], [6,16], [7,18], [8,20]×2, [9,22],
[10,24], [12,28]. **Unused pairs in the established grain: [7,17], [6,18],
[10,20]** — [9,22] is now consumed by bloom and no longer available. Stage
names: all 32 in use are listed in §2; the design's [Flat, Level, Crossed]
collides with none.

**Base ticks used:** 5 (×4), 6 (×5 incl. guardian and bloom), 7 (husk alone),
0 (wisp). No unused value exists in the 5–7 grain — a new kind reuses one.

**HP used:** 2 (flicker, wisp), 3 (×6), 4 (husk, bracehold), 30 (guardian).
No unused value in the 2–4 grain; a new kind reuses one.

**Spit ranges (_fightTick ternary, world.js — verbatim in recon.out/recon3.out):**
12 guardian (shadow-spit), **9 husk+withe**, 11 standard for every other spitter
(bloom took the standard 11 and the ternary was explicitly NOT extended for it).
No unused range value; a new kind takes 11, or shares 9 by extending the
ternary on the withe precedent (withe's build extended it for exactly this).

**Rise moduli used:** %4 (husk, bracehold, undercut, stratum, thicket, withe,
bloom), %5 (flicker alone). %3/%6 unused but set aside at EE 1497 for cause
(%3 denser than any precedent with no design need; %5's rarity is the
flicker's identity) — the standard %4 stands.

**Accel (MONSTER_ACCEL L391):** 1.0, 2.0 (flicker + withe), 0.5 (husk,
bracehold). No unused value; a third 2.0 or a third 0.5 erases its signal.

**Visibility branches:** phase 0 (default — surface, undercut, stratum,
thicket, withe), phase≠2 (husk, bracehold, **bloom — the normal-pace/hp-3
pairing EE 1507 claimed is now consumed**), flicker inverted-while-bursting,
wisp always. Remaining unclaimed visibility pairings are combinations, not
branches: phase≠2 has never been paired with a stalker or with a pack kind;
phase 0 has been paired with everything except a short-range (9) stalker.

**Roles:** hunter (every native kind except stratum), stalker (stratum alone
as a native kind; surface is stalker only 1-in-3 by hash). **A stalker-only
native kind outside Trust Fall is unclaimed.** Pack seats: surface, flicker,
undercut, thicket. Solitary: husk, bracehold, stratum, withe, bloom.

**The one genuinely new pairing left in the existing mechanics:**
stalker-by-nature + spit range 9 + solitary. Stratum (the only stalker native)
has range 11; husk and withe (the only range-9 kinds) are both hunters.
No kind in the cast combines the interception role with the short spit —
that combination is a pairing of existing mechanics only (role assignment in
spawnMonster on the stratum precedent; one ternary extension on the withe
precedent), requiring zero new verbs or mechanisms.

NOT available (rejected for cause, still true in demo97): gravity-coupled
monster (gravity acts on fox/blocks/scrolls, never on monsters); fleeing
monster (no flee behaviour exists); water/river monster (no water medium);
workshop/blade-guide native (seeding explicitly guarded out);
jenny-codex native (tune-only, off PORTAL_ORDER).

## 4. Design — THE REACH, in the world's terms

**Honesty first — both remaining realms are weak, and Plain is the less weak:**
Halycon and Plain offer no lush superlative like Orchid's, no density like
Elven's, no strata like Trust's. But they are not equal. Halycon's record is
amp 2 / density 0 / canopy "none" / mix "pale" with no lushT or dryT at all —
the emptiest record in REALM_GEN, with no axis on which it is first. Plain
holds three genuine superlatives in code: the flattest portal ground
(amp 1.2 / amp2 0.6), the widest wavelength (s1 40 / s2 12), and the driest
meadow (dryT 0.80 against 0.66 everywhere else). Flat, wide, dry, open ground
is exactly the ground a stalker reads: nothing stands between the fox and
the thing, so the fight is about *where it is going*, not about finding it.
That is a real pairing — the realm's measures, the stalker role, and the
short spit that forces the thing to close and cut across — so Plain is
taken and Halycon is rejected for cause below, not merely passed over.

- **Name / kind id:** THE REACH (`reach`) — a glimmer that learned the
  plain: on the level there is nowhere to hide and nothing to climb, so
  this is the thing that learned the *reach* — the long level stretch of
  the plains — by running it across, to where the fox will be, not where
  the fox is. (A *reach* is the level stretch itself, in the world's own
  plain speech, as a withe was the willow's strand and a bloom the
  orchid's opening; and its spit *reaches* only nine — the name holds
  both the ground and the limit.)
- **Realm:** Plain View only — roll/meadow, base 12, amp 1.2, amp2 0.6,
  s1 40, s2 12, density 0.003, trunk 3, oak canopy, lushT 0.62,
  **dryT 0.80 (the world's driest meadow)**, **the flattest and
  widest-wavelength portal ground** (REALM_GEN plain record, world.js
  L900ff; REALMS L95).
- **Shape:** a dark-thing body drawn long and low, stretched level with
  the ground it crosses — it reads as one more long shadow on the flat
  until it turns across your path; eyes forward, at the leading end.
  No PointLight of its own (the husk owns the low light).
- **Behavior:** **stalker only** (never hunter — stratum's role, on
  stratum's precedent: it runs to cut the fox off); **solitary** (in
  neither pack list — no strike-share, no `_noteSeen` either way; every
  stalker native is solitary, and plain's sparse density 0.003 ground
  is a lone crosser's ground); fight cycle **[lunge, spit, guard]**
  (reused — the surface/flicker cycle; see the audit: the brace-free
  space is exhausted and reuse is the cast's own precedent — its
  identity is not its cycle but its role and its range); **visible
  phase 0 only** (the default — on open flat ground it phases like a
  glimmer; phase≠2 is not claimed here, because nothing in Plain's
  record holds a thing in view the way Orchid's lush held the bloom);
  shared haunt/disengage/re-engage discipline (FAMILIAR_RANGE 24,
  DISENGAGE_TICKS 10, REENGAGE_TICKS 30) with no exemption.
- **Teaching:** the interception lesson, taught on the one ground with
  no cover to break it: this thing does not chase you, it *crosses* to
  your line ahead — so do not run a straight line on the flat, and do
  not comfort yourself with distance, because its spit is short
  (range 9 — the 10–11 band IS safe footing here, the withe's lesson
  read on open ground) but its lunge is aimed at where you will be.
  Turn across it, make its cut-off miss, and strike while it is
  committed to the crossing.
- **Drops:** scar-only, exactly as every kind — BLOCK.SCAR override +
  log line; if carried and killed abroad, the scar line names Plain
  View (add `reach` to the strikeMonster scar kind ternary, world.js
  L2492–2496).
- **Numbers:** hp **3** (sword/paw ×3, Lance ×2 — the cast's standard
  native count; its hardness is its interception and its short-range
  discipline, not bulk); FIGHT_STAGE_TICKS **[7,17]** (verified unused
  pair — between thicket's [6,16] and withe's [7,18]; a level thing
  kindles at a measured pace); stage names **[Flat, Level, Crossed]**
  (no collision with any of the 32 stage names in use);
  MONSTER_ACTIONS **["lunge", "spit", "guard"]**
  (reused surface/flicker permutation — explicitly NOT a new sequence;
  the audit in §3 is the record that none remains); FIGHT_ACTION_BASE_TICKS
  **5** (reused — surface/flicker/undercut/thicket value; interval
  max(3, 5−stage) = 5/4/3, a baseline cadence that lets the stalker's
  movement, not its fight clock, carry the menace — stratum's base 6
  stays stratum's); spit range **9** (shares the husk/withe short range
  by extending the _fightTick ternary on the withe precedent — the
  ternary gains `|| m.kind === "reach"`; range 11 is NOT taken, because
  a full-range spit would let it snipe across the flat and erase the
  crossing its design teaches); spawn **`reachRises`:
  `hash(seed|reach|sx,sy) % 4 === 0`** (1-in-4, the standard native
  modulus), Plain View scrolls only, in _createScroll's riseKind chain
  (world.js L1349–1367, beside the bloom branch L1363–1364); local hunt
  rise unchanged (surface only, every native kind's precedent);
  **snare: normal** (pace ×0.5 while snared; only the husk is deaf);
  pace normal, **accel default 1.0** (NO MONSTER_ACCEL entry — the
  undercut/stratum/thicket/bloom precedent); **visibility: phase 0**
  (default branch — monsterVisible is NOT extended for this kind);
  **carriable: yes**; **cap-counted: yes** (add to the
  _realmSurfaceCount kind list, L2212).

## 5. Rejected for cause (grounded in demo97 code)

- **Halycon kind** — no superlative on any axis and no mechanic to pair
  with: amp 2 / density 0 / canopy "none" / mix "pale", with no lushT
  or dryT in its record at all. The fleeing/pale design remains
  impossible (no flee behaviour exists in the hunt), a phase≠2 halycon
  kind would merely copy the bloom's pairing onto barer ground with
  no in-world reason (Halycon's mix is "pale", not lush — nothing holds
  a thing in view there), and a stalker there would be this same design
  on strictly less distinct ground (Plain beats it on flatness, dryness
  and wavelength). Rejected, not deferred: if a halycon kind is ever
  designed, it needs a mechanic this audit did not find.
- **Any brace-permutation kind** — 16 of 18 brace triples are unused,
  but every one borrows the husk's or bracehold's identity verb; the
  frontal-only brace exception stays bracehold's alone, and a braced
  stalker would spend the stratum/reach interception lesson on a
  planted thing's verb.
- **A phase≠2 plain kind** — phase≠2 at normal pace was consumed by
  the bloom at EE 1507/1513, paired with Orchid's lushT 0.75; Plain's
  record (lushT 0.62, Nova's value) gives no ground for the same claim.
- **A pack plain kind** — pack membership on density 0.003 ground
  contradicts the realm's sparse record; the pack seats (surface,
  flicker, undercut, thicket) are all on denser or channel ground.
- **A second burst/stop kind** — dilutes the flicker's tempo identity
  (the burst clock is kind-branched flicker code, not a shared table).
- **A third accel-2.0 kind** — withe consumed that pairing at
  EE 1497/1504; a third 2.0 entry erases the spool as a signal. A
  half-pace (0.5) plain kind likewise borrows the husk/bracehold bulk
  identity on a kind whose design is crossing, not planting.
- **Full-range (11) spit for the reach** — rejected in the design
  itself (see Numbers): it would erase the short-reach limit that
  forces the crossing.
- **Workshop / Blade Guide kinds** — monster seeding is explicitly
  guarded out in _createScroll for those set-piece realms.
- **Jenny Codex kind** — tune-only realm, off PORTAL_ORDER, terrace
  duplicate of the bracehold's ground.
- **Any gravity/flee/water kind** — gravity never acts on monsters,
  no flee behaviour exists, no water medium exists.

## 6. No-new-verbs check — CONFIRMED, with one new pairing named precisely

The design uses only [lunge, spit, guard] (all existing verbs, in the
already-used surface/flicker order — no sequence is claimed as new),
the rise-hash idiom (`%4 === 0`, the
husk/bracehold/undercut/stratum/thicket/withe/bloom pattern),
solitary-by-omission (stratum/withe/bloom precedent), stalker-by-assignment
in spawnMonster (the stratum precedent, verbatim shape), and table values
(stage pair [7,17] verified unused, stage names with no collision, base
ticks 5 reused, no MONSTER_ACCEL entry, monsterVisible untouched).
**The one genuinely new pairing of existing mechanics, named precisely:
stalker-by-nature (role) + spit range 9 (the _fightTick ternary, extended
by one kind on the withe precedent) + solitary — a combination no kind in
demo97 holds (stratum, the only stalker native, spits at 11; husk and
withe, the only range-9 kinds, are hunters).** Zero new verbs, physics,
gravity coupling, flee behaviour, visibility mechanism, or drop system.

## 7. Hot files (one line)

world.js (riseKind chain L1349–1367 with bloom branch L1363–1364, fight tables L510–549, spawnMonster hp L2362 / role chain beside the bloom entry, strikeMonster scar ternary L2492–2496, _fightTick spit-range ternary — husk‖withe branch, _realmSurfaceCount kind list L2212, `reachRises` beside the rise helpers L3392–3465), game3.js (MONSTER_INTROS/introKindKey L4837ff with bloom entry L4848, buildMonsterMesh bloom branch L4803ff as pattern, hurt/morph sound branches L349–373, rift-carry view lists L7310/L7584), test3.mjs (import L24ff — add `reachRises`; new per-kind section patterned on bloom L7336ff); build3.py untouched.

## 8. Proposed next tick

BUILD — dispatch a builder in fresh demo98 (copy of demo97 lineage at exo
97d43ad) implementing THE REACH exactly per the numbers above, hub-side,
with unit coverage patterned on the bloom section; no stamp, no staging
(producer tree).
