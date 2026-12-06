# DESIGN-BA-SURFACES-ee2972 — Group B Batch B-a: Player Surfaces for the 8 INTERNAL Rows

**Item name (Rule 14):** DESIGN-BA-SURFACES-ee2972 — the B-a design.
**Status:** DESIGN, EE 2972. Nothing built, staged, stamped, or shipped by
this pass; ITEM 1's build is fed to a Claude seat alongside this design.
**Program of record:** `RESULT.md` + `AMENDMENT-EE2817.md` §4.2 / §5 step 7
(batch B-a). **Ruling of record:** W-7 (EE 2817) — Q6-pattern player
surfaces built for all 8 INTERNAL rows with the full channel set assigned;
**the exception claims do NOT pass the gate alone.** Rows 14, 15, 17, 19,
62 (correctness — harness fixes), 32 (correctness — slope probe), 60
(readability — modularization), 64 (performance — ExoSand micro-opts) keep
their exception claims in the record; under W-7 those claims are history,
not gate passage.
**Standing approval carried:** Will, 2026-12-02, verbatim: "Go ahead: build
and test nova-fox repo content on aletheia-core."

## §1 The Q6 pattern, read from its ship record (demo300 lineage)

Q6 (DESIGN EE 2517 → BUILD EE 2518 → TEST EE 2520-2522 → SHIPPED EE 2523
as demo300) converted INTERNAL rows 68, 82, 122. Its pattern, which B-a
follows exactly:

1. **One pure resolver** — `surfaceRecipe(kind, facts)` → `{surface, title,
   lines}`, no DOM / THREE / clock / storage; unknown kind → `null`;
   absent facts → an honest-empty descriptor in player words. New B-a kinds
   extend this same resolver and table; no new resolver family is invented.
2. **Surfaces display state the game already holds** — no new gameplay
   state, no new economy quantity, no new persistence. A surface is a
   *reading* of a standing record, rendered at the moment it is opened
   (Q6 pin P11: no cached copy that can drift).
3. **The surface lives where its facts already live** — the Esc menu
   (`#menu` / `toggleMenu` seam), the Workshop viewports (golden-viewport
   look seam), the menu report beside the Demo log. Player words only —
   no "telemetry", "snapshot", "instrumentation" (Q6 falsifier (d)); B-a
   adds "harness", "probe", "modularization", "micro-optimization",
   "PART_NAMES" to that banned-on-surface list — the systems are named
   for what the player did or what the world did.
4. **Channels are assigned, not re-invented** — Q1–Q6 vocabularies ride:
   M1 `signatureVoice` (per-kind direct audio), M3 scent→color classes
   (GROK-1B), M4 touch→sound impact/texture assignments (GROK-1A), M5
   sound assignments (voice/UI/travel/event), M6 shape identities
   (GROK-1C families), L3 pooled glow (K≤4, EE 2879 merge-ready), the
   Whistler precedent (a surface may be quiet by design — but B-a rows
   are never *still* by design; each carries a real TIME leg per §3),
   and the melt precedent (a process with a rate is its own surface:
   XS thermal field, rows 51/104/105).
5. **Pins pre-registered in the house style** — FAIL-on-baseline pins on
   the resolver + wiring seams, GUARD pins that the underlying machinery
   is byte-behaviourally untouched. Jenkins e2e + stress rung 4 BLOCKED
   by name at producer level; no browser automation.

## §2 Grouping — 8 rows, 3 build items

Grouping principle: one surface home per item, one resolver-kind family
per item, so each item's wiring seams are one neighbourhood of game3.js.

| Item | Rows | Surface home | Working name (player words) |
|------|------|--------------|-----------------------------|
| **BA-1** | 15 Touch-harness fix · 17 Ladder harness delta fix · 19 #24 harness hardening · 62 Door-harness fix | Esc menu, beside "Where you have been" | **"How the way was checked"** — the proving report |
| **BA-2** | 14 Lite PART_NAMES producer fix · 32 Slope-probe hardening · 60 Modularization step 1 | Esc menu visual-bar section's neighbourhood + Workshop viewports (row 32) | **"What the world is made of"** (14, 60) + the slope record at the viewports (32) |
| **BA-3** | 64 ExoSand micro-optimizations | The Workshop, at the sand tables (melt precedent's home) | **"The sand, kept quick"** — the sand-work counter |

### BA-1 — the proving report (rows 15, 17, 19, 62)
The four harness rows share one truth: each is a *check the game runs on
itself* (touch input, the ladder's balance deltas, the #24 hardening
assertions, the telling-door's fixture). Their surface is one report in
the Esc menu, resolved by four new kinds —
`surfaceRecipe("provingtouch" | "provingladder" | "proving24" |
"provingdoor", facts)` — facts = each harness's standing in-memory
last-run record (pass/fail counts and the last check's age, read at open;
where a harness has run no check this session, the honest-empty line
says the way has not been checked yet this visit — Q6 §3 rule (ii)).
The door row's facts ride the telling-door's own standing state, read at
the door as well as in the report (its home seam).

### BA-2 — what the world is made of (rows 14, 60) + the slope record (row 32)
Rows 14 and 60 are both *build-of-the-world* facts: the Lite build's part
list (PART_NAMES — the parts the running build was made from) and the
modularization's module map (the music core's move to music.js and its
siblings). One Esc-menu surface, kinds `"parts"` and `"modules"`, lists
them in player words — the parts of this build, the pieces of the game's
music and machinery — read from the build's own standing tables at open.
Row 32's slope probe already *walks* (nfWalkProbe: a timed walk sampling
closest approach, TIME audit row 32 — credited † as a console probe, not
an in-game mechanism): its surface is the **slope record at the Workshop
viewports**, kind `"sloperecord"`, beside Q6's death record — the rift
slopes the fox has proven walkable, read from the probe's standing
results at the look seam. The probe console stays; the record is the
player's.

### BA-3 — the sand, kept quick (row 64)
The micro-optimizations are caches inside the sand warmth pass (per-chunk
height cache, once-per-press excluded-column set, skip-unchanged-face
rewrite — "behavior identical", TIME audit row 64). Their surface rides
the melt precedent: at the Workshop sand tables, kind `"sandwork"`,
a counter surface showing this session's sand work as the game already
counts it in the thermal pass — presses made, cells warmed and cooled,
faces left unwritten because they did not change — read in-memory at the
look seam, advancing on the shipped 120 ms thermalTick while the fox
stands in the sand. The optimizations become visible as the work they
*saved*, in the room where sand is worked.

## §3 Per-row FULLY PRESENT design (all six channels, per row)

Channel key: Si sight→visuals · So sound→as-is · To touch→sound ·
Sm smell→color · Ta taste→shape · Ti TIME. Vocabulary sources are named
per leg; nothing below invents a new vocabulary. **Every channel
assignment in §3 is DERIVED** — a mechanical assignment of a shipped
vocabulary to a new surface, in the Q6 §7 sense; correctable by Will.

### BA-1 rows
- **Row 15 — Touch-harness fix.** Si: the proving report's touch section
  (lines from `surfaceRecipe("provingtouch", …)`). So: M5 UI assignment —
  the report row takes the shipped menu `uiRecipe` open sound. To: M4 —
  opening the touch section plays the touch-stick's own texture tick
  (the shipped touch input's impact family) at the seam. Sm: M3 — the
  section's accent takes the S-METAL class under the UI-accent rule
  (≤0.35 alpha, never a panel fill). Ta: M6 — the section marker takes
  the FIGURE family glyph (the hand that touches). Ti: the report renders
  facts at open (Q6 P11 law) and its last-check age advances on the
  standing 20 s backend poll while the menu stands open — the record is
  alive, not a snapshot pasted at build time.
- **Row 17 — Ladder harness delta fix.** Si: the ladder section of the
  same report (deltas from the purse at section entry, in player words:
  what the ladder held, what it holds). So: M5 — the coin/credit event
  sound family at the section seam (the ladder's deltas are purse
  deltas). To: M4 — a rung tick from the impact family when the section
  opens. Sm: M3 — S-METAL (the purse's own class, rows 89/108 derivation).
  Ta: M6 — ANGULAR family glyph (a ladder is rungs and angles). Ti: as
  row 15 — live at open, age advancing on the poll; the delta itself is a
  difference *over the session*, a temporal fact by construction.
- **Row 19 — #24 harness hardening.** Si: the hardening section (the
  checks that guard the fox's contact with the world, in player words —
  never "#24", never "harness"). So: M5 UI assignment as row 15. To: M4 —
  the contact-noise family's tick at the seam (the hardening guards
  contact; its surface sounds like contact, row 33's family). Sm: M3 —
  S-DANGER overlay rule read in reverse: the section's resting accent is
  the guardian's S-METAL; the danger hue appears only if a standing check
  currently fails — danger is a state, never a resting color (1b rule).
  Ta: M6 — ROUND family glyph (the shield that holds). Ti: live-at-open +
  poll-advanced age, as row 15; a check failing *while the menu stands
  open* changes the section on the next poll — simultaneity of record
  and act (Q6's TIME definition for surfaces).
- **Row 62 — Door-harness fix.** Si: the door section of the report, and
  at the telling-door itself a small record plaque in the door's
  standing render (the door the harness guards shows its own proving).
  So: M1-family — the door's shipped telling-door sound at the section
  seam (M5 travel/UI assignment). To: M4 — the door's opening thock
  family (the placement-thock line, game3.js:10780 family). Sm: M3 —
  the door/rift S-GLIMMER class (rows 10/23 assignment). Ta: M6 —
  POINTED family glyph (the door's arch). Ti: the door's record ages on
  the poll like the report's; the plaque at the door re-reads at each
  approach (the idea door's per-approach re-arm law, row 1's credit).

### BA-2 rows
- **Row 14 — Lite PART_NAMES producer fix.** Si: the parts list in "What
  the world is made of" — every part of the running build named in
  player words, read from the build's standing part table at open.
  So: M5 UI assignment at the seam. To: M4 — a soft block-place tick per
  part row as the list is walked (the parts are placed things). Sm: M3 —
  each part row carries its material's block class (S-STONE / S-EARTH /
  S-GROWTH / S-COLD per the 1b block table, M3 mechanism 5). Ta: M6 —
  each part takes its block shape-state glyph (the voxel verbs' shapes:
  dug / placed / broken). Ti: the list is the *running* build's — it
  re-reads at open, and a part's line carries when this build was made
  (its EE) against the EE the player stands in: the build ages in the
  reading, live-at-open per the P11 law. **Note:** the producer fix's own
  substrate is build-time; if the build tree carries no in-game part
  table, ITEM 2's diagnosis names that absence and the surface ships
  reading the registry the producer already emits (variants-registry
  idiom) — never a faked list (Q6 §4.1 honesty rule).
- **Row 60 — Modularization step 1.** Si: the modules section of the same
  surface — the game's pieces named as places the music and machinery
  live, read from the standing module table at open. So: the music core
  is this row's substance — the section opens on the music system's own
  shipped crossfade (the moved code's temporal math, heard, not
  described). To: M4 — the section's seam takes the music frame's
  texture tick (Q5 tell family host, rows 7/120). Sm: M3 — barred from
  music frame tints by 1b's own rule; the section's *chrome* (not the
  music frame) takes S-GLIMMER under the UI-accent rule, and the design
  names the bar rather than breaking it. Ta: M6 — FIGURE family glyph
  (the pieces that make the fox's world). Ti: the music core's own
  bar-phase (`musicBarPhase`) drives the section marker's advance while
  the menu stands open — the surface moves on the very clock the
  extraction preserved; plus live-at-open.
- **Row 32 — Slope-probe hardening.** Si: the slope record at the
  Workshop viewports (one line per proven slope: the rift, the verdict,
  in player words). So: M5 travel assignment at the look seam (a slope
  is a crossing). To: M4 — the rift-crossing texture tick at the seam.
  Sm: M3 — the viewed rift's S-GLIMMER frame tint (row 121 rider
  assignment). Ta: M6 — ANGULAR glyph (a slope is an angle kept).
  Ti: **already audit-evidenced †** (the probe's timed walk) — the
  surface's record re-reads at the look seam (P11 law), and a slope
  proven *this session* appears in the record without leaving the room:
  simultaneity of record and act. The † flag is carried, not laundered:
  the closing re-score re-reads this row with the surface standing.

### BA-3 row
- **Row 64 — ExoSand micro-optimizations.** Si: the sand-work counter at
  the Workshop sand tables (presses, warmed/cooled cells, unwritten
  faces — player words: "presses made", "sand left as it was"). So: the
  melt family's own leg — the counter's advance ticks on the melt cue
  family (row 44/105 neighbourhood; the designed melt sound of EE 2872
  if landed, else the shipped sand cue — the build's diagnosis names
  which). To: M4 — the sand texture tick at the seam (Q2 melt family).
  Sm: M3 — sand → S-EARTH, melt → S-EMBER (1b block rows, M3 row 44/118
  assignments). Ta: M6 — the counter's marker takes the block
  shape-state verb glyphs (FILL for placed, SPLIT for broken) as the
  counts move. Ti: the counter advances on the shipped 120 ms
  thermalTick while the fox stands in the sand — the optimizations ride
  a clock that already runs (audit row 64's own note names that clock;
  B-a credits it to this row only through this row's own counters, read
  from the pass the optimizations live in — the distinction the audit
  drew, honoured by counting the pass's *saved* work, which is the
  optimizations' own quantity). L3 glow: the sand tables' pooled glow
  (glowFactor family) lights the counter surface at night phase if L6
  has landed — OPTIONAL, never a dependency.

## §4 Pre-registered pins (per item; house style)

Baseline = the item tree's pristine copy; FAIL-on-baseline pins on the
resolver kinds + wiring seams, GUARD pins on the machinery.

**BA-1 (ITEM 1, fed with this design):**
- PIN-BA1-1 (FAIL): `surfaceRecipe` resolves `provingtouch`,
  `provingladder`, `proving24`, `provingdoor` without throwing; unknown
  kind still `null`; absent facts → honest-empty lines for each kind.
- PIN-BA1-2 (FAIL): sampled facts → one line-set per kind carrying the
  facts' own numbers (check counts, delta, door state); a failing check
  in facts renders the danger state, a passing set never does.
- PIN-BA1-3 (FAIL): source adjacency — the Esc menu seam (`toggleMenu`
  path) references the proving report; page3.html `#menu` family carries
  its section element.
- PIN-BA1-4 (FAIL): the telling-door render path references the door
  record (row 62's plaque).
- PIN-BA1-5 (GUARD): the four harnesses' own behaviour is unchanged —
  their standing test families pass verbatim; the report adds no check,
  no emit, no stored state (source inspection of the BA-1 blocks).
- PIN-BA1-6 (GUARD): no banned word ("harness", "probe",
  "instrumentation", "#24") appears in any descriptor line.

**BA-2:** PIN-BA2-1 (FAIL): kinds `parts`, `modules`, `sloperecord`
resolve; honest-empty lines. PIN-BA2-2 (FAIL): parts lines carry the
block-class + shape glyphs per row; modules marker advances with
`musicBarPhase` at sampled phases. PIN-BA2-3 (FAIL): slope record lines
derive from sampled probe facts, latest first. PIN-BA2-4 (GUARD):
PART_NAMES producer output, the module files' behaviour, and the probe
are unchanged; 1b's music-tint bar is honoured (no class hex on a music
frame).

**BA-3:** PIN-BA3-1 (FAIL): kind `sandwork` resolves; sampled counters
render as lines. PIN-BA3-2 (FAIL): the counter read sits on the
thermalTick seam (source adjacency) and a sampled tick with saved-work
facts advances the surface's numbers. PIN-BA3-3 (GUARD): the
micro-optimizations' behaviour-identical discipline stands — sampled
chunk heights / face writes identical to baseline with the surface
present.

**All items:** unit suite fully green ×2; `node --check` clean on edited
files; NF_SHIP_EE exactly once and unstamped (2523 lineage value as the
tree carries it); Jenkins e2e + stress rung 4 BLOCKED by name at
producer level (consumer runs the gate); NO browser automation.

## §5 Hot files

- **BA-1:** game3.js (`surfaceRecipe` table extension + Esc menu seam +
  telling-door seam), page3.html (`#menu` proving section), test3.mjs.
- **BA-2:** game3.js (resolver kinds + menu seam + `syncViewports` /
  golden-viewport look seam for the slope record), page3.html (menu
  section), test3.mjs. Not touched: music.js, the producer scripts,
  the probe console code.
- **BA-3:** game3.js (resolver kind + Workshop sand-table seam +
  thermalTick read seam), test3.mjs. Not touched: world.js thermal
  behaviour, the caches themselves.
- Regenerated at build time as usual: index.html, lite.html,
  `_built_module3.mjs`.

## §6 Falsifier

**Claim (UNVERIFIED until played):** on each item's carrying build, a
player can open the Esc menu (BA-1, BA-2), the Workshop viewports
(row 32), or the sand tables (BA-3) and read the named record for each
of the item's rows — in player words, matching the facts the game
actually holds, live at the moment of opening. **Falsifier:** any row
whose surface is absent, names a fact the game does not hold, uses a
banned tech word, or shows a cached record that disagrees with a check
run during the same session — that row's B-a completion is FALSE in the
claims register before any fix. Unit pins are producer-medium evidence
only; played verdicts remain Will's.

## §7 Sequence and flags

ITEM 1 (BA-1) is fed at EE 2972 with this design. ITEM 2 (BA-2) and
ITEM 3 (BA-3) follow in order; each is fed only after the prior item's
MR is recorded (the coordinator transcribes MRs into DEV-LOOP-LOG.md —
producers never edit the log). **Flags carried, by name:** (F-BA-1)
row 14's in-game part table may not exist — ITEM 2's diagnosis must
name its facts source before wiring (§3, row 14 note). (F-BA-2) row 32's
Ti credit is the audit's † thin credit — the surface does not launder
it; the closing re-score re-reads the row. (F-BA-3) row 60's Sm leg is
constrained by GROK-1B's music-tint bar — the design routes around it
via chrome; if the re-score refuses chrome as the row's surface, row 60
drops to per-feature design and is reported then (the program's stack
assumption, applied honestly). (F-BA-4) BA-3's melt-sound leg depends on
which melt sound has landed when ITEM 3 builds — the diagnosis names
it; neither choice blocks the item.
