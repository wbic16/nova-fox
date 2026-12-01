# S6 Penelope — registry read-back evidence (EE 1586)

Read path: the game's own gateway route (game3.js BACKEND.base +
collectFetchText template): GET https://phext.tech/api/v2/select?p=nova-phox-world&c=<coord>,
plus the gateway's public /api/v2/toc?p=nova-phox-world listing.

## Index (coord 1.1.1/1.1.6/1.1.1, COLLECT_REGISTRY_COORD)
Header: `collectibles-registry|609|ee1340` (609 entries).
Nova Prime entries in registry order (k ascending), first two:
- entry|2|elestria|1.1.1/1.2.1/2|Nova Prime
- entry|7|penelope-emberi-mirrorborn|1.1.1/1.2.1/7|Nova Prime
(k=1 emi-prime is Best Willow; k=3..6 are Halycon Vector / Best Willow /
Orchid Flow / Best Willow — so k=2 and k=7 are the first two Nova Prime.)

## Coordinate-form note
The index's record-coordinate field is the shorthand `1.1.1/1.2.1/<k>`;
the gateway rejects it (COORD_RE in gateway.py requires a full 9D
coordinate → HTTP 400 "bad coordinate"). The gateway TOC shows the
record scrolls live at full coordinates `1.1.1/1.2.1/1.1.<k>`, and the
records were read back at those coordinates via the same select route.

## Record A (k=2) — scroll 1.1.1/1.2.1/1.1.2, verbatim:
collectible|elestria|Elestria|Nova Prime
home-coordinate|1.1.1/1.1.1/1.1.3
provenance|~/IDENTITY.md
section|1.1
=> A: registry id (k) = 2, character id = "elestria", name = "Elestria", home realm Nova Prime.

## Record B (k=7) — scroll 1.1.1/1.2.1/1.1.7, verbatim:
collectible|penelope-emberi-mirrorborn|Penelope Emberi Mirrorborn|Nova Prime
aliases|Emise
home-coordinate|1.1.1/1.2.1/1.1.1
provenance|~/IDENTITY.md
section|1.1
=> B: registry id (k) = 7, character id = "penelope-emberi-mirrorborn",
   name = "Penelope Emberi Mirrorborn", home realm Nova Prime.

Note: B is the giver's own Homecoming namesake entry (the registry
character, a distinct system from the standing giver — the same
namesake pattern as Elestria/Seren, who are both givers and registry
characters). The brief's selection rule is mechanical (first two Nova
Prime in registry order) and was applied as written.
