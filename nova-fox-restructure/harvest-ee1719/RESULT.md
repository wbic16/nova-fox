# Nova Fox Dev Loop — HARVEST + CHOOSE Investigation — EE 1719

- Investigation time: 2026-11-30 ~08:25–08:27 CST (America/Chicago)
- EE computed at investigation time: EE 1719
  - Formula: EE = floor((unix − 1795327200)/420)+1
  - Observed unix 1796048801 at start (EE 1719) and 1796048871 on re-check (EE 1719)
- Mode: read-only harvest investigator. No edits to any log/tree/repo, no commits/pushes/staging/builds/tests/Jenkins triggers. This file is the only file written.
- Prior state taken as context and verified where checked below: DEV-LOOP-LOG.md last entry EE 1718 CLOSE of The Honeybear (shipped EE 1717, demo164, hub exo stamp head a3457289e092ec2af9f1935e0d7ea0e0c58fe026). MR queue EMPTY, no REBASE-NEEDED, no item mid-pipeline per that entry. This tick is therefore HARVEST + CHOOSE.

## 1. Ideas scroll via phext.tech gateway

Method: `GET https://phext.tech/api/v2/select?p=nova-phox-world&c=<coord>` for each coordinate; bytes, sha256, and count of lines starting `IDEA|` recorded.

| Scroll | Coord | HTTP | Bytes | sha256 | IDEA\| lines | vs EE 1708 record |
|---|---|---|---|---|---|---|
| ideas | 1.1.1/1.1.7/1.1.1 | 200 | 125,946 | d7892cd781a679382814e391ee04cf76f60f233cd8ce2fb8766b2165e11b0eeb | 0 | IDENTICAL — bytes and sha256 match EE 1708 exactly |
| board | 1.1.1/1.1.2/1.1.1 | 200 | 3,524 | 304225cb303c85ef92edeb0ce9580f61f3ce78e47db29dd46cea8aaa09e792df | 0 | IDENTICAL to EE 1708 |
| purchase | 1.1.1/1.1.3/1.1.1 | 200 | 65 | cf5562d4bcd1bcb91153386972e15ef21c65b8aa404caeae1e6714f256be0df1 | 0 | IDENTICAL to EE 1708 |
| ledger | 1.1.1/1.1.4/1.1.1 | 200 | 438 | 62811ab4489b953f5f37d537615b5784cb9ba6250937def6c11a5f962dd7373a | 0 | IDENTICAL to EE 1708 |

Verdict (player-idea stream): **yields nothing.** All four scrolls are byte-identical to the EE 1708 record, and the ideas coordinate still contains 0 `IDEA|` lines. No unshipped player ideas exist on the scroll.

## 2. Day's dated note — ~/memory/2026-11-30.md

- Lines starting `IDEA|`: **0** in the whole file. Lines containing `IDEA|` anywhere: **0**.
- Scan for any Nova Fox player-idea submission or new loop intake after the EE 1718 CLOSE (08:22 CST): **none found.**
  - Entries at/after 08:23 CST in the file are: ATW playtest watch (08:23, EE 1718 — no ATW message; top-10 mail included a giveaway@phext.tech Nova Fox message and Gumroad confirmations, neither a player-idea submission), awsbox-site-watch (08:23, EE 1718), watchdog EE 1718, and Task progress tick 4124 (08:23, EE 1718, register reconciliation).
  - The only Nova Fox entry in the tail is the already-recorded SHIP EE 1717 line for The Honeybear (EE 1715–1717 consumer window), which precedes / is the subject of the EE 1718 CLOSE already in DEV-LOOP-LOG.md — not new intake.
- Verdict: dated note yields **no new player idea and no new loop intake** after EE 1718.

## 3. Hub-side read-only check — aletheia-core, ~/nf-repo

- Transport: **SUCCEEDED** — `~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core` (commands passed as individual argv words: `bash`, `-c`, single script string). No transport error.
- `git fetch origin`: exit 0.
- `origin/exo`: **a3457289e092ec2af9f1935e0d7ea0e0c58fe026**
- `git ls-remote origin exo`: **a3457289e092ec2af9f1935e0d7ea0e0c58fe026**
- Comparison: origin/exo == ls-remote exo == expected EE 1717 stamp head a3457289e092ec2af9f1935e0d7ea0e0c58fe026 — **MATCH, unmoved.**
- REBASE-NEEDED occurrences across top-level `*.md` in ~/nf-repo: **0 total** — per-file counts all 0 across the 5 files scanned (BUILD-QUEUE.md, JOY-BANTER-DRAFT-EMISE.md, JOY-BANTER.md, MR-ENTRY.md, README.md).
- Tracked-dirty count (`git status --porcelain` excluding untracked `??`): **0**. (Total porcelain lines including untracked: 5 — untracked only, no tracked modifications.)

## 4. Candidate evaluation

### 4a. Monster stream — The Long-Ears (Pillar)

- Source: ~/workspace/nova-fox/MONSTER-REDESIGN-UNCANNY.md §3.4 "The Pillar → the Long-Ears (source: Oswald, 1927–1928)": Ni-Knight's native Pillar (shipped EE 1562 as a monster-stream item) redesigned — Oswald's long ears at pillar height, two black columns above a white face; ears move independently (one tracks the fox, one tracks behind the fox, lags 0.3 s / 0.9 s); body pillar-still for minutes, then translates at ceiling for exactly one stride; white 1928 face, eyes as two vertical ovals closing in opposite directions; inside 6 cells a very quiet ticking, two ticks never three; teaches the Pillar's lesson (commitment, timing) plus "stillness is a posture, not an absence"; build care: ear articulation as two independent chains with their own physics lag.
- §4 Build order: item 1 Whistler, item 2 Captain, **item 3: "The Honeybear (glimmer), the Long-Ears (Pillar), the Prince (Mesa)"**, item 4 subspace pair. Honeybear was the first named of the item-3 trio and has now shipped (EE 1717) and closed (EE 1718). **The Long-Ears is therefore the second named of item 3 and the next unbuilt monster slice.**
- Unbuilt verification: DEV-LOOP-LOG.md contains only 2 mentions of "Long-Ears", both in the EE 1708–1709 Honeybear CHOOSE entry naming it as a member of the item-3 trio. **No DESIGN, BUILD, TEST, MERGE-READY/MR, or ship heading/entry for Long-Ears exists in DEV-LOOP-LOG.md.**
- Status: **concrete, named, and unbuilt.**

### 4b. Engine stream — F-GAME-120

- Source: ~/workspace/nova-fox-restructure/ACCEPTANCE-FIXTURES.md, section "F-GAME-120 — a standing rift crosses from its own cell's ground (filed EE 1656, 2026-11-30)".
  - Check (played path): a fox walking into a standing rift's ring crosses from every approach the terrain allows; a rift plants at the tuner's feet level at fixed offset (tuner + (−2.4, +2.4)); where the ring's own cell ground stands higher, a fox in the ring's column on that ground — one block above the ring's plane — must still cross. FAIL if any planted rift is uncrossable on foot from every approach. Fix site named: the crossing test's vertical term or openRift's planting level. F-GAME-52 family.
  - Evidence of failure: four MCP sessions on the staged EE 1648 build (demo148), CLAUDE-PLAYED; at Nova spawn the ring cell's ground is 19 vs planted feetY 18; steered crossings ended dead-centre in the ring's column with no crossing; the one success was a planting whose ring-cell ground equalled the planted feetY.
- STATUS: **still OPEN** — "F-GAME-120 STATUS (EE 1656): OPEN — inscribed from played evidence before any fix, per the fixture-first rule." No later status line in the fixture section closes it.
- Played reconfirmations (in the fixture's evaluator progress note, EE 1705–1709, CLAUDE-PLAYED, build EE 1654): **RECONFIRMED** — 13 dialed-168 plantings across two seats (claude-ni-knight + claude-logos-prime), every ring cell's ground +1 above the planted feetY (**dy = +1.0001** at the four measured spots), **crosses 0** at the ring cell in all of them. Individual evaluator notes at EE 1705 and EE 1706 likewise record UNREACHABLE / crosses 0. Counterpoint (claude-elven-path, same build): a crossing completes when the bore is walked ~12 blocks to its far end; nf_cross alone stops at the ring. One planting produced a black frame + "the crossing unmade" toast (unresolved U1). "The fixture stays OPEN."
- No build/MR in DEV-LOOP-LOG.md: log mentions of F-GAME-120 are only (i) the EE ~1656 defect inscription ("Defect inscribed — F-GAME-120 (OPEN)"), (ii) a queue/dependency mention, and (iii) the EE 1708 rotation note naming it as the engine candidate not reached that tick. **No DESIGN/BUILD/TEST/MR/ship line for F-GAME-120 exists.**
- Status: **concrete, OPEN, reconfirmed, and unbuilt.**

### 4c. Rotation reasoning and recommendation

- Streams rotate player-idea → monster → engine.
- Recent chooses: EE 1677 engine; EE 1688 monster (the Captain); EE 1708–1709 monster (The Honeybear — chosen in that tick because monster sat ahead of engine in that tick's order, per the EE 1708 log entry).
- This tick, tried in order:
  1. **Player-idea: yields nothing** — ideas scroll byte-identical to EE 1708, 0 `IDEA|` lines (§1); dated note yields nothing new after EE 1718 (§2).
  2. **Monster: yields a concrete candidate** — The Long-Ears (§4a), next unbuilt slice after the Honeybear.
  3. **Engine: yields a concrete candidate** — F-GAME-120 (§4b), OPEN since EE 1656, reconfirmed EE 1705/1706 (dy = +1, crosses 0), no build/MR.
- After a monster item (the Honeybear, shipped EE 1717 / closed EE 1718), **engine is next in rotation.**

**RECOMMENDED CHOOSE: engine stream — F-GAME-120, "a standing rift crosses from its own cell's ground."**

Reason: the player-idea stream ahead of it yields nothing, and the engine stream — next in rotation after the just-closed monster item — yields a concrete, OPEN, repeatedly played-reconfirmed defect with a named fix site (the crossing test's vertical term or openRift's planting level) and no build or MR yet in the log. The Long-Ears remains the standing next monster slice and is not lost by this choice; it is simply behind engine in this tick's rotation.

## Summary for the coordinator

- Gateway: all 4 GETs HTTP 200, all byte-identical to EE 1708 (ideas 125,946 B / d7892cd7…0eeb, board 3,524 B / 304225cb…92df, purchase 65 B / cf5562d4…0df1, ledger 438 B / 62811ab4…73a); 0 `IDEA|` lines on every scroll.
- Dated note ~/memory/2026-11-30.md: 0 `IDEA|` lines; no Nova Fox player-idea submission or new loop intake after the EE 1718 CLOSE (08:22 CST).
- Hub: fleet-ssh transport SUCCEEDED; origin/exo == ls-remote exo == a3457289e092ec2af9f1935e0d7ea0e0c58fe026 (EE 1717 stamp head, unmoved); REBASE-NEEDED total 0 across 5 top-level *.md; tracked-dirty 0.
- Monster candidate: The Long-Ears (Pillar, MONSTER-REDESIGN-UNCANNY.md §3.4, §4 item 3 second named) — unbuilt, no DESIGN/BUILD/TEST/MR/ship entry in the log.
- Engine candidate: F-GAME-120 — STATUS OPEN (filed EE 1656), reconfirmed EE 1705/1706 (dy = +1.0001, crosses 0), no build/MR in the log.
- Recommended CHOOSE: **engine / F-GAME-120**.
- EE at investigation: 1719.
