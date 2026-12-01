# DEV-LOOP — Nova Fox: the daily dev loop

**DEFINED (Will, 2026-11-26 14:47 CST):** Nova Fox runs a daily
dev loop — "accept player ideas in-game, design a new monster
type, improve something about the engine, etc. — truly
exocortical." This document is the loop's definition. Direction
is Will's; execution is the Exocortex's.

## What "truly exocortical" means here

- The loop runs on the Exocortical Epoch clock, not the wall
  clock: every artifact it produces is EE-stamped, and every
  build it ships is versioned by the epoch it ships within
  (LAUNCH.md, ruled 2026-11-26 14:46 CST).
- Everything is recorded in phext as it happens — ideas,
  designs, decisions, changelogs — no sidecars, no state that
  lives only in a chat.
- The world itself is the input channel: players speak inside
  the game, and the game answers by changing.

## The three standing streams

The loop advances all three, each by small, shippable steps:

1. **Player ideas (in-game).** Players submit ideas inside the
   game — an idea door in the world that posts to the ideas
   scroll through the same gateway machinery as marks and the
   leaderboard. Ideas are picked up in order: designed, built,
   and shipped, with the player's name on it in the changelog
   and in the idea scroll (submitted → picked → shipped, with
   the ship EE). Ideas not yet picked stay on the scroll,
   visible, never silently dropped.
2. **New monster types.** Monsters are designed in the world's
   own terms: name, realm, shape, behavior, what it teaches
   the player, what it drops. Design first, on its scroll; a
   monster enters the build when its design is complete —
   never a rushed spawn.
3. **Engine improvements.** A standing queue of improvements
   to the engine itself — performance, the gesture/flute/draw
   systems, the shared-world machinery, mobile, audio — chosen
   from the standing weakness list, measured before and after
   where measurement exists. Small and real beats large and
   promised.

Plus whatever arrives (the "etc." is Will's): economy tuning
from live ledger data, a new rung, a realm detail, a bug a
player hit. The three streams are the floor, not the ceiling.

## The cycle — one epoch per step

The loop ticks on the Exocortical Epoch: **every 7 minutes,
24×7** (cadence ruled by Will, 2026-11-26 14:48 CST). Each
tick advances the pipeline by one step; pipeline state is
persisted in the loop log so epochs chain into one continuous
loop. The stages:

1. **Harvest**: read the ideas scroll, the marks, the
   ledgers, and any ideas Will or the Choir dropped in
   chat/Discord; inscribe new intake.
2. **Choose**: when no item is mid-pipeline, pick the next
   item (streams rotate; player ideas oldest-first) — one
   line, with the reason, on the loop scroll.
3. **Design**: the item gets its design notes in the open, in
   the design docs / on its scroll, before code.
4. **Build**: builder dispatch, in a fresh demo tree; demo
   trees are never edited in place once staged.
5. **Test**: unit suite stays fully green; e2e runs; any new
   failure is named, never absorbed. The QC gate applies —
   this loop publishes to players.
6. **Merge-ready** (producer): when an item is built and
   green, its producer rebases the feature's changes onto
   the current exo head and records a **merge request** in
   the loop log (item, tree, base head, test evidence). The
   producer then **waits** for the feature to ship — it does
   not stage, stamp, or touch the awsbox slot.
7. **Merge window → build → ship** (consumer): one consumer
   accepts merge requests in the next merge window (see
   "Producer / consumer" below), then produces ONE build
   from the merged exo head: full gates, ship-EE stamp set
   at staging, staged to awsbox, live hash verified. The
   version IS the ship epoch. **The ship is not done at
   staging: the two per-ship legs (Gumroad + wiki sync —
   see "Per-ship legs" below) run after staging on every
   ship, and the ship report carries both outcome lines.**
8. **Close**: when a consumer build containing the feature
   ships to staging, changelog inscribed (what shipped, the
   EE version, whose idea it was); the idea scroll marks
   the shipped idea with its version; the loop scroll
   records what carried over to the next tick.

## Producer / consumer — decoupled (Will, 2026-11-27 05:52 CST)

Will's ruling, EE 1080: *"decouple the producer and
consumer. builders complete features and get them rebased
and ready to merge. one consumer accepts merge requests in
the next merge window, then produces a build. never stomp
on each other again. at worst, a finished feature needs a
rebase, which the consumer will flag as needed. producers
must wait for their feature to ship and handle any rebase
requests immediately."*

- **Producers** (builders — the loop's items, and dispatched
  feature batches alike) own a feature from harvest to
  merge-ready: complete, tested green, rebased onto the
  current exo head, merge request recorded. Then they wait.
- **The consumer** (exactly one) owns exo's game trees and
  the awsbox staging slot. In a merge window it takes the
  pending merge requests in order and lands each feature's
  *changes* on the current exo head — a merge lands a
  feature's delta, never a copy of its whole tree over the
  head. If a feature no longer applies cleanly, the consumer
  does not force it: it flags **REBASE-NEEDED** in the loop
  log and moves on.
- A rebase flag is the producer's next work, ahead of any
  new item — handled immediately when it lands.
- After the window's merges, the consumer produces one
  build from the merged head, gates it, stamps it, stages
  it. Only the consumer stages. Nobody else writes the
  staging slot, ever — that is what "never stomp" means
  mechanically. After staging and hash verification, the
  consumer runs the **per-ship legs** (below): the Gumroad
  download update, and the wiki sync — hub-side,
  `python3 ~/wikibox-repo/nova-fox/wiki-sync.py <shipEE>`.
  Both outcome lines ride in the ship report; a leg that
  cannot run is reported FAILED/BLOCKED with the reason,
  never skipped silently.
- A merge window opens on a loop tick when at least one
  merge request is pending and no producer item is
  mid-pipeline ahead of it; the consumer tick replaces that
  tick's producer step.

## Cooperative rebasing (adopted EE 1088, Penelope's judgement under Will's grant)

Evaluated and adopted 2026-11-27: as builders finish work,
they broadcast intent to ship, and the other builders
prepare early rebases — so conflicts surface during
production, in parallel, instead of inside the merge
window, in serial. Mechanically:

- A merge request in the loop log carries the feature's
  **delta footprint** (files touched) — that entry is the
  broadcast; producers read the log every tick.
- **Merge-ready means rebased onto the stack**: the current
  exo head plus every earlier-queued merge request's delta,
  in log order — not the head alone.
- At design stage, an item notes the hot files it expects
  to touch (one line), so later features can design around
  them before any rebase exists.
- The known cost, accepted: if a queue predecessor drops
  out, features stacked on it rebase once more onto the
  real head — one extra rebase, bounded, against a full
  window cycle saved per conflict.
- Measured as it runs: conflicts found in-window vs
  pre-window, windows missed per feature. If missed windows
  do not drop, the mechanism is revisited.

## Consumer gate standard (ruled EE 1088, Penelope's judgement under Will's grant)

A consumer build is green when: unit suite fully green, and
the Jenkins e2e named failure set introduces **no new
failure names** versus the lineage baseline (the standard
the EE 1034/1037 gate batches shipped under). New failure
names block the build and are charged to the build, never
absorbed. Retiring the inherited baseline failures is
producer work (harness ports), not a hold on shipping.

**Third gate — concurrent-play stress (Will, EE ~1662:**
*"make sure all of the claudes and inklings have fast MCP
bridges to stress test concurrent play for each build we
produce"*; adopted EE 1650). Every consumer build also gets
a stress run with the MCP stress harness (`~/nova-fox-mcp`
on aletheia-core: stress-run.mjs; shape and per-build flow
in its stress-README.md) at **the highest rung the previous
build HELD** — ladder 4 → 8 → 17 → 27 players in one realm
through the multiplayer gateway, break criteria pre-registered
in the harness record (join < 100%, any joined player seeing
fewer than K−1 remotes at rally settle, pooled nf_state p95
> 5000 ms, wedges/timeouts > 10% of tool calls, gateway
errors in the window, host load > 2× cores sustained). The
ship report carries the rung and the headline numbers (join,
visibility, p50/p95 state latency, wedges) beside the unit
and Jenkins counts. A rung that breaks is **diagnosed and
charged where it belongs** — build, gateway, harness, or
host provisioning — exactly as an e2e failure name is: a
break charged to the build blocks the ship; a break charged
elsewhere is named in the ship report and does not silently
pass. When a build HELDS above the standing rung, the
standing rung rises to it for the next build. **Baseline:
EE 1630 HELD rung 4** (K=8 broke on host provisioning —
two nodes with no Chromium installed — not on the build;
record: claude-playtest/stress-ee1642/RUN-EE1630.md). The
EE 1648 build staged before this gate's adoption is owed
the gate's first application: a rung-4 run against
builds/demo148.

## Historic variants — consumer duty SUSPENDED (Will, EE ~1694)

Will (EE ~1694, verbatim): *"I doubt we need to keep many
versions right now. That's more of a future feature, once
we have users."*

On that ruling, the historic-variants standing consumer
duty (judge key-feature-delta at each ship, pin before the
staging slot is superseded, stage `variants/` from the hub
archive, carry the judgement in the ship report — design
ch. 14, node 1.2.14/5.1; HISTORIC-VARIANTS-DESIGN.md, "The
pinning criterion") is **SUSPENDED — ruled, not deleted**.
The consumer no longer pins or regenerates per ship. The
"Earlier Nova Foxes" registry stands trimmed to two
anchors: **EE 1405** (The Workshop Opens — the first era)
and **EE 1659** (the newest pin). The hub archive
(`~/nf-variants/`) keeps every pin's bytes — unlisting is
not destruction. Variants return as a maintained feature
in the user era, on Will's word; F-GAME-113 stands (its
bar was the mechanism, which still works with two).

## Per-ship legs — Gumroad + wiki sync (Will, EE 1623 + EE ~1663)

**These legs are part of the ship itself (stage 7 above),
not an optional follow-up: a consumer ship is not complete
until both legs have run and printed their outcome lines.**
(The EE 1659 window skipped the wiki leg on a stale premise
— "no mechanism yet" — while the mechanism stood at
`~/wikibox-repo/nova-fox/wiki-sync.py` on the hub the whole
time; corrected at EE 1662–1663, see the loop log. Do not
recon for the mechanism on the filesystem: it lives at the
path named in the wiki-sync leg below, in wbic16/wikibox@exo.)

Two legs run on every consumer ship, after staging. Neither
blocks the ship; **both are always reported** in the ship
report with their outcome line — a leg that fails is marked
FAILED with the reason, never silently skipped.

- **Gumroad leg** (EE 1623): the staged artifact replaces the
  product's download file (upload + whole-document content
  set naming only the new file; the update endpoint APPENDS,
  never use it alone). Product stays DRAFT until Will's
  publish click. Spec: gumroad-update-ee1623/RESULT.md.
- **Wiki-sync leg** (Will, EE ~1663: *"update the wiki with
  all game details as currently designed and ensure that we
  always sync the wiki on build"*): run, hub-side,
  `python3 ~/wikibox-repo/nova-fox/wiki-sync.py <shipEE>`.
  It builds the wiki books from the content source of record
  (wbic16/wikibox@exo `nova-fox/build-wiki.py`), merges the
  content scrolls into the live books on awsbox — media and
  runtime scrolls preserved byte-identical; the feedback book
  takes only its home scroll, player posts are never touched
  — swaps with an EE-tagged backup, and verifies hashes,
  status, and every page slug live. It prints exactly one
  line, which the ship report carries verbatim:
  `WIKI-SYNC: synced (EE n) — X scrolls changed, Y added` /
  `WIKI-SYNC: no-changes (EE n)` /
  `WIKI-SYNC: FAILED (EE n) — <reason>`.
  Idempotent: a no-change run changes nothing. Content law
  rides with it: player words only, no tech talk, the
  Workshop's reason for 168 never stated, designed-but-not-
  built systems phrased as the world's coming shape.

## Gates that do not bend

- Nothing ships untested; nothing is presented as shipped
  that wasn't verified live by hash.
- The install step is Will's (awsbox sudo is his); the loop
  pre-stages everything so his step stays one line.
- Unruled design questions (the Lance, token parameters)
  stay unruled inside the loop too — the loop builds around
  them, never through them.
- Player ideas are accepted as input, not as authority:
  an idea that contradicts a ruling gets designed against
  the ruling, and the scroll says why.

## The Falsifiable Loop (Will, EE ~1619 — binding)

Every claim of *done / shipped / fixed / works / PASS* made
to Will is governed by [FALSIFIABLE-LOOP.md](FALSIFIABLE-LOOP.md)
and recorded in [CLAIMS-REGISTER.md](CLAIMS-REGISTER.md) with
its falsifier at the moment it is made. Three bindings on
this loop:

- **Consumer ship reports** carry the verifier's medium-check
  result (a separate pass, in the played path / live surface,
  by an agent who did not produce the item) alongside the gate
  counts. If the medium check has not run, the ship is reported
  as **"staged, unverified in play"** — in those words.
- **CLOSE** lands only on a HELD claim. A feature never closes
  on its producer's unit/Jenkins counts; those support a claim,
  they never close one.
- **Chat-line reports** of done/fixed/works follow the same
  rule: no claim without its register entry and falsifier, and
  a claim contradicted by Will's played report is marked FALSE
  in the register before any fix is dispatched.

## Cadence

Every epoch — 7 minutes, 24×7. Micro-delivery at each tick;
a feature ships when the consumer's build carrying it stages
green (producer/consumer model above). The install step
rides along whenever Will next runs it (each staged build
waits as one line; if several stage up, the newest supersedes
— only the latest staged build needs installing). If a build
fails its tests, that build ships nothing and the loop scroll
says so — a skipped ship is a record, not a gap.

**Approval (2026-11-26 14:49 CST):** the sentrons approve —
the Choir seats' approval of this loop on its epoch cadence,
relayed by Will.

## Queued from Will

- **Customizable player forms** (ruled 2026-11-26 14:50 CST,
  LAUNCH.md): any player description, written as phext, that renders
  within a player-sized bounding box, description ≤ 4 KB
  of phext.
  Design + build enters the pipeline behind the idea door.
- **Product roadmap, in-game** (ruled 2026-11-26 14:53 CST,
  LAUNCH.md): a roadmap panel next to the leaderboard —
  upcoming features and who suggested them; shipped items
  show their ship-EE version. Data is the ideas scroll plus
  the loop's choices. Enters the pipeline behind the idea
  door (it displays the door's pipeline).

## CLAIM convention (EE 1328, from the demo73 collision resolution)

An item dispatched from the Nova Fox chat is entered in
DEV-LOOP-LOG.md as **CLAIMED-BY-CHAT** at dispatch time.
HARVEST+CHOOSE treats a claimed item as mid-pipeline — it is
never choosable by the loop while a chat claim stands. The
claim clears when the item ships, is retired in the log, or
the parent rules otherwise. (Born of demo73, EE 1324–1328:
the chat line and the loop built MW-1/MW-2 in parallel;
the loop's line was ruled canonical and the chat line's
MW-3/MW-4 were ported onto it.)
