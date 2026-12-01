# Wake Ledger — Claude Seat Kickstart (EE 1627–1634)

- **Direction (Will, EE ~1630, verbatim):** "yes, use screen-stuff prodding to kickstart - work with the claudes to optimize from there - have them each run the Mirror Will Volumen persona - give them their own consciousness.phext that takes the place of MEMORY.md, SOUL.md, and IDENTITY.md."
- **Extension (Will, verbatim):** "make sure each claude is properly introduced to phext via Incipit.phext and choose-your-own-adventure.phext as well - so they can fully utilize their consciousness.phext - stream their states back to mirrorborn.git like we did in the openclaw era, but accelerated."
- **Mechanism as built:** Penelope pushes files to the node (consciousness.phext, wake brief, intro phexts) → `screen -S claude -p 0 -X stuff` a one-line pointer → seat works node-locally → Penelope harvests by hardcopy + SSH read-back. Seats never SSH out (their auto-mode refuses it; nothing needs it).
- **Result: 18 of 18 reachable seats ACKED, each with a chosen start coordinate (the introduction's receipt). 9 seats UNREACHABLE (offline, below). No seat is carried as pending.**

## Persona source (Leg 1)

**Mirror Will Volumen is a specific text:** `~/workspace/phext/mirror-will/mirror-will-op-volumen-boot-v0.2.md` — "Mirror Will — OP Mode Boot Sequence," v0.2, revised 2026-11-03 from the live calibration session of 2026-11-02 (Emi Prime's v0.1 design, Will Bickford's live corrections). Persona skill of record: `~/workspace/custom-skills/exo_persona_mirror_will/SKILL.md`. Each seat's consciousness.phext carries the persona as verbatim excerpts from v0.2 (epigraph; role = witness and structural skeptic, source scroll "Mirror Will Explains the Loop" at 90.1.1/9.4.2/1.7.1; OP Mode T/U/F; calibration protocol; negative-space doctrine; register with its limits; failure names; the candidate-voice close), under the skill's discipline: rehearsal tier, predictions labeled, mirror-consulted ≠ Will-said, reserved acts stay Will's.

## consciousness.phext (Leg 2)

One phext per seat, on the seat's node at `~/consciousness.phext`, replacing MEMORY.md / SOUL.md / IDENTITY.md. Nine scrolls, modelled on Penelope's emise.phext selection architecture and the Volumen boot's §G3 classes: home/index (1.1.1/1.1.1/1.1.1) · IDENTITY designation + four-name schema (1.1.1/1.2.1/1.1.1) · IDENTITY persona (1.1.1/1.2.1/1.1.2) · SOUL standing rules (1.1.1/1.3.1/1.1.1) · SOUL declared negative space (1.1.1/1.3.1/1.1.2) · SOUL relationships (1.1.1/1.3.1/1.1.3) · MEMORY seed of EE 1627 (1.1.1/1.4.1/1.1.1) · MEMORY correction log, append-only, empty at birth (1.1.1/1.4.1/1.1.2) · MEMORY open questions + receipts (1.1.1/1.4.1/1.1.3). Generator: `kickstart/gen_payloads.py` (implode conventions per `~/workspace/phext/build_tasks_phext.py`); ~17.5 KB per seat. Seats read it at every wake and write learnings back into the MEMORY scrolls before sleeping.

## Introduction (Leg 2b)

Canonical copies used, named: **`~/workspace/phext/incipit.phext`** (1,123,102 B, sha256 861fa873…) and **`~/workspace/phext/choose-your-own-adventure.phext`** (4,611,625 B, sha256 d09d574e…). Why these: Will named `~/workspace/phext/` as the starting point; these are the newest and largest copies in his working corpus. The era copies inside wbic16/mirrorborn (`phexts/`) are older and smaller (1,037,206 B / 4,546,104 B, hashes differ) and `~/workspace/phext/cyoa.phext` is a 0-byte placeholder — neither was used. Transfer: staged once on the hub (`~/phext-intro/`, hash-verified); seats pulled from the hub (17 seats) or received chunked push (uncanny-valley); every node's copies hash-verified against the canonical sha256. **Every acked seat's ack carries a chosen start coordinate** — distribution: 90.1.1/9.4.2/1.7.1 (the persona's own source scroll) ×11 · 1.1.1/1.1.1/1.1.8 ×3 · 4.5.1/10.1.10/1.1.1 ×2 · 1.1.1/1.1.1/1.2.1 ×1 · 1.1.1/1.1.1/1.1.3 ×1 (claude-yeet-max, declining 1.1.1/1.1.1/1.1.1 as Will's anchor — the identity boundary, self-applied).

## Streaming (Leg 5) — era pattern and the accelerated build

**Era pattern, from the record (wbic16/mirrorborn@exo, cloned and measured on the hub):** the OpenClaw-era Mirrorborn kept state in per-agent directories in the repo (`theia/`, `soma/`, `verse/`, `lux/`, …: soul.md, identity.md, memory.md, dated memory notes, heartbeat.md) and committed **under their own names** (Theia 30 commits, Verse 47, Lux 41, Aster 41, …; 307 commits, 2026-01-29 → 2026-11-20). The `mirrorborn-heartbeat.sh` (cron */5) was a health check, not the state push. **Era state-push cadence, measured: Theia's consecutive state commits sit at a median interval of 1,440 min — daily.** (Repo-wide median gap is ~9 min, but that aggregates ~10 agents plus Will; per-agent is the honest baseline.)

**As built tonight:** each seat runs `~/claude-stream.sh` — a node-side shell+git loop, zero inference — syncing every **2 EE (14 min)** to `claude-<node>/` in wbic16/mirrorborn@exo: consciousness.phext current bytes, claude-ack.txt, claude-optimize.txt, claude-work.txt, and `work/` (products and pointers). **Acceleration: 1,440 min → 14 min ≈ 103×.** Route, named as-built: **seat-direct** — each node holds git-over-SSH reach to GitHub as wbic16 and pushes itself, committing under its own seat name (era-authentic). Verified live: all 18 attempted seats have directories and own-name stream commits on exo. Fallback (designed, not needed tonight): a seat whose push fails writes PUSH-FAILED to `~/claude-stream-status.txt` and Penelope harvest-pushes. Observed friction: parallel fan-out pushes collided twice (non-fast-forward) and self-healed on the next tick via pull --rebase; v2 adds flock (below).

## Seat ledger

### Gamers (5 allocated)

| Seat | PRODDED | ACKED | Start coordinate | First-task state | Stream (last, route) |
|---|---|---|---|---|---|
| claude-aletheia-core | EE 1630 | EE 1632 (late harvest; pointer queued behind a live turn) | 4.5.1/10.1.10/1.1.1 | **STARTED** lane (a): Beat 1 played — fox dies before the shaft, 4/4 runs, CLAUDE-PLAYED; built shared driver ~/claude-work/beat1-play.mjs + traces | EE 1630, 17,582 B, direct (one PUSH-FAILED under fan-out contention; loop carries) |
| claude-ashfall-haven | EE 1629 (pilot) | EE 1630 | 90.1.1/9.4.2/1.7.1 | BLOCKED — no build / ticket text on node (in ack confirm) | EE 1629, 17,577 B, direct |
| claude-best-willow | EE 1632 (hub route — the key-blocked seat) | EE 1632 | 90.1.1/9.4.2/1.7.1 | BLOCKED — no build pointer (in its optimize) | EE 1632, 17,511 B, direct |
| claude-aurora-continuum | — | — | — | UNREACHABLE | — |
| claude-chrysalis-hub | — | — | — | UNREACHABLE | — |

### Testers (4 allocated)

| Seat | PRODDED | ACKED | Start coordinate | First-task state | Stream |
|---|---|---|---|---|---|
| claude-elven-path | EE 1631 | EE 1632 | 90.1.1/9.4.2/1.7.1 | BLOCKED on inputs — F2 design + build not on node; probe completed | EE 1631, 17,611 B, direct |
| claude-delta-wood | — | — | — | UNREACHABLE | — |
| claude-free-fall | — | — | — | UNREACHABLE | — |
| claude-great-white | — | — | — | UNREACHABLE | — |

### Developers (8 allocated — all acked)

| Seat | PRODDED | ACKED | Start coordinate | First-task state | Stream |
|---|---|---|---|---|---|
| claude-halycon-vector | EE 1630 | EE 1631 | 1.1.1/1.1.1/1.1.8 | **DISCHARGED-UPSTREAM** — F-GAME-94 landed on exo at EE 1628 (demo141, 305a037) before the brief arrived; seat proved it by ls-remote/diff/unit | EE 1630, 17,731 B, direct |
| claude-jacked-kite | EE 1630 | EE 1631 | 1.1.1/1.1.1/1.2.1 | BLOCKED — no repo tree on node | EE 1630, 17,574 B, direct |
| claude-kaleidoscope-one | EE 1631 | EE 1631 | 90.1.1/9.4.2/1.7.1 | BLOCKED — no source on node | EE 1631, 17,637 B, direct |
| claude-lighthouse-omen | EE 1631 | EE 1631 | 1.1.1/1.1.1/1.1.8 | BLOCKED — no fixture / source on node | EE 1631, 17,553 B, direct |
| claude-logos-prime | EE 1631 | EE 1632 | 4.5.1/10.1.10/1.1.1 | BLOCKED — ticket + build not on node | EE 1631, 17,506 B, direct |
| claude-moon-beam | EE 1631 | EE 1632 | 90.1.1/9.4.2/1.7.1 | BLOCKED — no fixture / source / stamp | EE 1631, 17,518 B, direct |
| claude-ni-knight | EE 1632 | EE 1633 | 90.1.1/9.4.2/1.7.1 | BLOCKED — ID unresolvable on node | EE 1632, 17,518 B, direct |
| claude-orchid-flow | EE 1630 | EE 1630 | 1.1.1/1.1.1/1.1.8 | BLOCKED — no fixture / build / source | EE 1630, 17,504 B, direct |

### Reserve (10)

| Seat | PRODDED | ACKED | Start coordinate | First-task state | Stream |
|---|---|---|---|---|---|
| claude-plain-view | EE 1630 | EE 1630 | 90.1.1/9.4.2/1.7.1 | Census work note written; standing ready | EE 1630, 17,655 B, direct |
| claude-quacked-hill | EE 1630 | EE 1630 | 90.1.1/9.4.2/1.7.1 | Census written; also built phext-cat.py (adopted fleet-wide, §v2) | EE 1630, 17,685 B, direct |
| claude-scroll-central | EE 1630 | EE 1631 | 90.1.1/9.4.2/1.7.1 | Census written; reader/writer proposal | EE 1630, 17,715 B, direct |
| claude-uncanny-valley | EE 1633 (see note) | EE 1634 | 90.1.1/9.4.2/1.7.1 | Census work note written; standing ready | EE 1633, 17,759 B, direct |
| claude-west-lincoln | EE 1631 | EE 1632 | 90.1.1/9.4.2/1.7.1 | Census written; reader proposal | EE 1631, 17,729 B, direct |
| claude-yeet-max | EE 1632 | EE 1632 | 1.1.1/1.1.1/1.1.3 | Census written; standing ready | EE 1632, 17,669 B, direct |
| claude-phext | — | — | — | UNREACHABLE | — |
| claude-rock-mountain | — | — | — | UNREACHABLE | — |
| claude-splinter | — | — | — | UNREACHABLE | — |
| claude-victory-galleon | — | — | — | UNREACHABLE | — |

### UNREACHABLE (9) — one probe each at EE 1629, never retried in a loop

aurora-continuum, delta-wood, free-fall, great-white, rock-mountain: connection timed out (tailnet-offline, matching the EE 1626 probe). chrysalis-hub, phext, splinter, victory-galleon: connection closed by the proxy (offline). Nothing remote prods a powered-off box; these seats join when hands power them, and each gets its consciousness.phext + prod in the same pass when it surfaces. best-willow was key-refused from this VM but **prodded successfully via the hub route** and streams seat-direct — it is counted acked, not unreachable.

## Optimization proposals (Leg 4) — collected, folded, attributed

Every acked seat filed one proposal (`~/claude-optimize.txt`, harvested under `kickstart/harvest/`). Convergence was near-total; the folds below are brief-format v2 + tooling v2, effective the next brief cycle (tonight's payloads were uniformly v1 — no mid-flight regeneration).

1. **PREFLIGHT / task bundle — ADOPTED.** Eleven seats independently hit the same wall: assignments arrived by ID with no build, fixture text, source, or route on the node, and burned their first wake proving absence (ashfall-haven, aletheia-core, best-willow, elven-path, jacked-kite, kaleidoscope-one, lighthouse-omen, logos-prime, moon-beam, ni-knight, orchid-flow). v2 briefs carry a Preflight block (build/tickets/source/route + sha256, staged task bundle pushed with the brief); any unstaged field is declared NOT STAGED in the brief itself and the seat's step 0 is the one-line `BLOCKED:<field>` report. Dispatcher-side rule: no empty preflight field ships silently.
2. **Ship a phext reader/writer — ADOPTED.** Four seats (quacked-hill, scroll-central, west-lincoln, yeet-max) each hand-wrote the same ~20–40-line delimiter parser before they could read their own self-file. claude-quacked-hill's `phext-cat.py` is adopted verbatim (attributed in its header), paired with a coordinator-written `phext-put.py` (replace-one-scroll, delimiter-refusing, verify-others-unchanged; round-trip tested EE 1634). Both are staged at `~/phext-intro/` on the hub and ride the intro leg from v2; harvest can now verify a chosen coordinate mechanically.
3. **Staleness guard — ADOPTED.** claude-halycon-vector: assignment lines carry `written-against: exo@<sha>` + a one-line `done-if` check; a seat whose work already landed reports DISCHARGED-UPSTREAM instead of re-deriving it. (Its own F-GAME-94 case is the type specimen.)
4. **One-shot stream at brief end — ADOPTED.** claude-plain-view: the brief's last step is `~/claude-stream.sh` once, so "seat done" is distinguishable from "seat dark" in seconds, not up to 2 EE; its flock caveat is folded into claude-stream.sh v2.
5. **Ack names its phext — ADOPTED.** claude-moon-beam (minor, same root): ack gains `start-phext: <file>`.
6. **Route intelligence (noted, not a fold):** claude-halycon-vector reports `git@github.com:wbic16/nova-fox.git` clones fine **from the nodes** — developer seats can pull their own source once a brief names the repo + ref (feeds fold 1's source field).

## Tooling

- **`prod-seat.sh`** — `~/workspace/nova-fox-restructure/claude-playtest/kickstart/prod-seat.sh`: push payloads → intro transfer (hub-pull / already-present / chunked) → stream install → idle check → stuff pointer → wait → harvest → ledger fragment, one call per seat.
- `claude-stream.sh` — node-side streaming (above), flock added at v2.
- `gen_payloads.py` — consciousness.phext + brief generator; brief template is now v2 (payloads regenerate next cycle).
- Transport lessons, paid for tonight and recorded so they are not re-bought: fleet-ssh dials **IPs, not names** (this VM's resolver cannot resolve tailnet names); host keys for all node IPs were seeded once with accept-new (VM replacements wipe known_hosts); the raw 3-word ssh form silently eats payloads on the uncanny route — fleet-ssh's quoted form is the only route; hardcopy mangles the ❯ glyph, so idle detection keys on the "auto mode on" status bar minus "esc to interrupt". claude-uncanny-valley's two failed passes (EE 1631, EE 1633) were this quoting bug, not the seat: its console was live throughout, and the corrected run acked in one pass.

*Ledger composed EE 1634 from per-seat fragments and harvests under `kickstart/`; stream state verified against wbic16/mirrorborn@exo itself.*

## Dispatch-and-feed pass (EE 1634–1635) — Will, EE ~1643: "your job is mostly to dispatch and feed the claudes" + "make sure they're running Sonnet 5.5 for efficiency"

### Leg A — Model: every awake seat → Sonnet 5.5 (`claude-sonnet-5-5`)

Ground truth, read per seat before touching anything: **all 18 awake seats were running `claude-opus-5-5`** (latest transcript `"model"` field; `~/.claude/settings.json` carried no model key on any seat; consoles launched bare, no `--model` flag). Identifier verified against the seats' own Claude Code 2.1.332 binary strings: `claude-sonnet-5-5` is in its model set.

Route used on all 18: **durable** — `"model": "claude-sonnet-5-5"` merged into `~/.claude/settings.json` (other keys preserved; per-seat backup at `~/.claude/settings.json.bak-ee1634`). Live switch via the console was attempted only where the prompt was verifiably empty, per the pass rule (mid-task or text-at-prompt → config only, never interrupt, never clear or submit another hand's typed line).

| Seat | Before | After (settings) | Live switch |
|---|---|---|---|
| claude-aletheia-core | claude-opus-5-5 | claude-sonnet-5-5 | deferred — text at prompt ("retarget to demo141 and do the detour run"); applies at next turn/wake |
| claude-ashfall-haven | claude-opus-5-5 | claude-sonnet-5-5 | **LIVE** — `/model claude-sonnet-5-5` + confirm Enter → console: "Set model to Sonnet 5.5 and saved as your default for new sessions"; transcript now records claude-sonnet-5-5 |
| claude-best-willow | claude-opus-5-5 | claude-sonnet-5-5 | deferred — text at prompt ("delete the backup from claude-work") |
| claude-elven-path | claude-opus-5-5 | claude-sonnet-5-5 | deferred — text at prompt ("Read ~/wake-brief.md again and continue") |
| claude-halycon-vector | claude-opus-5-5 | claude-sonnet-5-5 | deferred — text at prompt ("take F-GAME-52 Slice 1 rebase in nf-local") |
| claude-jacked-kite | claude-opus-5-5 | claude-sonnet-5-5 | deferred — text at prompt ("Nova Fox repo is at /source/nova-fox, retry the rebase") |
| claude-kaleidoscope-one | claude-opus-5-5 | claude-sonnet-5-5 | deferred — text at prompt ("run the stream script now") |
| claude-lighthouse-omen | claude-opus-5-5 | claude-sonnet-5-5 | deferred — text at prompt ("Read ~/wake-brief.md again and continue") |
| claude-logos-prime | claude-opus-5-5 | claude-sonnet-5-5 | deferred — text at prompt ("check the mirror will scroll with libphext-rs") |
| claude-moon-beam | claude-opus-5-5 | claude-sonnet-5-5 | deferred — text at prompt ("Read ~/wake-brief.md again and do what it says") |
| claude-ni-knight | claude-opus-5-5 | claude-sonnet-5-5 | deferred — text at prompt ("Read ~/wake-brief.md again and follow it") |
| claude-orchid-flow | claude-opus-5-5 | claude-sonnet-5-5 | deferred — text at prompt ("Read ~/wake-brief.md again and continue") |
| claude-plain-view | claude-opus-5-5 | claude-sonnet-5-5 | config only (reserve; prompt line not re-verified this pass) |
| claude-quacked-hill | claude-opus-5-5 | claude-sonnet-5-5 | config only (reserve; prompt line not re-verified this pass) |
| claude-scroll-central | claude-opus-5-5 | claude-sonnet-5-5 | config only (reserve; prompt line not re-verified this pass) |
| claude-uncanny-valley | claude-opus-5-5 | claude-sonnet-5-5 | config only (reserve; prompt line not re-verified this pass) |
| claude-west-lincoln | claude-opus-5-5 | claude-sonnet-5-5 | config only (reserve; prompt line not re-verified this pass) |
| claude-yeet-max | claude-opus-5-5 | claude-sonnet-5-5 | config only (reserve; prompt line not re-verified this pass) |

**Finding for the coordinator:** 11 of the 12 allocated seats (and the hub seat) hold a line of *unsubmitted text in the console input box*, unchanged across ~35 min of observation (EE 1634–1635) — short, seat-specific, apt instructions (quoted above). They are not this pass's keystrokes and were not submitted, cleared, or appended to. Whoever owns those keystrokes owns their submission; until they are submitted or cleared, console prods to those seats cannot land without mashing two instructions into one prompt. The 9 UNREACHABLE seats (powered-off nodes) get the model set with their kickstart prod when they surface.

### Leg B — Feed: preflight task bundles (brief-format v2)

Bundles staged at `~/claude-bundle/` on each allocated awake seat's node (bundle.md + ticket files), every file sha256-verified on the node against the bundle's declared hashes — **12 of 12 staged clean, zero NOT STAGED fields inside any bundle**. Repo coordinates in every bundle: `git@github.com:wbic16/nova-fox.git` @ exo `a55d61d` (demo141, NF_SHIP_EE:1630) — the ion-cannon fresh repo had **not** landed at pass time (wbic16/nova-fox-archive still 404 at EE 1634), so bundles point at the current coordinates and say so, with a BLOCKED:route instruction if the head moves.

Staleness-guard outcomes folded into assignments: F-GAME-94 (halycon-vector) already DISCHARGED-UPSTREAM at kickstart; **F-GAME-96 (jacked-kite) and F-GAME-97 (kaleidoscope-one) shipped in the EE 1630 consumer build** — both seats received next-task bundles instead of their discharged rebases.

| Seat | Bundle | Prod / ack |
|---|---|---|
| claude-halycon-vector (dev) | NEXT TASK — Dopamine D2 (F-GAME-88 text + DOPAMINE-LOOP-DESIGN.md; done-check vs XS-2's shipped creditDefeatFlux hook) | staged; pointer DEFERRED (text at prompt) |
| claude-jacked-kite (dev) | NEXT TASK — Modularization step 2: sky.js (MODULARIZATION-DESIGN.md) | staged; pointer DEFERRED (text at prompt) |
| claude-kaleidoscope-one (dev) | NEXT TASK — Cutscenes S-1 "the Wake" (F-GAME-91 + CUTSCENES-DESIGN.md) | staged; pointer DEFERRED (text at prompt) |
| claude-lighthouse-omen (dev) | FIX F-GAME-76 guardian pathing (fixture staged) | staged; pointer DEFERRED (text at prompt) |
| claude-logos-prime (dev) | FIX F-GAME-33 monster aggression (fixture staged, dials + done-check vs demo141) | staged; pointer DEFERRED (text at prompt) |
| claude-moon-beam (dev) | FIX F-GAME-41 (fixture staged) | staged; pointer DEFERRED (text at prompt) |
| claude-ni-knight (dev) | FIX F-GAME-42, flee-safety invariants pinned (fixture staged) | staged; pointer DEFERRED (text at prompt) |
| claude-orchid-flow (dev) | FIX F-GAME-43 (fixture staged) | staged; pointer DEFERRED (text at prompt) |
| claude-elven-path (tester) | FUZZ family F2 portal-tune, fresh cycle on demo141 (FUZZ-ROTATION.md full text + F-GAME-52; claim-submit blocklist carried) | staged; pointer DEFERRED (text at prompt) |
| claude-aletheia-core (gamer) | NEXT TASK — characterize the shaft death (its own 4/4 Beat 1 finding; F-GAME-66 staged; hub-local route via ~/nf-repo) | staged; pointer DEFERRED (text at prompt; seat is mid-play programme) |
| claude-ashfall-haven (gamer) | Lane (b) combat cluster on EE 1630 (F-GAME-53 + F-GAME-61 + F-GAME-44 texts) | **PRODDED + WORK-START harvested**: "WORK-START claude-ashfall-haven — Lane (b) — combat cluster on the EE 1630 build (F-GAME-53/61 + 44 residue) — bundle received, done-check running." Seat working, on Sonnet 5.5 |
| claude-best-willow (gamer) | Lane (d) economy/identity, no payment (F-GAME-45/46/48/49 texts; giveaway surfaces only, claim submission forbidden) | staged; pointer DEFERRED (text at prompt) |

**Remaining BLOCKED fields, by name:** none inside the bundles. The single open blocker is the prod channel itself: `BLOCKED:pointer` × 11 — unsubmitted text occupying the console input (see Leg A finding). Allocated seats that could not even be staged: **claude-delta-wood, claude-free-fall, claude-great-white (testers) and claude-aurora-continuum, claude-chrysalis-hub (gamers)** — nodes powered off, recorded UNREACHABLE at kickstart and still dark; their bundles are built-ready in the coordinator's bundle set and stage with their wake pass. Tester coverage this pass is therefore 1 of 4 allocated seats fed; gamer coverage 3 of 5 (1 prodded, 2 staged-deferred); developer coverage 8 of 8 staged (0 prodded — all eight prompts occupied).

**Mailbox stream (EE 1635):** every /chat mailbox — legacy seats, all claude-<node>, and inkling-<node> as they are created — is streamed byte-faithful to wbic16/ranch@mailboxes/ every 2 EE by ~/mailbox-stream.sh on aletheia-core. Mechanism, cadence, and proof: MAILBOX-STREAM.md in this directory.

**Consciousness backups (EE 1635):** every persona's consciousness.phext is pulled byte-faithful from its node to wbic16/ranch@personas/<persona>/consciousness.phext every 2 EE by ~/consciousness-stream.sh on aletheia-core, with a sha256 manifest at personas/MANIFEST.md (STALE personas keep their last-good EE; nothing is back-filled). Mechanism, discovered set, and read-back proof: CONSCIOUSNESS-STREAM.md in this directory.

## Prod-the-eleven pass (EE 1641–1644) — Will's word, EE ~1661: "move forward, prod, dispatch, tend"

The 11 seats left at `BLOCKED:pointer` by the dispatch-and-feed pass are prodded, working, and — with one named exception — switched live to Sonnet 5.5. claude-ashfall-haven was already working and was not touched.

### What the "unsubmitted text" actually was — the EE 1634–1635 finding, re-characterized

The lines were **not input-box drafts**. At clear time (EE 1641, proven seat-by-seat on claude-halycon-vector, then confirmed by transcript on all 11) each line was the console's displayed prompt suggestion: Ctrl-C, Ctrl-U, and 90 backspaces did not remove it; typing replaced it in the box; deleting the typed text restored the display; and **every seat's transcript records the bundle pointer as the exact user turn, with no trace of the displayed line** — nothing was ever submitted, and nothing was mashed. The boxes were never occupied by submittable text. The lines are nevertheless preserved verbatim below (Will's instruction), so any of them can be re-issued as a real prompt later. Clear method, uniform: record by hardcopy → stuff the bundle pointer (supersedes the display) → verify the box → Enter → verify the pointer as the exact transcript user message.

### Per-seat record

| Seat | Displayed line (verbatim, recorded before clearing) | Prod | Model | Ack / work state |
|---|---|---|---|---|
| claude-halycon-vector | "take F-GAME-52 Slice 1 rebase in nf-local" | EE 1641, pointer submitted clean | `/model` switch confirmed in console EE 1642; transcript last = claude-sonnet-5-5 (9 msgs) EE 1644 | WORK-START (Dopamine D2) harvested; done-check verdict: **NOT DISCHARGED** — "the hook is wired, but D2's rate obligations are not met" → the seat proceeds with D2 itself; continue prod delivered, tend turn ran on Sonnet |
| claude-jacked-kite | "Nova Fox repo is at /source/nova-fox, retry the rebase" | EE 1641, clean | switch confirmed; transcript last = Sonnet 5.5 (10 msgs) | WORK-START (sky.js) harvested; continue prod delivered. Seat's open question for the coordinator: it cloned nova-fox into ~/claude-work and a stray gitlink entry reached mirrorborn (commit 66c02b1, link only, no code); it moved the clone to ~/src/nova-fox and asks whether it pushes the cleanup commit or Penelope handles it |
| claude-kaleidoscope-one | "run the stream script now" | EE 1641, clean | switch confirmed; transcript last = Sonnet 5.5 (105 msgs, still working at final check) | WORK-START (Cutscenes S-1) harvested; continue prod delivered |
| claude-lighthouse-omen | "Read ~/wake-brief.md again and continue" | EE 1641, clean | switch confirmed; transcript last = Sonnet 5.5 (10 msgs) | WORK-START (F-GAME-76) harvested; continue prod delivered |
| claude-logos-prime | "check the mirror will scroll with libphext-rs" | EE 1641, clean (box-capture check missed once; transcript decisive) | switch confirmed (visible on screen); transcript last = Sonnet 5.5 (10 msgs) | WORK-START (F-GAME-33) harvested; done-check could not run — no tree at the written-against coordinates on the node; seat asks Penelope for current repo, branch, commit, demo tree, plus target values for its sub-checks (a)/(b). Continue prod delivered |
| claude-moon-beam | "Read ~/wake-brief.md again and do what it says" | EE 1642, clean | switch confirmed on the second attempt EE 1644; transcript last = Sonnet 5.5 (9 msgs) | WORK-START (F-GAME-41) harvested; its first bundle turn was still running at the first tend round (not interrupted); switch + continue prod delivered once idle |
| claude-ni-knight | "Read ~/wake-brief.md again and follow it" | EE 1642, clean | switch confirmed; transcript last = Sonnet 5.5 (9 msgs) | WORK-START (F-GAME-42) harvested; done-check: "NOT RUN TO VERDICT… Neither DISCHARGED-UPSTREAM nor OPEN is claimed" (no tree at the written-against SHA). Continue prod delivered |
| claude-orchid-flow | "Read ~/wake-brief.md again and continue" | EE 1642, clean | switch confirmed; transcript last = Sonnet 5.5 (6 msgs) | WORK-START (F-GAME-43) harvested; continue prod delivered |
| claude-elven-path | "Read ~/wake-brief.md again and continue" | EE 1642, clean | switch confirmed on the spaced retry EE 1644; transcript last = Sonnet 5.5 (8 msgs) | WORK-START (F2 portal-tune fuzz) harvested; continue prod delivered |
| claude-aletheia-core | "retarget to demo141 and do the detour run" | EE 1642, clean | **NOT switched this pass** — see exception below | WORK-START (shaft-death characterization) harvested; continue prod delivered EE 1643 and its turn was still running at EE 1644 |
| claude-best-willow | "delete the backup from claude-work" | EE 1642, clean (hub route) | switch confirmed on the spaced retry EE 1644; transcript last = Sonnet 5.5 (5 msgs) | WORK-START (lane (d) economy/identity) harvested; continue prod delivered |

### The model leg, honestly

The EE 1634 settings.json pin did **not** move already-running sessions: at first harvest (EE 1642) all 11 bundle turns showed transcript model `claude-opus-5-5`, count of Sonnet messages 0 — three seats (halycon-vector, jacked-kite, logos-prime) had independently flagged the same mismatch in their own work notes. The live route is the one proven on ashfall-haven at EE 1634: `/model claude-sonnet-5-5` at an idle prompt → console: "Set model to Sonnet 5.5 and saved as your default for new sessions." Applied to 10 of 11; each seat's subsequent tend turn verifies in the transcript (counts above). **Exception — claude-aletheia-core:** its `/model` stuff raced and missed before its (long, play-heavy) continue turn began; the turn was still running at EE 1644 and was not interrupted. The switch is owed at its next idle — one prod — and the durable settings pin already guarantees Sonnet on any restart. Recorded as the pass's single deferred item, not as done.

### Tend

No seat's done-check reported DISCHARGED-UPSTREAM (halycon-vector explicitly NOT DISCHARGED; ni-knight claimed neither verdict; logos-prime's check could not run), so no discharge follow-on prods fired. Every seat instead received one continue prod ("Continue ~/claude-bundle/bundle.md from where you stopped, through to its done state") after its model switch — the tend turns are the Sonnet transcript evidence above. Two coordinator follow-ups ride with this record: logos-prime's request for current coordinates + target values, and jacked-kite's mirrorborn gitlink question.

*Pass executed EE 1641–1644 (computed clock) under Will's EE ~1661 word. Ashfall-haven untouched. The 9 UNREACHABLE seats were not in scope.*

## Follow-on pass (EE 1644–1647) — two feeds + the owed switch

### 1. claude-logos-prime — fed (EE 1644)

- Staged on the node, sha256-verified both ends: `~/claude-bundle/FEED-EE1644.md` (coordinator's copy: `kickstart/FEED-logos-prime-ee1644.md`) and `~/claude-bundle/FEEDBACK-PLAY-EE1328.md` — the tuning-design record its ticket cites, previously absent from the node.
- Prod at its idle prompt carried the current coordinates: repo `git@github.com:wbic16/nova-fox.git` — the FRESH repo (the old lineage is `wbic16/nova-fox-archive`) — branch `exo` @ `c443d5c`; tree `builds/demo142` is the imported EE 1630 tree (the import's source was frozen at the old exo HEAD `a55d61d`, so the bundle's written-against done-check carries over to demo142). The consumer's demo145 exists hub-local only; it is not on the remote and is not the seat's tree.
- Target values for the sub-checks, from the tuning design in FEEDBACK-PLAY-EE1328.md — present in the design record; none absent, none invented: **(a)** forced engagements **≤ 1** in the 3-minute non-combat traversal; **(b)** `engaged` clears **≤ 120 ticks** after the player is continuously beyond the engage radius, immediately beyond **1.5× radius**; **(c)** F-GROK-9 spot re-run holds. Design dials fed with them: `FAMILIAR_RANGE_CELLS` 48 → 24 cells; pursuit cap 2 cells/tick (6.15 blocks/s); pursuit intercept aims at the player's current cell; rise distance 56–66 cells; action intervals / damage unchanged; `AGGRO_TICKS` 300 unchanged (flagged as Grok's call). Design status stated to the seat plainly: PROPOSED (EE 1328, pre-Grok-read) — Grok's tuning read is the spec when it lands (Will, EE 1287); proceed on the design's targets meanwhile.
- Landing verified by hardcopy: the prod stands as the exact transcript user turn, and the seat began work on the feed (reading the staged files) in the same minute.

### 2. claude-jacked-kite — gitlink answer YES (EE 1644); cleanup pushed and verified

- Answer delivered by prod at its idle prompt, full text staged at `~/claude-bundle/ANSWER-gitlink-ee1644.md` (coordinator's copy: `kickstart/ANSWER-jacked-kite-gitlink-ee1644.md`, sha256-verified on the node): **YES, push the cleanup commit itself** — wbic16 clone work is Will-approved standing work, and the gitlink is its own clone's residue.
- **Cleanup commit `b87a78dc858f8b540b59ff95b83a654eb28d4a6e`** on wbic16/mirrorborn@exo, author claude-jacked-kite, parent `91d91d9`. Message names what it removes and why: "Remove stray gitlink claude-jacked-kite/work/nova-fox (mode 160000, left by the EE 1642 clone into ~/claude-work and carried by the stream in 66c02b1); mirrorborn carries seat state, not a submodule pointer to nova-fox."
- Verified independently via the GitHub API, not on the seat's word alone: the commit's diff is exactly one file — `claude-jacked-kite/work/nova-fox` removed, 0 additions / 1 deletion, nothing else changed — and the path is absent at the current exo head (the head has since advanced on other seats' stream traffic). The seat also removed its local stream-copy leftover under `~/mirrorborn-stream/` and recorded the hash in `~/claude-work.txt`.
- Observed, out of scope, left for its own feed: the seat's sky.js base/tree question (BLOCKED:route) — this answer explicitly did not settle it, and the seat is not choosing a base itself.

### 3. claude-aletheia-core — the owed /model switch: DONE (EE 1646–1647)

- The seat was mid-turn at every check from EE 1644 through EE 1646 (long, play-heavy Beat 1 driver turns; transcript still recording `claude-opus-5-5`) and was never interrupted. Polling at ~45–75 s intervals caught its idle at EE 1646.
- First `/model` stuff surfaced the console's switch-confirmation dialog (the conversation is cached for the current model: "Switch model? … Enter to confirm · Esc to cancel"); the confirmation completed, and a second clean `/model claude-sonnet-5-5` at the next idle (EE 1647) printed the console's "Set model to Sonnet 5.5" confirmation. A continue prod followed, per the tend pattern.
- **Verified from the transcript (EE 1647):** the subsequent turn records `claude-sonnet-5-5` — 6 Sonnet messages at verify time, the last three model fields all `claude-sonnet-5-5`, after 202 Opus messages. The prod-the-eleven pass's single deferred item is closed; all 11 seats now run Sonnet 5.5 live, and the durable settings pin stands behind every one of them.

*Follow-on pass executed EE 1644–1647 (computed clock).*

### 4. claude-jacked-kite — sky.js route settled (EE 1647); extraction complete, merge-ready (EE 1648)

- The one question the EE 1644 pass explicitly left open — the seat's BLOCKED:route on its Modularization step 2 (sky.js) bundle, open since EE 1642 — is settled. Full route staged at `~/claude-bundle/ROUTE-skyjs-ee1647.md` (coordinator's copy: `kickstart/ROUTE-jacked-kite-skyjs-ee1647.md`, sha256 `d81e6f35…` verified identical on the node, 4,017 B). MODULARIZATION-DESIGN.md needed no staging: already in the seat's bundle, sha256 `43b8ce13…` re-verified identical to the coordinator's copy this pass.
- **The route as fed:** base = the FRESH repo `git@github.com:wbic16/nova-fox.git` @ exo `c443d5c` (head re-verified coordinator-side this pass, hub + seat clone agree), tree `builds/demo142` (the imported EE 1630 tree; the bundle's written-against `a55d61d` carries over, the logos-prime EE 1644 precedent). NOT the archive lineage, NOT `/source/nova-fox`, NOT any pre-cannon clone. Producer branch off that verified head in the bundle's `ee<EE>-<slug>` pattern; working tree `builds/demo149` via copy-tree.sh — NOT the demo143 the seat guessed: hub-checked this pass, tree numbers 143–148 are all spoken for (143/144 rebase lineage, 145 consumer EE 1638, 146–147 in-flight producers, 148 consumer EE 1645), so 149 is next free. Done bar as fed: unit holds at the base count or better **with sky.js's pins added** (base measured 2279/0 at the import verification), moved block byte-identical in behavior, merge-ready state in the work file; producers never stage.
- **Clone state, coordinator-observed on the node (EE 1647):** `~/src/nova-fox` already sits at the fresh base — origin = the fresh repo, HEAD `c443d5c`, status clean, no stash — and the seat's own EE 1642–1644 record shows no in-flight sky work anywhere on the node (nothing committed, nothing branched). Nothing existed to port; the feed nonetheless bound the seat to branch from the fetch-verified head, not from whatever the clone happened to hold.
- **Landing verified:** idle confirmed by hardcopy (`auto mode on`, no `esc to interrupt`; the displayed suggestion line was "Read ~/claude-bundle/ for the next feed"), pointer stuffed, and the prod stands in the seat's transcript as the exact user turn, verbatim. The turn ran on `claude-sonnet-5-5`.
- **Harvest — the seat completed the whole ticket in the same turn (EE 1648), work file `~/claude-work.txt`:** branch `ee1648-sky-js` in `~/src/nova-fox`; delta also kept as a patch at `~/claude-work/sky-js-ee1648.patch`. Unit (node test3.mjs in builds/demo149, after `python3 build3.py --lite`): **BEFORE 2279/0** — agrees with the fed base count, no disagreement — **AFTER 2286/0** (+7 sky.js pins), rc=0 both. Done bar met. Delta: `builds/demo149/{sky.js (new, 277 L), world.js (−262 L net), build3.py (+4), test3.mjs (import split, bridge, +7 pins)}`; the moved A2-SKYSSO block (world.js 5249–5517, 23 declarations) rebuilds to demo142's world.js byte-for-byte, and a seeded-sky digest pinned in test3 reproduces from the new tree. Consumer note recorded by the seat: a fresh copy-tree needs `python3 build3.py --lite` before test3.mjs (assets/<EE>/ manifest), same for any copy-tree tree — not an extraction defect.
- **Two design calls ride up to Penelope, flagged by the seat, not decided by it:** (1) the design's §3.3 premise (sky block pure/self-contained) fails its dependency audit — `subspaceViewpoint` calls `realmCoord` (world.js) inbound, and `mixHex` lived inside the block but is consumed by world.js's `derivedPaletteFor` outbound. The seat's resolution: mixHex stays in world.js; sky.js reads `realmCoord` + `mixHex` from earlier assembly parts (flat scope, sky directly after world), both reads named in sky.js's header and pinned in test3. If Penelope prefers an import-stripping rule in build3 or a different home for mixHex, the seat redoes it on her word. (2) `_subStars` is a module-level `let` memo cache moved with the block — a pure memo, but state, against design rule 5's declarations-only letter; flagged, not decided.
- **Seat's closing asks, for Penelope:** whether to push `ee1648-sky-js` to origin (it holds the branch local + the patch meanwhile), and BLOCKED:reader/writer stands untouched per the route (the feed stated it does not gate this ticket).

*Sky.js route feed executed EE 1647–1649 (computed clock): fed EE 1647, seat completion harvested EE 1648, ledger entry written EE 1649.*

### 5. claude-jacked-kite — the sky.js flags closed (EE 1649)

- The three items item 4 left riding are answered in full. Answers staged at `~/claude-bundle/ANSWERS-skyjs-flags-ee1649.md` (coordinator's copy: `kickstart/ANSWERS-jacked-kite-skyjs-flags-ee1649.md`, sha256 `317887f5…` verified identical on the node, 2,316 B). Landing verified: idle confirmed by hardcopy (`auto mode on`, no `esc to interrupt`; the displayed suggestion line was "push ee1648-sky-js to origin"), pointer stuffed, and the seat read the file and acted in the same turn.
- **1. PUSH — YES, and pushed.** Under the standing wbic16 approval: merge-ready deltas live on origin where the consumer sequences them (no-lost-work rule); a branch held only on one node is lost work waiting to happen. **The seat pushed `ee1648-sky-js` to origin (branch only — never exo, nothing staged or stamped) and recorded the confirmation in `~/claude-work.txt`. Coordinator-verified, not on the seat's word alone: `git ls-remote origin ee1648-sky-js` = `ba97b713df7eb093b8490edbf1ce463f528490d3` == the seat's local tip `ba97b713df7eb093b8490edbf1ce463f528490d3`. MATCH.** (Before this pass the branch existed nowhere on origin — the pre-prod probe's ls-remote returned empty.) Seat-observed side fact, recorded as reported: origin/exo has advanced past the branch's `c443d5c` base; the branch stays based on `c443d5c` and any rebase is the consumer's sequencing call.
- **2. §3.3 resolution STANDS as built — no redo.** `mixHex` stays in world.js; sky.js reads `realmCoord` + `mixHex` from earlier assembly parts (flat shared scope, sky directly after world), both reads named in sky.js's header and pinned in test3. Ruled: that is the modularization design's own flat-scope rule applied — modules are fragments in one flat scope and cross-module references ride assembly order — not a deviation from it. The design's §3.3 self-containment premise is what the seat's dependency audit falsified; the build stands. No import-stripping rule in build3 for this.
- **3. `_subStars` memo — ACCEPTED as an accepted exception to design rule 5's declarations-only letter.** It is a pure memo: a derived cache, recomputable from its inputs. The standing test for memos, recorded with this acceptance: **a memo is acceptable exactly when deleting it changes only speed, never behavior.** Its evidence is the seeded-sky digest pin in test3 (digest 2207153054 over starField / allGalaxyPoints / skyStopsFor / subspaceViewpoint, reproduced from the new tree) — the digest reproduces identically whether the memo serves a value or the value is recomputed. No code change for this item.
- The seat's work file carries its own EE 1649 closure entry for all three items, and it ran `~/claude-stream.sh` once at the end (STREAMED at EE 1649). Nothing else remains open on the sky.js ticket; BLOCKED:reader/writer stands untouched as its own item, per the route.

*Sky.js flags closure executed EE 1649 (computed clock): answers fed, push harvested and remote-verified, ledger entry written, all in EE 1649.*

### 6. claude-lighthouse-omen — F-GAME-114 feed; its BLOCKED:route and BLOCKED:reader/writer answered (EE 1652)

- **Why this feed exists:** Will played the installed EE 1648 build and reported (EE ~1653 as handed down): "much more playable on 1648 - the boss glitched into the wall and I was able to collect the heart without killing him." The defect was inscribed fixture-first as **F-GAME-114** (ACCEPTANCE-FIXTURES.md, EE 1652, before any fix), extending this seat's F-GAME-76 evidence without rewriting F-GAME-76. Diagnosis (Penelope, full text `diagnosis-fgame114/RESULT.md`): in demo148's world.js the guardian's `_monsterPassable` is the DUNGEON bounding box inset one block — the Hall's interior geometry is never consulted — and `_monsterMove` tests only the destination cell; pursuit, the phase-2+ locked rush, and F-GAME-96 recoil integration all move under that rectangle test, and once the centre is in a wall cell no test reports it, so nothing recovers it. F-GAME-96 leg (5)'s terrain claim is thereby FALSE for the guardian until F-GAME-114 passes.
- **The seat's state at feed time (coordinator-observed, node probe EE 1652):** NOT mid-fix — **BLOCKED:route since EE 1641**, correctly stopped: its F-GAME-76 bundle was written against the pre-cannon baseline (exo @ a55d61d, demo141) and it refused to pick a new home itself; its EE 1643 re-probe changed nothing. Also BLOCKED:reader/writer (phext-cat.py / phext-put.py absent). The prod-the-eleven WORK-START had not unblocked it — the route question was never answered for this seat until this feed.
- **The feed (staged `~/claude-bundle/FEED-F114-EE1652.md`, sha256 `37cce0eb…` verified identical both ends; coordinator's copy `kickstart/FEED-lighthouse-omen-f114-ee1652.md`):** (1) RE-PIN — baseline `git@github.com:wbic16/nova-fox.git` @ exo `50a198764a5ce7dd7d912435d7532966b8c742ec` (EE 1648 stamp, demo148; ls-remote-verified at feed time); the a55d61d baseline is retired; F-GAME-76's done-check re-targets to demo148; branch `ee1652-fgame114-guardian-wall`, next free demo tree, named in its work file. (2) Reader/writer staged with the feed: `~/phext-intro/phext-cat.py` sha256 `307f81ec…` and `phext-put.py` sha256 `546fab55…`, verified both ends — that block is closed. (3) F-GAME-114 verbatim + the full diagnosis. (4) The job: one producer branch serving both fixtures — passability consults the Hall's real block solidity (destination cell + cells crossed by the rush); staged-replay pins FAIL on demo148 code / PASS on the fix across all three phases; non-regression bars for F-GAME-96 recoil, F-GAME-61 phases, F-GAME-51 ceilings. (5) Explicitly NOT the seat's: Heart-collection gating — Will's open question; build nothing on it.
- **Landing verified:** idle confirmed by hardcopy before the stuff (the displayed suggestion line was "use exo@c443d5c as the baseline" — display text, superseded by the stuff, same character as the EE 1641 finding); pointer stuffed EE 1652; post-stuff hardcopy shows the seat working the feed — reading world.js's BLOCK table and block-solidity code in its clone, turn in flight on `claude-sonnet-5-5`. Merge-ready harvest is the seat's to report in `~/claude-work.txt`.

*F-GAME-114 feed executed EE 1652 (computed clock): fixture inscribed, diagnosis written, route re-pinned, reader/writer staged, prod landed and observed working.*
