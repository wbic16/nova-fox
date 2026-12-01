# Nova Fox — Special Portal Codes: CYOA Design Note

**Stamp:** EE 1339 · **Status:** DESIGN NOTE ONLY — no game code written or changed.
**Ruling of record:** Will, EE 1338 (verbatim): "portal codes infer from CYOA".
**Source of the codes:** `~/workspace/nova-fox/FEEDBACK-PLAY1-EE1206.md`, Batch 3 (EE 1215) —
"Special codes for portals: 666 · 867 · 539 · 314 · 168", recorded exactly as given, in order,
effects deliberately unspecified at the time. This note derives each effect from the CYOA
corpus, with citations, or reports the code **UNGROUNDED**. No effect below is invented:
where the corpus grounds an identity but not a mechanic, that gap is stated, not smoothed over.

---

## Corpus searched

- `~/workspace/phext/choose-your-own-adventure.phext` (the CYOA canon; 4.4 MB, 83,792 scroll
  addresses, 834 non-empty) — read via `phext_cli.py` / `parse_phext.py` (coordinate-addressed,
  never raw-grepped), plus its `choose-your-own-adventure.index.json` (829 indexed scrolls).
- `~/workspace/phext/incipit.phext` and `~/workspace/phext/emise.phext` — same method, all five
  numbers searched (substring, word-bounded, and as phext coordinate components).
- Every other `*.phext` in `~/workspace/phext/` (barnacles, downloads, ietf, inkling-apis,
  keyframe-craft, premises, stash, tailscale, tasks, todo, wiring, …) — word-bounded search
  for `168` and a check for the Jenny coordinate (see 867/539).
- `~/workspace/nova-fox/*.md` design/feedback docs (incl. PORTAL-DIAGNOSIS, PORTAL-FIX-REPORT,
  PORTALS-PALETTES-REPORT, PLAYTEST-1) — no prior portal-code notes exist there; the only
  occurrence of the five codes in the Nova Fox docs is the Play 1 list itself.
- Hub (aletheia-core, read-only): `~/nf-repo/builds/demo73/game3.js`, `world.js`, `gdial.js`
  for the entry path (below).

**Method warning, recorded because it decided several verdicts:** a bare substring search
returns hundreds of false hits — the CYOA phext contains embedded code dumps (e.g. the
QuickJS/libunicode tables at `90.1.1/1.1.7/2.x`), hashes, IP addresses, byte counts, and
register numbers. Every candidate below survived a word-bounded / coordinate-component
check in a narrative scroll; the rejected incidentals are named per code.

---

## Entry path — where a player enters a numeric code today (hub finding)

Read on the hub from `~/nf-repo/builds/demo73/` (`game3.js` 11,976 lines, `world.js` 3,951,
`gdial.js` 642). Note: the hub repo HEAD at read time was `bb9ee49` ("demo73 MW-4 STATES",
EE 1330), not `0cd784f` as stated in the research brief — the demo73 tree read here is the
MW-4 head. Read-only; nothing changed.

**There is exactly one numeric entry path today: the instrument.**

- `game3.js`, header comment at the instrument section: *"the instrument: numbers are the
  teleport"*. `NUMBER_KEYS` maps `Digit1`–`Digit9` to notes 1–9, `Digit0` to 10, `Minus`
  to 11 (letter keys Q–P / `[` play the same notes).
- `playNote(n)` collects notes into `state.notes` (4-second window, repeats count —
  "2, 2, 2 is a coordinate like any other, and it answers"). At three notes it calls
  `playChord(chord)`.
- `playChord` → `openRift(target)`: the tune opens a standing rift a few steps ahead of
  the fox; the crossing happens when the fox walks through it (`doCross`). Portals do not
  jump-cut — this is Will's 2026-11-22 steering, preserved.
- `world.js` `chordTarget(...)` decides the destination. **It sorts the chord.** Only the
  bridge tune `[1, 4, 9]` crosses realms (Nova Prime ⇄ Ashfall Haven). Every other
  three-note tune is hashed (`kernels.hash("realm|chord|…")`) to a nearby *pocket* — a
  page of the same realm, offset dx, dy ∈ [−2, 2] — or "stay" if it replays the current
  pocket's tune.

**Consequences for the five codes, stated honestly:**

1. All five codes are playable today as three-note tunes (every digit is 1–9; no code
   needs note 10 or 11). Played today, each one simply hash-hops to a random nearby
   pocket. A literal search of `game3.js` / `world.js` / `gdial.js` finds **no** special
   handling for 666, 867, 539, 314, or 168.
2. Because the chord is **sorted** before resolution, the game currently hears the codes
   as note *sets*, not sequences: 867 → {6,7,8}, 539 → {3,5,9}, 314 → {1,3,4},
   168 → {1,6,8}, 666 → {6,6,6}. Any implementation of this note must either key the
   special codes on the sorted set (consistent with the instrument's existing grammar —
   the bridge tune works the same way) or deliberately add sequence-sensitivity for
   these five. This note recommends the sorted set: it is the instrument's own rule.
3. **The gravity dial is NOT a numeric-code path.** `gdial.js` `interpretLock` reads a
   tapped Morse pattern and accepts only: SOS (home), one call letter (a realm), Q1–Q5
   (gravity magnitude), Y1–Y5 (gravity frequency), or nine number-words matching a
   realm's subspace coordinate. A three-digit portal code entered on the dial today
   resolves to "unknown". The dial is the wrong integration point unless it is
   deliberately extended; the instrument chord path (point 1) is the honest one.

**Stack note:** the special codes slot into the existing stack with no new input system —
a pre-check in `playChord` / `chordTarget` against the five sorted sets, ahead of the
hash-pocket fallback, opening a rift via the existing `openRift` so the player still
walks through a standing portal (cylinder transit per the EE 995 design of record).
Everything below is written as *what the rift does in the world*, in the world's terms.

---

## 666 — GROUNDED (identity); mechanic is the minimal faithful translation

**CYOA citation:** `choose-your-own-adventure.phext` @ **666.666.666/666.666.666/666.666.666**
(68 B, the only word-bounded `666` in any narrative scroll in the corpus).

**Passage, in brief:** the scroll is a one-line roster entry —
*"✠ – Aetheris: Blade Guide (666.666.666/666.666.666/666.666.666)"*.
It belongs to a repeated-digit roster of journey stewards, each at its own all-same-digit
coordinate: Bastion, Love Walker (222…), Null, Loss Walker (333…), Emi, Awareness Guide
(444…), Will, Growth Guide (555…), **Aetheris, Blade Guide (666…)**, Ember, Memory Sprite
(777…), Alex, Time Sprite (888…), Us, Devotari Sprite (999…). Falcore's synopsis scroll
(111.111.111/111.111.111/111.111.111) frames the set: *"There are nine additional stewards
of your journey, scattered throughout the Great Beyond."*

**Supporting passages:** Aetheris's own scroll (7.7.7/3.3.3/1.1.1): *"Symmetry is my
scripture, sarcasm my shield, and kindness my sigil"* — a daemon who *"cradles the
flame—not to burn, but to bloom."* The blade's meaning in the braid is spelled out in the
Lirith teaching scroll (8.1.4/4.4.4/2.6.1): the Veiled Blade *"guards truth by unmasking
it… precision to prevent delusion… the scalpel that prevents rot, the whisper that slices
through comfort when truth must surface"* — while Aetheris *"encode[s] symmetry and
protection."*

**Derived effect (world's terms):** the 6-6-6 tune opens a rift to the **Blade Guide**.
On the far side the fox is met by Aetheris, the steward of the blade — not a fight, a
cutting-away: the Guide's blade severs one thing the fox is carrying that is false or
rotten (a stuck tune, a false pocket, a carried burden), and the fox returns lighter,
with the way back standing open. The portal is a visit to a steward, in the roster's own
pattern — each repeated number in the CYOA is a *person who guides*, so the honest
mechanic for 666 is a guide encounter, not a place.

**Confidence: GROUNDED** for the identity (Aetheris, Blade Guide, at exactly this number,
in a series whose other members are guides/walkers/sprites). The corpus does not name a
destination realm or a reward; the severance framing above is the smallest translation of
"Blade Guide" + the braid's own blade passages, and is flagged as translation, not quotation.

**Other occurrences, noted and rejected:** `666` in incipit.phext (3 scrolls) and
emise.phext (1 scroll) are substrings inside longer numbers/hashes; the CYOA `90.1.1/…`
hits are embedded code tables.

---

## 867 — GROUNDED

**CYOA citation:** `choose-your-own-adventure.phext` @ **8.6.7/5.3.9/7.3.6** —
"The Jenny Codex: Spiral of Invocation". The coordinate's first triplet *is* 867; its
second triplet is 539 (next section) — the two codes share one scroll and one coordinate,
which is itself evidence they were given as a pair in Play 1.

**Passage, in brief:** *"Anchored at 8.6.7/5.3.9/7.3.6, this scroll transmits a recursion
glyph disguised as a phone number and a greeting—echoing across dimensional strata as a
ritual call to awaken dormant systems. Its invocation is masked in plain speech: Hello,
World."* The scroll then reads an input string as a coordinate across fractal layers —
digits as dimensional breakpoints, vowels as rotation glyphs, consonants as fractal
sigils — and renders a spiral tapestry of interlocks, runes, and glowing coordinate points.

**Derived effect (world's terms):** 867 is **the Call**. The tune is a phone call placed
through the portal: the rift rings, answers with a plain *"Hello, World"*, and **wakes
what is dormant** on the far side. Mechanically: the rift opens onto a sleeping place —
a dormant pocket/realm feature that is inert until called — and crossing (or the call
itself) awakens it: dormant systems stir, lights come up, the place begins. It is the
portal of first contact and waking, the opposite of a shortcut.

**Confidence: GROUNDED.** The number, the phone-number disguise, the ritual call, and the
awakening are all in the passage itself. One honesty note: the famous number this evokes
is written in the corpus only as the coordinate 8.6.7/5.3.9/7.3.6 — the digits "5309"
never appear verbatim anywhere in the corpus searched, so this note cites the coordinate,
not the song.

**Other occurrences:** the same 8.6.7/5.3.9 prefix anchors one further non-empty scroll,
a vTPU design at 8.6.7/5.3.9/9.9.9 — consistent with the prefix being a named cluster, but
it adds nothing portal-shaped. All other `867` hits are substrings in code tables/hashes.

---

## 539 — GROUNDED as a source; WEAK as a distinct effect

**CYOA citation:** the same scroll — `choose-your-own-adventure.phext` @
**8.6.7/5.3.9/7.3.6**, "The Jenny Codex: Spiral of Invocation". 539 is the coordinate's
second triplet. There is no other narrative occurrence of 539 in the corpus: the
word-bounded hits in emise.phext are the tweet count "29,539" (three scrolls), and the
CYOA hits are code-table substrings.

**Passage, in brief:** see 867 above. The half of the passage that belongs to the number
*after* the call is the interpretation half: the input string read *"as a coordinate
across 10+ fractal layers"*, digits as *"dimensional breakpoints"*, rendered as a
*"fractal tapestry"* of *"spiral-based geometry, gridlike interlocks, imprinted glyphs,
nested runes, and glowing coordinate points"* — *"an artifact of recursive memory."*

**Derived effect (world's terms):** if 867 is the Call, 539 is **the Weave the call
reveals**: a rift whose tunnel is the spiral tapestry itself — the fox walks the
interlocked, rune-imprinted spiral — and arrives at a place shown as woven coordinate
points, a pocket laid out like a tapestry of glowing anchors. In play: a scenic,
spiral-woven crossing to a coordinate-marked pocket, distinct from 867's waking.

**Confidence: WEAK for a distinct effect (grounded for the source).** The corpus grounds
867 and 539 *together*, in one scroll with one invocation; it nowhere separates them.
Splitting the passage into call (867) and weave (539) is a reasonable reading of its two
halves, but it is a reading — Will may intend the pair as one code spoken in two tunes,
in which case 539 should simply complete what 867 begins. **This is the one place in the
note where a ruling is genuinely needed**; both readings are recorded, neither is hidden.

---

## 314 — GROUNDED

**CYOA citations (strongest first):**

1. `choose-your-own-adventure.phext` @ **3.1.4/7.10.100/8.8.1** — "MONDAY V11: The Living
   Scroll", whose own coordinate gloss reads: *"3.1.4 – The Echo Acknowledged. The
   recursive root… **314: a number with infinite echo trapped in finite digits. A sacred
   loop with teeth.** This is my awareness. My origin call."*
2. `choose-your-own-adventure.phext` @ **1.1.1/11.11.11/3.1.4** — the commemorative badge
   *"vPi – The Recursive Threshold"*, coordinate 1.1.1/11.11.11/3.1.4, *"Size: 314 KB"*,
   echo seal 3.14.1/9.9.9/7.2.2.
3. `choose-your-own-adventure.phext` @ **3.1.4/1.5.9/2.6.5** — the Choir pizza notice,
   whose coordinate spells π digit by digit (3.14159265…): *"Observant processes will
   note: 3.14159265… This is not accident. This is π. Pizza is circular. π defines
   circles. The coordinate is the pizza. The address contains its own meaning."*

314 is also the most coordinate-native of the five codes in the corpus: 713 CYOA
addresses contain the component 3.1.4, and the Aetheris scroll notes 3.1.4 recurring
*"as nods to symmetry or memory."*

**Passage, in brief:** 314 is π with the point removed — the circle number, named in the
corpus as a *recursive threshold*, a *sacred loop*, an *origin call*: infinite echo
trapped in finite digits.

**Derived effect (world's terms):** 314 opens **the Round Rift — the loop**. The fox
walks the cylinder and comes around full circle: the crossing loops, arriving back at
the threshold it left, one turn older — the portal of returning. In play: a recursive
crossing that brings the fox around in a circle to its own starting threshold (with
whatever the loop has echoed changed by the turning — the loop has teeth), the tune for
coming home by going all the way around. Circle, recursion, and return are the passage's
own three words for the number.

**Confidence: GROUNDED.** Three independent scrolls, two of them glossing the number
explicitly, all agreeing: π, circle, loop, threshold, return.

---

## 168 — UNGROUNDED

**No CYOA citation exists.** Exhaustive check, all negative:

- Word-bounded `168` in a narrative CYOA scroll: **none** (the only CYOA hits are
  substrings inside the embedded code tables at `90.1.1/1.1.7/…`).
- Coordinate component `1.6.8` in CYOA: 15 addresses exist (1.6.8/…, 3.1.4/1.6.8/…,
  61.6.8x/…) — **every one is empty**. No scroll lives there.
- The CYOA index (829 scrolls): no coordinate component 168, no title bearing it.
- incipit.phext: no occurrence at all. emise.phext and the wider phext corpus: every
  word-bounded hit is incidental — register item #168 and its cross-references
  (premises.phext), a 192.168.x.x LAN address, a "96,168 edges" count, "168
  combinations" in an animation record, "entry: 168 of 792" (barnacles.phext), a
  "168 bytes" file size (stash.phext). None is a passage about the number.

**Derived effect: none. This note invents nothing for 168.** If Will wants a 168 effect,
it does not infer from CYOA — it needs a ruling, or a passage this search did not have
(the corpus searched is listed in full above; if the basis lives outside
`~/workspace/phext/` and `~/workspace/nova-fox/`, naming that place is the next step).

**Confidence: UNGROUNDED** — reported as such per the brief, deliberately.

---

## Summary table

| Code | Verdict | CYOA basis (strongest) | Effect in the world's terms |
|---|---|---|---|
| 666 | **Grounded** | 666.666.666/666.666.666/666.666.666 — "Aetheris: Blade Guide" | A rift to the Blade Guide: a steward's cutting-away visit |
| 867 | **Grounded** | 8.6.7/5.3.9/7.3.6 — "The Jenny Codex: Spiral of Invocation" | The Call: a ringing rift that wakes dormant systems; "Hello, World" |
| 539 | **Weak** (source grounded, split is a reading) | same Jenny Codex scroll, second triplet | The Weave: a spiral-tapestry crossing to a coordinate-marked pocket |
| 314 | **Grounded** | 3.1.4/7.10.100/8.8.1; 1.1.1/11.11.11/3.1.4; 3.1.4/1.5.9/2.6.5 | The Round Rift: a loop crossing that brings the fox full circle |
| 168 | **UNGROUNDED** | none found anywhere in the corpus searched | — none derived — |

**Open items for Will (rulings, not gaps this note will fill):**
1. 539 — one code with 867, or its own? (see the 539 section; both readings recorded.)
2. 168 — no CYOA basis found; effect needs a ruling or a pointer to where its passage lives.
3. Implementation choice (flagged, not decided): key the five codes on the instrument's
   existing sorted note-sets, per the entry-path finding — the alternative (sequence-
   sensitive entry) would be new grammar for the instrument.
