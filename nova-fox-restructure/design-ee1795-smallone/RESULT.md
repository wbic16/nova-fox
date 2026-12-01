# DESIGN EE 1795 — The Small One (F-GAME-90 §4 item 4, second of the subspace pair, monster stream): read-only diagnostic

Item: settle or name-unstated the DESIGN gaps EE 1794 recorded for the Small One
(MONSTER-REDESIGN-UNCANNY.md §3.6): kind mapping first, then drops, realm/rise,
hp/stages/actions, size/speed, the −120 ms flinch mechanism, "the book
remembers", ears +25%, and the voice-shaped noise.
Mode: read-only. No game code edited, nothing committed/pushed/staged.
Evidence gathered EE 1795 (hub clock 2026-11-30T17:20:31-06:00, now_unix
1796080831) on aletheia-core; scripts + raw output in this directory:
`hub-investigate1..5.sh`, `out-01..05.txt`, `runner.sh`.

## Tree / commit inspected (exact)

- Stamp commit: `e3e9c39227dff607d647d8ead59eddb3ef031f08` ("demo178: stamp
  NF_SHIP_EE:1792", parent land `46bb6f6` — the Bouncer feature).
- Verified hub-side (`out-01.txt`): `origin/exo` == `ls-remote origin exo` ==
  `e3e9c39…`; the expected EE 1792 hash is an ancestor with rev-list count 0 —
  **exo unmoved since EE 1792**.
- Tree inspected: `builds/demo178` at that commit, extracted hub-side to
  `/tmp/nf178` from `git show`. Sizes: world.js 6,458 lines, game3.js 15,481,
  test3.mjs 15,439. sha256 (git show | sha256sum): game3.js
  `a7ded5cdba0331261210a3cf9ee67148bd2badffa1f56f98c803124351fde82e`, world.js
  `744ce1ce1242ec7ec06e79f21557cd814e18cbe7d6367641a512f4c8172ad8b8` (matches the
  EE 1783 producer record for the Bouncer delta file), test3.mjs
  `f9ba00b7891b9268c9e71417c39e3c05e13530057bb1cfd8626e4936d77945f3`.
- NF_SHIP_EE in demo178: `game3.js:23: const NF_SHIP_EE = "NF_SHIP_EE:1792";`
- All line numbers below are `builds/demo178/…` unless prefixed otherwise.
- Design source: local `~/workspace/nova-fox/MONSTER-REDESIGN-UNCANNY.md`
  (md5 `0143046bb24d26941d0bbd1a422f0c91`). No copy exists in `~/nf-repo`
  (hub `find -maxdepth 2 -name "MONSTER-REDESIGN*"` = no hits, `out-04.txt`) —
  the local copy is the only one checked; no hub divergence could be tested.

## Priority verifications

- **(1) REBASE-NEEDED: total 0.** Per-file counts across every top-level `*.md`
  in `~/nf-repo` (BUILD-QUEUE.md, JOY-BANTER-DRAFT-EMISE.md, JOY-BANTER.md,
  MR-ENTRY.md, README.md) are each 0; concatenated occurrence count 0
  (`out-01.txt`). Corroborates the EE 1794 record.
- **(2) MR queue: EMPTY.** No top-level `*.md` contains "MERGE REQUEST" and no
  file matches "PENDING" (`out-01.txt`); DEV-LOOP-LOG EE 1794 independently
  records the queue EMPTY. No consumer window fires; this DESIGN tick is the
  correct priority-(3) step.
- **(3) Small One absence at the stamp — confirmed discriminating.** grep for
  `smallOne|small_one|SmallOne|piglet|Piglet|"Small One"|syncSmallOne|SMALLONE|
  SMALL_ONE` = **0 / 0 / 0** in world.js / game3.js / test3.mjs, and
  case-insensitive "small one" = 0 in all three (`out-01.txt`). Against that,
  the Bouncer's positive counts at the same stamp (test3 `check("bouncer:` =
  47; `check(` total grep occurrences in test3.mjs = 2,519 — a grep count, not
  a run count; the carried TEST/run record is unit 2572/0, EE 1791–1792) prove
  the check discriminates. The Small One is unbuilt.

## §3.6 verbatim — the Small One (and its pair context)

From `~/workspace/nova-fox/MONSTER-REDESIGN-UNCANNY.md`, §3.6 heading at line
273, Small One bullet at lines 287–295 (§3.6 spans lines 273–295; §2's
subspace sentence is line 273's preamble, quoted in the Realm section):

> ### 3.6 Subspace kinds → **the Bouncer** and **the Small One** (sources: Tigger 1928; Piglet 1926)
>
> Subspace monsters have no native Y and read by silhouette, timing, and
> sound — the two Shepard/Milne figures whose *motion* is their identity
> fit the subspace grammar best.
>
> - **The Bouncer** (Tigger, *The House at Pooh Corner* iteration). A
>   bounce with wrong physics: he hangs at the apex 0.35 s too long
>   (gravity dial's domain, used as horror), lands without compression,
>   and the bounce interval is a prime count of frames against the realm's
>   rhythm so he never syncs with anything. Stripes: the count is right,
>   the spacing drifts 2% per bounce. Sound: the spring of him arrives
>   *before* the landing it belongs to. Teaches: subspace timing —
>   strike on the hang, never on the rise.
> - **The Small One** (Piglet, Shepard 1926). Very small, very fast, and
>   the only monster whose wrongness is kindness: he *flinches* from the
>   fox — a full-body startle, 120 ms before the fox's own action lands,
>   as if he heard it first. His ears are +25% (Piglet's ears were always
>   the drawing's largest note; the drift exaggerates the truth). Sound:
>   a small voice-shaped noise, never resolved into a word. Teaches:
>   not everything in subspace is a threat; the fight verbs are a choice
>   (he is the roster's mercy lesson, and killing him is permitted and
>   recorded — the book remembers which foxes did).

That bullet is the **complete** §3.6 specification for the Small One. It pins
exactly four measures: flinch lead **120 ms**, ears **+25%**, "very small",
"very fast" (both unquantified). It pins **no** name beyond "The Small One",
**no** realm, **no** kind id, **no** drops, **no** hp/stages/actions, **no**
size/speed numbers, **no** flinch trigger, **no** book mechanism, **no** face
measure. §4 item 4 (line 317) names only "The subspace pair (Bouncer, Small
One)" as build order. No other record adds Small One specifics: DEV-LOOP-LOG
EE 1794's choose entry restates the same four measures and explicitly lists
the rest as gaps.

## 1. KIND MAPPING — evidence, and recommendation: NEW KIND

The shipped cast at demo178 is **17 kinds** — the 16 originals plus `bouncer`
(EE 1792). The fight tables (`world.js:710-767`) now read, in full:

| kind | hp (`monsterMaxHp` world.js:848; spawnHp :3235) | FIGHT_STAGE_TICKS / names | MONSTER_ACTIONS | base ticks |
|---|---|---|---|---|
| surface | 3 | [4,14] / Glimpse-true, Kindled, Unbound | lunge, spit, guard | 5 |
| husk | 4 | [12,28] / Banked, Cracked, Molten | spit, lunge, brace | 7 |
| flicker | 2 | [5,15] / Still, Stirred, Alight | lunge, spit, guard | 5 |
| bracehold | 4 | [8,20] / Settled, Rooted, Entrenched | brace, spit, lunge | 6 |
| undercut | 3 | [4,14] / Scored, Carved, Hollowed | spit, guard, lunge | 5 |
| stratum | 3 | [8,20] / Layered, Faulted, Sheer | guard, lunge, spit | 6 |
| thicket | 3 | [6,16] / Shaded, Canopied, Crowned | guard, spit, lunge | 5 |
| withe | 3 | [7,18] / Hung, Loosed, Fallen | lunge, guard, spit | 6 |
| bloom | 3 | [9,22] / Budded, Bloomed, Overblown | spit, lunge, guard | 6 |
| reach | 3 | [7,17] / Flat, Level, Crossed | lunge, spit, guard | 5 |
| pale | 2 | [6,18] / Dusted, Shaled, Bared | spit, lunge, guard | 6 |
| pillar | 3 | [10,20] / Flagged, Posted, Pillared | guard, lunge, spit | 6 |
| mesa | 2 | [8,18] / Sanded, Stepped, Tabled | guard, lunge, spit | 6 |
| moss | 3 | [9,20] / Creeping, Spreading, Smothering | lunge, guard, spit | 6 |
| bouncer | 2 | [6,18] / Crouched, Sprung, Loose | lunge, spit, guard | 5 |
| guardian | 30 | [10,24] / Keeper, Woken, Heart-Bared | shadow-spit, roar | 6 |
| wisp | 2 | [] / Pale | [] (never morphs, never acts) | 0 |

Shared facts, updated for demo178: `MONSTER_ACCEL` (`world.js:497`) still has
only six explicit entries (surface 1.0, flicker 2.0, husk 0.5, bracehold 0.5,
guardian 1.0, withe 2.0); bouncer has **no** entry (default 1.0 via
`monsterAccelFor`, `world.js:547-556`). `bouncer` was added to every full-cast
list: the rise chain (`world.js:2046-2047`), the hunt/aggro lists
(`:2457, :2470, :2505, :2723`), `_realmSurfaceCount` (`:3119`,
`REALM_SURFACE_CAP = 32` at `:606`), the disengage list (`:3180`), and the
strike/scar/morph naming chains (`:3365, :3410, :3422-3423, :3447`).
`carryMonster` (`world.js:3311-3314`) still refuses only wisp and guardian —
bouncer is carriable, cap-counted. `monsterVisible` (`world.js`, shown in
`out-04.txt`) has no bouncer branch — default phase-0 visibility. Roles
(`spawnMonster` role chain, `out-05.txt`): every fighting kind is "hunter" or
"stalker" (stalkers: stratum, reach, pillar, moss; surface hash-splits; the
rest hunt); bouncer is "hunter" (`world.js:3293`).

**Taken kinds:** §3.1–§3.5's five (flicker, surface, guardian, pillar, mesa)
plus bouncer (§3.6 first figure, EE 1792). **Un-redesigned:** husk, bracehold,
undercut, stratum, thicket, withe, bloom, reach, pale, moss, wisp.

**Why no existing kind maps — the Small One's own evidence, not the Bouncer's:**

- **Size.** §3.6's first measure is "very small". No shipped kind is small:
  `buildMonsterMesh` group scales are guardian 1.7 (`game3.js:5201`), husk
  1.3 (`:5521`), bracehold 1.1 (`:5539`), undercut 0.95 (`:5740`) — 0.95 is
  the smallest group scale in the cast, and every other branch is at or
  above ordinary scale. There is no small body to re-skin.
- **Speed.** "Very fast" has exactly two shipped expressions — the flicker
  and the withe at spool 2.0 (`world.js:497`) — and both are taken or
  identity-pinned: flicker is the Whistler (§3.1, shipped), and the withe's
  2.0 is its own pinned identity ("a continuously-moving hunter — no burst
  clock, no stop"). No un-redesigned kind is fast.
- **The flinch-from-the-fox / non-threat identity contradicts every role.**
  The role table admits only hunter, stalker, and the wisp's no-role. Every
  fighting kind engages, aggros, and — once struck — answers as a pack or
  alone (aggro set in `strikeMonster`, `world.js:3388` ff.; pack-answer list
  at `:3396`). A kind whose teaching is "not everything in subspace is a
  threat" and whose signature is flinching *away* from the fox has no role
  in that table; assigning him "hunter" (the bouncer's pin) would contradict
  §3.6's teaching in the kind's own mechanics.
- **The wisp is the only non-fighter, and it cannot carry the lesson.**
  The wisp has no actions (`MONSTER_ACTIONS []`), no stages
  (`FIGHT_STAGE_TICKS []`), is never seeded (placed only), is not carriable
  and not cap-counted, and exists as the training thing. §3.6 requires a
  monster the fox *can* kill as a choice among fight verbs — "killing him
  is permitted and recorded". Mapping the Small One onto the wisp would
  delete the mercy choice (there is no fight to decline) and break the
  wisp's pinned training role.
- **The redesign precedent test fails for every candidate.** Slices 1–6
  established that a redesign changes body/voice/motion only; kind id,
  fight tables, and pinned mechanics stay untouched (Bouncer DESIGN,
  EE 1782–1783). Every un-redesigned kind would need its size class, its
  speed class, or its role/threat identity replaced to become the Small
  One — each a mechanics change, not a redesign. That is the same test the
  Bouncer failed, reached here from the Small One's own measures.

**Prior-record note (flagged, not relied on):** the EE 1782–1783 DESIGN entry
and the EE 1782 RESULT.md both assert in passing that the new-kind verdict
would apply to the Small One too. EE 1794 explicitly ruled that assertion
was the Bouncer's case, not this one's, and required this tick to establish
the mapping independently. The independent evidence above converges on the
same answer.

**RECOMMENDATION: NEW KIND** — the Small One should be authored as a new
kind in the new-kind idiom (the bracehold/bouncer pattern: the design pins
the kind's tables itself, existing verbs only, no new physics). The kind id
itself is **not in the record** — `bouncer` was the Bouncer's design pin;
the Small One's id (e.g. `smallone`) is a DESIGN decision for the
coordinator to pin, not evidence. What to do about the verdict (author the
new kind as this pipeline item, as the Bouncer was, or take it to Will) is
likewise the coordinator's call.

## 2. DROPS — settled by evidence: scar-only, universal rule still holds

demo178's death path is unchanged. `strikeMonster`'s death branch
(`world.js:3413-3425`, `out-02.txt`): `m.alive = false`, queued fight events
for the monster are filtered out, `m.diedAt` is set, then **exactly one**
`setOverride(..., BLOCK.SCAR)` (`:3420`) and **exactly one**
`this.log("scar", ...)` (`:3421`). The only kind-conditional content remains
the guardian's scar height (`by = DUNGEON.floorY + 1`, `:3419`) and the
abroad-naming variant (`:3422-3423`, whose kind list now includes bouncer).
There is still **no drop system**: grep `-i "\bdrop"` in world.js yields
only unrelated uses (Honeybear "dropped weight" decel, geometry, trail-feed
drops — `out-02.txt`). Per-kind test pins still assert "on death it leaves
the scar, and only the scar" kind by kind (husk `test3.mjs:6051`, flicker
`:6221`, bracehold `:6874`, undercut `:7129`, stratum `:7377`, thicket
`:7607`, withe `:7830`, bloom `:8051`, and the bouncer block in the same
idiom). **Settled: whatever its kind turns out to be, the Small One's drops
line is scar-only, as shipped — one scar, no exceptions, no new system.**

## 3. REALM / RISE — UNSTATED for the Small One; the precedent-shaped option named

- §3.6 names **no realm** for either subspace figure. §3.6's preamble and §2
  call them "subspace" figures, but in the shipped code subspace is the
  substrate holding every monster, not a realm (Bouncer RESULT §1;
  `world.js:1932` — the Subspace "holds every realm's live scroll states,
  the monsters, the block overrides (scars), and the inscription log").
  No record — §3.6, §2, §4, DEV-LOOP-LOG EE 1781–1794 — pins a native realm
  for the Small One. **Named unstated.**
- The rise machinery he would use is fully shipped and now has a two-native
  precedent in Nova Prime: the `_createScroll` rise chain (`world.js:2042-
  2069`) runs husk (Ashfall) → **flicker (Nova, `flickerRises` % 5) →
  bouncer (Nova, `bouncerRises` % 4 === 0, `world.js:5020-5021`, placed
  AFTER flickerRises at `:2046-2047`, effective rate (4/5)×(1/4) = 1/5)** →
  undercut (Delta) → stratum (Trust) → moss → thicket (Elven) → withe
  (Willow) → bloom (Orchid) → reach (Plain) → pale (Halycon) → pillar →
  mesa → bracehold, fallback "surface". Every `*Rises` helper is the same
  idiom: `kernels.hash(`${seed}|<kind>|${sx},${sy}`) % 4 === 0` (flicker
  % 5). Nova Prime placement also inherits the F-GAME-43 Arrival-clearing
  (no spawn within the 24-cell engage radius of Arrival, `world.js:2025`
  ff.).
- If DESIGN chooses Nova Prime (the Bouncer's realm — the pair sharing the
  timing/mercy curriculum ground), a `smallOneRises`-style branch placed
  after `bouncerRises` would have effective rate (4/5)×(3/4)×(1/4) = 3/20,
  and the Elven/Ni-Knight precedents show the chain tolerates ordered
  multi-native realms without touching earlier kinds' rates. But that
  placement, the realm itself, and the rate are **design decisions, not
  record facts** — the Bouncer's Nova Prime pin was argued from *his*
  timing lesson and does not transfer by itself.

## 4. HP / STAGES / ACTIONS — UNSTATED; the pinning space is fully mapped

§3.6 pins none of them, and no other record does. What the record does give
DESIGN is the complete space of shipped values to pin from (table in §1
above): hp classes 2 (light: flicker, mesa, pale, bouncer, wisp), 3
(standard), 4 (husk, bracehold), 30 (guardian); stage-tick pairs already
used: [4,14], [5,15], [6,16], [6,18], [7,17], [7,18], [8,18], [8,20],
[9,20], [9,22], [10,20], [10,24], [12,28]; action cycles: all brace-free
permutations are exhausted and reuse is the cast's own precedent (bouncer
reused surface/flicker's [lunge, spit, guard], `world.js:763`); base ticks
5–7 (0 for wisp). Two §3.6-shaped tensions DESIGN must resolve explicitly,
because the record does not:

- **Does he fight back at all?** §3.6 says "the fight verbs are a choice"
  and killing him is "permitted" — it never says he attacks. Every fighting
  kind in the cast has a repertoire and aggros when struck (`world.js:3388`
  ff.). A repertoire of [] is the wisp's shape, with the wisp's
  consequences (no stages, no morphs, base ticks 0). Either pin is
  defensible from §3.6's text; neither is in it.
- **Role.** Hunter/stalker both contradict the mercy teaching in spirit
  (see §1); the role chain (`spawnMonster`, `out-05.txt`) has no third
  option besides the kind-name fallback the wisp effectively takes. A new
  role behaviour (e.g. flee/flinch-only) would be new mechanics, beyond
  the new-kind table idiom — DESIGN must say which side of that line it
  takes.

## 5. SIZE / SPEED — only "very small, very fast" is pinned; numbers UNSTATED

- **Size:** §3.6 gives no number. The measure idiom for a pinned scale
  exists: per-kind group scales in `buildMonsterMesh` (guardian 1.7,
  husk 1.3, bracehold 1.1, undercut 0.95 — `game3.js:5201, 5521, 5539,
  5740`) and the proportional-drift constant idiom (Honeybear head:
  `HONEYBEAR_HEAD_BASE_D` × `HONEYBEAR_HEAD_SCALE` 1.10, `world.js:4551-
  4553`). A Small One body scale would be a new constant below 0.95 — the
  value is a DESIGN pin, not in the record.
- **Speed:** §3.6 gives no number. Speed in the shipped model is the accel
  spool (`MONSTER_ACCEL`, max shipped 2.0 — flicker/withe) read through
  `monsterAccelFor` (`world.js:547-556`), under shared ceilings
  `MONSTER_CEILING_NORMAL` 0.65 × fox run / `MONSTER_CEILING_HARDCORE`
  (`world.js:592-594`). "Very fast" could be pinned as a `MONSTER_ACCEL`
  entry at 2.0 (the shipped max) or above it (no precedent above 2.0), or
  left at default 1.0 with speed carried by size alone — **unstated;
  DESIGN pins it.**

## 6. FLINCH MECHANISM — the −120 ms trigger is MISSING as literally stated; three routes named

This is the tick's hardest gap, and the evidence is decisive about what
does **not** exist:

- **The fox's strike has no future landing to precede.** In demo178 the
  fox's action resolves synchronously inside the input handler:
  `tryStrike` (`game3.js:8406` ff., `out-05.txt`) calls `showSwing()`,
  computes `strikeTarget()`, and applies `sub.strikeMonster(best, ...)` in
  the same call (`:8439`); the dash path `applyStrikeHit` is the same
  shape (`:8299-8301`). There is **no windup, no swing duration, no
  scheduled landing, and no fox-action timestamp written before the blow**
  — the only post-landing timestamps are `monsterHitAt.set(m.id,
  performance.now())` (`game3.js:8305, 8441`; the Map itself at `:5143`)
  and the mesa-gated `m._lastSoundAt` writes (below), all written *after*
  `strikeMonster` returns. A startle 120 ms *before* the landing cannot be
  keyed to any shipped fox-action event, because at −120 ms the fox has
  not yet acted in any code-visible way.
- **Negative offsets exist only where the future event is computable.**
  The Bouncer's spring sounds 180 ms *before* its landing
  (`BOUNCER_SPRING_LEAD_MS`, `world.js:4887`; `bouncerSpringAtMs` /
  `bouncerSpringDue`, `:4922-4926`; fired Map-gated in `syncBouncer`,
  `game3.js:6616-6619`) — possible because the landing is a pure function
  of a periodic clock. The fox's click is not a clock.
- **The Prince ear-flick is the closest sound→reaction precedent, and it
  runs the other way.** `PRINCE_EAR_FLICK_DELAY_MS` 500 (`world.js:4841-
  4842`): `syncPrince` (`game3.js:6556-6572`) reads `m._lastSoundAt`,
  written at exactly three sites, all mesa-gated and all at/after a sound
  the Prince himself made — `stepFightEvents` spit (`game3.js:7767`) and
  the two landed-strike hurt sites (`:8305, :8441`); test pins hold the
  writer count at exactly 3 (`test3.mjs:8941-8961`). It proves the idiom —
  a per-monster timestamp field + a pure `at = ts + offset` helper + a
  sync that poses inside a window — but its offset is +500 ms *after* a
  past event, not −120 ms before a future one.
- **The shipped flinch is the inverse of the Small One's.**
  F-GAME-95's `strikeFlinchTicks` starts *at* the landed strike
  (`world.js:3377`: "the reaction starts exactly here — a landed strike
  only"), lasts `STRIKE_FLINCH_TICKS` 12 ticks, and is posed mesh-only by
  `strikeFlinchPose` (`world.js:768-785`; view at `game3.js:6760-6789`).
  Reusing it would put the startle after the blow — the wrong sign, and
  §3.6's whole point ("as if he heard it first") is the sign.
- **Scheduled-future events do exist — on the monster side.** Monster
  actions are pre-scheduled on the fight clock: `_fightTick` sets
  `m.nextActionTick = tickCount + monsterActionInterval(kind, stage,
  hitsTaken)` (`world.js:3449-3451`; interval helper `:797-803`; world
  tick = 650 ms, `world.js:489, 590`), and the guardian's telegraph rears
  2 ticks before its slam (`world.js:3507, 3560-3564`). So the codebase
  knows how to react *before* a known landing — for actors whose actions
  the world schedules. The fox is not one of them.
- **The one fox action with a gather phase:** the charged strike —
  `CHARGE_MS` 550 (`game3.js:8072`, with `DASH_MS`/`FEINT_MS` beside it).
  A charge's release is player-timed, so even here the landing moment is
  not known 120 ms ahead; only its *earliest* possible landing is
  (charge start + 550 ms).

**Verdict: mechanism MISSING in shipped terms — named, not smoothed.**
DESIGN must pick and pin one of (at least) these routes, each with its
cost stated:
(a) **Swing-keyed reinterpretation** — flinch fires at the fox's swing
    start (the `showSwing()` moment in `tryStrike`), i.e. the startle
    reads as preceding the *perceived* landing (the swoosh arc animates
    via `state.swingT`, `game3.js:13962`) while damage still applies
    synchronously. Cheapest, precedent-shaped (a new per-kind sync +
    timestamp idiom), but the −120 ms is then a fiction of perception,
    not of the clock — DESIGN must say so in those words.
(b) **Charge-only literal reading** — the flinch keys to the charged
    strike's gather (`CHARGE_MS`), the only fox action with a windup;
    covers charged blows only, and bare/sword strikes get no startle.
(c) **New scheduled landing** — delay `strikeMonster` application by a
    pinned windup (≥120 ms) after swing start, at least for this kind.
    This is the only route that makes −120 ms literally true, and it is
    a **fight-mechanics change with no precedent** — it changes when
    every affected strike lands, interacts with the brace/glance gates,
    and is far beyond a redesign/new-kind table slice. If DESIGN wants
    the literal reading, this is a Will-sized ruling, not a pin.

## 7. "THE BOOK REMEMBERS" — the recording machinery exists; a distinct Small One record does not

Three different "books" exist in the shipped game; only one of them
remembers kills:

- **The inscription log (the wal) — this is the remembering machinery.**
  `Subspace.log(op, where, detail)` pushes `{seq, op, where, detail}` to
  `this.wal` (`world.js:1940, 1963-1965`). Every kill already writes two
  entries: a `strike` line naming the kind on each landed non-final blow
  (`world.js:3409-3410`) and the `scar` line at death (`:3421-3424`). The
  wal is **persistent and shared**: `backendFlush` inserts each segment
  into the shared log scroll `1.1.1/1.1.1/1.1.1` (`BACKEND.logCoord`,
  `game3.js:2503`) in the format `#<seq> <op> @ <where> — <detail> [<by>]`
  (`game3.js:2777` — the `[by]` attribution is the fox's name, so "which
  foxes did" is already carried by every flushed line). The phext export
  `worldToPhext` (`world.js:6030` ff.) renders the wal as the scroll
  literally titled "# The inscription log" at `1.1.1/1.1.1/1.1.2` inside
  the exported book (realms stand at "book i+2", `:6051-6061`).
- **The collect book is not it.** `renderCollectBook` (`game3.js:3301-
  3315`) renders collectible-character *meetings* from the collectibles
  registry — no kills, no monsters.
- **The kill branch's other record is economic, not memorial:**
  `onMonsterDefeated(m)` in the view's kill flow (`game3.js:8307` ff.) is
  the XS-2 defeat→flux seam (`creditDefeatFlux`) — a credit, not a record
  of which kind died or who killed it.

**The distinctness gap, named:** at home (native realm), the scar line's
detail is the generic "struck out of the world; the place keeps the scar"
— it does **not** name the kind (`world.js:3424`). The kind is named only
(i) in the preceding `strike` lines, and (ii) in the scar line when the
kind died *abroad*, via the per-kind naming chain (`:3422-3423`). So
today, a Small One killed at home would be remembered by the book exactly
as generically as every other kind. A **distinct** Small One record is
achievable entirely inside existing machinery — add the new kind to the
abroad-naming chain (the per-kind idiom every new kind follows) and, if
DESIGN wants the mercy lesson's record to bite at home too, pin a
kind-named home scar detail for this kind in `strikeMonster` — but that
second step is a **new distinction no kind currently has**, and §3.6 does
not say whether "the book remembers" means the generic scar (already
true for everyone) or a named record. **Named unstated; machinery
settled, distinctness is a DESIGN pin.**

## 8. EARS +25% — settled: §3.6 pins the number; both ear precedents are mesh-side

- §3.6 itself pins the measure: ears at **+25%** ("the drift exaggerates
  the truth" — Piglet's ears were the drawing's largest note). This is
  the one Small One number besides the 120 ms that needs no pinning.
- **Ear construction precedents:** Long-Ears' ears are two independent
  articulated groups stored as `userData.longearsEars = {fox, behind}`
  (`game3.js:5936-5957`), posed by `syncLongEars` with their own lags
  (`LONGEARS_EAR_FOX_LAG_MS` 300 / `LONGEARS_EAR_BEHIND_LAG_MS` 900,
  `world.js:4662-4664`); the Prince's ears are a small group pair
  `userData.princeEars = {left, right}` (`game3.js:6007-6037`) whose only
  motion is the ear-flick rotation in `syncPrince` (`game3.js:6572`).
  Neither precedent scales ears by a drift factor — the *scale* idiom
  comes from the Honeybear head (`HONEYBEAR_HEAD_SCALE` 1.10 over a base
  diameter, `world.js:4551-4553`): a `SMALLONE_EAR_SCALE`-style constant
  1.25 over the mesh's base ear size, pinned in world.js with a pure
  helper, is fully precedent-shaped. Whether his ears also *move* (a
  flick, a lag) is **not** in §3.6 — unstated; the flinch (§6) is his
  motion, and DESIGN should not import the Prince's flick or Long-Ears'
  lags (see Constraints).

## 9. VOICE — settled as precedent-shaped: a new bespoke sfx voice; its shape is a DESIGN pin

- The sfx pattern is one bespoke voice per slice, computed by world.js
  helpers and played from the `sfx` object (`game3.js:205`):
  `monsterHurt(kind)` per-kind branches (`:341-398`, bouncer's at `:389`),
  `whistlerWhistle()` (`:414`), `captainRoar()` (`:450`),
  `honeybearHum()` (`:465`), `longearsTick()` (`:484`),
  `princeBranchSnap(bearingDeg)` (`:498`), `bouncerSpring()` (`:524`).
  Voices are fired from the kind's sync, timestamp-Map-gated
  (`whistlerWhistleAt :6297`, `captainRoarAt :6355`, `honeybearHumAt
  :6448`, `longearsTickAt :6497`, `princeSnapAt :6555`, `bouncerSpringAt
  :6601`).
- "A small voice-shaped noise, never resolved into a word" maps onto
  exactly this pattern: a new `sfx` method beside `bouncerSpring`
  (`game3.js:524`), world.js constants/helpers shaping a short
  formant-like phrase that stops before resolution, fired from the new
  kind's sync under a Map gate. **No such voice exists today** (the
  Small One grep is 0 everywhere), and §3.6 pins no Hz, gain, duration,
  or trigger condition (on glimpse? on flinch? on engage that never
  comes?) — the voice's existence and idiom are settled; its parameters
  and trigger are **DESIGN pins, unstated in the record**.

## Hot files — confirmed (EE 1794 line stands, widened by the new-kind recommendation)

EE 1794's hot-files line is confirmed and, under the new-kind
recommendation, takes the Bouncer's widened shape:

- **world.js** — new-kind tables (FIGHT_STAGE_TICKS / NAMES,
  MONSTER_ACTIONS, FIGHT_ACTION_BASE_TICKS, `monsterMaxHp` + spawnHp
  chains), the `spawnMonster` role chain entry, a new `*Rises` helper +
  rise-chain placement (realm per DESIGN §3 above), `_realmSurfaceCount`
  and the other full-cast lists (`:2457, :2470, :2505, :2723, :3180`),
  the strike/scar/morph naming chains (`:3365, :3410, :3422-3423,
  :3447`), a visibility branch only if DESIGN departs from default, a
  `MONSTER_ACCEL` entry only if DESIGN pins one (§5), plus the Small One
  measure block after the Bouncer block (`world.js:4866-4926`; rises
  helpers at `:5017-5022`): flinch lead 120 ms, ear scale 1.25, and
  whatever size/speed/voice helpers DESIGN pins — all as named constants
  + pure helpers.
- **game3.js** — a `buildMonsterMesh` branch for the new kind (after the
  bouncer branch, `game3.js:6063` ff.; ears at +25% in the mesh), a
  `sync<Name>` beside `syncBouncer` (`:6601` ff.) + its dispatch beside
  `game3.js:6803-6804`, the flinch pose wiring per the §6 route DESIGN
  chooses, a bespoke sfx voice beside `bouncerSpring` (`:524`), a
  `monsterHurt` branch (`:341-398`), the THE SMALL ONE entry in
  `MONSTER_INTROS` (`:6141`; bouncer's at `:6158`) + its `introKindKey`
  line (`:6196`), and a `cuteMotion` exemption decision (bouncer
  precedent, `game3.js:6267`).
- **test3.mjs** — new `<kind>:` pins plus the kind's table/seeding/scar
  pins in the per-kind idiom (bouncer added 47; baseline grep `check(` =
  2,519 in demo178).
- build3.py / page3.html expected byte-identical per precedent; built
  outputs (`_built_module3.mjs`, `index.html`, `lite.html`) regenerated
  by build3.py only.

## Constraints from prior slices — not to reuse

- **The Bouncer's measures are his alone** (EE 1782–1783 constraints
  line, extended by his ship): apex hang 350 ms, compressionless
  landing, 47-frame prime bounce cycle, stripe spacing drift ×1.02,
  spring lead 180 ms, 9-stripe count. The Small One's only timing
  measure is his own: the 120 ms flinch lead.
- **Slices 1–5 measures likewise stay with their kinds:** split blink /
  held grin / whistle with flat fifth (Whistler); peg-late step, limp,
  never-blink, stillness (Captain); head +10% / 6° tilt, stitch eye,
  4° gaze offset, fourth-step hitch, mis-gapped hum (Honeybear);
  independent lagged ears (0.3 s / 0.9 s), asymmetric eye closes, binary
  one-stride translation, two-tick sound (Long-Ears); extra antler
  point, 12°/s head turn, doubled eye-shine, 10° shadow offset,
  blind-interval repositioning, mis-panned branch-snap, **ear-flick at
  sound +500 ms** (Prince). In particular the Prince's ear-flick must
  not be re-pointed at the Small One: it is mesa-gated in code and in
  pins (exactly three `_lastSoundAt` writers), and its sign is wrong
  for §3.6 anyway.
- **F-GAME-95's strike flinch is not the Small One's flinch** — it is
  the generic landed-strike reaction for every kind, starts at the
  landing, and is already his by inheritance if he is a fighting kind;
  the §3.6 startle is a separate, pre-action pose (§6).
- **F-GAME-97 stance and F-GAME-96 recoil composition apply as shipped**
  for a new kind (Bouncer DESIGN constraint, carried).
- **No new physics, no gravity-dial change** — the Bouncer DESIGN's
  discipline carries: monsters have no native Y, the dial is the fox's
  instrument; the Small One needs no verticality at all.
- **The mercy tension is his alone:** no prior kind is a non-threat, so
  no prior slice's aggro/pack/engage behaviour may be assumed for him —
  DESIGN pins his engage/aggro/fight-back behaviour explicitly (§4).

## Summary of verdicts

| Gap (EE 1794) | Verdict |
|---|---|
| Kind mapping | **NEW KIND recommended** — established independently from size/speed/role/wisp evidence (§1); kind id itself unstated, a DESIGN pin |
| Drops | **Settled** — scar-only, universal rule verified in demo178 (§2) |
| Realm / rise | **Unstated** — no realm in any record; Nova Prime after `bouncerRises` (3/20) is the precedent-shaped option, not a fact (§3) |
| hp / stages / actions | **Unstated** — full pinning space mapped; fight-back and role questions named (§4) |
| Size / speed | **Unstated numerically** — "very small, very fast" only; constant idioms available (§5) |
| Flinch −120 ms | **Mechanism missing as literally stated** — fox strikes land synchronously; three routes named, (c) is a Will-sized ruling (§6) |
| Book remembers | **Machinery settled** (wal → shared log scroll 1.1.1/1.1.1/1.1.1 with `[by]` fox attribution; export inscription log) — **distinctness unstated**: home scar line names no kind today (§7) |
| Ears +25% | **Settled** — number pinned by §3.6; scale-constant idiom precedent-shaped; ear *motion* unstated (§8) |
| Voice-shaped noise | **Idiom settled** — new bespoke sfx voice + Map-gated sync firing; parameters/trigger unstated (§9) |
