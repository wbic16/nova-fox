# Portal Integration — design (EE 1617)

Will's played verdict on the EE 1603 build (EE 1616, verbatim):
*"still glitchy - portals don't integrate well with the game - they
feel tacked on and clumsy."*

The routing is not the problem. F-GAME-52's mechanism held —
crossings connect genuinely different realms, the codes name the
realms they open. What failed is everything around the routing:
the journey leaves the game's own verbs and surfaces at every
beat. Evidence: the played-path diagnosis,
`~/workspace/nova-fox-restructure/diagnosis-ee1616-portal/RESULT.md`
(EE 1617) — eleven findings, ranked, each with code and replay
evidence. This design is the smallest set of changes that makes
the journey one continuous act of play.

## The integration standard — the game's own best transitions

The craft already exists in this codebase, twice:

- **The monster intro hold** (`startIntro`): a new thing is
  *introduced* — named on a card with an epithet that teaches its
  rule, the world dimmed around it, the threat held harmless for
  2,100 ms while the player reads.
- **The transit music**: a dedicated TRANSIT track crossfades in
  over 1.2 s at transit entry and the destination realm's own
  track over 2.5 s on arrival. The music never flash-cuts. It is
  the one fully integrated leg of the journey (diagnosis
  finding 11) and it is not touched by this design.

The portal journey is integrated when every beat meets the
standard those two set: nothing unnamed, nothing instant that
could be continuous, nothing announced that isn't true.

## The journey, beat by beat — what changes

### Slice 1 — Arrival tells the truth (THE FIRST SLICE; the worst seam)

The diagnosis names the worst seam as one stretch: *from the
along-12 cut to the first seconds standing in the new realm.*
This slice repairs that stretch end to end. Three changes, all
inside `doCross`'s arrival moment:

1. **Every realm announces itself by its own name.** Today
   `doCross` has two arrival beats: Ashfall's, and BEAT-cross-nova
   — *"Nova Prime! Home Base and safety. The monsters cannot find
   you here."* — spoken for the other twelve realms, including
   realms where the safety promise is false. Replace the binary
   branch with a per-realm arrival line for all 14 realms, drawn
   from the realm's own identity in `world.js` (its name and what
   is true of it), in the game's voice. Nova keeps BEAT-cross-nova;
   Ashfall keeps BEAT-cross-ashfall; the other twelve gain lines
   of the same shape — the realm's name first, then one true
   clause. No line promises safety the realm doesn't keep.
2. **The arrival line is the last word at the arrival instant.**
   Today `joyMorseOnExplore("enter")` fires its Morse-dial lesson
   into the same `#comms` slot as the final call of the crossing,
   overwriting the arrival toast before it can be read (replay:
   Ashfall, Workshop, and Logos arrivals all displayed the Morse
   line). A crossing-enter no longer triggers the explore lesson's
   toast. The lesson keeps its other triggers; the arrival toast
   stands for its full read time.
3. **Arrival faces the way home, and says so.** Today the fox
   lands on the same (8,8) square in every realm, facing his
   departure heading, with the return ring 3.4 blocks *behind*
   him, never mentioned. On a via-link arrival, `doCross` turns
   the fox to face the return ring standing at the far end of his
   link, and the arrival toast names it: the realm's name, and
   that the ring home stands before him. The guide's "re-tune to
   go back" teaching stays true — but the standing door is now
   the first thing he sees, not a secret behind his back.

**One silence is preserved by ruling:** the death rescue's
arrival in the Workshop (F-GAME-56 — Joy pulls you to 168 and
does not tell you where you are) gains *no* naming beat, no
toast, no turn. The arrival announcement applies to voluntary
link crossings (tune, panel, viewport); the rescue's crossing
context is distinguishable at the seam and stays silent.

**Pins (journey beats touched):** arrival beat selected per
destination realm for all 14 realms (nova → its own line,
ashfall → its own line, workshop → a Workshop line with no
safety promise, one panel realm → its own line); no
BEAT-cross-nova on any non-Nova arrival; `#comms` at the arrival
instant carries the arrival toast, not the Morse lesson;
via-link arrival yaw faces the return ring within a small
tolerance and the landing square is unchanged; rescue arrival
fires no arrival beat and no arrival toast.

### Slice 2 — The tunnel runs where the ring points

Diagnosis findings 2 and 7. The ring is planted along the fox's
yaw; the bore snaps to the dominant cardinal axis, so a diagonal
crossing bends his walk 45° against a wall, and the crossing
fires at along ≥ 12 of a 15-block bore — he vanishes mid-bore,
short of the far disc that dresses its end. The fix direction:
the bore is crafted along the direction the ring actually
stands (the link's own geometry), and the crossing executes at
the far disc, so the walked tunnel is walked out of. The entry
flash stays; whether the cut keeps its second flash is decided
against the music's standard — a crossfade-shaped transition,
not a second strike — when this slice is designed in detail.

### Slice 3 — One door, honestly kept

Diagnosis findings 3, 5, and 10. The realms panel and the
instrument are one system presented as two: the panel opens
eleven realms with no tune and never says tunes exist; the three
portal-code realms are on no panel. The panel rows name their
tunes (the tune is shown as the way, the click as the shortcut),
so the instrument is taught by the surface that bypasses it.
A tune that names no realm currently opens a silent hash-pocket
~90 blocks away with a generic toast: the pocket hop itself is a
designed mechanic and stays, but it is *named* as what it is —
a small fold in this world — so a fumbled tune reads as a
fumble, not an unexplained teleport. And when a new tune folds a
standing cross-realm link, the fold is announced ("the ring home
folds as the new rift opens") — today `openRift`'s `closeRift()`
destroys the player's way home without a word, and the ruled
promise "it's not a 1-way trip" dies silently with it.

### Slice 4 — A portal in the world (later; named, not designed here)

Diagnosis finding 4, the root of "tacked on": nothing in any
realm *is* a portal — `openRift` is only ever called by the tune,
the panel, the viewports, and the rescue, so a player who misses
guide step N-05 can walk every realm forever and never see the
game's central object. A standing, findable rift presence in the
world (at Arrival, or at realm landmarks) is the deepest
integration change and the largest; it is named here so it is
not lost, and designed separately when slices 1–3 have landed.

## Named, and NOT changed by this design

- **Diagnosis findings 6 and 8** (the instrument laid over the
  movement keys; the permanent bore a folded link leaves in two
  landscapes): real, recorded, and out of the smallest set.
  Finding 6's mitigation today is legibility — the number row is
  the clean surface, and slice 3's panel work can say so; the
  key map itself is not remapped here. Finding 8's bore is
  inscribed on the shared tunnel scroll; healing it is a
  world-record change, not a journey change, and waits for its
  own design.
- Portal codes and their destinations, exactly as ruled
  (666 → blade-guide, 867/539 → jenny-codex, 314 → origin
  crossing, 168 → the Workshop, 1-4-9 the bridge). `chordTarget`'s
  routing table is not touched.
- PORTAL_ORDER and DIAL_REALMS membership — the panel/instrument
  realm sets stay as ruled; slice 3 changes presentation, not
  membership.
- The Workshop's 168 semantics, the viewports, and the death
  rescue's silence (F-GAME-56).
- The flight gate (`flightUnlocked()`, purchase surfaces only).
- The landing squares (ARRIVAL (8,8) in every realm) — wards and
  guide steps rely on them; orientation is repaired by the turn
  and the naming, not by moving landings.
- The walked-tunnel concept, the ring, the transit music, and
  the pocket hop's existence.

## Fixture

F-GAME-52 stays OPEN. Its mechanism check stands as passed; the
integration bar is now the fixture's live check: the journey
above, beat by beat, on Will's played verdict. Slice 1 closes
the arrival findings (1 and 9) when a carrying build passes his
played verdict — not before.
