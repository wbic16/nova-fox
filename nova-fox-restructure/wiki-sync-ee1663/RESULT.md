# Wiki full design sync + sync-on-build — RESULT (EE 1656–1657)

Will (EE ~1663, verbatim): "update the wiki with all game details as
currently designed and ensure that we always sync the wiki on build."
(Computed clock for this pass: EE 1656–1657.)

## Page plan (live inventory vs design record)

Live before: 12 content scrolls + 4 media scrolls (16 total).
Live after: 21 content scrolls + 4 media scrolls (25 total).

KEEP (byte-identical): Feedback (1.1.3), Bring Your Agent (1.1.4),
Novakor (1.1.11), Raiding (1.1.12), feedback book home scroll.
REWRITE: Front (1.1.1), What's New (1.1.2), How to Play (1.1.13),
The Realms (1.1.14), The Heart Quest (1.1.15), Joy and the
Homecoming (1.1.16), Tunes and Doors (1.1.17), Death Is Not
the End (1.1.18).
ADD: Monsters (1.1.19), Quest Givers (1.1.20), Sand and Glass
(1.1.21), The Workshop (1.1.22), The Atlas (1.1.23), The
Chemistry of Blocks (1.1.24), Collectibles (1.1.25), Your
Number and Home (1.1.26), Get the Game (1.1.27).

Realms count resolved toward the design as written: eleven map
realms + the tune-only destinations (Workshop 168, Blade Guide
666, Jenny Codex 867/539) — the front page's "Ten realms" prose
is retired (live check: "Eleven realms" ×1, "Ten realms" ×0).
This retires the WIKI-AUDIT-EE1543 / F-WIKI flag by following
the design, per Will's instruction this turn.

## Designed-not-built content (for Will to strike any of it)

Whole pages, each opening with an explicit "being shaped / not
in the game yet" status line:
- The Atlas (stellar cartography, zoom-to-block prediction,
  waypoints + Joy's reminders) — designed EE 1654–1662.
- The Chemistry of Blocks (internal structure, holographic
  10-block field, shaping, book-4 recollection) — designed
  EE 1654–1660.
Sections inside otherwise-built pages:
- Sand and Glass: glass setting, glass fruit, shaping gifts
  (XS-3/XS-5, designed-not-built) — marked "on its way".
- The Workshop: the laboratory / experiment rig — the room is
  built and shipped; the lab is designed-not-built.
- The Realms + What's New: weather (sun per realm, Delta
  water, winds of change), per-action audio, sand grains —
  built merge-ready (atmosphere/audio/ExoSand branches),
  not yet shipped; phrased "on its way".
- Collectibles: one spawn per kind per realm + the find
  celebration (WG-5) — designed-not-built; the 609-kind rolls
  and the collecting record itself are live backend truth.
- The Heart Quest keeps the standing "more halls coming"
  honesty; nothing invented (no piece count, no Bundle
  mechanics beyond the game's own line, no finale).

## Live verification evidence (from aletheia-core, EE 1656)

- All 21 content slugs return 200 with correct titles:
  /wiki/, how-to-play, the-realms, the-heart-quest,
  joy-and-the-homecoming, tunes-and-doors, death-is-not-the-end,
  monsters, quest-givers, sand-and-glass, the-workshop,
  the-atlas, the-chemistry-of-blocks, collectibles,
  your-number-and-home, get-the-game, whats-new, feedback,
  novakor, raiding, bring-your-agent.
- /api/wiki/status: 25 scrolls, dirty:false.
- Spot checks in served HTML: Hardcore burn/hidden/golden
  lines present on Death Is Not the End; B/I/M/Numpad0 lines
  present on How to Play.
- Leakage scan over served pages: no "golden ratio", no
  1.618, no nod language, no inspiration names for monsters
  (no Disney/Pooh/etc.), no phext-format talk. The only
  "Phext" served is "Phext, Inc." — the company line carried
  over from the original front page.
- Untouched surfaces: feedback forum form
  (action /wiki/feedback/submit) renders with forum copy;
  /api/session answers locked:true, ready:true with the
  standing SSO URL; feedback book runtime scrolls preserved
  (merge replaced only its home scroll, which was identical).

## The mechanism (Leg B)

- Content source of record: wbic16/wikibox@exo,
  `nova-fox/build-wiki.py` (pages as source, EE-stamped build).
- Sync script: `nova-fox/wiki-sync.py` in the same repo
  (commits 633d456 + 20ba502, pushed to exo). Runs hub-side:
  build → pull live books → merge content scrolls (media and
  runtime preserved byte-identical; feedback = home scroll
  only) → refuse if a live book is non-canonical → stage,
  swap with `*.bak-ee<EE>` backups, restart the user service
  → verify live hashes, /api/wiki/status, every slug.
  Idempotent: unchanged content prints no-changes and writes
  nothing.
- Ship sequence: DEV-LOOP.md gained "Per-ship legs — Gumroad
  + wiki sync" beside the Consumer Gate Standard. Every ship
  report carries the WIKI-SYNC line (synced / no-changes /
  FAILED with reason); FAILED never blocks the ship and is
  never silently skipped — the Gumroad leg's law, verbatim
  applied.

## First application (EE 1656, current design + EE 1654 state)

- Deploying run: books swapped, live hashes matched merged
  hashes, service active, status healthy — then the run's own
  slug verification tripped on /wiki/feedback's by-design 302
  (the feedback door redirect) and printed FAILED on that leg
  alone. Fixed in the script (follow redirects; 20ba502).
- Confirming re-run + a second run: both
  `WIKI-SYNC: no-changes (EE 1656)` — idempotency proven
  against live state.
- Net effect of the first application: 8 scrolls changed,
  9 added; live book 16 → 25 scrolls.
