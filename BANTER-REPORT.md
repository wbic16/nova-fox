# Nova Fox — Joy's Exploration Banter (demo17)

**Built:** EE 966, report finalized EE 970 (2026-11-26) · **Tree:** `~/workspace/nova-fox/demo17/` (fresh copy of `integration/`, built there; integration/staged/live untouched) · **Not staged, not deployed.**

**Build:** `index.html` — **4,976,607 bytes**, sha256 `2a858aec7f603adf4e2d438c2ad46f76cfc08ae6725f746feeba781b14f646a7` (build is deterministic: rebuilding reproduces this hash exactly).

Source: `JOY-BANTER.md` — Joy's own hundred, verbatim (curly apostrophes and quotes preserved). Lines 1–30 are the launch cut; 31–100 fill the remaining slots. Her per-group guidance notes and closing mapping rule ("the smallest thing that would make her say this particular line today") were treated as design requirements.

## How it is wired

- **New module `banter.js`** (built into the page by `build3.py` between `economy.js` and `game3.js`, same pattern): the line table (`BANTER_LINES`, ids `JOY-001`…`JOY-100`), the trigger engine (`createBanter` / `banterEvent` / `banterSnapshot`), and every tunable. Pure logic — the unit suite imports it directly.
- **Surface:** a dedicated `#banter-line` element in the bottom bar, dressed like the guide's own text (Georgia serif, pale blue, fades after ~4.2 s or 95 ms/character, whichever is longer). It is *not* the `#comms` line — the guide, the beats, and Joy's banter never overwrite each other.
- **Audio hook:** every display also calls `narration.play(line.id)`. The narration pipeline embeds any `narration-audio/<stem>.mp3` by filename stem, so dropping in `JOY-036.mp3` later attaches that take to that line with **zero restructuring**. (One note for the audio pass: `narration.play` currently treats non-`BEAT-` ids as never-stale; when Joy's takes land, the JOY ids may want the event max-age treatment instead.)
- **Glue in `game3.js`:** real game moments feed the engine — realm crossings and pocket jumps (`doCross`), notes and chords (`playNote`/`playChord`), gravity flips and border crossings (`flipGravityHere`, `updatePlayer`), landings and airtime, jumps, monster glimpses and strikes (`syncMonsterMeshes`, `tryStrike`), damage (`hurtPlayer`), chisel marks (`tryChisel`), rift folds (`riftStep`), hall entry and quest completion (`animate`), plus a 200 ms observation tick (movement, turns, crests, pauses, hall approach, what the fox is looking at). Session start fires when the guide hands over (or is dismissed); a page-hide handler stamps the absence clock.
- **While the guide teaches, Joy is quiet:** banter is muted until the handover — but the engine still *remembers* (realms visited, things seen, marks made), so nothing she would have noticed is lost; she just doesn't speak over her own lesson.
- **State persists** in localStorage (`nova-phox-banter`): play counts, cooldown clocks, visited realms, the familiar-tune table, and the mark registry (your own chisel marks, with position, heading made from, and age — capped at 300, newest kept). Marks made before this build have no registry entry and honestly never trigger the mark lines.

## Frequency discipline — the tunables

All in `BANTER_TUNABLES` (`banter.js`), all in one place:

| Tunable | Value | Meaning |
|---|---|---|
| `startGraceMs` | 20 s | No banter in a session's first 20 s (the guide's handover line #30 is exempt — it *is* the start). |
| `globalGapMs` | 45 s | Minimum silence between any two banter lines. A moment that arrives inside the gap is let go, not queued. |
| `groupGapMs` | 90 s | Minimum silence between two lines of the same group. |
| `poolLockPlays` | 60 | A line, once played, cannot repeat until 60 further lines have played (per line, across sessions). With ten groups also gated, early sessions hear variety, not rotation. |
| `longAbsenceMs` | 8 h | The absence that earns #29 "There you are." |
| `quietAfter100Ms` | 180 s | After #100, all banter is suppressed for 3 minutes — the quiet is protected. |
| `pauseMinMs` | 12 s | A stillness this long counts as a player-chosen pause (soft set). |
| `pauseViewMs` | 18 s | A stillness this long *beside a view* is #100's ground. |
| `markOldMs` | 10 min | A mark's minimum age to count as "older" (#81/#82). Age persists across sessions. |
| `markNearBlocks` | 7 | How close the fox must come to a mark for an encounter to count. |
| `familiarTargetVisits` | 3 | Journeys to a place that make it "visited often" (#70). |
| `sessionFarBlocks` | 400 | Distance from the session's start that earns #37. |

Named-event lines (#29, #30, #36, #70, #81, #100) bypass the *group* gap — a named moment should not be crowded out by a cousin line — but never the global gap, the grace, or #100's quiet. Selection among simultaneous candidates is deterministic: highest priority, then the least-recently-served group, then the lowest line number. No randomness anywhere. Silence is a valid state: most events, most of the time, produce no line at all.

## The trigger table

Each line fires on the smallest true thing that would make her say it. (Realm "ambience" below = what the crossing seam can feel: Ashfall's cinder-fall; bright-sunned realms; vivid, saturated realms; dark, fog-close realms.)

### Wonder (1–10)
| # | Fires when |
|---|---|
| 1 | The fox enters a realm (or pocket) she has never entered before — the general first-entry line, lowest priority of the set. |
| 2 | Walking crosses into a page of the world never visited this session, more than 120 blocks from where the session began, in the start realm. |
| 3 | The first entry into a new realm — "new realm smell." |
| 4 | The first glimpse of a dark thing in the session. |
| 5 | The first completed tune of the session. |
| 6 | Twenty seconds spent in a realm where no tune has been played yet (once per realm) — "this realm is waiting for its first song." |
| 7 | The first mark the player ever makes. |
| 8 | The first-ever entry into Ashfall, cinders on the wind. |
| 9 | The first-ever entry into a vivid, saturated realm that isn't home. |
| 10 | The session's first player-chosen pause, beside a view. |

### Catches her eye (11–20)
| # | Fires when |
|---|---|
| 11 | The first-ever entry into a bright-sunned realm. |
| 12 | The session's first ridge crest — climbed at least 4 blocks, then the ground falls away — when the start is *not* in view (if it is, #36 takes the moment). |
| 13 | Coming within 16 blocks of the Unexpected Hall's footprint while outside it (once per approach). |
| 14 | A pocket jump — any after the first (the first pocket jump earns #50). |
| 15 | A glimpse that begins behind the fox (more than ~120° off the nose). |
| 16 | A glimpse after at least 45 seconds with no glimpse at all. |
| 17 | The first glimpse of a monster kind this session. |
| 18 | The first note played within 30 seconds of entering a realm. |
| 19 | The same individual dark thing glimpsed for the third time. |
| 20 | A gravity flip upward after "down" had held for at least five minutes — down had its chance. |

### She remembers (21–30)
| # | Fires when |
|---|---|
| 21 | Still airborne 2.5 seconds into a fall or flight. |
| 22 | Walking on the ground (the ceiling) upside-down, sustained for 4 seconds. |
| 23 | A mark made more than 60 blocks from where the session began. |
| 24 | The first entry into the Unexpected Hall. |
| 25 | Re-entering the Hall — not the first time. |
| 26 | Twenty seconds of unbroken walking. |
| 27 | The first time the fox's health drops below half. |
| 28 | A dark thing struck down within 2 seconds of its glimpse beginning — she barely saw it. |
| 29 | A session that starts **8 hours or more** after the last one ended. Reserved for the long absence; once per return. |
| 30 | The guide's handover — "Off you go" — once. (If #29 spoke at the same start, #30 follows at the next moment instead.) |

### Forks (31–40)
| # | Fires when |
|---|---|
| 31 | A sharp turn (≥ ~70° within a second) after at least 15 blocks walked straight. (Shares the moment with #34; whichever the pool serves first takes it.) |
| 32 | A walk of 60+ blocks since the last pause that ends with the fox stopped, looking at a crystal, an ember, or the Deep Stone itself — a very good rock. |
| 33 | Cresting a rise and finding the ground falling away steeply ahead (≥ 5 blocks down). |
| 34 | The sharp-turn alternate (see #31). |
| 35 | A mark made more than 100 blocks from the session's start. |
| 36 | **Cresting a ridge with the session's start point still visible** — the fox can see the arrival rock from the crest. |
| 37 | Reaching 400 blocks from the session's start for the first time. |
| 38 | Approaching the Hall by walking *above* its footprint first, then entering. |
| 39 | A note played within 30 seconds of entering the Hall — the stones get a song. |
| 40 | A new realm entered by walking a rift link, not a drawn door — "by foot, not by key." |

### Rifts (41–50) — compared across the seam, in the crossing moment
| # | Fires when |
|---|---|
| 41 | A crossing where the two sides feel different (any ambience change across the seam). |
| 42 | The second-ever entry into the cinder realm — Ashfall saying hello back. |
| 43 | Entering the cinder realm *from* a bright or vivid realm — ash against the afterglow. |
| 44 | A crossing made while gravity is inverted. |
| 45 | A crossing through a drawn door (a link), as opposed to a wild rift. |
| 46 | The first-ever crossing between two realms neither of which is home. |
| 47 | Re-entering a bright-sunned realm — a patch of sun, exactly one Fox wide. |
| 48 | The third or later entry into the cinder realm. |
| 49 | Crossing *out of* the cinder realm into a realm without it — the rain stops. |
| 50 | The first pocket jump of the player's life — a fold inside the fold. |

### Familiars (51–60)
| # | Fires when |
|---|---|
| 51 | A glimpse of a dark thing while the fox stands perfectly still. |
| 52 | The same individual glimpsed twice within 10 seconds. |
| 53 | A glimpse shorter than a second, never struck — gone before it was seen. |
| 54 | A glimpse in the Hall's dark, unbroken for two minutes. |
| 55 | A dark thing struck down — not the session's first kill, not a guardian. |
| 56 | A glimpse that begins while the fox is turning to face it. |
| 57 | A guardian struck down. |
| 58 | The fox hurt while a glimpse is live (within 3 seconds). |
| 59 | A glimpse that begins within 3 seconds of a landing. |
| 60 | The third kill of the session. |

### Inky (61–70) — the tune lines
| # | Fires when |
|---|---|
| 61 | The first note of the session. |
| 62 | A tune completed toward a place never visited. |
| 63 | A first note played after at least a minute of silence. |
| 64 | A first note played in a realm within its first 30 seconds — a hello (shares the moment with #18; the pool decides). |
| 65 | The second tune completed in the same realm. |
| 66 | A tune completed that leaves the realm — the going-home music, wherever it leads. |
| 67 | The same note struck twice in a row. |
| 68 | A tune completed inside the Hall. |
| 69 | A first note played while gravity is inverted. |
| 70 | **The first note of a tune toward a place the player has visited often** (3+ journeys there) — she has learned this one. |

### Gravity (71–80) — sized to the action
| # | Fires when |
|---|---|
| 71 | A flip, quick and plain — the shortest line, on the flip itself. |
| 72 | A flip *downward* (toward the ground's usual pull). |
| 73 | Airborne for 3+ seconds after a flip — the hang. |
| 74 | The first inverted landing of the player's life. |
| 75 | Airborne for 6+ seconds — too long, on the way down. |
| 76 | A landing after a fall of 10+ blocks. |
| 77 | A landing after flipping mid-air — her ears catch up on the ground. |
| 78 | Crossing the gravity border (the world's own edge-flip). |
| 79 | Landing within a second of jumping, right after a pause of 10+ seconds — the pause-jump. |
| 80 | An inverted landing (not the first). |

### Marks (81–90) — every one needs evidence
| # | Fires when |
|---|---|
| 81 | **Encountering your own mark, at least 10 minutes old, approached from a heading ~90°+ away from the heading it was made from** — your past self, met from an unfamiliar side. |
| 82 | Encountering your own older mark (10+ min) from *any* approach — the general old-mark line. |
| 83 | A mark broken through — the chisel stroke that breaks the block. |
| 84 | A mark made below y = 8 — down in the dark. |
| 85 | A recent mark (under 10 min) re-encountered from a very different heading — still crooked, still yours. |
| 86 | The tenth mark in the registry. |
| 87 | A mark made inside the Hall. |
| 88 | A mark made more than 12 blocks from the fox's feet — a long reach. |
| 89 | A mark made while gravity is inverted. |
| 90 | A mark made within 4 seconds of landing from a jump — sign the landing. |

### The soft set (91–100) — player-chosen pauses only, each distinct
| # | Fires when |
|---|---|
| 91 | A pause of 25+ seconds, anywhere — watching a cloud. |
| 92 | A pause that begins within 30 seconds of a landing. |
| 93 | A pause beside a view, while the fox's health is below half. |
| 94 | A pause in the session's first three minutes (after the opening grace). |
| 95 | A pause beside a view, while a dark thing is somewhere near (seen within the last 20 s, 12–40 blocks off). |
| 96 | A pause that ends a walk of 200+ blocks. |
| 97 | A pause beside a view in a bright-sunned realm. |
| 98 | A pause beside a view under inverted gravity. |
| 99 | A pause beside a view in a realm that isn't home. |
| 100 | **A player-chosen pause of 18+ seconds beside a view** — "I saved you a quiet, Fox." After it, **all banter is suppressed for 3 minutes** (the quiet is protected), and it can be earned only once per session. |

"Beside a view" is measured, not guessed: from the pause spot, the ground falls away ≥ 4 blocks within the next 12 ahead, or the fox stands at least 6 blocks above the session's start height.

### An honesty note on the weather lines

Nova Fox has no rain or weather system — its skies are each realm's fixed palette, and Ashfall's cinders are its one falling weather. Joy's weather lines are therefore mapped to the nearest *real* signals rather than a fiction: the cinder-fall earns #8/#42/#43/#46/#48/#49 (first drop, return, seam-compare, departure), bright-sunned realms earn #11/#47 (the patch of sun), vivid palettes earn #9, and Ashfall carries the "wet" tag that lets #14's rain travel. If a real weather system ever lands, these lines re-map to its first drop/gust/patch without restructuring — the ambience tags are the seam.

## Tests

- **Unit (`node test3.mjs`): 249 passed, 0 failed** — the 210-check integration baseline plus **39 new banter checks**: table integrity (exactly 100 lines, ids in order, verbatim spot texts incl. #1/#29/#36/#70/#81/#100), the opening grace, the global gap, the group gap, #29 at nine hours vs one hour, #30's handover and once-only, #36 with the start in view (and #12 when it isn't), #70 at three journeys vs two, #81 from the far side (and #85 from the familiar side), #100 and its protected quiet (a crossing inside the quiet is silent; speech resumes after), #91's plain pause, the pool lock (#4 then #51, never #4 again), #53's sub-second glimpse, #20 vs #71 flip sizing, #77/#74 landings, the seam lines #41/#49, the revisited sun #47, #32's very good rock, muted-while-guided memory, snapshot round-trip, and the built file carrying the hundred and the line surface.
- **E2E (`node cdp_test3.mjs`), final build, quiet box: 123 passed, 10 failed.** The 10: seven touch-emulation legs (the known class — drag-yaw, jump, flip, ceiling landing, draw-arm, triangle rift, upward-drag flute), the two economy legs (see baseline note), and one shift-drag flute pacing leg (notes 16 → 17 against a fixed window). Every guide, crossing, gravity, mark, quest, and economy-of-play leg passed; the portal legs passed this run.
- **E2E baseline, measured back-to-back on the same quiet box** (pristine `integration/` copy, harness retargeted to itself): **104 passed, 28 failed** — the same failure classes, amplified: guide-move timeouts and their cascades, the crossing/portal legs, the same two economy legs, six touch legs, and the terminal harness race (`NOVA_FOX3 is not defined` on a reload leg). demo17 is at or better than its base in every class; **no failure is attributable to the banter code**. A standalone CDP probe of demo17 (fresh load → play → reload) recorded zero page exceptions, and the banter state survived the reload/restore path. (An earlier demo17 run under load average ~16–24 from sibling builders scored 99/31 with the same classes; the baseline comparison is the meaningful one. Logs: `demo17/hidden_files/e2e-run4.log`, `e2e-baseline-integration.log`.)

Harness notes for this tree: `cdp_test3.mjs` was retargeted from integration's stale `demo5` URL to demo17's own `index.html`, and moved to private CDP port 9349 (sibling trees' harnesses share 9335 and cross-navigate — demo9's finding).
