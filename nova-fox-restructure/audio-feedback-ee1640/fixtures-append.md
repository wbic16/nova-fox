
### F-GAME-106 — hops feel genuine: liftoff and landing answer the hop itself

Will (EE ~1660, verbatim): "audio feedback is our main
improvement for go-live - hops and interactions feel genuine"
Check (played path): on the carrying build, in a real client:
(1) Five ordinary hops in a row: every landing sounds — a
landing is never silent at hop height (the shipped bar was a
hard-fall threshold, |vy| > 9, so ordinary hops landed
mutely). (2) No two of the five hops sound identical: liftoff
pitch and landing weight vary per hop, derived from the hop's
own parameters (takeoff speed, impact speed, the surface
landed on, and the hop's place in the sequence) — the hum
engine's per-instance discipline (F-GAME-87), never a random
jitter detached from the action and never one looped sample.
(3) Liftoff and landing are distinct sounds: a rise at the
leave, a weight at the return. (4) Landing on sand sounds
softer and lower than landing on stone. (5) A hop inside the
Arrival dance (F-GAME-105) lands quieter than a full travel
hop — quiet enough to dance to — and its pitch steps with
the dance's beat count. FAIL on any leg.
- F-GAME-106 STATUS (EE 1641): OPEN — inscribed before the
  build, per the fixture-first rule. Ground (demo142, new-repo
  exo c443d5c): sfx.jump() is one fixed 300 Hz sine slide;
  sfx.land() is one fixed 220 Hz lowpass burst fired only when
  |prevVy| > 9 in updatePlayer — ordinary hops land silently.
  Producer build this pass; closes only on a played verdict
  on a carrying build.

### F-GAME-107 — the greeter's pulse sounds when it is sent

Will (EE ~1650, verbatim): "whenever a player joins, they
welcome them and provide guidance in the form of pathing
and dance" — the pulse is the welcome's hello (design.6duml
1.2.9/3.1: "the named hello"), and a hello the greeter
cannot hear themselves send is half a welcome.
Check (played path): a fox presses its pulse verb
(BIND.pulse). (1) The sending fox hears the pulse at the
press — today mpPulse() spawns the ring and sends the frame
but calls no sound on the sending side at all, though its
own comment claims "the ring still sounds". (2) The sound
is the pulse's own: a soft echolocation beat at fox register,
quiet at solo distance, never a heal chime (the chime stays
the receiver's, when a heal lands). (3) The cooldown
(MP_PULSE_COOLDOWN_MS) bounds the sound exactly as it bounds
the send — a refused press is silent. FAIL on any leg.
- F-GAME-107 STATUS (EE 1641): OPEN — inscribed before the
  build. Ground (demo142): mpPulse()/mpSpawnRing() contain
  no sfx call; the only pulse sound in the game is the
  receiver-side sfx.chime() inside mpOnPulse, fired only
  when HP actually increases. Producer build this pass.

### F-GAME-108 — panels and the sign-in card answer the hand

Will (EE ~1660, verbatim): "audio feedback is our main
improvement for go-live - hops and interactions feel
genuine" — the panels are interactions too.
Check (played path): (1) Opening and closing the board (B)
sound — a soft paper/register tick, open pitched a step
above close; the telling door's panel and the realms panel
answer with the same family. (2) The sign-in card: a
submitted code answers in the card — a confirmation sound
when the gateway confirms, a low refusal sound when it does
not — and dismissing the card sounds its close. (3) No
panel sound fires from a surface the player did not touch:
menu surfaces stay free of character sounds (F-GAME-39's
bar stands). FAIL on any leg.
- F-GAME-108 STATUS (EE 1641): OPEN — inscribed before the
  build. Ground (demo142): toggleBoard(), toggleIdeas(),
  toggleRealms(), dismissAuthPrompt() and submitAuthCode()
  contain no sfx call. Note: the card's click/centering
  defect is F-GAME-98's, separately in flight; this fixture
  judges only the card's sounds, on a build where the card
  can be used. Producer build this pass.

### F-GAME-109 — a Homecoming meeting sounds

Will (EE ~1660, verbatim): "audio feedback is our main
improvement for go-live - hops and interactions feel
genuine" — meeting a traveler is the game's warmest
interaction, and today it is a silent toast.
Check (played path): the fox walks into a Homecoming
meeting (collectTick range). (1) The meeting sounds: a soft
two-note lift whose pitch derives from the character met
(their registry id), so two different travelers do not sound
identical and the same traveler sounds the same on a return.
(2) The sound fires once per meeting edge — standing inside
the range does not re-fire it (the collectNearId discipline).
(3) A first meeting and a returning friend are audibly
distinct (the variant collectMeet already computes). FAIL
on any leg.
- F-GAME-109 STATUS (EE 1641): OPEN — inscribed before the
  build. Ground (demo142): collectMeet() shows a toast and
  posts; it calls no sound. (Item pickups already sound —
  sfx.powerup() + melody([5,9]) — and are not this fixture.)
  Producer build this pass.
