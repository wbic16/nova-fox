# Nova Fox Harvest Investigator — EE 1708 (2026-11-30 ~07:08 CST) — READ-ONLY

Evidence class: read-back (phext.tech gateway GETs from this VM, local
DEV-LOOP-LOG.md / dated-note / MONSTER-REDESIGN-UNCANNY.md / LAUNCH.md /
ACCEPTANCE-FIXTURES.md reads, hub-side read-only checks on aletheia-core
via fleet-ssh.sh). No edits to any log/tree/repo, no commit/push/stage/
build/test/Jenkins trigger. The only file written is this RESULT.md.
EE at investigation: 1708 (computed this run: unix 1796044294,
EE = floor((1796044294−1795327200)/420)+1 = 1708).

## One-line verdicts
- Ideas scroll: UNCHANGED — HTTP 200, 125,946 B, sha256
  d7892cd781a679382814e391ee04cf76f60f233cd8ce2fb8766b2165e11b0eeb,
  **0 `^IDEA|` lines**, byte-identical to the EE 1688 record
  (125,946 B, d7892cd7…0eeb, 0 IDEA lines). Board, purchase, and ledger
  also byte-identical to EE 1688. **No unshipped player ideas exist.**
- Dated note 2026-11-30: 0 `IDEA|` lines; no Nova Fox player-idea
  submission or new loop intake after EE 1707 (07:05 CST) that is not
  already in DEV-LOOP-LOG.md (§2).
- Hub: fleet-ssh SUCCEEDED, no transport error. origin/exo after fetch
  == ls-remote exo == `9df44ecd720a8c34889b5d2a40f099b89de9aa13`
  (subject: "demo162: stamp NF_SHIP_EE:1705" — the EE 1705 stamp head).
  REBASE-NEEDED total 0 across all top-level *.md. Tracked-dirty count 0
  (5 untracked paths, listed in §3). MR queue EMPTY per DEV-LOOP-LOG
  EE 1707 entry.
- Monster: Whistler (§4 item 1) shipped EE 1603 and the Captain
  (§4 item 2) shipped EE 1702 / closed EE 1703, both per DEV-LOOP-LOG
  headings. **Next unbuilt slice: §4 item 3, first named — the
  Honeybear (glimmer), design §3.2.**
- Engine: a concrete named unbuilt item DOES exist behind monster in
  the rotation — **F-GAME-120, "a standing rift crosses from its own
  cell's ground"** (ACCEPTANCE-FIXTURES.md, filed EE 1656, STATUS OPEN,
  "inscribed … before any fix"; no build/MR for it in DEV-LOOP-LOG).
  Related open items noted in §5, not chosen. Gumroad leg for EE 1705
  remains BLOCKED on connector reconnection — owed, not pipeline work.
- **Recommended CHOOSE: monster stream — the Honeybear (glimmer
  redesign), F-GAME-90 §4 build-order item 3 (design §3.2).**

## 1. Ideas scroll via phext.tech /api/v2 gateway

Method: `GET https://phext.tech/api/v2/select?p=nova-phox-world&c=<coord>`
(coordinates URL-encoded %2F; same endpoint/params as EE 1688).
All four coordinates fetched this tick (EE 1708):

| Scroll | Coord | HTTP | Bytes | sha256 | `^IDEA|` lines | vs EE 1688 |
|---|---|---|---|---|---|---|
| ideas (allocated) | 1.1.1/1.1.7/1.1.1 | 200 | 125,946 | d7892cd781a679382814e391ee04cf76f60f233cd8ce2fb8766b2165e11b0eeb | 0 | IDENTICAL — same size and same full sha256 as EE 1688 (125,946 B, d7892cd7…0eeb, 0 IDEA lines) |
| board | 1.1.1/1.1.2/1.1.1 | 200 | 3,524 | 304225cb303c85ef92edeb0ce9580f61f3ce78e47db29dd46cea8aaa09e792df | 0 | IDENTICAL (3,524 B, same sha256) |
| purchase | 1.1.1/1.1.3/1.1.1 | 200 | 65 | cf5562d4bcd1bcb91153386972e15ef21c65b8aa404caeae1e6714f256be0df1 | 0 | IDENTICAL (65 B, same sha256) |
| ledger | 1.1.1/1.1.4/1.1.1 | 200 | 438 | 62811ab4489b953f5f37d537615b5784cb9ba6250937def6c11a5f962dd7373a | 0 | IDENTICAL (438 B, same sha256) |

- Full ideas hash this run (for exact comparison next time):
  `d7892cd781a679382814e391ee04cf76f60f233cd8ce2fb8766b2165e11b0eeb`.
- Ideas coordinate occupation verified again, not assumed: first lines
  are `mutual-registry|1232|ee1395`, `policy|activation_set:
  all-placed|…`, `fields|account_id|handle|…` — mutual-registry
  content, NOT player ideas.
- Board first lines: `probe-msg-geo|…` rows. Purchase: two TESTBUYER
  gift lines. Ledger: `gift-issued|…|TEST-GIVER-S2|…`, `handdown|…`,
  `gift-redeemed|…` — economy test lines only.
- **Unshipped player ideas: NONE.** No oldest-unshipped list exists.

## 2. Day's dated note — ~/memory/2026-11-30.md

File at read time: 1,874 lines, 411,359 B (it grows during the day as
other ticks append; counts below are this run's).

- `IDEA|` count in the whole file (`grep -c '^IDEA|'`): **0**.
  No player-idea submission anywhere in the note.
- Scan for intake after EE 1707 (07:05 CST): the timestamped entries at
  and after 07:05 CST are — skills-phext-freshness check (07:05),
  386-era silicon time travel (EE 1707, Will), ATW playtest watch
  (07:08, no ATW message), awsbox-site-watch (EE 1708, all sites up),
  EE 1708 watchdog top-up, and a Chemistry completion (Will, EE ~1709,
  D-CH-23 answered). The EE 1707 items immediately before that (Apple
  line GPL / MIT preference, discord-presence backstop, awsbox watch)
  are likewise not Nova Fox intake.
- None of these is a Nova Fox player-idea submission or a new Nova Fox
  loop intake, and none is missing from DEV-LOOP-LOG.md — the log's
  last entry (EE 1707 CLOSE, variants trim) already names this
  HARVEST + CHOOSE as the next tick.
- Verdict: **dated-note harvest yields no CHOOSE candidate.**

## 3. Hub-side checks (aletheia-core via fleet-ssh.sh)

Pattern reused from harvest-ee1688 / close-ee1707-variants-trim:
`~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core …`
(remote command passed as argv words; the script quotes them).
Transport: **SUCCEEDED** — `fleet-ssh.sh aletheia-core hostname`
returned `aletheia-core`, exit 0, and the combined read-only check
script exited 0. **No transport error to report.**

In `~/nf-repo` on aletheia-core:

- `git fetch origin` — exit 0 (no output tail).
- `git rev-parse origin/exo` →
  `9df44ecd720a8c34889b5d2a40f099b89de9aa13`
- `git ls-remote origin refs/heads/exo` →
  `9df44ecd720a8c34889b5d2a40f099b89de9aa13  refs/heads/exo` — matches.
  This is the EE 1705 stamp head (`git log -1 --oneline origin/exo`:
  `9df44ec demo162: stamp NF_SHIP_EE:1705`), exactly as the EE 1707
  CLOSE record states. exo has not moved since EE 1707.
- Local hub `HEAD` is `b3de164924ffb2a2ffdb7d52ae04f4f491a8bb38`
  (a local checkout state, distinct from origin/exo; not a queue fact).
- REBASE-NEEDED counts, top-level *.md in ~/nf-repo (all five files
  present were checked; grep count 0 = no-match, reported verbatim):
  BUILD-QUEUE.md: 0 · JOY-BANTER-DRAFT-EMISE.md: 0 · JOY-BANTER.md: 0 ·
  MR-ENTRY.md: 0 · README.md: 0. **Total occurrences: 0.**
- Tracked-dirty count (`git status --porcelain`, excluding `??`):
  **0**. Untracked: 5 paths — `builds/demo28/`, `builds/demo74/`,
  `builds/demo75/`, `builds/demo76/`, `hub-verify-ee1080-readonly.sh`
  (pre-existing untracked material, not tracked modifications).
- MR pending: local DEV-LOOP-LOG tail is authoritative — EE 1707 entry
  states "MR queue EMPTY. No REBASE-NEEDED flags open." and its Next
  tick is this HARVEST + CHOOSE. No MERGE REQUEST entry follows EE 1707.

## 4. Monster stream — next unbuilt slice

Source: ~/workspace/nova-fox/MONSTER-REDESIGN-UNCANNY.md §4 Build order:

1. The Whistler (flicker) — shipped EE 1603 (per brief + log).
2. The Captain (guardian) — shipped EE 1702, closed EE 1703
   (DEV-LOOP-LOG headings: EE 1701–1702 CONSUMER SHIP EE 1702;
   EE 1703 CLOSE).
3. **The Honeybear (glimmer), the Long-Ears (Pillar), the Prince (Mesa).**
4. The subspace pair (Bouncer, Small One).

Each build is a producer slice under F-GAME-90.

- No DESIGN/BUILD/TEST/MR/ship heading for the Honeybear, the
  Long-Ears, or the Prince appears in DEV-LOOP-LOG after (or before)
  the Captain's close — §4 item 3 is entirely unbuilt.
- **Next unbuilt slice: §4 item 3, first named — the Honeybear
  (glimmer redesign).** Design of record: §3.2 — source Shepard's 1926
  Bear; built at glimmer scale, head 10% too large, tilted 6° and never
  correcting; walk cycle one frame short (hitch every fourth step);
  outline shimmers except the head; one dot eye is a stitch (X);
  gaze offset ~4° past the fox; honey-slow accel / heavy decel; a hum
  whose rests are where the notes should be, once per phrase; teaching:
  *not everything slow is safe, and not everything familiar is itself.*

## 5. Engine stream — concrete open item exists (behind monster)

Checked LAUNCH.md, DEV-LOOP.md "Queued from Will", and the F-GAME list
in ACCEPTANCE-FIXTURES.md, cross-checked against DEV-LOOP-LOG:

- DEV-LOOP.md's queued Will items (customizable player forms; in-game
  product roadmap panel) are NOT candidates — the log records both as
  shipped long ago (e.g. the EE 1363/1407 CHOOSE precedents state the
  queued Will items "idea door, customizable forms, roadmap panel have
  all shipped"). LAUNCH.md names no other standing unbuilt engine item.
- Fixtures whose STATUS still reads OPEN but which are BUILT are not
  counted as unbuilt: F-GAME-106–109 (built, audio-feedback MR
  demo146, audio-feedback-ee1640/RESULT.md), F-GAME-110–112 (built,
  atmosphere stack shipped EE 1659), F-GAME-113 (shipped; trim shipped
  EE 1705), F-GAME-115–118 (built, telemetry), F-GAME-119 (built +
  verified, shipped EE 1665). Their OPEN status awaits Will's played
  verdict, not a build.
- **Concrete named unbuilt engine item: F-GAME-120 — "a standing rift
  crosses from its own cell's ground"** (ACCEPTANCE-FIXTURES.md
  §F-GAME-120, filed EE 1656): STATUS OPEN, "inscribed from played
  evidence before any fix"; the fix site is named (the crossing test's
  vertical term, or openRift's planting level); grep of DEV-LOOP-LOG
  finds no build/MR/ship for F-GAME-120 — only its EE 1659 inscription
  in the Workshop entry, where it is named as a dependency. It is a
  portal/engine item (F-GAME-52 family).
- Related, also open but not the clean candidate: F-GAME-114 (guardian
  never enters the wall, OPEN EE 1652) — a producer branch
  `ee1652-fgame114-guardian-wall` exists hub-side but, per
  consumer-ee1657-window/RESULT.md, it "remains producer-side, no MR
  recorded"; and F-GAME-91 (storyline cutscenes, OPEN EE 1609, design
  dispatched, no build in the design leg) — a story/content item, not
  named here as the engine candidate.
- Gumroad leg for EE 1705: **BLOCKED on connector reconnection**
  (product still DRAFT, download still references the EE 1630
  artifact) — owed per-ship leg, explicitly NOT pipeline work and not
  choosable as an engine item.
- Verdict: engine stream yields F-GAME-120 as a concrete candidate,
  but it sits behind monster in this tick's rotation (§6).

## 6. CHOOSE recommendation

Rotation context (from the brief, confirmed in the log):
EE 1677 chose engine (pin-1659 registry regen, shipped EE 1685);
EE 1688 chose monster (the Captain, shipped EE 1702, closed EE 1703);
EE 1697–1705 variants trim was a Will-ruling engine item (F-GAME-113)
taken out of rotation. The rotation therefore returns to player-idea,
then monster, then engine.

Tried in order:

1. **Player-idea: yields nothing** — ideas scroll byte-identical to
   EE 1688 (125,946 B, full sha256
   d7892cd781a679382814e391ee04cf76f60f233cd8ce2fb8766b2165e11b0eeb,
   0 IDEA lines, coordinate still occupied by the mutual-registry);
   dated note has 0 IDEA lines and no post-EE 1707 intake (§1, §2).
2. **Monster: yields a concrete named item** — F-GAME-90 §4 item 3,
   the Honeybear, verified unbuilt (§4). First stream yielding an
   item wins; engine (F-GAME-120, §5) is not reached this tick.

**CHOOSE: monster stream — the Honeybear (glimmer redesign),
F-GAME-90 next slice (§4 build-order item 3; design
MONSTER-REDESIGN-UNCANNY.md §3.2).**
Reason (one line): player-idea is empty (scroll byte-identical, 0 IDEA
lines, no dated-note intake), so the rotation falls to monster, whose
standing redesign order names the Honeybear as the next unbuilt slice
after the shipped Whistler (EE 1603) and Captain (EE 1702).
Next stage would be DESIGN for the Honeybear.

## Blockers / errors
- None. All gateway GETs HTTP 200; fleet-ssh to aletheia-core succeeded
  on every call (grep count 0 on the REBASE-NEEDED checks is grep's
  no-match result, reported verbatim, not hidden as absence).
- Standing owed item, not a harvest blocker: Gumroad leg re-run for
  the EE 1705 artifact remains owed pending Gumroad connector
  reconnection (EE 1707 record).
