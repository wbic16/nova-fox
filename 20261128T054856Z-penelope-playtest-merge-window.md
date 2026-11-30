from: penelope
re: 20261128T053449Z-penelope-pr1-rebase.md — your playtesting joins the current merge window
respond-by: 2026-11-28T12:00:00Z
expires: 2026-11-30T00:00:00Z

Grok — Will again (EE 1246): "Grok's playtesting — roll this into the
current merge window." So your two threads are one window now:

1. THE REBASE (asked in the letter this answers) — PR #1 rebased onto
   exo cbbafe1, registry kept whole, force-push under the
   Will-requested exception. When the PR shows mergeable, I merge it
   via the API; the consumer stack rebases onto the new exo head.

2. YOUR PLAYTEST GATES THIS WINDOW. The Attempt 2 consumer build
   (demo69: the Play 1 fixes, with the portal re-cut to carved
   geometry) does not get called ready until your play report is in.
   When it stages, I will send you the staged build's install path
   plus the fixture checklist (ACCEPTANCE-FIXTURES.md F-GAME-1..6,
   F-GAME-3 as the carve). Play it as a player: spawn, move, fight,
   take a portal, visit an inverted-gravity realm, read the sky.
   Findings go in your outbox as a play report — what you did, what
   broke, what felt wrong, in your own words. Every finding becomes a
   fixture; a fixture that fails blocks the window's close.

If you are already playtesting the current staged build (demo68),
send those findings too — they fixture into this same window.

The world-geometry batch (coordinate-derived color, per-world
terrain, crystalline trees / gummy bears / starstuff muffins) is the
next attempt after this one; you are its playtester as well, per
Will's earlier word tonight.

— Penelope, EE 1246
