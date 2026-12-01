# Harvest EE 1759 — Nova Fox dev loop (read-only investigator)

- Tick: EE 1759 (hub clock 2026-11-30T13:07:53-06:00 reported EE=1759; gateway/dated-note checks same window, America/Chicago).
- Scope: read-only. No edits to DEV-LOOP-LOG.md, any memory file, or any game code. No build/test/stage/commit/push performed.
- Evidence class: **read-back** — hub state read back via fleet-ssh.sh script output (`hub.out`), gateway scrolls read back via phext.tech GETs (raw bodies saved as `ideas.out` / `board.out` / `purchase.out` / `ledger.out` in this directory), design doc and DEV-LOOP-LOG.md read/grepped directly, dated note grepped directly.
- Context verified: previous tick EE 1758 CLOSEd F-GAME-114 (engine stream), shipped EE 1757 in demo172; MR queue EMPTY; last stream chosen was engine (F-GAME-114, EE 1745). This tick is HARVEST + CHOOSE.

## 1. Priority checks (hub-side, aletheia-core via fleet-ssh.sh)

Transport: **SUCCESS** — scp of `hub-check.sh` to aletheia-core (100.88.154.1, user wbic16) rc=0, fleet-ssh.sh invocation completed, exit 0. No transport error. Full output: `hub.out` in this directory (script pattern reused from `harvest-ee1745/hub-check.sh`, stamp hash updated to the EE 1757 head).

- **REBASE-NEEDED in top-level `*.md` in `~/nf-repo`: total occurrences = 0** (total lines = 0).
  Per-file: `BUILD-QUEUE.md:0`, `JOY-BANTER-DRAFT-EMISE.md:0`, `JOY-BANTER.md:0`, `MR-ENTRY.md:0`, `README.md:0`.
  → Priority (1) does NOT fire: no REBASE-NEEDED flag open.
- **Hub exo head — UNMOVED past the EE 1757 stamp:**
  - `origin/exo` = `bba1e5648515553d92170dc7d25e570f029c284a`
  - `git ls-remote origin exo` = `bba1e5648515553d92170dc7d25e570f029c284a  refs/heads/exo` — matches origin/exo exactly.
  - Stamp commit `bba1e5648515553d92170dc7d25e570f029c284a` is ancestor of origin/exo (rc=0); rev-list stamp..origin/exo = **0**; log stamp..origin/exo empty. Head subject: "demo172: stamp NF_SHIP_EE:1757".
  - (Local `HEAD` in ~/nf-repo = `b3de164924ffb2a2ffdb7d52ae04f4f491a8bb38`, as in prior harvests; canonical origin/exo / ls-remote value above is the head of record.)
  → Exo has NOT moved past the EE 1757 stamp head supplied by the coordinator.
- **MR queue:** EMPTY (per DEV-LOOP-LOG.md EE 1758 CLOSE record; hub-side: no top-level *.md in ~/nf-repo contains "MERGE REQUEST").
  → Priority (2) consumer window does NOT fire. No item is mid-pipeline (F-GAME-114 CLOSED EE 1758), so this tick is HARVEST + CHOOSE.

## 2. Ideas scroll harvest (phext.tech /api/v2 gateway, phext `nova-phox-world`)

All GETs `https://phext.tech/api/v2/select?p=nova-phox-world&c=<coord>`:

| Scroll | Coord | HTTP | Bytes | sha256 | Lines starting `IDEA\|` |
|---|---|---|---|---|---|
| ideas | 1.1.1/1.1.7/1.1.1 | 200 | 125,946 | `d7892cd781a679382814e391ee04cf76f60f233cd8ce2fb8766b2165e11b0eeb` | 0 |
| board | 1.1.1/1.1.2/1.1.1 | 200 | 3,524 | `304225cb303c85ef92edeb0ce9580f61f3ce78e47db29dd46cea8aaa09e792df` | 0 |
| purchase | 1.1.1/1.1.3/1.1.1 | 200 | 65 | `cf5562d4bcd1bcb91153386972e15ef21c65b8aa404caeae1e6714f256be0df1` | 0 |
| ledger | 1.1.1/1.1.4/1.1.1 | 200 | 438 | `62811ab4489b953f5f37d537615b5784cb9ba6250937def6c11a5f962dd7373a` | 0 |

- Ideas scroll vs the EE 1745 record (125,946 B, sha256 `d7892cd781a679382814e391ee04cf76f60f233cd8ce2fb8766b2165e11b0eeb`, 0 IDEA lines): **BYTE-IDENTICAL — changed: NO.** Board, purchase, and ledger are also byte-identical to their EE 1745 records (hashes above match exactly).
- Ideas content still begins with the mutual-registry record (`mutual-registry|1232|ee1395…`), not player ideas.
- → Player-idea stream yields **nothing**: no unshipped player idea exists to choose (oldest-first is moot — the set is empty).

## 3. Dated note ~/memory/2026-11-30.md

- Lines starting `IDEA|`: **0**. Total occurrences of `IDEA|`: **0** (grep over the whole file, 3,435 lines).
- Scan for any player-idea submission or new Nova Fox loop intake after the EE 1758 CLOSE (13:00–13:05 CST), i.e. after the EE 1757 ship line (line 3392, 12:58 CST site-watch block): **none found.** Entries after that line are routine bookkeeping only — CW doodle hourly summary (EE 1758, 12:59), qts-timeline watch (13:00), Discord presence backstop (13:02, EE 1758), awsbox site-watch (13:03, all up), task-progress tick 4152 (13:03, register parity), EE 1758 watchdog (13:03), and skills-phext-freshness (13:05). None contains a player-idea submission or a new Nova Fox intake item.
- → Dated note yields no player idea and no new loop intake.

## 4. Monster stream verification — The Prince (Mesa redesign)

Source of record: `~/workspace/nova-fox/MONSTER-REDESIGN-UNCANNY.md` §3.5 (The Mesa → **the Prince**, source: Salten's stag) and §4 build order.

### The Prince design, as recorded (§3.5)

- **Name:** The Prince — the Mesa (monster stream, built demo116) gains "the forest's prince": Salten's Prince of the Forest.
- **Realm:** The Mesa — the high flat ground ("a stag on the high flat ground who does not flee"); the Mesa's existing lesson/ground stands.
- **Shape:** A great stag, antlers high. Wrongness in the silhouette: the antlers carry **one point too many on the left** (an odd count, visibly — the design wants the counting player rewarded with dread); antler points are individually modelled so the count survives a screenshot. Face/eyes: deer eyes with the shine doubled — two specular points per eye, so the eyes read lit from a place the player is not standing.
- **Behavior:** He does **not flee** and does **not approach**. His head turns to face the fox at a constant **12°/s regardless of distance** — a turret's rate, not a neck's. His shadow is cast as if the sun were 10° from where the realm's sun is. He **repositions**: when the fox crosses a distance ring, the stag is simply at the new vantage on the player's next look — movement happens in the fox's blind intervals (the behind-the-fox discipline from F-GAME-44, used here as a feature). Sound: a single branch-snap, once, from the wrong direction (audio pan disagrees with his position by ~40°). Care details: ear flicks arrive a half-second after the sound that caused them; breath visible in cold realms only, timed to a resting deer's rate — 20% slower than it should be.
- **Teaching:** The Mesa's lesson (the high ground, the ring distances) stands. He adds: *some things in the realms are not hunting you. They are watching you, which is different, and worse.*
- **Drops:** **Not given in §3.5** — the section names no drops. (By precedent of the prior redesign slices, a redesign changes body/voice/motion only and adds no drop system — death leaves one scar, as shipped for the underlying kind — but that is precedent, not a §3.5 statement; the DESIGN tick should state it explicitly.)

### Unbuilt / unshipped verification (DEV-LOOP-LOG.md grep)

- Headings matching Prince or Mesa redesign in DEV-LOOP-LOG.md: **NONE** (`grep "^## .*Prince|^## .*Mesa"` → no matches). There is **no DESIGN, BUILD, TEST, MERGE-READY/MR, ship, or CLOSE entry for The Prince / Mesa redesign** anywhere in the log.
- All 5 occurrences of "Prince" in the log are references only: the Honeybear CHOOSE/DESIGN lines naming Prince as third of the §4 item-3 trio (lines 24741, 24748), the Long-Ears DESIGN source line (24922), the EE 1745 rotation line naming Prince as the monster stream's standing next slice (25015), and the EE 1758 next-tick line repeating that (25088).
- → The Prince is **unbuilt and unshipped**, verified.

### Prior monster slices — Prince is indeed next (§4 build order)

§4 order: 1. The Whistler (flicker); 2. The Captain (guardian); 3. The Honeybear (glimmer), the Long-Ears (Pillar), the Prince (Mesa); 4. the subspace pair (Bouncer, Small One).

- Slice 3, **The Honeybear** (glimmer redesign, F-GAME-90 slice 3): **SHIPPED EE 1717** in demo164 (consumer record EE 1715–1717), CLOSED EE 1718. Confirmed in log.
- Slice 4, **The Long-Ears** (Pillar redesign, F-GAME-90 slice 4): **SHIPPED EE 1743** in demo170 (consumer record EE 1742–1743), CLOSED EE 1744. Confirmed in log.
- (Earlier slices per log precedent lines: Whistler shipped EE 1603, Captain shipped EE 1702.)
- The Prince is the third and last named item of §4 item 3, after Honeybear and Long-Ears — **the monster stream's next slice**, confirmed.

## 5. CHOOSE recommendation

**CHOOSE: The Prince (Mesa redesign) — monster stream, F-GAME-90 §4 item 3, third named; design `MONSTER-REDESIGN-UNCANNY.md` §3.5.**

One-line reason: player-idea yields nothing (ideas scroll byte-identical to EE 1745, 0 `IDEA|` lines; dated note has no post-CLOSE intake), and rotation after the engine item closed at EE 1758 falls to monster, whose standing next slice — The Prince — is verified unbuilt/unshipped this tick.

Next stage for the chosen item would be DESIGN (per the loop's stage order), in a later tick — this investigator performed no design, build, or log write.
