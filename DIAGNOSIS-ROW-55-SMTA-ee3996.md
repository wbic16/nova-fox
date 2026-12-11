# DIAGNOSIS — ROW-55-SMTA (EE 3996): F-GAME-95 a landed strike visibly lands, row 55, Sm + Ta

## Census finding (PACKET-3, demo333 numbering)
Row 55 | F-GAME-95 a landed strike visibly lands | Si ✓ · So ✓ · To ✓ · Sm ✗ · Ta ✗ · Ti ✓ | NOT.
- Si: game3.js strikeFlinchPose offset/tilt/pulse on the struck mesh (world.js strikeFlinchPose).
- So: the Q2 A1 impact sound in the struck kind's material on the landed strike (m5LandedStrikeRows "own").
- To: m4Touch(55) in m4StrikeContact.
- Ti: strikeFlinchTicks decay to rest.
- PACKET-3 notes (Rows 55–59, combat): Sm ✗ — the struck monster's red hit-heat lerps toward STRUCK_AIR_SCENT with M3's 2 Hz danger pulse; that is a shared danger state, and no row in 55–59 is assigned that leg, so it is INDIRECT for each. Ta ✗ — the flinch tilt and pulse (55), the recoil squash (58) and the stance lean (59) are silhouette changes, but none routes through Q4/M6 (no shapeRecipe or M6 entry for these rows).

## Already-complete check (EE 3996, live demo369 tree at exo b1ab987)
Not complete: no `ROW55`/`row55` mechanism in game3.js or test3.mjs (grep
count 0 for both, verified at prep and at baseline), and
m5LandedStrikeRows carried no row-55 scent-class or shape assignment
(its only scent line is Row 84's kind-gated Bouncer flash). Port proceeded.

## Design choices, grounded in the tree's own machinery
- Sm class source: the struck kind itself. Row 55's own M4 entry
  (M4_ROWS[55]) names its material "kind" (fam M4-F1, action A1,
  seam "applyStrikeHit + tryStrike: the landed-strike block").
  GROK-1B's kind table names that stuff: scentClassFor(kind) —
  husk S-EMBER, bouncer/guardian S-METAL, mesa/bracehold/reach/
  pillar S-STONE, pale S-ROT, moss/thicket/undercut/withe
  S-GROWTH, flicker/stratum/wisp S-COLD, smallone S-GLIMMER,
  bloom/surface S-SWEET (world.js SCENT_KIND_CLASS). So the
  struck body resolves that class; the hex comes from
  SCENT_CLASSES[cls].hex, state-marked classes refused, never a
  hand-written hex, no new table row added. The shared S-DANGER
  hit-heat was rejected as the Sm source: that is exactly the
  state colour the census refused as INDIRECT for this row, and
  the strike does not announce danger — it announces the kind
  that was struck. Row 84's Bouncer flash (scentClassFor on one
  kind, at this same recorder) is the direct precedent; row 55
  is the general landed strike, so the answer covers every
  classed kind and stays silent (null) for an unclassed one.
- Ta verb: FILL, and only FILL. A count fills its shape — the
  B-1 floater precedent and Row 33's contact frame (a monster-
  recipe frame keyed at an event). The shape is the struck
  kind's own silhouette: shapeRecipe("monster:"+kind) through
  the M6 resolver → family BEAST, the kind's one-line
  silhouette key, primitive monster-<kind>; the measure keyed
  to it is the strike's own quantity — the consecutive-hit
  streak (m._q2HitStreak) the shipped Q2 A3 recoil line already
  counts at this event, incremented at both strike sites just
  before m5LandedStrikeRows runs — capped at the frame's 12
  segments, fill = twelfths of the streak. NOTCH was rejected:
  Row 124 (CX5-1, The Blow Lands) already cuts the struck
  body's top edge with the NOTCH frame at this same event; a
  second claim on that cut would double-count one mark, and
  row 55's frame must be its own. TURN rejected (a value shown
  on a token; the strike shows a count, it does not turn),
  SHRINK (consumed/eaten — the muffin's stages), SPLIT
  (broken/spent — the ward). No sixth verb. The fill is a
  rendering measure only: the streak is read, never written;
  no damage, recoil or economy number moves.
- Rendered path: the Row 84 halo idiom, generalized. The
  recorder (row55StruckStrike, in the ROW55-RUNTIME block)
  resolves the frame at the event and arms a per-monster flash;
  row55StepHalo, called from syncMonsterMeshes beside Row 124's
  strikeNotch record, draws one additive halo sprite per struck
  mesh — tinted with the frame's class hex (Sm), opacity from
  scentHaloK at tier 0.6 eased out over ROW55_FLASH_MS = 700
  (the hit-heat window's own length, so the class answer lasts
  exactly as long as the burn it stands apart from), and scaled
  by row55HaloScale(frame) = HALO_SIZE × (0.75 + 0.45 × fill)
  (Ta: the halo stands fuller as the streak fills). The frame
  is recorded on the mesh (userData.strikeShape55 while the
  flash lives, null at rest — Row 124's strikeNotch recording
  idiom) and exposed by the strikeShape55 play hook. The halo
  is its own sprite, outside mesh.userData.mats, so the heat
  loop's red lerp never touches it and it never touches the
  body. Every unstruck monster (no Map entry) renders exactly
  as before, and the Row 84 / Row 96 halos beside it stand
  intact.
- Harness guard: the wiring line in m5LandedStrikeRows is
  typeof-guarded (the Row 84 idiom on the line directly above
  it), because harness scopes that execute the recorder's
  source may carry no row-55 runtime. In play the function is
  defined and the line fires. This is named here, not a re-pin:
  no standing pin's text or assertion changed.
- Placement: the pure block stands inside the Q4/M6 region
  after ROW51SMTA-END. It makes no resolver/sound calls the Q4
  boundary guard bars — it only reads the scent kind table and
  shapeRecipe. The runtime and wiring stand with
  m5LandedStrikeRows and syncMonsterMeshes, the sites they ride.

## Scope held
Sm + Ta only. Si (strikeFlinchPose and its mesh writes), So
(the A1/A3 impact lines and the M5 "own" record), To
(m4Touch(55) in m4StrikeContact) and Ti (strikeFlinchTicks /
monsterHitAt, the flinch-heat clock) stand as shipped — the
shipped strike lines byte-identical, pinned by PIN-R55-G.
world.js untouched (the P10 byte-pin stands); strikeMonster,
the streak counter and the recoil untouched; no economy or
damage number moved.

## Named re-pins
None. All standing guards pass unmodified on the final ported
tree (4314 passed / 0 failed ×2), on the first ported run —
no fix pass was needed.

## Deviations from the Row 49/51 floater pattern, named
1. **Rendering vehicle:** Rows 49/51 rode the coinFloater
   pending seam because their sites were floaters. Row 55's
   site has no floater — its shipped answers are the flinch
   pose, the hit-heat and the crosshair tell. The legs ride
   the tree's struck-body idiom instead (Row 84's halo sprite
   + Row 124's mesh-recorded frame), generalized from one
   kind to every classed kind. The pure-block + pending-record
   discipline, the resolver-derived class, the FILL verb and
   the pin set (0..4/G/B/BG) are the Row 49/51 pattern,
   unchanged.
2. **Silhouette key per kind:** Rows 49/51 carried one derived
   key for one surface. Row 55's frame takes the struck kind's
   own codified key from the M6 resolver (18 keys), so no
   single ROW55 key constant exists; PIN-R55-2 pins the frame's
   key to the resolver's own for the kind.
