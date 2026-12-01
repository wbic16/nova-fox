# Nova Fox Harvest Investigator — EE 1688 (2026-11-30) — READ-ONLY

Evidence class: read-back (phext.tech gateway GETs from this VM, local
DEV-LOOP-LOG.md / dated-note / MONSTER-REDESIGN-UNCANNY.md reads, hub-side
read-only checks on aletheia-core via fleet-ssh.sh). No edits to any
log/tree/repo, no commit/push/stage/build/Jenkins trigger. The only file
written is this RESULT.md. EE at investigation: 1688 (computed:
unix 1796035912, EE = floor((1796035912−1795327200)/420)+1 = 1688).

## One-line verdicts
- Ideas scroll: UNCHANGED — HTTP 200, 125,946 B, sha256 d7892cd7…0eeb,
  **0 `^IDEA|` lines**, byte-identical to EE 1677 (and EE 1583/1606).
  Board, purchase, and ledger also byte-identical to EE 1677.
  **No unshipped player ideas exist — player-idea stream yields nothing.**
- Dated note 2026-11-30: no player-idea submission or new Nova Fox loop
  intake not already recorded in DEV-LOOP-LOG.md (§2).
- Hub: fleet-ssh SUCCEEDED; origin/exo == ls-remote exo ==
  `7a64ec35f50cedcd3a82d8d19df133babc748cfa` (EE 1685 stamp head);
  REBASE-NEEDED count 0 in every top-level *.md checked (§3).
  MR queue EMPTY per DEV-LOOP-LOG EE 1687 entry.
- Monster: **The Captain (guardian redesign, F-GAME-90 §4 slice 2) is
  still unbuilt** — no heading/entry after EE 1677 touches it; the only
  post-1677 log mention is EE 1677 itself naming it "next unbuilt slice"
  as the fallback (§4).
- Engine: **no concrete named still-open engine remainder** for a new
  pipeline item after the EE 1685 ship / EE 1687 close (§5). The EE 1676
  remainder (pin-1659 registry) is the item just shipped EE 1685 and
  closed EE 1687. EE 1665 pin consideration was judged NOT PINNED at
  EE 1676 — closed, not a candidate. Gumroad leg remains BLOCKED on
  connector reconnection — owed, not pipeline work.
- **Recommended CHOOSE: monster stream — F-GAME-90 slice 2: The Captain
  (guardian redesign)** (source: Pete as depicted in the 1928 cartoons;
  MONSTER-REDESIGN-UNCANNY.md §3.3 design, §4 build order item 2).
  One-line reason: player-idea is empty (scroll byte-identical, 0 IDEA
  lines, no dated-note intake) and no concrete engine remainder is open,
  so the rotation falls to monster, whose standing named next slice is
  The Captain. This CONFIRMS the expected choice in the brief.

## 1. Ideas scroll via phext.tech /api/v2 gateway

Method: same as harvest-ee1677/RESULT.md — `GET
https://phext.tech/api/v2/select?p=nova-phox-world&c=<coord>`
(coordinates URL-encoded %2F in this run; same endpoint/params).
All four coordinates fetched this tick (EE 1688):

| Scroll | Coord | HTTP | Bytes | sha256 | `^IDEA|` lines | vs EE 1677 |
|---|---|---|---|---|---|---|
| ideas (allocated) | 1.1.1/1.1.7/1.1.1 | 200 | 125,946 | d7892cd781a679382814e391ee04cf76f60f233cd8ce2fb8766b2165e11b0eeb | 0 | IDENTICAL (125,946 B, d7892cd7…0eeb) |
| board | 1.1.1/1.1.2/1.1.1 | 200 | 3,524 | 304225cb303c85ef92edeb0ce9580f61f3ce78e47db29dd46cea8aaa09e792df | 0 | IDENTICAL (3,524 B) |
| purchase | 1.1.1/1.1.3/1.1.1 | 200 | 65 | cf5562d4bcd1bcb91153386972e15ef21c65b8aa404caeae1e6714f256be0df1 | 0 | IDENTICAL (65 B) |
| ledger | 1.1.1/1.1.4/1.1.1 | 200 | 438 | 62811ab4489b953f5f37d537615b5784cb9ba6250937def6c11a5f962dd7373a | 0 | IDENTICAL (438 B — note EE 1677 had already recorded the 362→438 B change vs EE 1606; no further change this tick) |

- Ideas coordinate occupation verified again, not assumed: first lines
  are `mutual-registry|1232|ee1395`, `policy|activation_set: all-placed|…`,
  `fields|account_id|handle|…` — mutual-registry content, NOT player ideas.
- Board first lines: `probe-msg-geo|…` rows. Purchase: two TESTBUYER gift
  lines. Ledger: `gift-issued|…|TEST-GIVER-S2|…`, `handdown|…`,
  `gift-redeemed|…` — economy test lines only.
- **Unshipped player ideas: NONE.** No oldest-unshipped list exists.

## 2. Day's dated note — ~/memory/2026-11-30.md

File: 1,274 lines, 277,628 B; it is the day's memory-extraction /
bookkeeping log. Grepped for idea / IDEA| / Nova Fox / F-GAME and read
the relevant sections, including the tail (entries through 04:48 CST).

- `IDEA|` count in the whole file: **0**. No player-idea submission.
- Nova Fox content present is Will-direction / ship bookkeeping already
  carried in DEV-LOOP-LOG.md: monster-design direction (public-domain
  figures, care/time, Uncanny Valley — the F-GAME-90 line), EE 1603
  playtest feedback, 6DUML/modularization direction, historic-variants
  direction, F1 diagnostic / HP bars / monster recoil requests (already
  in the pipeline record as shipped F-GAME items), ship lines for
  EE 1648/1654/1659/1665, the EE 1655–1665 side-chat flush (04:10 CST),
  and watchdog lines naming the dev loop / consumer.
- Post-EE 1677 entries (03:51–04:48 CST) are watchdog / awsbox-site-watch /
  ATW-watch / mutable-cicd lines only — no new loop intake.
- Verdict: **no new player-idea submission and no unrecorded Nova Fox
  loop intake today.** Dated-note harvest yields no CHOOSE candidate.

## 3. Hub-side checks (aletheia-core via fleet-ssh.sh)

Transport: **SUCCEEDED** — `fleet-ssh.sh aletheia-core hostname` returned
`aletheia-core`, exit 0. No transport error to report; no fallback needed.

- `git -C ~/nf-repo ls-remote origin refs/heads/exo` →
  `7a64ec35f50cedcd3a82d8d19df133babc748cfa  refs/heads/exo`, exit 0.
- `git -C ~/nf-repo rev-parse origin/exo` →
  `7a64ec35f50cedcd3a82d8d19df133babc748cfa` — the EE 1685 stamp commit,
  exactly matching the EE 1687 CLOSE record (stamp head, not superseded).
  exo has not moved since EE 1687.
- REBASE-NEEDED grep counts, top-level *.md in ~/nf-repo (all five files
  present at top level were checked; grep exit 1 = no-match semantics,
  reported verbatim, not hidden):
  BUILD-QUEUE.md: 0 · MR-ENTRY.md: 0 · README.md: 0 ·
  JOY-BANTER.md: 0 · JOY-BANTER-DRAFT-EMISE.md: 0. **Total 0.**
- MR pending: local DEV-LOOP-LOG tail is authoritative here — EE 1687
  entry states "MR queue EMPTY. No REBASE-NEEDED flags open." and its
  Next tick is this HARVEST + CHOOSE. No MERGE REQUEST entry follows
  EE 1687 in the log.

## 4. Monster stream — The Captain still unbuilt

- Source: ~/workspace/nova-fox/MONSTER-REDESIGN-UNCANNY.md §4 Build order:
  1. The Whistler (flicker) — shipped EE 1603; **2. The Captain
  (guardian) — "the boss carries the doctrine furthest"**; 3. The
  Honeybear (glimmer), the Long-Ears (Pillar), the Prince (Mesa);
  4. the subspace pair (Bouncer, Small One). Each build is a producer
  slice under F-GAME-90.
- Design of record: §3.3 — the Guardian → the Captain (source: Pete,
  1928): boss of the Unexpected Hall; peg leg on the wrong side, gait
  asymmetry in the accel model (100% whole-leg / 62% peg stride), head
  8% too small, never blinks, head a half-second behind the body, 3 s
  still phase, low held note a fifth below the Whistler's first note.
- Log verification: `grep -n "The Captain" DEV-LOOP-LOG.md` — the only
  substantive mentions are the EE 1677 entry ("next unbuilt slice The
  Captain (guardian redesign) — held as the fallback") and earlier
  F-GAME-90 context. Headings after EE 1677 are exclusively the
  historic-variants registry item: EE 1678 DESIGN, EE 1679 BUILD,
  EE 1680–1681 TEST, EE 1682 MERGE-READY, EE 1683–1685 CONSUMER ship,
  EE 1687 CLOSE. No DESIGN/BUILD/TEST/MR/ship entry for The Captain
  exists anywhere after EE 1677 (or before it as a built slice).
- **Verdict: The Captain slice is STILL UNBUILT.** It is the precisely
  named next monster-stream item; no monster name is invented here.

## 5. Engine stream — no concrete remainder

Checked the log tail after the EE 1685 ship (EE 1683–1685 and EE 1687
entries, read in full):

- The EE 1676 named remainder (pin-1659 registry/fragment regeneration)
  was chosen EE 1677, shipped EE 1685, closed EE 1687 — **done, not open**.
- EE 1665 pin consideration: judged **NOT PINNED** at EE 1676 — a closed
  judgement, not a candidate.
- Gumroad leg re-run (now for the EE 1685 artifact): **BLOCKED —
  connector not_connected** (EE 1683–1685 record); owed when the Gumroad
  connector is reconnected, product stays DRAFT. Explicitly NOT pipeline
  work and not choosable.
- EE 1687 "outstanding follow-up work, recorded not absorbed": producer
  CLOSE ticks for the remaining EE 1659 ship groups (atmosphere stack)
  and the five EE 1630 features (F-GAME-93, F-GAME-94, F-GAME-96,
  F-GAME-97, Modularization Step 1). These are CLOSE-stage bookkeeping
  ticks for already-shipped features — they are not a named new engine
  item for a HARVEST + CHOOSE, and none is framed in the log as an
  engine-stream candidate.
- No other engine item (no new e2e failure name, no named host/registry
  remainder) is recorded open in the tail.
- **Verdict: engine stream yields no concrete candidate this tick.**

## 6. CHOOSE recommendation

Rotation tried in order (player-idea → monster → engine per the brief;
first stream yielding a concrete named item wins):

1. **Player-idea: yields nothing** — ideas scroll byte-identical to
   EE 1677, 0 IDEA lines, coordinate still occupied by the
   mutual-registry; dated note has no intake (§1, §2).
2. **Monster: yields a concrete named item** — F-GAME-90 §4 slice 2,
   The Captain (guardian redesign), verified still unbuilt (§4).

**CHOOSE: monster stream — The Captain (guardian redesign), F-GAME-90
next slice (§4 item 2; design MONSTER-REDESIGN-UNCANNY.md §3.3).**
Reason (one line): player-idea is empty and no concrete engine remainder
is open, so the rotation falls to monster, whose standing redesign order
names The Captain as the next unbuilt slice. This confirms the expected
choice in the brief. Next stage would be DESIGN for The Captain.

## Blockers / errors
- None. All gateway GETs HTTP 200; fleet-ssh to aletheia-core succeeded
  on every call (grep exit 1 on the REBASE-NEEDED counts is grep's
  no-match exit with count 0, reported verbatim).
- Standing owed item, not a harvest blocker: Gumroad leg re-run for the
  EE 1685 artifact remains owed pending Gumroad connector reconnection
  (EE 1687 record).
