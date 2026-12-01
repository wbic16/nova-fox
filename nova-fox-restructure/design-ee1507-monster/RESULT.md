# DESIGN recon EE 1507 — new monster grounding in demo96 (read-only)

Evidence class: read-back, hub-side only. Hub: aletheia-core (100.88.154.1, wbic16) via
fleet-ssh.sh; scripts scp'd to /tmp and invoked by bare path. Scripts + verbatim output
in this dir: `hub-recon.sh`→`recon.out` (1887 lines), `hub-recon2.sh`→`recon2.out`
(848 lines), `hub-recon3.sh`→`recon3.out` (387 lines), `run-hub.sh`. Nothing edited,
built, tested, staged, pushed, merged, stamped or triggered hub-side; DEV-LOOP-LOG.md
not modified; no game code touched. Snapshot: Sun 2026-11-29 07:44 CST — hub EE formula
reads **1507** (recon.out head), agreeing with the sequential tick label.
Context: EE 1506 HARVEST+CHOOSE chose a new monster type (monster stream), following
THE BRACEHOLD, THE UNDERCUT, THE STRATUM (EE 1461), THE THICKET (EE 1481) and
THE WITHE (EE 1497, shipped EE 1504 in demo96).
Rulings preserved: the Lance stays unruled/dormant, token parameters (n)/(o) keep
draft behavior, price is $6 via Gumroad only.
Files: builds/demo96/world.js, game3.js, test3.mjs (line counts in recon.out).

## 1. Recon verdicts — all match expectation, no mismatch

- HEAD == origin/exo == ls-remote exo == `8d9d5c83f01fc7a1cba50145daabe3e933083058`
  ("demo96: stamp NF_SHIP_EE:1504"), branch `exo`, fetch exit 0. Log: 8d9d5c8 /
  2534bfe (demo96: THE WITHE, unit 1736/0) / 22f0e0a (demo95 stamp EE 1494).
- Tracked dirty: **0** (untracked known only: builds/demo28/, demo74/, demo75/,
  demo76/, hub-verify-ee1080-readonly.sh).
- REBASE-NEEDED in top-level *.md in ~/nf-repo: **total 0** (BUILD-QUEUE 0,
  JOY-BANTER-DRAFT-EMISE 0, JOY-BANTER 0, MR-ENTRY 0, README 0).
- MR pending: **No** — hub MR-ENTRY.md is only the historical EE 1351 X-FACTOR
  LEG B entry (demo73, base c51efdd; recon3.out head). THE WITHE's MR was carried
  by the EE 1504 consumer build and closed EE 1505.
- Highest tree: **demo96**; **demo97 absent** (`ls builds/demo97` → No such file
  or directory, recon3.out) → next free tree = demo97.
- demo96/index.html: exactly **1 × NF_SHIP_EE:1504** (recon.out uniq count).
- Jenkins nova-fox-e2e (read-only GET, builders token loaded hub-side, never
  printed, len 34 recorded only): **lastBuild #100, result SUCCESS, building
  false** (recon2.out head) — matches the EE 1503–1504 consumer re-gate record.
  Nothing triggered.

## 2. Existing cast (demo96, world.js unless noted)

Fight-clock tables, world.js L510–546 (verbatim in recon.out / recon3.out):

```
FIGHT_STAGE_TICKS  surface [4,14]  husk [12,28]  flicker [5,15]  bracehold [8,20]
                   undercut [4,14]  stratum [8,20]  thicket [6,16]  withe [7,18]
                   guardian [10,24]  wisp []
FIGHT_STAGE_NAMES  surface [Glimpse-true,Kindled,Unbound]  husk [Banked,Cracked,Molten]
                   flicker [Still,Stirred,Alight]  bracehold [Settled,Rooted,Entrenched]
                   undercut [Scored,Carved,Hollowed]  stratum [Layered,Faulted,Sheer]
                   thicket [Shaded,Canopied,Crowned]  withe [Hung,Loosed,Fallen]
                   guardian [Keeper,Woken,Heart-Bared]  wisp [Pale]
MONSTER_ACTIONS    surface [lunge,spit,guard]  husk [spit,lunge,brace]
                   flicker [lunge,spit,guard]  bracehold [brace,spit,lunge]
                   undercut [spit,guard,lunge]  stratum [guard,lunge,spit]
                   thicket [guard,spit,lunge]  withe [lunge,guard,spit]
                   guardian [shadow-spit,roar]  wisp []
FIGHT_ACTION_BASE_TICKS  surface 5, husk 7, flicker 5, bracehold 6, undercut 5,
                   stratum 6, thicket 5, withe 6, guardian 6, wisp 0   (L546)
MONSTER_ACCEL (L391)  surface 1.0, flicker 2.0, husk 0.5, bracehold 0.5,
                   guardian 1.0, withe 2.0 — undercut/stratum/thicket: no entry → ?? 1.0
```

| kind | name | native realm(s) | hp (spawnMonster L2357) | role (L2360ff) | spawn rule | traits |
|---|---|---|---|---|---|---|
| surface | THE GLIMMER | every realm (generic + local hunt rise, surface only) | 3 | hunter, or stalker 1-in-3 | default rise kind | pack (strike-share + `_noteSeen`); phase 0 only; normal pace/accel 1.0; snare normal; carriable; cap-counted |
| flicker | THE FLICKER | Nova Prime only | 2 | hunter | `flickerRises` %5 (1-in-5) | burst 3 / stop 6 clock; visibility inverted while bursting; pack; accel 2.0; carriable; cap-counted |
| husk | THE CINDER HUSK | Ashfall only | 4 | hunter | `huskRises` %4 (L3385) | solitary; snare-deaf; half pace, accel 0.5; spit range 9; visible phase≠2; own PointLight; carriable; cap-counted |
| bracehold | THE BRACEHOLD | Ni-Knight + Logos (terrace) | 4 | hunter | `braceholdRises` %4 | half pace, snared ×0.25 composed; accel 0.5; brace glance frontal-only (its alone); de-facto solitary; visible phase≠2; carriable; cap-counted |
| undercut | THE UNDERCUT | Delta Wood (channel) | 3 | hunter | `undercutRises` %4 | pack; [spit,guard,lunge] base 5; spit 11; no accel entry; snare normal; phase 0; carriable; cap-counted |
| stratum | THE STRATUM | Trust Fall (ridge, strata period 9, amp 17) | 3 | stalker only | `stratumRises` %4 | solitary; [guard,lunge,spit] base 6; spit 11; snare normal; phase 0; carriable; cap-counted |
| thicket | THE THICKET | Elven Path (density 0.02 densest, trunk 4, lushT 0.45) | 3 | hunter | `thicketRises` %4 (L3438) | pack; [guard,spit,lunge] base 5; stages [6,16]; spit 11; snare normal; phase 0; carriable; cap-counted |
| withe | THE WITHE | Best Willow (canopy "willow", trunk 4, amp 8) | 3 | hunter | `witheRises` %4 (L3445), riseKind chain L1358–1359 | solitary; [lunge,guard,spit] base 6; stages [7,18] Hung/Loosed/Fallen; accel 2.0, NO burst clock; spit range 9 (ternary L2542: husk \|\| withe); snare normal; phase 0; carriable; cap-counted. Shipped EE 1504 |
| guardian | THE KEEPER | Dungeon/Hall, Nova — set-piece | 30 | boss state machine | spawned once at scroll creation | [shadow-spit,roar] base 6, shadow-spit range 12; Heart gate; NOT carriable, NOT cap-counted |
| wisp | TRAINING WISP | Nova set-piece | 2 | none — never hunts | set by the view | [] / 0; always visible; NOT carriable, NOT cap-counted |

Shared discipline for every hunting kind (kind lists at world.js L1748, L1761,
L1794, L1946, L1977, L2207, L2265 — all now include withe): FAMILIAR_RANGE 24,
DISENGAGE_TICKS 10, REENGAGE_TICKS 30 (close 18), PURSUIT_CAP 2, strike arc
±60°, turn cap 25°/tick. Cap: `_realmSurfaceCount` (L2204–2207) counts
surface+husk+flicker+bracehold+undercut+stratum+thicket+withe toward
REALM_SURFACE_CAP 32. Scar list (strikeMonster L2487–2488) names the native
realm for husk/flicker/bracehold/undercut/stratum/thicket/withe carried kills.
**Drops: scar-only for every kind — no drop/loot system exists in code**
(death = BLOCK.SCAR override + log line). Snare law: SNARE_TICKS 6,
SNARE_FACTOR 0.5 (L3357–3358); husk alone deaf, bracehold alone ×0.25 composed,
flicker alone stop-lengthened. Pace branches (hunt tick L1876–1879): husk and
bracehold half-by-nature; all other kinds normal, snared ×0.5.
Visibility (monsterVisible, world.js L2404ff, verbatim in recon2.out): wisp
always; engaged always; husk phase≠2; bracehold phase≠2; flicker inverted
while bursting; default phase 0 only.

**Remaining realms with no native kind** (REALMS L86–123; REALM_GEN L889ff,
verbatim in recon3.out): **orchid, halycon, plain** (portal realms) —
workshop (guarded out in _createScroll seeding) and blade-guide (guarded out)
and jenny-codex (tune-only, off PORTAL_ORDER) excluded for cause, as before.
- orchid / Orchid Flow: roll, meadow, base 11, amp 3, amp2 1.5, density 0.005,
  trunk 3, canopy "oak", **lushT 0.75 — the lushest realm in the world** (no
  other realm exceeds 0.62).
- halycon / Halycon Vector: roll, pale, amp 2 (flattest lived realm),
  density 0, canopy "none".
- plain / Plain View: roll, meadow, amp 1.2 (near-flat), density 0.003,
  lushT 0.62 — no superlative on any axis.
Gummy bears already list orchid among GUMMY_REALMS — a separate creature
system (no hp/fight), which does not fill the native-kind gap.

## 3. Unused-mechanic audit (demo96)

**Action sequences.** All 6 permutations of [lunge, spit, guard] are now used
except one: `[lunge,spit,guard]` surface+flicker · `[guard,lunge,spit]`
stratum · `[guard,spit,lunge]` thicket · `[lunge,guard,spit]` withe ·
`[spit,guard,lunge]` undercut · **`[spit,lunge,guard]` UNUSED — the last
unused brace-free permutation, and the only spit-led cycle whose guard comes
last** (undercut's spit-led cycle ends on lunge; husk's ends on brace).
Brace-containing triples: only `[spit,lunge,brace]` (husk) and
`[brace,spit,lunge]` (bracehold) are used of 18 — but every remaining brace
sequence borrows the husk's or bracehold's identity verb (see Rejected).
Guardian-only [shadow-spit, roar] is not available to a generic kind.

**Stage-tick pairs used:** [4,14]×2, [5,15], [6,16], [7,18], [8,20]×2,
[10,24], [12,28]. **Unused pairs in the established grain: [7,17], [6,18],
[9,22], [10,20]** — [9,22] sits cleanly between stratum/bracehold's [8,20]
and the guardian's [10,24]. Stage names: all 29 in use are listed in §2;
the design's [Budded, Bloomed, Overblown] collides with none.

**Base ticks used:** 5 (×4), 6 (×4 incl. guardian), 7 (husk alone), 0 (wisp).
No unused value exists in the 5–7 grain — a new kind reuses one.

**HP used:** 2 (flicker, wisp), 3 (×5), 4 (husk, bracehold), 30 (guardian).
No unused value in the 2–4 grain; a new kind reuses one.

**Spit ranges (_fightTick ternary, world.js L2542):** 12 guardian
(shadow-spit), **9 husk+withe** (the withe consumed the short-range pairing
at EE 1497), 11 standard for every other spitter. No unused range value;
a new kind takes the standard 11 or shares 9.

**Rise moduli used:** %4 (husk, bracehold, undercut, stratum, thicket,
withe), %5 (flicker alone). %3/%6 unused but set aside at EE 1497 for cause
(%3 denser than any precedent with no design need; %5's rarity is the
flicker's identity) — the standard %4 stands.

**Accel (MONSTER_ACCEL L391):** 1.0, 2.0 (flicker + withe), 0.5 (husk,
bracehold). No unused value; withe consumed "2.0 without the burst clock".

**Visibility branches:** phase 0 (default — surface, undercut, stratum,
thicket, withe), **phase≠2 (husk, bracehold — both slow, solitary, hp 4,
accel 0.5, half-pace)**, flicker inverted-while-bursting, wisp always.
**Phase≠2 has never been paired with normal pace, hp 3, or a spit-led
cycle — that pairing is unclaimed**, and it is a one-branch addition to
monsterVisible exactly on the husk/bracehold pattern (no new mechanism).

**Snare variants:** normal (×0.5), deaf (husk alone), ×0.25 composed
(bracehold alone), stop-lengthening (flicker alone) — all claimed
individually; a new kind takes normal. **Pack seats:** surface, flicker,
undercut, thicket. **Solitary:** husk, bracehold, stratum, withe — and
every phase≠2 kind so far is solitary.

NOT available (rejected for cause, still true in demo96): gravity-coupled
monster (gravity acts on fox/blocks/scrolls, never on monsters); fleeing
monster (no flee behaviour exists); water/river monster (no water medium);
workshop/blade-guide native (seeding explicitly guarded out);
jenny-codex native (tune-only, off PORTAL_ORDER).

## 4. Design — THE BLOOM, in the world's terms

**Why the Orchid fallback, and why it is stronger now than at EE 1497:**
EE 1497 held the Orchid [spit,lunge,guard] design as viable fallback only,
on two grounds: spit-first was already undercut/husk lead identity, and
"orchid's measures are mid-table on every axis, no second mechanic pairs
as cleanly". Demo96 recon answers both. (1) The cycle is not merely
spit-first: [spit,lunge,guard] is the **last unused brace-free
permutation in the game**, and uniquely among spit-led cycles its guard
comes **last** — it is the only cycle in the cast that ends covered.
(2) Orchid holds one true superlative the EE 1497 summary understated:
**lushT 0.75, the lushest ground in the world** (REALM_GEN, recon3.out) —
and a second mechanic pairs with exactly that: **phase≠2 visibility**.
The two kinds that stay shown two phases of three (husk, bracehold) are
both slow solitary bulks on hard ground (ashfall strata, terrace flags);
a phase≠2 kind at normal pace in the lushest realm — held in view by the
lush ground itself — is an unclaimed pairing (§3), implementable as one
monsterVisible branch on the existing pattern. Halycon and Plain offer
no equivalent pairing (no superlative mechanic couples to flatness or
pale dust without new behaviour), so Orchid is taken, not held.

- **Name / kind id:** THE BLOOM (`bloom`) — a glimmer that learned the
  orchid: in Orchid Flow the lush ground holds everything in the light
  longer, and this is the thing that opened there — it does not hide
  between the phases, it *blooms* in view, spits first, and closes
  covered. (A *bloom* is the orchid's opening — the flower the realm
  is named by, in the world's own terms as withe was the willow's.)
- **Realm:** Orchid Flow only — roll/meadow, base 11, amp 3, density
  0.005, trunk 3, oak canopy, **lushT 0.75 (the world's lushest)**,
  dryT 0.66 (REALM_GEN orchid record, world.js L889ff; REALMS L92).
- **Shape:** a dark-thing body opened into broad petal planes like an
  orchid bloom — it reads as one more flower-head in the lush until it
  moves; eyes at the throat of the bloom. No PointLight of its own
  (the husk owns the low light).
- **Behavior:** hunter only (never stalker — stratum/surface own that);
  **solitary** (in neither pack list — no strike-share, no `_noteSeen`
  either way; every phase≠2 kind is solitary, and orchid's sparse
  density 0.005 ground is a lone flower's ground, not a pack's);
  spit-led fight cycle [spit, lunge, guard] — it opens at range, closes
  on the lunge, and ends its cycle guarded; **visible phase≠2** (shown
  two phases of three, the husk/bracehold branch — in the lush it does
  not phase-dance); shared haunt/disengage/re-engage discipline
  (FAMILIAR_RANGE 24, DISENGAGE_TICKS 10, REENGAGE_TICKS 30) with no
  exemption.
- **Teaching:** the patience-and-timing lesson, inverted from the
  withe's — this one is *more* visible than anything else in the cast
  (two phases of three at normal pace), so there is no excuse for
  losing it: watch its whole cycle. Respect the opening spit (full
  range 11 — the withe's safe 10–11 band is NOT safe here), close
  during the lunge when it is committed, and **never spend your strike
  on its last beat** — its cycle ends on guard, so the strike saved
  for the end glances; strike early in the cycle, on the spit or the
  lunge beat.
- **Drops:** scar-only, exactly as every kind — BLOCK.SCAR override +
  log line; if carried and killed abroad, the scar line names Orchid
  Flow (add `bloom` to the strikeMonster scar kind list, world.js
  L2487–2488).
- **Numbers:** hp **3** (sword/paw ×3, Lance ×2 — the cast's standard
  native count; its hardness is its visibility and its closing guard,
  not bulk); FIGHT_STAGE_TICKS **[9,22]** (verified unused pair —
  between [8,20] and [10,24]; a lush thing kindles slowly);
  stage names **[Budded, Bloomed, Overblown]** (no collision with any
  of the 29 stage names in use); MONSTER_ACTIONS **[spit, lunge,
  guard]** (the last unused brace-free permutation; the only spit-led
  cycle ending on guard); FIGHT_ACTION_BASE_TICKS **6** (reused —
  bracehold/stratum/withe/guardian value; interval max(3, 6−stage)
  = 6/5/4, pairing a middling cadence with the slow kindling);
  spit range **11** (the standard generic range via the shared rule —
  the L2542 ternary is NOT extended; range 9 stays husk+withe's);
  spawn **`bloomRises`: `hash(seed|bloom|sx,sy) % 4 === 0`** (1-in-4,
  the standard native modulus), Orchid Flow scrolls only, in
  _createScroll's riseKind chain (world.js L1348–1361); local hunt rise
  unchanged (surface only, every native kind's precedent);
  **snare: normal** (pace ×0.5 while snared; only the husk is deaf);
  pace normal, **accel default 1.0** (NO MONSTER_ACCEL entry — the
  undercut/stratum/thicket precedent); **visibility: phase≠2** (one
  branch in monsterVisible on the husk/bracehold pattern — shown two
  phases of three); **carriable: yes**; **cap-counted: yes** (add to
  the _realmSurfaceCount kind list, L2204–2207).

## 5. Rejected for cause (grounded in demo96 code)

- **Halycon kind** — the fleeing/pale design remains impossible (no flee
  behaviour exists in the hunt) and a non-fleeing pale kind has no
  mechanic to pair with: amp 2 / density 0 / canopy "none" is the
  flattest, emptiest record in REALM_GEN, and phase≠2 there would
  merely copy the bloom's pairing onto barer ground with no in-world
  reason (Halycon's mix is "pale", not lush — nothing holds a thing in
  view there).
- **Plain View kind** — no superlative on any axis (amp 1.2 near-flat,
  density 0.003, lushT 0.62 = Nova's value): the dressing-only re-skin
  every prior recon (EE 1461/1481/1497) rejected.
- **Any brace-permutation kind** — 16 of 18 brace triples are unused,
  but every one borrows the husk's or bracehold's identity verb, and
  the frontal-only brace exception stays bracehold's alone.
- **A second burst/stop kind** — dilutes the flicker's tempo identity
  (the burst clock is kind-branched flicker code, not a shared table).
- **A second accel-2.0 kind** — withe just consumed that pairing at
  EE 1497/1504; a third 2.0 entry erases the spool as a signal.
- **Workshop / Blade Guide kinds** — monster seeding is explicitly
  guarded out in _createScroll for those set-piece realms.
- **Jenny Codex kind** — tune-only realm, off PORTAL_ORDER, terrace
  duplicate of the bracehold's ground.
- **Any gravity/flee/water kind** — gravity never acts on monsters,
  no flee behaviour exists, no water medium exists.

## 6. No-new-verbs check — CONFIRMED

The design uses only [spit, lunge, guard] (all existing verbs, in the
one remaining unused order), the rise-hash idiom (`%4 === 0`, the
husk/bracehold/undercut/stratum/thicket/withe pattern), solitary-by-
omission (stratum/withe precedent), one monsterVisible kind branch on
the verbatim husk/bracehold phase≠2 pattern, and table values (stage
pair [9,22] verified unused, stage names with no collision, base ticks
6 reused, standard spit range 11 with the ternary untouched, no
MONSTER_ACCEL entry). Zero new verbs, physics, gravity coupling, flee
behaviour, visibility mechanism, or drop system.

## 7. Hot files (one line)

world.js (riseKind chain L1348–1361, fight tables L510–546, spawnMonster hp/role L2357–2369, monsterVisible phase≠2 branch L2404ff, strikeMonster scar list L2487–2488, _realmSurfaceCount L2204–2207, `bloomRises` beside the rise helpers L3385–3445), game3.js (MONSTER_INTROS/introKindKey L4813–4854, buildMonsterMesh kind branch — withe branch L4781 as pattern, hurt/morph sound branches, rift-carry view lists L7284/L7558), test3.mjs (import L24 — add `bloomRises`; new per-kind section patterned on withe L7047–7259); build3.py untouched.
