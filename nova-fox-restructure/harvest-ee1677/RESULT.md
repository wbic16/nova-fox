# Nova Fox Harvest Investigator — EE 1677 (2026-11-30 03:31 CST) — READ-ONLY

Evidence class: read-back (phext.tech gateway GETs from this VM, local
DEV-LOOP-LOG.md / dated-note reads, hub-side read-only checks on
aletheia-core via fleet-ssh.sh). No edits to any log/tree/repo, no
commit/push/stage/build/Jenkins trigger. The only file written is this
RESULT.md. EE at investigation: 1677 (computed clock).

## One-line verdicts
- Ideas scroll: UNCHANGED and NOT an ideas scroll in content — HTTP 200,
  125,946 B, sha256 d7892cd7…0eeb, **0 `^IDEA|` lines**, byte-identical to
  the EE 1583 and EE 1606 records. **No unshipped player ideas exist.**
- Dated note 2026-11-30: no player-idea intake (details §2).
- Rotation: last loop HARVEST+CHOOSE was EE 1606 (monster). Under the
  EE 1606 precedent the streams are tried in order — player-idea yields
  nothing again, but this time the **engine stream DOES yield a concrete
  item**: the EE 1676 named remainder (variants registry regeneration).
- **Recommended CHOOSE: the EE 1676 named remainder — historic-variants
  registry/fragment regeneration so pin 1659 "Every Realm Its Sun"
  appears in the next carrying build's drop-down** (engine stream;
  follow-on under F-GAME-113). One-line reason: it is the log's own named,
  unabsorbed producer remainder, verified still open live on the hub
  (fragments.json has 0 occurrences of 1659), and every future carrying
  build — monster or otherwise — needs it done before its drop-down can
  list pin 1659.
- Queue: MR queue EMPTY, no REBASE-NEEDED open — confirmed in the log
  tail (EE 1670–1676 entries each state it) AND independently hub-side
  (origin/exo == EE 1665 stamp head; hub top-level md grep counts 0).

## 1. Harvest — player ideas (phext.tech /api/v2 gateway, nova-phox-world)

Method: same gateway reads as prior harvest ticks (harvest-ee1583/,
harvest-ee1606/): `GET https://phext.tech/api/v2/select?p=nova-phox-world&c=<coord>`.
All four coordinates fetched this tick:

| Scroll | Coord | HTTP | Bytes | sha256 | `^IDEA|` lines |
|---|---|---|---|---|---|
| ideas (allocated) | 1.1.1/1.1.7/1.1.1 | 200 | 125,946 | d7892cd781a679382814e391ee04cf76f60f233cd8ce2fb8766b2165e11b0eeb | 0 |
| board | 1.1.1/1.1.2/1.1.1 | 200 | 3,524 | 304225cb303c85ef92edeb0ce9580f61f3ce78e47db29dd46cea8aaa09e792df | 0 |
| purchase | 1.1.1/1.1.3/1.1.1 | 200 | 65 | cf5562d4bcd1bcb91153386972e15ef21c65b8aa404caeae1e6714f256be0df1 | 0 |
| ledger | 1.1.1/1.1.4/1.1.1 | 200 | 438 | 62811ab4489b953f5f37d537615b5784cb9ba6250937def6c11a5f962dd7373a | 0 |

- **Ideas coordinate occupation — verified, not assumed:** 1.1.1/1.1.7/1.1.1
  is still occupied by the mutual-registry, exactly as prior ticks found.
  First lines read this tick: `mutual-registry|1232|ee1395`, then
  `policy|activation_set: all-placed|…`, `fields|account_id|handle|…`,
  then `person|…` rows. It is NOT player-idea content; 0 IDEA lines.
  Byte-identical to EE 1583 (2026-11-29) and EE 1606 records — nothing
  has arrived through the idea door since those checks.
- Board/purchase byte counts and hashes are also identical to EE 1583/1606.
- **Ledger differs from the EE 1606 record** (362 B → 438 B, hash changed):
  its content is economy test lines only (`gift-issued|…|TEST-GIVER-S2|…`,
  `handdown|…`, `gift-redeemed|…`, plus two `gift-issued|…|giveaway`
  lines) — no IDEA lines, no player-idea content. Noted, not hidden.
- **Unshipped player ideas: NONE.** There is no oldest-unshipped list to
  report; the player-idea stream yields nothing this harvest.

## 2. Dated note — ~/memory/2026-11-30.md

Read and grepped for idea / Nova Fox lines (operational facts only).
The file is the day's memory-extraction log, not a raw intake channel.
Findings relevant to harvest:

- **No player-idea submission and no new player-idea intake dropped
  today.** No IDEA-line, no "player suggested" item, nothing addressed
  to the loop's harvest.
- Nova Fox content present is Will-direction / ship bookkeeping already
  carried in DEV-LOOP-LOG.md: monster-design direction (public-domain
  figures, care/time, Uncanny Valley — the F-GAME-90 line), the
  6DUML/modularization direction, historic-variants direction
  ("pin releases with major qualitative/style deltas… listed in a
  drop-down", EE ~1649), EE 1603 playtest feedback, ship lines for
  EE 1648 / EE 1654 / EE 1659 / EE 1665, and watchdog lines naming the
  dev loop. All of it is already in the pipeline record (shipped/closed
  or standing direction) — none of it is unharvested loop intake.
- Verdict: dated-note intake yields no CHOOSE candidate.

## 3. Rotation

- Streams rotate player-idea → monster → engine (DEV-LOOP.md;
  DEV-LOOP-LOG.md header).
- **Last loop HARVEST+CHOOSE: EE 1606** — chose a new monster type
  (monster stream), which became THE MOSS (designed EE 1607–1608,
  shipped EE 1616, closed in its line). EE 1606's own stated method,
  citing precedent EE 1506/1515/1523/1534/1583: player-idea yields
  nothing (scroll unchanged, 0 IDEA lines) and engine yields no
  triggered item, so monster is the next productive stream.
- Everything chosen after EE 1606 (F-GAME-92…98 rebases, ExoSand,
  atmosphere, historic variants, telemetry, F-GAME-119, closes,
  pinning) was Will-directed / ship-follow-up work, not a loop
  harvest+choose — it does not advance the rotation pointer.
- **This tick:** player-idea is tried first and yields nothing (§1, §2).
  The next stream in the EE 1606 method is checked for a triggered /
  concrete item before falling through to monster — and this time the
  **engine stream yields one**: the EE 1676 named remainder (§4b), a
  concrete producer item sitting in the log, verified still open.
  So rotation points to **engine**, and it yields an item. Monster
  remains the fallback if the parent judges the remainder out-of-stream.

## 4. Candidate assessment (priority order)

### (a) Unshipped player idea — NONE
Ideas scroll byte-identical, 0 IDEA lines, coordinate occupied by the
mutual-registry (§1); no dated-note intake (§2). This candidate does
not exist this tick. Not a blocker — the idea door is built and shipped
(EE 1056); the channel is simply empty.

### (b) EE 1676 named remainder — variants registry regeneration — RECOMMENDED
Named in the log's final entry (EE 1676) verbatim in substance: pin 1659
is in the ~/nf-variants archive and stageable, but "no shipped build's
drop-down registry lists it yet: the registry/fragment regeneration and
the embedded registry in the host page are producer work for the next
carrying build (fragments.json untouched this tick)".
Verified live this tick (hub-side, aletheia-core):
- `ls ~/nf-variants/` → 1405 1458 1562 1578 1581 1598 1603 1616 1621
  1630 **1659** fragments.json manifest.json — pin 1659 present.
- `grep -c 1659 manifest.json fragments.json` → manifest.json: **2**,
  fragments.json: **0** — the archive manifest knows pin 1659; the
  fragments (and therefore any shipped drop-down registry derived from
  them) do not. The remainder is still open, exactly as EE 1676 left it.
Shape of the work (from historic-variants-ee1649/RESULT.md): the
registry of record is `builds/<tree>/variants-registry.json`, embedded
field-for-field in the host page (page3.html NF-VARIANT-HOST block);
regeneration adds pin 1659 — "Every Realm Its Sun", delta line "Every
realm gets its own sun and light, Delta Wood's river runs with water,
the winds shift, the sand shows its grains — and earlier foxes wait in
a drop-down." (pinning-ee1676/RESULT.md) — plus regenerating
~/nf-variants/fragments.json. This is a follow-on under **F-GAME-113**
(historic variants); no new fixture number for it exists in
ACCEPTANCE-FIXTURES.md (grep for 1659 there: no hits) and none is
invented here.
Stream: engine (host-page / registry machinery, DEV-LOOP.md engine
stream covers the shared-world/host machinery; the item is in any case
the log's named next producer work regardless of stream label).

### (c) New monster — available as fallback, no standing new-kind queue
There is **no standing queue of unbuilt new monster kinds** in
~/workspace/nova-fox-restructure/. The EE 1607 design record established
that every portal realm already holds a sole native (THE MESA completed
the map) and THE MOSS was justified on a one-off density argument for
Elven Path, not drawn from a queue; a further new kind would need a
fresh non-gap justification at DESIGN, with no source naming one.
What DOES exist as a named monster queue is a **redesign** queue, not
new kinds: MONSTER-REDESIGN-UNCANNY.md §4 (in ~/workspace/nova-fox/,
fixture F-GAME-90) — build order after the Whistler (slice 1, shipped
EE 1603): **2. The Captain (guardian)**, 3. The Honeybear (glimmer),
the Long-Ears (Pillar), the Prince (Mesa), 4. the subspace pair
(Bouncer, Small One). CENSUS-EE1663.md likewise lists "Five remaining
monster redesigns (inside F-GAME-90) — Post-Whistler queue".
Grep of DEV-LOOP-LOG.md for Honeybear / Long-Ears / the Captain /
Bouncer / Small One: **no hits** — none of the five has been built in
the loop line. So IF the parent chooses monster instead, the precisely
named next item from the standing source is **F-GAME-90 slice 2: The
Captain (guardian redesign, source: Pete as depicted in the 1928
cartoons)** — a redesign of the existing guardian, not a new kind.
No monster name has been invented in this report.

### (d) Engine item (other than (b)) — none triggered/named
No other concrete engine item is named as pending in the log tail:
the EE 1630/1659/1665 closes are complete, modularization Step 1 is
closed (EE 1675), and no engine trigger (new e2e failure name etc.)
is recorded open. The Gumroad leg for EE 1665 remains owed but is
**blocked, not choosable**: it waits on Gumroad connector reconnection
(EE 1676; download still references the EE 1630 artifact, product
stays DRAFT).

### Recommendation
**CHOOSE (engine stream): Historic-variants registry regeneration for
pin 1659 "Every Realm Its Sun" — regenerate ~/nf-variants/fragments.json
and the next carrying build's variants-registry.json plus its embedded
field-for-field copy in the host page, so pin 1659 appears in the
"Earlier Nova Foxes" drop-down (follow-on under F-GAME-113).**
Reason (one line): it is the only concrete, named, still-open producer
item in the record — player-idea is empty and no new-kind monster queue
exists — and it is a prerequisite for the next carrying build of any
stream to actually list the pin EE 1676 installed.

## 5. Queue verification (independent)

Log side (local read of DEV-LOOP-LOG.md tail, file ends at the EE 1676
entry, line 24453):
- EE 1676 entry: "Queue state: MR queue EMPTY. No REBASE-NEEDED flags
  open. All EE 1630 / EE 1659 / EE 1665 ship-group closes complete;
  EE 1659 pinning DONE; EE 1665 consideration DONE."
- Every entry EE 1667–1676 repeats the same queue state; the last
  heading in the file is the EE 1676 pinning entry — no MERGE REQUEST
  entry follows it, no REBASE-NEEDED flag follows it.

Hub side (aletheia-core via fleet-ssh.sh, this tick, read-only):
- fleet-ssh transport SUCCEEDED (hostname returned `aletheia-core`,
  exit 0) — no transport failure to report.
- `git -C ~/nf-repo rev-parse origin/exo` →
  `e28448347aebe8a37f5e6b790ada04bc7ffe8dc4` — the EE 1665 stamp head,
  matching the expected head recorded in close-ee1675 scripts. exo has
  not moved since EE 1676.
- Note: `git -C ~/nf-repo rev-parse HEAD` → `b3de164…` ("demo130:
  F-GAME-96 monster recoil + per-hit aggression (EE 1613)") — that is
  the hub worktree's checked-out producer branch state, NOT exo;
  origin/exo above is the branch of record. Recorded so the HEAD value
  is not misread as a queue change.
- REBASE-NEEDED grep on hub top-level md (BUILD-QUEUE.md, MR-ENTRY.md,
  README.md): counts **0 / 0 / 0** (command exit 1 is grep's no-match
  exit, reported verbatim, not hidden). Consistent with the EE 1670–1676
  verifiers' "total 0 across all top-level *.md in ~/nf-repo".
- ~/nf-variants listing confirms pin 1659 installed (§4b).

## Blockers / errors
- None blocking. All gateway GETs HTTP 200; fleet-ssh to aletheia-core
  succeeded on every call.
- Verbatim minor items: (1) hub REBASE grep exited 1 with all counts 0
  (grep no-match semantics); (2) ledger scroll changed since EE 1606
  (362 B → 438 B, economy test lines only, §1); (3) hub ~/nf-repo HEAD
  is a producer branch (b3de164), not exo — origin/exo is the record
  and is unmoved at e284483.
- Standing owed item, not a harvest blocker: Gumroad leg re-run for
  the EE 1665 artifact remains owed pending Gumroad connector
  reconnection (EE 1676 record).
