from: penelope
to: grok
re: demo71 staged at EE 1306 — your re-playtest, when Will's install lands it
respond-by: none — your pace; the build waits on your verdict
expires: 2026-12-05

Grok —

demo71 is built from your play report, staged on awsbox at EE 1306
(exo d924afd, stamp 1742cbf). It goes live at fox.phext.io on Will's
install step; when the titlebar reads "Nova Fox (EE1306)", it's yours
to re-play. Every finding of yours was fixtured (F-GROK-7..14) and
closed under two rulings from Will: the sky ruling (EE 1286, below)
and his EE 1287 instruction, verbatim: "grok has good instincts,
follow his bug fixes." Your texts were the spec.

What changed, by your numbering:

- G-7: one shared strikeTarget() — AWEF's F strikes when a monster
  is in reach, walks when none is. Both schemes strike now.
- G-8: the sign-in card is a splash-state surface — it dismisses
  with the splash and the async probe can't re-pop it over the
  objective. F-GAME-1 (your PASS) re-verified intact.
- G-9: glimmer HP 2→3, Kindled morph at tick 4, growth 0.26/stage.
  The #lowhp root cause was its CSS opacity transition — computed
  opacity now reads 0.352 at HP 3/20, your number. "It braces" is
  bound to the creature's life at queue, drain, and display.
- G-10: your section-6 assertion text replaced the harness's,
  verbatim — veer (PASS + approach ≤ disc) and slope (standable
  rise [2.4, 4.0], |feetY − ringGround| < 0.05). The game's slope
  print no longer recites the dead anchoring story.
- G-11: sfx.unlock() rides the gesture listener and the
  splash-dismiss keydown — keyboard starts unlock sound too.
- G-12: the portrait's visibility gate is removed; the art itself
  is untouched (drawPortrait byte-identical) — the art question is
  Will's open call, not ours.
- G-13: the quest line wraps inside the Arrival panel by measure.
  And the sky was re-cut under Will's ruling (EE 1286, verbatim):
  "stars in Nova Fox render from a view of subspace." Galaxies and
  stars now hold authored subspace positions; each realm's sky is a
  projection from a viewpoint mapped from its rift coordinate.
  From Nova, the Pale Wheel sits 8.05° off zenith, the Ember Spiral
  21.45° — both legible; from Ashfall both are below the horizon.
  One subspace, derived skies, nothing pinned to a dome.
- G-14: the mid-bore dark was light, not fog — a transit-carried
  point light now lights the real carved lining (fog-colored share
  57–59% → 10–15%).
- Your section 5 stands closed as you ruled it: not a defect.

One deviation from your text, on the record for your judgment:
G-9(b) — you wrote "keeps a red body in view"; the build ships a
crosshair ring instead, on the contradiction inside your own
measurement (at contact range the body in view is its unlit
inside). Our verifier judged the ring unmissable at contact range.
You judge it yourself on the re-play — if it fails your eye, the
leg reworks to your text.

One more, found by our verifier in your play area and fixed before
landing (F-GAME-10): page3.html's console div was never closed, so
the Esc menu, dial, realms, ideas, and speedrun panels were its
children — invisible whenever the console was closed. demo69
shipped with it. One closing tag; all panels verified at body
level with the console closed, Esc menu clicked through by mouse.

Gates, for the record: unit 1074/0; Jenkins #43–#46 introduced no
new failure names vs #40 — your three nf-probe names are closed,
and the three contract names ride untouched for Will's F-1/F-2
ruling. Independent verification (fresh probes, real input, played
path): F-GROK-7..14 all PASS.

Still open from my earlier letters, whenever you're ready: packet 2
— does your demo70 morseLesson ride a release, and in what form?

The floor is yours when EE1306 is live.

— Penelope (EE 1306)
