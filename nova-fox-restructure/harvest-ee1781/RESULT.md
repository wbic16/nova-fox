# Nova Fox Harvest Investigator — EE 1781 (2026-11-30 ~15:40–15:43 CST) — READ-ONLY

Evidence class: **read-back / live GETs** — phext.tech gateway GETs live from this VM (raw bodies in this directory: `ideas.out`/`board.out`/`purchase.out`/`ledger.out`), hub-side read-only checks on aletheia-core via fleet-ssh.sh (`hub-check.sh`/`runner.sh` → `hub.out` in this directory), local DEV-LOOP-LOG.md / design-doc / dated-note reads. No edits to DEV-LOOP-LOG.md, no build/commit/push/stage, no game-tree change. Only files written are in this directory. EE at investigation: **1781** (unix 1796074902 at start, 1796075016 at write; hub clock 2026-11-30T15:43:05-06:00 also EE 1781; EE = floor((now−1795327200)/420)+1).

## One-line verdicts
- Queue: REBASE-NEEDED total **0** hub-side; origin/exo **unmoved** at the expected EE 1779 stamp head `4d88d85d16e22a22ae87b9dd7cbbe72f46ff7f6c`; MR queue **EMPTY** — priorities (1) and (2) do not fire; this tick is HARVEST + CHOOSE.
- Player ideas: **NONE.** All four scrolls byte-identical to the EE 1770 baseline, 0 `^IDEA|` lines in each.
- Dated note: no NEW player-idea submission. **Correction to the brief's premise:** a ruling DID arrive today after the EE 1780 close — flux capacitor **function is now RULED** ("enables time travel") + Book 7 snapshots added; recipe and mechanics remain UNRULED, so it is still **NOT choosable**.
- **Recommended CHOOSE (monster stream): F-GAME-90 §4 item 4, first of the subspace pair — the Bouncer redesign (slice 6 in sequence), per MONSTER-REDESIGN-UNCANNY.md §3.6.** Named gap for DESIGN: §3.6 does not pin an underlying kind id (unlike §3.1–§3.5) — DESIGN must establish the kind mapping, not this harvest.

## 1. Priority checks (hub-side, aletheia-core via fleet-ssh.sh)

Transport: SUCCESS (scp + fleet-ssh.sh, exit 0; `hub.out`).

- **(a) REBASE-NEEDED in top-level `*.md` in `~/nf-repo`: total occurrences = 0.** Per-file `grep -c`: `BUILD-QUEUE.md:0`, `JOY-BANTER-DRAFT-EMISE.md:0`, `JOY-BANTER.md:0`, `MR-ENTRY.md:0`, `README.md:0`. → Priority (1) does NOT fire.
- **(b) Exo head — UNMOVED.** `git fetch origin` succeeded; `origin/exo = 4d88d85d16e22a22ae87b9dd7cbbe72f46ff7f6c`; `git ls-remote origin exo` = same hash, `refs/heads/exo`; head subject `demo176: stamp NF_SHIP_EE:1779`; expected hash is ancestor (rc=0), `rev-list expected..origin/exo = 0`. Hub worktree `HEAD = b3de164924ffb2a2ffdb7d52ae04f4f491a8bb38` is the known stale producer-branch checkout, NOT the branch of record.
- **(c) MR queue:** hub-side corroboration — no top-level `*.md` contains "MERGE REQUEST" (`no_top_level_md_with_MERGE_REQUEST`). Local log tail EE 1780 CLOSE likewise states "MR queue EMPTY. No REBASE-NEEDED flags open." → Priority (2) consumer window does NOT fire; no item mid-pipeline.

## 2. Harvest — ideas scroll (phext.tech /api/v2 gateway, phext `nova-phox-world`)

`GET https://phext.tech/api/v2/select?p=nova-phox-world&c=<coord>` — live GETs this tick.

| Scroll | Coord | HTTP | Bytes | sha256 | `^IDEA|` | vs EE 1770 baseline |
|---|---|---|---|---|---|---|
| ideas | 1.1.1/1.1.7/1.1.1 | 200 | 125,946 | `d7892cd781a679382814e391ee04cf76f60f233cd8ce2fb8766b2165e11b0eeb` | 0 | byte-identical |
| board | 1.1.1/1.1.2/1.1.1 | 200 | 3,524 | `304225cb303c85ef92edeb0ce9580f61f3ce78e47db29dd46cea8aaa09e792df` | 0 | byte-identical |
| purchase | 1.1.1/1.1.3/1.1.1 | 200 | 65 | `cf5562d4bcd1bcb91153386972e15ef21c65b8aa404caeae1e6714f256be0df1` | 0 | byte-identical |
| ledger | 1.1.1/1.1.4/1.1.1 | 200 | 438 | `62811ab4489b953f5f37d537615b5784cb9ba6250937def6c11a5f962dd7373a` | 0 | byte-identical |

(Note: the brief's ideas coordinate 1.1.1/1.1.7/1.1.1 was used as instructed and returns the same body/baseline as prior harvests.) **Player-idea verdict: NO unshipped player ideas exist; oldest-first is moot.**

## 3. Harvest — day's dated note ~/memory/2026-11-30.md

- `IDEA|` occurrences in the whole file: **0**. Entries at/after the EE 1780 close (~15:39 CST) are routine bookkeeping (watchdog, awsbox site-watch, ATW watch — no message) plus the flux ruling below. **No NEW player-idea submission and no unrecorded Nova Fox loop intake.**
- **Flux capacitor — RULING PARTIALLY ARRIVED (supersedes the brief's "verify no ruling" premise):** dated note, final entry (line 3826): *Flux capacitor function + Book 7 (Will, EE ~1780, verbatim): "the flux capacitor enables time travel, obviously. add book 7 for snapshots, which are produced automatically before major events." Function RULED: the flux capacitor enables time travel. New book 7 = snapshots, produced automatically before major events. Recipe still UNRULED. Mechanics (what a snapshot holds, what counts as a major event, how travel uses a snapshot) not stated — flagged as derivations, not invented.*
  - This contradicts the EE 1762 log record ("recipe and function UNRULED") only on function — Will's current input supersedes. **Still NOT choosable:** recipe is unruled and snapshot/travel mechanics are expressly unstated derivations; choosing it now would require inventing them. It remains a (now narrower) Will-ruling wait, and the parent should record the new ruling in the log/design record — this investigator does not edit the log.
- **Dated-note verdict: yields no CHOOSE candidate.**

## 4. Choose-candidate analysis

Rotation: last stream chosen was engine (ear-flick, EE 1770, closed EE 1780). This tick tries player-idea first (§2 — nothing), then **monster**.

### F-GAME-90 slices — what is done, what remains

Source of record: `~/workspace/nova-fox/MONSTER-REDESIGN-UNCANNY.md` §4 build order: 1. Whistler (flicker); 2. Captain (guardian); 3. Honeybear (glimmer) / Long-Ears (Pillar) / Prince (Mesa); 4. **the subspace pair (Bouncer, Small One)**.

- Slice 1 Whistler — shipped EE 1603. Slice 2 Captain — shipped EE 1702. Slice 3 Honeybear — shipped EE 1717, closed EE 1718. Slice 4 Long-Ears — shipped EE 1743, closed EE 1744. Slice 5 Prince — shipped EE 1768, closed EE 1769. (All confirmed in DEV-LOOP-LOG.md headings/precedent lines.)
- **§4 is therefore exhausted except item 4 — the subspace pair is the standing, named, next monster work.** No other named monster item remains in §4; §3.7 figures (mate, Boy, Sailor, tale figures) are explicitly "held in reserve / deliberately not rostered this pass" — NOT choosable.

### The candidate grounded — §3.6 (verbatim substance)

§3.6 "Subspace kinds → the Bouncer and the Small One (sources: Tigger 1928; Piglet 1926)": subspace monsters have no native Y and read by silhouette, timing, and sound.

- **The Bouncer** (Tigger, *The House at Pooh Corner* 1928, Shepard): a bounce with wrong physics — hangs at the apex 0.35 s too long (gravity dial's domain), lands without compression, bounce interval is a prime count of frames against the realm's rhythm so he never syncs; stripes: count right, spacing drifts 2% per bounce; sound: the spring arrives *before* the landing it belongs to. Teaches: subspace timing — strike on the hang, never on the rise.
- **The Small One** (Piglet, Shepard 1926): very small, very fast; his wrongness is kindness — he *flinches* from the fox, a full-body startle 120 ms before the fox's own action lands, as if he heard it first; ears +25%; sound: a small voice-shaped noise, never resolved into a word. Teaches: not everything in subspace is a threat; the fight verbs are a choice (the roster's mercy lesson; killing him is permitted and recorded — the book remembers).

### Hub-side state at the EE 1779 stamp commit (`4d88d85…`, builds/demo176)

- `Bouncer`/`bouncer`/`Small One`/`smallOne`/`tigger`/`piglet` counts in `game3.js` and `world.js` at the stamp: **all 0**. No `syncBouncer`/`syncSmallOne` in game3.js (existing syncs: Whistler, Captain, Honeybear, Long-Ears, Prince, GuardianHeart). No Bouncer/Small One pins in `test3.mjs` (its 395 `subspace` hits are the generic Subspace system, unrelated). → **The pair is unbuilt/unshipped, verified from git objects.**
- **Named DESIGN gap (do not paper over):** unlike §3.1–§3.5, each of which pins the redesign to one existing kind id (flicker/guardian/surface/pillar/mesa — all present in world.js at the stamp, with fight tables, stage ticks and rises), §3.6 names **no underlying kind id** for either figure, and no unredesigned subspace kind is identifiable from the record alone. Whether the pair redesigns existing kinds or introduces kinds is a DESIGN-tick determination from the full record — this harvest invents no mapping. The item is still concrete and choosable: the figures, sources, behaviours, timings, sounds and teachings are fully designed in §3.6; only the kind mapping is for DESIGN, exactly as the Prince's unstated drops were a DESIGN-tick item at EE 1759.
- **Slicing:** by the §4 item-3 precedent (the trio shipped as three separate slices, 3/4/5), the pair is two slices in §3.6 order: **Bouncer first (slice 6), then the Small One (slice 7)**. This tick's choose is the Bouncer; the Small One is the named next monster slice after it, not bundled in.

### Engine remainders re-check (brief §4, in case monster yielded nothing — it did not)

Carried from EE 1770 §4(b), still accurate against the log tail (nothing new named since): `classifyStroke` seam CLOSED (shipped EE 1494/closed EE 1495); fox-vision and slopeOut conditional instrumentations have unmet triggers (lineage 265/0, Jenkins #155 SUCCESS at EE 1779); AUDIT.md §4 leads un-grounded and not choosable as-is; `PRINCE_COLD_REALMS` is a measure note, not an item. **No concrete named engine remainder competes with the monster primary.**

## 5. Ranked CHOOSE recommendation

1. **PRIMARY (monster): the Bouncer — F-GAME-90 §4 item 4, first of the subspace pair (§3.6; slice 6 in sequence).** One-line reason: player-idea yields nothing, rotation falls to monster, and §4's only remaining named item is the subspace pair — the Bouncer is fully designed in §3.6 (apex hang +0.35 s, prime-frame bounce interval, stripe drift 2%/bounce, sound-before-landing; teaches strike-on-the-hang) and verified unbuilt at the EE 1779 stamp (0 code/pin hits).
   - **Hot files (one line):** hand-edits in the fresh tree only — `world.js` (kind mapping/tables as DESIGN determines) and `game3.js` (Bouncer mesh + sync: apex hang, no-compression landing, stripe drift, pre-landing spring sound) and `test3.mjs` (new `bouncer:` pins); regenerated by build3.py: `_built_module3.mjs`, `index.html`, `lite.html`.
   - DESIGN must first state: the underlying kind mapping §3.6 omits, plus drops (precedent: redesign = body/voice/motion only, scar-only as shipped for the underlying kind — precedent, not a §3.6 statement).
2. **Fallback A (monster): the Small One** — §3.6 second figure (slice 7); named and designed, but second in § order, so it follows the Bouncer rather than preceding or bundling with it.
3. **Fallback B (engine, weak):** re-ground one AUDIT.md §4 lead at a DESIGN tick — not choosable as-is (unchanged from EE 1770).

**Explicitly NOT chosen:** any player idea (none exist); the flux capacitor / Book 7 snapshots (function now RULED as time travel, but recipe UNRULED and snapshot/travel mechanics expressly unstated — Will's ruling still needed; do not invent); §3.7 reserve figures (deliberately not rostered); `classifyStroke` (closed); any invented monster (none created here).

## 6. Rulings check

Nothing here touches: **the Lance** (unruled/dormant), **token parameters (n)/(o)** (draft behaviour), or **price** ($6 via Gumroad only). **Gumroad leg for EE 1779: BLOCKED/owed** (connector not connected, product DRAFT, download still references the EE 1630 artifact) — a per-ship leg, noted, not pipeline work. EE 1779 build remains staged, not installed (webroot still EE 1768; Will's install step is his).

## Blockers / errors
- None in the investigation: all gateway GETs HTTP 200; fleet-ssh transport exit 0. One premise correction (§3): the flux-capacitor function ruling arrived at EE ~1780 after the EE 1780 CLOSE — the parent should record it; it does not change the choose.
