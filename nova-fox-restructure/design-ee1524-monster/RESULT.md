# DESIGN recon EE 1524 — new monster grounding in demo98 (read-only)

**Monster: THE PALE — kind id `pale` — Halycon Vector.**
**Contradiction check vs coordinator context: NO contradiction of the verified hub facts** (head, tree, REACH consumption all confirmed below). **One correction to a prior design record, not to the coordinator context:** EE 1516's claim that Halycon has "no axis on which it is first" is **refuted by demo98 code it did not weigh** — see §3. This design therefore takes the Halycon path the task allowed, on new grounded evidence, and records the EE 1516 rejection and its rebuttal explicitly (§3, §5).

Evidence class: read-back, hub-side only. Hub: aletheia-core via fleet-ssh.sh; scripts scp'd to /tmp and invoked by bare path. Scripts + verbatim output in this dir: `hub-recon.sh`→`hub-recon.out`, `hub-recon2.sh`→`hub-recon2.out`, `hub-recon3.sh`→`hub-recon3.out`, `hub-recon4.sh`→`hub-recon4.out`, `run-hub.sh`. Nothing edited, built, tested, staged, pushed, merged, stamped or triggered; DEV-LOOP-LOG.md not modified. Snapshot: Sun 2026-11-29 09:42 CST — hub EE formula reads **1524** (hub-recon.out head), agreeing with the tick label.
Context: EE 1523 HARVEST+CHOOSE chose a new monster (monster stream), grounded in the demo98 cast. Prior designs: THE WITHE (EE 1497, demo96), THE BLOOM (EE 1507, demo97), THE REACH (EE 1516, demo98, shipped EE 1522).
Rulings preserved: the Lance stays unruled/dormant, token parameters (n)/(o) keep draft behavior, price is $6 via Gumroad only. Drops scar-only. No new verbs/physics/gravity/flee/drop systems.

## 1. Recon verdicts — hub state verified, no contradictions

- HEAD == origin/exo == ls-remote exo == `bd6e4471250c2527cd42304d9e3e3e07a67adad1` ("demo98: stamp NF_SHIP_EE:1522"), branch `exo`, fetch exit 0. Log: bd6e447 / 8226b6f (demo98: THE REACH, unit 1814/0) / 97d43ad (demo97 stamp EE 1513).
- Tracked dirty: **0** (untracked known only: builds/demo28/, demo74/, demo75/, demo76/, hub-verify-ee1080-readonly.sh).
- REBASE-NEEDED in top-level *.md in ~/nf-repo: **total 0** (BUILD-QUEUE 0, JOY-BANTER-DRAFT-EMISE 0, JOY-BANTER 0, MR-ENTRY 0, README 0).
- demo98/index.html: exactly **1 × NF_SHIP_EE:1522** (valued count 1); sha256 `54981ed8e79da75bb2836e5d789a3693d67cf9562e65227120289660fff916d9`, 6,273,493 bytes.
- Highest tree: **demo98**; **demo99 absent** (verified) → next free tree = demo99.
- Files: builds/demo98/world.js 4853 lines, game3.js 13342, test3.mjs 11404.

## 2. Existing cast (demo98, world.js unless noted)

Fight-clock tables, world.js L515–552 (verbatim hub-recon.out):

```
FIGHT_STAGE_TICKS  surface [4,14]  husk [12,28]  flicker [5,15]  bracehold [8,20]
                   undercut [4,14]  stratum [8,20]  thicket [6,16]  withe [7,18]
                   bloom [9,22]  reach [7,17]  guardian [10,24]  wisp []
FIGHT_STAGE_NAMES  surface [Glimpse-true,Kindled,Unbound]  husk [Banked,Cracked,Molten]
                   flicker [Still,Stirred,Alight]  bracehold [Settled,Rooted,Entrenched]
                   undercut [Scored,Carved,Hollowed]  stratum [Layered,Faulted,Sheer]
                   thicket [Shaded,Canopied,Crowned]  withe [Hung,Loosed,Fallen]
                   bloom [Budded,Bloomed,Overblown]  reach [Flat,Level,Crossed]
                   guardian [Keeper,Woken,Heart-Bared]  wisp [Pale]
MONSTER_ACTIONS    surface [lunge,spit,guard]  husk [spit,lunge,brace]
                   flicker [lunge,spit,guard]  bracehold [brace,spit,lunge]
                   undercut [spit,guard,lunge]  stratum [guard,lunge,spit]
                   thicket [guard,spit,lunge]  withe [lunge,guard,spit]
                   bloom [spit,lunge,guard]  reach [lunge,spit,guard] (reuse)
                   guardian [shadow-spit,roar]  wisp []
FIGHT_ACTION_BASE_TICKS  surface 5, husk 7, flicker 5, bracehold 6, undercut 5,
                   stratum 6, thicket 5, withe 6, bloom 6, reach 5, guardian 6, wisp 0 (L552)
MONSTER_ACCEL (L391)  surface 1.0, flicker 2.0, husk 0.5, bracehold 0.5,
                   guardian 1.0, withe 2.0 — undercut/stratum/thicket/bloom/reach: no entry → 1.0
```

| kind | name | native realm(s) | hp (spawnMonster L2367) | role (L2369ff) | spawn rule | traits |
|---|---|---|---|---|---|---|
| surface | THE GLIMMER | every realm | 3 | hunter, or stalker 1-in-3 | default rise kind | pack (strike-share L247x + `_noteSeen` L1898); phase 0; accel 1.0; carriable; cap-counted |
| flicker | THE FLICKER | Nova Prime | 2 | hunter | `flickerRises` %5 (L3412ff) | burst 3 / stop 6 clock; visibility inverted while bursting; pack; accel 2.0; carriable; cap-counted |
| husk | THE CINDER HUSK | Ashfall | 4 | hunter | `huskRises` %4 (L3398) | solitary; snare-deaf (L1738); half pace, accel 0.5; spit 9; phase≠2; own PointLight; carriable; cap-counted |
| bracehold | THE BRACEHOLD | Ni-Knight + Logos | 4 | hunter | `braceholdRises` %4 (L3430) | half pace, snared ×0.25 composed; accel 0.5; brace glance frontal-only (its alone); de-facto solitary; phase≠2; carriable; cap-counted |
| undercut | THE UNDERCUT | Delta Wood | 3 | hunter | `undercutRises` %4 (L3437) | pack; base 5; spit 11; no accel entry; phase 0; carriable; cap-counted |
| stratum | THE STRATUM | Trust Fall | 3 | stalker only | `stratumRises` %4 (L3444) | solitary; base 6; spit 11; phase 0; carriable; cap-counted |
| thicket | THE THICKET | Elven Path | 3 | hunter | `thicketRises` %4 (L3451) | pack; base 5; stages [6,16]; spit 11; phase 0; carriable; cap-counted |
| withe | THE WITHE | Best Willow | 3 | hunter | `witheRises` %4 (L3458) | solitary; base 6; stages [7,18]; accel 2.0, no burst clock; spit 9; phase 0; carriable; cap-counted |
| bloom | THE BLOOM | Orchid Flow | 3 | hunter | `bloomRises` %4 (L3465) | solitary; base 6; stages [9,22]; no accel entry; spit 11 (ternary not extended); phase≠2 at normal pace; carriable; cap-counted |
| reach | THE REACH | Plain View | 3 | stalker only | `reachRises` %4 (L3472) | solitary; [lunge,spit,guard] reused, base 5; stages [7,17]; spit 9 (ternary extended L2555); phase 0; no accel entry; carriable; cap-counted. Shipped EE 1522 |
| guardian | THE KEEPER | Dungeon/Hall, Nova | 30 | boss state machine | spawned once at scroll creation | [shadow-spit,roar] base 6, range 12; NOT carriable, NOT cap-counted |
| wisp | TRAINING WISP | Nova set-piece | 2 | none | set by the view | [] / 0; always visible; NOT carriable, NOT cap-counted |

Shared discipline for every hunting kind (kind lists at world.js L1758, L1771, L1804, L1956, L1987, L2217, L2275 — all now include reach): FAMILIAR_RANGE 24, DISENGAGE_TICKS 10, REENGAGE_TICKS 30, PURSUIT_CAP 2 cells, strike arc ±60°, turn cap 25°/tick, accel-bounded movement (F-GAME-51). Cap: `_realmSurfaceCount` (L2214–2217) counts surface+husk+flicker+bracehold+undercut+stratum+thicket+withe+bloom+reach toward REALM_SURFACE_CAP 32. Pack seats are exactly {surface, flicker, undercut, thicket}: strike-share list (strikeMonster, hub-recon4.out) and `_noteSeen` call-sites L1898–1900 name no other kind. Scar list (strikeMonster L2500–2501) names the native realm for husk/bracehold/undercut/stratum/thicket/withe/bloom/reach carried kills (flicker is the fall-through name).
**Drops: scar-only for every kind — no drop/loot system exists in code** (death = BLOCK.SCAR override + log line). Snare law: SNARE_TICKS 6, SNARE_FACTOR 0.5; husk alone deaf (L1738: `snared = m.kind !== "husk" && …`), bracehold alone ×0.25 composed (L1887/L1919), flicker alone stop-lengthened.
Visibility (monsterVisible, world.js L2410ff, verbatim hub-recon2.out): wisp always; engaged always; husk phase≠2; bracehold phase≠2; bloom phase≠2; flicker inverted while bursting; default (surface, undercut, stratum, thicket, withe, reach) phase 0 only.
Spit ranges (_fightTick ternary, world.js L2555): 12 guardian (shadow-spit), **9 husk+withe+reach**, 11 standard for every other spitter.
PORTAL_ORDER (game3.js L10305–10306): trust, ashfall, logos, willow, elven, delta, halycon, ni-knight, orchid, plain, nova. **Halycon is now the ONLY portal realm without a native kind** (plain was filled by reach at EE 1522). Workshop (guarded out in seeding), blade-guide (guarded out), jenny-codex (tune-only, off PORTAL_ORDER) excluded for cause, as before.

## 3. The Halycon rejection, confronted — new grounded evidence EE 1516 did not weigh

EE 1516 rejected a Halycon kind for cause: "no superlative on any axis… amp 2 / density 0 / canopy 'none' / mix 'pale', with no lushT or dryT in its record at all… a phase≠2 halycon kind would merely copy the bloom's pairing onto barer ground… (Halycon's mix is 'pale', not lush — nothing holds a thing in view there)". That audit read only REALM_GEN. Demo98 code it did not cite establishes:

1. **Halycon is the brightest, clearest realm in the world.** REALM_PALETTES (world.js L248, hub-recon4.out): halycon fogNear **36** / fogFar **120** — both the largest values in the table (next: plain 32/108) — hemiI **1.1** (the table's maximum; next 0.95), sunI **1.7** (tied maximum, with plain). On the palette axis Halycon is first on three of four measures. **Something does hold a thing in view there: the light itself.** A phase≠2 kind in Halycon is grounded in the realm's recorded light, not copied from Orchid's lush — the in-world reason differs (brightest light vs lushest ground) even though the visibility branch is shared, exactly as husk and bracehold already share phase≠2 for different in-world reasons (banked fire; planted stance).
2. **Density 0 is a superlative, not an absence.** Halycon is the only portal realm with density **0** (REALM_GEN L902) — the minimum, uniquely held among portal realms (only the guarded workshop/blade-guide share 0). Its trees pass reads it directly: "Halycon stands bare" (world.js L4075, hub-recon4.out; test3.mjs L3260 pins "no wood in a whole chunk").
3. **Mix "pale" is unique and mechanically real.** Halycon is the only realm with mix `"pale"`, and it has its own surface branch (world.js L3866–3872): *"Halycon's pale flats: sandstone dusted with shale where the patch field rides high"* — `patchField(realmId,x,z) > 0.55 ? BLOCK.SHALE : BLOCK.SANDSTONE`. The patch field's own doc (L952) names "Halycon's dusting" as one of its two jobs. EE 995 left Halycon's surface byte-identical to Logos'; P-5 parted them measurably (test3.mjs L4386–4388).
4. **Its tunnel lining is BLOCK.VAULT** (TUNNEL_BLOCKS, world.js L3042) — the only realm lined in vault, one distinct substance per realm by the table's own rule.
5. **Second-widest wavelength:** s1 34 / s2 10, second only to plain's 40/12; amp 2 / amp2 1, second flattest portal ground after plain.

The other two EE 1516 objections stand and are honored, not overridden: **no flee behaviour exists** (grep `flee` in world.js returns only two comments about a *fleeing fox*, hub-recon3.out — no monster flee mechanism; this design does not flee), and **a stalker in Halycon would be the reach design on less distinct ground** (this design is a hunter, not a stalker). The rejection is therefore answered on its own terms: the missing superlative and the missing phase≠2 ground both exist in code the earlier recon did not read.

**Remaining unused-mechanic audit (demo98):** all 6 brace-free permutations used (reach reused surface/flicker's); brace triples still borrow husk/bracehold identity. Stage pairs used: [4,14]×2, [5,15], [6,16], [7,18], [8,20]×2, [9,22], [7,17], [10,24], [12,28]. **Unused in the established grain: [6,18], [10,20].** Base ticks: 5 (×5 incl. reach), 6 (×5), 7 (husk alone), 0 — no unused value; reuse only. HP: 2 (flicker, wisp), 3 (×7), 4 (husk, bracehold), 30 — reuse only. Accel values all used; a third 2.0 or third 0.5 still rejected for cause (EE 1516). Visibility pairings still unclaimed in demo98: phase≠2 has never been paired with **hp 2**, nor with a pack kind, nor with a stalker; phase 0 has been paired with everything except a pack kind at range 9. Roles: stalker natives = stratum + reach; every other native is a hunter.

## 4. Design — THE PALE, in the world's terms

- **Name / kind id:** THE PALE (`pale`) — a glimmer that learned the halycon: in the brightest, barest realm, where nothing grows and the ground itself is only sandstone dusted pale with shale, this is the thing the light could not burn off — a dusting of the dark that stayed. (Its name is the realm's own recorded word: mix `"pale"`, "Halycon's pale flats", world.js L902/L3866 — as a withe was the willow's strand, a bloom the orchid's opening, a reach the plain's level stretch.)
- **Realm:** Halycon Vector only — roll, base 12, amp 2, amp2 1, s1 34, s2 10, **density 0 (stands bare)**, trunk 3, canopy "none", **mix "pale" (unique)**, surface sandstone dusted with shale where the patch field rides high (>0.55); **palette fogNear 36 / fogFar 120 / hemiI 1.1 / sunI 1.7 — the brightest, farthest-seeing realm** (REALM_GEN L902; REALM_PALETTES L248; surface branch L3866–3872).
- **Shape:** patterned on the reach branch of buildMonsterMesh (game3.js L4827ff): a dark-thing body flattened and spread thin like a dusting that never settled — low, wide, pale-rimmed; flat dust planes scattered across its back in the surface's own two substances (sandstone pale, shale grey) so at rest it reads as one more dusted patch of the flats; the shared eye pair sits low at the front. Eye emissive **0xd8d8c8** at intensity **1.5** (a new eye color — the cast's pale register between stratum's 0xc8d4e0 and bloom's 0xf0b8d8; intensity 1.5 reuses thicket's value). Body color `0x12100c`, scale (1.35, 0.55, 1.1), body y 0.55; four dust slabs (BoxGeometry 0.55×0.08×0.5) in shades [0x2a2418, 0x33291a, 0x23231f, 0x3a2f1e] laid across the back. No PointLight of its own (the husk owns the low light).
- **Behavior:** **hunter only** (never stalker — stratum and reach own interception; a halycon stalker was rejected at EE 1516 and stays rejected); **solitary** (in neither pack list — no strike-share entry, no `_noteSeen` call-site, and no pack call reaches it; on density-0 bare ground there is no pack to call, and the pack seats stay {surface, flicker, undercut, thicket}); fight cycle **[spit, lunge, guard]** (reused — the bloom's permutation; the brace-free space is exhausted and reuse is the cast's own precedent, reach at EE 1516/1522 last; its identity is its light and its thinness, not its cycle); **visible phase≠2** (extended in monsterVisible on the bloom precedent — the brightest light in the world holds it in view two phases of three, as Orchid's lush held the bloom; it does not phase-dance); **snare: normal** (pace ×0.5 while snared; only the husk is deaf); shared haunt/disengage/re-engage discipline (FAMILIAR_RANGE 24, DISENGAGE_TICKS 10, REENGAGE_TICKS 30) with no exemption; local hunt rise unchanged (surface only, every native kind's precedent).
- **Teaching:** the exposure lesson: in the brightest realm there is almost no glimpse-game — this thing is *there*, shown two phases of three, coming straight at you across bare ground with nowhere for either of you to hide. It is thin (hp 2 — the lightest fighting native): the lesson is commitment, not caution — close and finish it in two strikes before its full-range spit (11) wears you down at distance; do not trade shots across the flats with a thing the light keeps handing back to your eyes.
- **Drops:** scar-only, exactly as every kind — BLOCK.SCAR override + log line; if carried and killed abroad, the scar line names Halycon Vector (add `pale` to the strikeMonster scar kind ternary, world.js L2500–2501).
- **Numbers:** hp **2** (sword/paw ×2, Lance ×1 — the flicker's count, but on a solitary hunter; its hardness is its exposure and its range, not bulk); FIGHT_STAGE_TICKS **[6,18]** (verified unused pair — thicket's first tick at a slower second deepening); stage names **[Dusted, Shaled, Bared]** (no collision with any of the 35 stage names in use; "Pale" itself is the wisp's stage name and is deliberately NOT reused as a stage name); MONSTER_ACTIONS **["spit", "lunge", "guard"]** (reused bloom permutation — explicitly NOT a new sequence); FIGHT_ACTION_BASE_TICKS **6** (reused — bracehold/stratum/withe/bloom value; interval max(3, 6−stage) = 6/5/4); spit range **11** (the standard — the _fightTick ternary is **NOT** extended for this kind; a short spit belongs to closed or crossing ground, and the flats' lesson is fought at full range); spawn **`paleRises`: `kernels.hash(\`${seed}|pale|${sx},${sy}\`) % 4 === 0`** (1-in-4, the standard native modulus), Halycon Vector scrolls only, in _createScroll's riseKind chain (world.js L1354–1372, as a new branch beside the reach branch L1368–1369); **accel: NO MONSTER_ACCEL entry** (default 1.0 — the undercut/stratum/thicket/bloom/reach precedent; a third 2.0 would erase the spool signal, EE 1516); **carriable: yes**; **cap-counted: yes** (add to the _realmSurfaceCount kind list, L2217, and to the shared kind lists at L1758, L1771, L1804, L1956, L1987, L2275).
- **View/sound numbers for the builder** (game3.js, patterned on reach): MONSTER_INTROS entry — name "THE PALE", epithet: "a glimmer that learned the halycon — the brightest light in the world could not burn it off; it stays in view and comes straight across the bare flats, so close and finish it in two strikes, never trade shots at range"; introKindKey branch returns "pale"; hurt sound branch after reach (L353ff): tone 175 sawtooth peak 0.16 decay 0.2 slide −70, noise peak 0.2 decay 0.2 freq 950 highpass (a dry dust tear — values between bloom's and reach's registers, no new sound mechanism); morph tone **148** / noise freq **610** in the monsterMorph ternaries (L376–377, between bloom 144/580 and reach 152/640); rift-carry view lists (L7334, L7608) gain `pale`.

## 5. Rejected for cause (grounded in demo98 code)

- **A second kind in an existing realm** — every other portal realm already has its native kind; a second kind there spends a realm's identity without filling the one remaining gap (Halycon, PORTAL_ORDER game3.js L10305–10306), and §3 gives Halycon grounded standing the EE 1516 audit lacked. Rejected in favor of the grounded Halycon kind, per the task's either/or.
- **A fleeing / pale-ghost halycon kind** (the pre-EE 1516 sketch) — no flee behaviour exists in the hunt (grep evidence, §3); still impossible without a new system. Rejected, as EE 1516 held.
- **A stalker halycon kind** — would be the reach design on less distinct ground (EE 1516, still true: stratum + reach own stalker; Halycon's distinct axes are light and bareness, not crossing geometry). Rejected.
- **A pack halycon kind** — pack membership on density-0 bare ground contradicts the realm's record (stands bare, L4075) exactly as a pack plain kind contradicted density 0.003 at EE 1516; phase≠2 + pack remains unclaimed for that same reason everywhere sparse. Rejected.
- **Accel 2.0 or 0.5 for the pale** — a third entry at either value erases its signal (flicker+withe spool; husk+bracehold bulk); the pale is neither a tempo kind nor a bulk kind. Rejected; default 1.0.
- **Spit range 9 for the pale** — short range is the husk/withe/reach lesson (closed ground, strands, the crossing); on the brightest open flats it would teach the reach's lesson a second time. Rejected; ternary untouched.
- **hp 3 or 4** — hp 3 is the cast's default (×7) and would make the pale a bloom-clone in numbers; hp 4 is the husk/bracehold bulk register. The dusting-thin hp 2 is the grounded count for a thing that is a surface film of dark. (hp 2 native is otherwise flicker-only, and the flicker is a pack tempo kind — no collision.)
- **Any brace-permutation kind** — 16 of 18 brace triples unused, but every one borrows the husk's or bracehold's identity verb; the frontal-only brace exception stays bracehold's alone. Unchanged from EE 1516.
- **A second burst/stop kind** — dilutes the flicker's tempo identity (kind-branched flicker code, not a shared table). Unchanged.
- **Workshop / Blade Guide kinds** — monster seeding explicitly guarded out for those set-piece realms. **Jenny Codex kind** — tune-only, off PORTAL_ORDER.
- **Any gravity/flee/water kind** — gravity never acts on monsters, no flee behaviour exists, no water medium exists.

## 6. No-new-verbs check — CONFIRMED, with one new pairing named precisely

The design uses only [spit, lunge, guard] (existing verbs, in the already-used bloom order — no sequence claimed as new), the rise-hash idiom (`%4 === 0`, the husk/bracehold/undercut/stratum/thicket/withe/bloom/reach pattern), solitary-by-omission (stratum/withe/bloom/reach precedent), hunter-by-assignment in spawnMonster (the majority precedent), one added branch in monsterVisible (the bloom precedent — an existing mechanism, not a new one), and table values (stage pair [6,18] verified unused, stage names with no collision, base ticks 6 reused, hp 2 reused, spit 11 standard with the ternary untouched, no MONSTER_ACCEL entry). **The one genuinely new pairing of existing mechanics, named precisely: phase≠2 visibility (monsterVisible branch) + hp 2 + solitary hunter — no kind in demo98 holds it (the phase≠2 kinds are hp 4 husk, hp 4 bracehold, hp 3 bloom; the only hp-2 fighting kind, the flicker, is a pack kind with inverted-burst visibility).** It is also the first native kind in a density-0 / mix-"pale" realm. Zero new verbs, physics, gravity coupling, flee behaviour, visibility mechanism, or drop system.

## 7. Hot files (one line)

world.js (fight tables L515–552, MONSTER_ACCEL L391 untouched, riseKind chain L1354–1372 beside the reach branch L1368–1369, shared kind lists L1758/L1771/L1804/L1956/L1987/L2275, _realmSurfaceCount L2214–2217, spawnMonster hp chain L2367 / role chain beside the reach entry, monsterVisible beside the bloom branch L2425, strikeMonster scar ternary L2500–2501, _fightTick ternary L2555 untouched, `paleRises` after reachRises L3472–3474), game3.js (hurt branch L353ff / morph ternaries L376–377, buildMonsterMesh eye ternary L4669–4670 + new `pale` branch after reach L4827ff, MONSTER_INTROS L4871 + introKindKey L4904ff, rift-carry view lists L7334/L7608), test3.mjs (import L24 — add `paleRises`; new per-kind section patterned on the reach section L7486ff); build3.py untouched.

## 8. Proposed next tick

BUILD — dispatch a builder in fresh demo99 (copy of demo98 lineage at exo bd6e447) implementing THE PALE exactly per the numbers above, hub-side, with unit coverage patterned on the reach section; no stamp, no staging (producer tree).
