# Harvest EE 1730 — Nova Fox dev loop (read-only investigator)

- Tick: EE 1730 (computed at run start; hub clock also reported EE=1730, 2026-11-30T09:45:21-06:00).
- Scope: read-only. No edits to DEV-LOOP-LOG.md; no build/test/stage/commit/push performed.
- Hub evidence script/output: `hub-check.sh` / `hub.out` in this directory.

## 1. Priority checks (hub-side, aletheia-core via fleet-ssh.sh)

Transport: SUCCESS — fleet-ssh.sh to aletheia-core (100.88.154.1) completed, exit 0. No transport error.

- **REBASE-NEEDED in top-level `*.md` in `~/nf-repo`: total occurrences = 0.**
  Files checked and per-file counts: `BUILD-QUEUE.md:0`, `JOY-BANTER-DRAFT-EMISE.md:0`, `JOY-BANTER.md:0`, `MR-ENTRY.md:0`, `README.md:0`. Lines matching: 0.
  → Priority (1) does NOT fire: no REBASE-NEEDED flag open.
- **Hub exo head:**
  - `origin/exo` = `341ed59537f0b131556f312548b47e42ff12cdde`
  - `git ls-remote origin exo` = `341ed59537f0b131556f312548b47e42ff12cdde	refs/heads/exo`
  - Previous head (EE 1728 stamp) was `341ed59537f0b131556f312548b47e42ff12cdde` — **unchanged**; rev-list previous..origin/exo = 0; previous head is ancestor of origin/exo (rc=0). Head subject: "demo166: stamp NF_SHIP_EE:1728".
  - (Observed local `HEAD` in ~/nf-repo = `b3de164924ffb2a2ffdb7d52ae04f4f491a8bb38`, same subject line; the canonical origin/exo / ls-remote value above is the head of record.)
- **MR queue state:** log-based. The MR queue lives in DEV-LOOP-LOG.md, not in ~/nf-repo (no top-level *.md in ~/nf-repo contains "MERGE REQUEST" — checked hub-side). Per DEV-LOOP-LOG.md tail (EE 1729 CLOSE entry): MR queue EMPTY, F-GAME-120 shipped EE 1728 and CLOSED EE 1729.
  → Priority (2) consumer window does NOT fire (no pending MRs).

## 2. Ideas scroll harvest (phext.tech /api/v2 gateway, phext `nova-phox-world`)

All GETs `https://phext.tech/api/v2/select?p=nova-phox-world&c=<coord>`:

| Scroll | Coord | HTTP | Bytes | sha256 | Lines starting `IDEA\|` |
|---|---|---|---|---|---|
| ideas | 1.1.1/1.1.7/1.1.1 | 200 | 125,946 | `d7892cd781a679382814e391ee04cf76f60f233cd8ce2fb8766b2165e11b0eeb` | 0 |
| board | 1.1.1/1.1.2/1.1.1 | 200 | 3,524 | `304225cb303c85ef92edeb0ce9580f61f3ce78e47db29dd46cea8aaa09e792df` | 0 |
| purchase | 1.1.1/1.1.3/1.1.1 | 200 | 65 | `cf5562d4bcd1bcb91153386972e15ef21c65b8aa404caeae1e6714f256be0df1` | 0 |
| ledger | 1.1.1/1.1.4/1.1.1 | 200 | 438 | `62811ab4489b953f5f37d537615b5784cb9ba6250937def6c11a5f962dd7373a` | 0 |

- Ideas scroll vs prior known (125,946 B, sha256 `d7892cd781a679382814e391ee04cf76f60f233cd8ce2fb8766b2165e11b0eeb`, 0 IDEA lines, occupied by mutual-registry): **BYTE-IDENTICAL — unchanged.** Its content still begins with the mutual-registry record (`mutual-registry|1232|ee1395…`), not player ideas.
- → Player-idea stream yields **nothing**: no unshipped player idea exists to choose.

## 3. Dated note ~/memory/2026-11-30.md

- Lines starting `IDEA|`: **0**. Total occurrences of `IDEA|`: **0**.
- Scan for player-idea submissions / new Nova Fox loop intake after the EE 1729 CLOSE (09:42 CST): **none found.** Entries present after that point are unrelated routine watches (Discord presence backstop EE 1729, startup disruption sweep EE 1729, ATW playtest watch EE 1730, Site Watch EE 1730, task progress tick) — no player-idea submission, no new Nova Fox intake.

## 4. Monster stream next slice — The Long-Ears (Pillar redesign)

Source: `~/workspace/nova-fox/MONSTER-REDESIGN-UNCANNY.md`

- **§3.4 "The Pillar → the Long-Ears" (source: Oswald, 1927–1928).** Quote (brief): "Ni-Knight's native (THE PILLAR, shipped EE 1562 as a monster-stream item). The pillar of Ni-Knight is a rabbit who stood still too long." Silhouette: Oswald's long ears at pillar height — two black columns above a white face; ears move independently (lags 0.3 s / 0.9 s), body pillar-still for minutes, one-stride ceiling-speed translations. Teaches: the Pillar's lesson stands (commitment, timing); adds "stillness is a posture, not an absence."
- **Realm: Ni-Knight** (the Pillar's native realm).
- **§4 build order:** item **3** — "The Honeybear (glimmer), the Long-Ears (Pillar), the Prince (Mesa)" — i.e. Long-Ears is the **second named of the §4 item-3 trio**, after the Honeybear (shipped EE 1717, closed EE 1718).
- **DEV-LOOP-LOG.md check:** no DESIGN / BUILD / TEST / MERGE-READY / ship heading or entry exists for "Long-Ears" or the "Pillar redesign" — every Long-Ears mention in the log is as the standing next slice (EE 1708–1709, EE 1719, EE 1729 next-tick notes). The log's PILLAR headings (EE 1535–1558) are the *original* Pillar build (shipped EE 1562), not the redesign. **→ The Long-Ears redesign is still UNBUILT.**

### Other concrete named OPEN engine items (ACCEPTANCE-FIXTURES.md, STATUS OPEN)

16 fixtures carry an explicit STATUS OPEN line (F-GAME-105 through F-GAME-120). Caveats: F-GAME-120's fixture stays OPEN by rule until played-path verification on an installed build, but its pipeline item is shipped EE 1728 / CLOSED EE 1729 — not a fresh engine candidate. Top concrete candidates not already shipped/closed as pipeline items:

- **F-GAME-119** — "on a phone, the game presents as a phone game": portrait fix shipped EE 1665, but the **landscape leg FAILED on Will's played verdict (EE ~1724, "not playable on Android")** and the fixture was scope-corrected EE 1725 to a full viewport grid (390×844 … 1920×1080); STATUS OPEN, fix owed across the grid.
- **F-GAME-114** — "the guardian never enters the wall" (filed EE 1652): STATUS OPEN.
- **F-GAME-105** — "a fox can dance, and another fox can see it" (EE 1635): STATUS OPEN.
- **F-GAME-106** — "hops feel genuine: liftoff and landing answer the hop itself" (EE 1641): STATUS OPEN.
- Also OPEN: F-GAME-107 (greeter's pulse), F-GAME-108 (panels/sign-in answer the hand), F-GAME-109 (Homecoming meeting sounds), F-GAME-110 (light tells the realm), F-GAME-111 (Delta Wood's river is water), F-GAME-112 (winds of change), F-GAME-113 (earlier Nova Foxes on main menu), F-GAME-115/116/117/118 (telemetry set, EE 1652).

## 5. Rotation reasoning & recommendation

- Rotation: player-idea → monster → engine. Last chosen: **EE 1719 engine** (F-GAME-120 — shipped EE 1728, closed EE 1729). The EE 1719 harvest note already named the monster stream's next slice as The Long-Ears.
- This tick: player-idea yields nothing (ideas scroll byte-identical, 0 IDEA lines; dated note has no intake), no REBASE-NEEDED, MR queue empty, nothing mid-pipeline.
- **Recommendation for the next CHOOSE: The Long-Ears (Pillar redesign, monster stream, MONSTER-REDESIGN-UNCANNY.md §3.4, §4 item 3 second named) — one-line reason: rotation puts monster next after the just-closed engine item, and Long-Ears is the monster stream's standing named unbuilt slice.**
