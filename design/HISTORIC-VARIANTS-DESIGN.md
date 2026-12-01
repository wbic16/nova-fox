# Historic Variants — earlier Nova Foxes on the main menu (F-GAME-113)

_Will (EE ~1649, verbatim, three messages): "include the ability to load historic versions of Nova Fox - pin releases with major qualitative/style deltas and include them on the main menu as alternate variants to play" · "not every deploy, but every deploy with key feature deltas" · "listed in a drop-down"._

Canonical home: design.6duml (this file is the working copy).

## The pinning criterion (standing)

A deploy is pinned when it carries a **key feature delta** — a player
choosing that variant would feel a different game. Routine deploys,
fix-only deploys, tuning batches, and single-monster steps are NOT
pinned. This judgement is a **standing consumer duty**: at each future
ship, the consumer judges key-feature-delta or not, pins accordingly
(extract + hash-verify the stamped artifacts into the variants archive
before the slot is superseded), and the ship report carries the
judgement in one line.

**SUSPENDED (Will, EE ~1694, verbatim: "I doubt we need to keep many
versions right now. That's more of a future feature, once we have
users.").** The standing duty above is suspended — ruled, not
deleted — and the registry is trimmed to two anchors: EE 1405 (The
Workshop Opens) and EE 1659 (the newest pin). The hub archive keeps
every pin's bytes. The duty resumes on Will's word in the user era.

## The pins (EE 1649)

Pinned from the ship record (DEV-LOOP-LOG + consumer RESULTs). Each
pin's artifacts were extracted from its stamp commit in the repo
object store and hash-verified at pin time; every pin's phext sha256
equals the sha256 its own Lite loader carries embedded
(`LOADER.phextSha256`) — the artifacts authenticate themselves.
EE 1621's reconstructed slot index sha256 (`1ba25b61…`) equals the
EE 1621 staged index hash in the EE 1630 consumer record, and
EE 1630's full artifact (`39a3e32d…`) equals its ship record —
the pinning pipeline reproduces staged bytes exactly.

| EE | Name | Key delta (player words) | Tree | Stamp |
|---|---|---|---|---|
| 1405 | The Workshop Opens | Portal 168 opens the Workshop — crafting tables in a white world, with lights you can toggle | demo80 | f753cdc |
| 1458 | Player Identity | You become someone: your own player number, a Home coordinate to choose, and a hidden, sterner way to play behind it | demo91 | b313975 |
| 1562 | THE PILLAR | The Pillar rises, the first voice cues sound, and washing your hands in Delta Wood becomes a moment | demo107 | 5636c50 |
| 1578 | Joy Hums | Joy starts humming along with everything you do — made up on the spot, from your own timing | demo111 | 33aeda0 |
| 1581 | Quest Givers | Seren waits in Nova with the first quest — people now ask things of you | demo114 | dd3e97f |
| 1598 | THE MESA | The Mesa arrives, your score steps into the light with floating gains, and the sand warms under your feet | demo124 | 6e27118 |
| 1603 | The Whistler | The first monster remade to unsettle — and sand melts at your word, pools, and sets | demo126 | e0d4a67 |
| 1616 | THE MOSS | The sand turns visibly warm gold where you walk, a new stalker hunts, and the board shows your account at last | demo131 | e63b21e |
| 1621 | The Hum Settles | Joy's endless hum learns its limits — and every strike lands with a swing you can see | demo135 | 4cb8b3a |
| 1630 | Combat Finds Its Weight | Monsters recoil when hit, press harder the longer you fight, show their hurt, and face you like a threat | demo141 | a55d61d |

Names marked "recorded" in the registry (THE PILLAR, THE MESA,
THE MOSS) are the ships' own names; the rest are plain labels naming
the delta, not invented ship names. Full hashes: the registry of
record is `variants-registry.json` in the carrying tree plus
`~/nf-variants/manifest.json` hub-side.

### Excluded deploys (each judged, none pinned)

- EE 1414 THE BRACEHOLD — one new monster kind; a step in the cast's growth, not a different game.
- EE 1427 — crossHomeToNova logging instrumentation only; nothing a player can feel.
- EE 1440 — the EE 1405 playtest tuning batch (Hall renamed, monster ceilings, portal pass); feel shifts, no key feature.
- EE 1467 THE STRATUM · EE 1487 THE THICKET · EE 1504 THE WITHE · EE 1513 THE BLOOM · EE 1522 THE REACH · EE 1532 THE PALE — each one new monster kind in one realm; the cast grows by steps between the pinned milestones.
- EE 1477 — a timeout follow-up fix. EE 1494 — a seam fix. Neither carries a feature.
- EE 1648 — the current build at pin time; it is the drop-down's home, not a pin. (Its own delta — the dialog fix + portal arrivals — is judged when a later ship succeeds it.)

### Unpinnable

None. All ten pins' real staged bytes were located (stamp-commit
trees in the repo object store) and verified. No pin is a rebuild
or a reskin.

## The drop-down

On the main menu (the splash panel, under the Controls row), in the
splash's own dress: a heading "Earlier Nova Foxes", a drop-down
("This Nova Fox — today's" plus one entry per pin, "EE ⟨ee⟩ — ⟨name⟩",
newest first), the chosen pin's delta line beneath it, and a
"play this one" button. Choosing loads `variants/<ee>/index.html`
relative to the site root. The splash steps aside for the drop-down
exactly as it does for the sign-in card (mouse, key, and touch
carve-outs — the F-GAME-98 rule); keys aimed at the drop-down are
already the drop-down's under the typing-target guard (SELECT is a
typing target).

## Load route and stage form

Each variant is staged in the slot form the site already uses:
`variants/<ee>/index.html` (the release's Lite loader with the
one-string fullUrl slot patch — the same patch staging applies to
the current build), `variants/<ee>/nova-fox-full.html` (the full
artifact), `variants/<ee>/assets/<ee>/` (the release's own asset
dir), `variants/<ee>/assets/cover.jpg`. Artifacts live hub-side in
`~/nf-variants/<ee>/` and are carried to the slot from disk at stage
time — never committed (GATE-RULES rule 6 discipline: no per-EE
snapshot copies re-enter the repo).

## Storage ruling (the one deliberate deviation)

Every era writes the same localStorage key family (`nova-phox-*`
plus `nf.scheme`, verified at demo80, demo91, demo107, demo141, and
demo148) — unguarded, the eras would share one store and a historic
variant would read and overwrite the current build's saves. The
artifacts are NOT modified to fix this. Instead, the current build
carries a small host script in `<head>` of page3.html (before the
game bundle can read a save) that quarantines the stores at the
menu door:

- **Entering a variant:** the current store's game keys are copied
  whole into `nfhost:backup` and cleared; the variant's own saved
  store (if any) is poured in from `nfhost:variant:<ee>`;
  `nfhost:active` is set; the browser navigates.
- **Coming back:** on any load of the current build with
  `nfhost:active` set — including a bfcache return via `pageshow` —
  the live game keys are captured into `nfhost:variant:<ee>`, the
  current store is restored from `nfhost:backup`, and the flags
  clear. Reconciliation runs before any game code reads a save.
- Keys outside the game family are never touched (pinned). The
  host never calls `localStorage.clear()` (pinned).

Named limits: (1) the way back is the browser's own back step — the
variant's bytes are its release's own and carry no added chrome, so
nothing inside a variant points home; the menu is one back-step
away and reconciliation makes the return safe. (2) A variant opened
by a direct bookmark, bypassing the menu, plays on whatever store
is live — the quarantine guards the menu path and every return to
the current build, which is where corruption would land. (3) With
no store at all (private mode), entry fails closed: the stores
cannot be quarantined, so the menu does not navigate.

## Verification

Unit pins (test3.mjs, F-GAME-113 section): registry integrity
(count, order, hash shapes, routes), embedded pins == registry pins
field for field, no pin is the current build, host key discipline,
reconcile-before-bundle ordering in the built page, the splash
carve-outs, and the store seam run against a stub store (enter,
progress, reconcile, refusal cases). Played path: a real-client
session on a slot replica (current build + variants staged side by
side) — drop-down lists the pins, a historic variant boots to its
own Arrival and plays, the trip home restores the current store.
