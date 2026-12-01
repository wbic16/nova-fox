# Feedback — Will's playtest, EE 1364 (build EE 1333 live)

Will, verbatim (EE ~1365 per the commissioning brief; recorded EE 1364):

> "E1333 monsters are too erratic - you can't target them - make sure they are sluggish enough to target and circle strafe around"

## What this asks

Monster movement, sharpened past the EE 1328 aggression complaint (F-GAME-33,
disengage / engage radius / pursuit speed). This is a movement-*quality*
requirement:

- Monsters move too erratically to target — heading jinks and re-aiming make
  them impossible to hold in aim and hit.
- Monsters must be sluggish enough that a player can (a) target and hit them,
  and (b) circle-strafe around them — orbit at strike range while fighting,
  staying out of the monster's front arc.

## Pipeline

- Fixture: F-GAME-41 (acceptance fixtures registry) — inscribed before any fix.
- Delta: monster movement tuning v2, stacked on current exo head
  (`ebd9b62`, the EE 1361 stamp), porting the still-unshipped EE 1328
  aggression delta (branch `tune-aggression`, `a4cda5f`) in as the base and
  extending it: smooth pursuit (no per-tick intercept jinks), rate-limited
  heading, turn-rate cap derived from the fox's strafe angular speed at
  strike range so the monster's facing lags the orbit.
- Damage, morph, and fight-clock values are NOT in scope.
- Grok's tuning read is still outstanding; when it lands it reconciles
  against this delta per the standing rule (EE 1287). Will's direct playtest
  words are the current spec; the delta does not wait for Grok.
- Merge-ready only — no staging; the consumer ships it.
