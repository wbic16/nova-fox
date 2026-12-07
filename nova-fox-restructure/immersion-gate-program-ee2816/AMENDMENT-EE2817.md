# Immersion-Gate Program — AMENDMENT EE 2817

**What this is.** Will ruled on all eight design-word items (W-1…W-8) on
2026-12-05; the rulings are recorded verbatim in DEV-LOOP-LOG.md at
EE 2817. This amendment folds them into the EE 2816 program
(`RESULT.md`, same folder): restated gap, revised groups, revised
sequence, revised totals. It supersedes RESULT.md §1–§3 wherever the two
disagree; RESULT.md §1.3 (source disagreements), §4b (evidence/identity
gaps), and §5 (gate effect on go-live) stand except as noted below.
Nothing was built, staged, or shipped by this amendment.

## 1. Restated state after the rulings

- **Shipped set: 129 features** (was 130 — row 91 struck, W-8).
- **FULLY PRESENT: 9** (was 11 — the Whistler and the melt leave, W-1/W-2).
- **Gate gap: 118 shipped features** (was 116: +1 Whistler, +1 melt,
  +1 row 21, −1 row 91 — the log's own arithmetic at EE 2817).
- RESOLVED (record): 2 (rows 6, 8 — untouched by the rulings).
  Check: 9 + 118 + 2 = 129.
- **§4a is empty.** Every design-word item is ruled; nothing in the
  program waits on Will's design word anymore. What still stands
  outside the program: Will's played verdicts (unchanged — gate
  passage is PROVISIONAL SHIPPING TRACKED until played) and the §4b
  record reconciliation (rows 22/69/86; B-2/B-4/B-8 — if all three B
  rows prove shipped, the amended gap grows 118 → 121).

## 2. Gap table deltas, per ruling

The EE 2816 §1 table stands except for these rows:

| Ruling | Row(s) | Before (EE 2816) | After (EE 2817) | Effect |
|--------|--------|------------------|-----------------|--------|
| W-1 | 50 — The Whistler (monster) | FULLY PRESENT (not in gap) | PARTIAL, in gap; missing **Ti** only | Gap +1; Group B |
| W-2 | 105 — Graphics #5, ExoSand melt | FULLY PRESENT (not in gap) | PARTIAL, in gap; missing **So** (the Q2 melt hiss is spillover, not its own audio leg) | Gap +1; Group B |
| W-3 | 108 — Coin/credit audio + collection identity | Group B (leg read blocked it; Sm missing) | Leg reads DIRECT (JC-9 settled); completes at **M3** on its scent tint | Group B → Group A; no count change |
| W-4 | 21 — crossHomeToNova | RECLASSIFIED infrastructure (not in gap) | A feature: surface assignment onto row 119 (travel legibility); counted in row 119's completion scope, carrying row 119's missing set (To, Sm, Ta) | Gap +1; Group A |
| W-5 | 87 — F-GAME-125 portals in 168 · 94 — Portal live-view | Group B, blocked on the ruling | Group B, unblocked: full travel-sound wiring for the 168 portals and the live-view open (Q3 deliberate-partial overridden, JC-8 settled); Sm/Ta ride M3/M6 | No count change |
| W-6 | 65 — Procedural voxel grains | Group B, blocked on the ruling | Group B, unblocked: design CHANGE — a real temporal carrier is built for the grain field ("never stored" stands as a storage rule only); So/To/Sm ride M3–M5 | No count change |
| W-7 | 14, 15, 17, 19, 32, 60, 62, 64 — the 8 INTERNAL rows | Group B, blocked on the ruling | Group B, unblocked: Q6-pattern player surfaces built for all 8 with the full channel set assigned; the exception claims do NOT pass the gate | No count change |
| W-8 | 91 — Giveaway channel | PARTIAL, in gap and in Group B (missing all six) | **Struck from the shipped set** — the record is corrected, not deleted (the EE 2817 log entry is the correction of record) | Gap −1; shipped set −1 |

One §1.3 note changes disposition: row 21's Ti disagreement (re-score ✗
vs audit EVIDENCED, on harness logging) is now *inside* the gate, but it
moves no count — under W-4 row 21 carries row 119's missing set, and its
completion is the surface assignment itself. The conservative side
(harness code is not the game's own mechanism) is the one the amended
census already reflects.

## 3. Amended census over the gap (118 rows)

**Sm 98 · Ta 93 · To 92 · So 72 · Ti 26 · Si 8 = 389 missing
channel-instances** (was 390 over 116 rows). The near-identical total is
a coincidence of offsetting deltas, not an error: row 50 adds Ti, row
105 adds So, row 21 adds row 119's set (To/Sm/Ta), and row 91 removes
one of everything (Si/So/To/Sm/Ta/Ti). Si's remaining 8 gaps are now
exactly the 8 INTERNAL rows — the last sight work in the program is
the W-7 surfaces.

## 4. Revised groups

### 4.1 Group A — shared moves (102 features, was 100)

The six moves and their workloads are unchanged (M1: 11 kinds · M3: 82
rows · M4: 77 · M5: 57 · M6: 79 · M2: 13 pool rows). Completion lists
change at two points:

- **M3 completes rows 12, 108, 111†** (was 12, 111† — W-3 adds row 108;
  its gameplay leg now reads DIRECT, so the scent tint is its last gap).
- **Row 21 completes with row 119 at M6** (W-4): its surface assignment
  rides row 119's M3/M5/M6 assignments; it adds no move and no item.

Move-by-move completions, amended: M1 → 16, 20, 25, 34, 36, 38, 39, 40,
41, 42, 48 (+11) · M3 → 12, 108, 111† (+3) · M4 → 47 (+1) · M5 → 2, 84,
89, 96, 117 (+5) · M6 → the EE 2816 list of 68, row 119 among them, and
row 21 with it (+69) · M2 → 9, 26, 27, 35, 37, 43, 75, 90, 95, 101, 114,
118, 161 (+13). **Group A total: 102** (11 + 3 + 1 + 5 + 69 + 13).

### 4.2 Group B — per-feature remainder (16 features, was 16)

Same size, different membership: rows 108 and 91 leave; rows 50 and 105
enter. Every row's blocker is now cleared — Group B is buildable work,
sequenced in §5.

| # | Feature | Missing | What completion now requires |
|---|---------|---------|------------------------------|
| 14, 15, 17, 19, 32, 60, 62, 64 | The 8 INTERNAL rows | All six (32: five — Ti audit-evidenced†) | W-7: Q6-pattern player surfaces, full channel set assigned (~3 items) |
| 22, 69, 86 | Hall name · F-GAME-119 first form · F-GAME-124 | So, To, Sm, Ta, Ti (each) | Locate in the record first (§4b), then per-feature channel design; row 86's Ti is a designed heal-over-time behavior |
| 50 | The Whistler | Ti | W-1: a temporal carrier that is not breath — the authored stillness does not count |
| 65 | Procedural voxel grains | So, To, Sm, Ti | W-6: design change — a real temporal carrier for the grain field; So/To/Sm ride M3–M5 |
| 87, 94 | Portals in 168 · Portal live-view | 87: So, To, Sm, Ta, Ti · 94: So, To, Sm, Ta | W-5: full travel-sound wiring (168 portals; live-view open); Sm/Ta ride M3/M6 |
| 105 | Graphics #5 — ExoSand melt | So | W-2: a designed melt sound of its own (the Q2 hiss is spillover) |

**Reconciliation: Group A 102 + Group B 16 = 118 = the amended gap.**

## 5. Revised sequence (cheapest-first)

1. **M1 — signatureVoice extension** (+11). First item; queued in
   DEV-LOOP-LOG.md as CHOOSE-ready (see the queue entry at the foot of
   the log).
2. **M3 — scent-color atlas** (completes 12, 108, 111†).
3. **M4 — touch-sound assignment pass** (completes 47).
4. **M5 — sound-assignment pass** (completes 2, 84, 89, 96, 117).
5. **M6 — shape-identity pass** (completes 69 rows incl. 119 — and row
   21's surface assignment lands with row 119's completion).
6. **M2 — TIME completion pass** (completes the 13 pool rows).
7. **Group B batches** (no ruling gate remains):
   - B-a: the 8 INTERNAL surfaces (W-7) — ~3 items at the Q6 rate.
   - B-b: travel-sound wiring, rows 87/94 (W-5) — 1 item; its Sm/Ta
     assignments ride steps 2 and 5, already sequenced.
   - B-c: the design completions — Whistler temporal carrier (W-1),
     designed melt sound (W-2), grain temporal carrier (W-6; its
     So/To/Sm ride steps 2–4) — batched at program pace at the low
     end, one item each at the high end.
   - B-d: locate-and-design, rows 22/69/86 — 1–2 items.
8. **Closing re-score** — the gate's certification pass (EE 2635/2759
   pattern), 1 item.

## 6. Revised program total

Same baselines and arithmetic style as RESULT.md §3 (cadence medians:
inception→built **3 EE**, inception→deploy-ready **11 EE** per item;
batching precedent: the 10-present program's 6 EE span).

Item count:
- Shared moves: **6 items** (one per move; W-3/W-4 add completions, not
  items).
- Group B: **6–9 items** — INTERNAL surfaces ~3 (W-7; now in *every*
  scenario — the original low bound's zero-build exceptions branch is
  ruled out); travel wiring 1; the three design completions 1–3;
  locate-and-design 1–2. (Row 91's existence build is gone — it was
  1 item at the original high end.)
- Closing re-score: **1 item**.
- **Total: 13–16 items**; if the three large assignment passes
  (M3/M4/M6, ~80 rows each) split by surface family, up to **19 items**.

Program total (serial, first inception → last deploy-ready):
- Low: 13 items × 6 EE (program pace) = **78 EE**.
- Median-pace band: 13–16 items × 11 EE = **143–176 EE**.
- High: 19 items × 11 EE = **209 EE**.
- **Amended program total: ≈ 78–209 EE, central band 143–176 EE.**
  Pure build time inside that is 39–57 EE (items × 3 EE built median);
  the remainder is queue/consumer latency, compressible under
  GATE-RULES Rule 13.

**Delta vs the original** (≈ 48–176 EE, central 99–143 EE; 8–13 items,
up to 16 split): **low +30 EE, central band +44/+33 EE, high +33 EE;
items +5 at the low end, +3 at the high end.** The delta is the
rulings' own shape: W-7 forecloses the zero-build branch the 48 EE low
rested on (+3 items in every scenario); W-1 and W-2 each add a
per-feature design completion; W-4 adds scope without an item; W-8
removes row 91's existence build (−1 item at the high end).

**Consumer ships implied: 13–19** (one per item; was 8–16). M1 may ride
the consumer window the road-to-ship package is already opening for the
`dist` fix — a possible −1 ship, not counted in the range.

## 7. Verification

Method: `amend_verify.py` (beside this file) loads the EE 2816
`analysis.json` — the parsed EE 2635 re-score marks as amended by the
EE 2759 TIME audit — reproduces the original program's counts exactly
(gap 116 = A 100 + B 16; census Sm 98 · Ta 93 · To 92 · So 72 · Ti 26 ·
Si 9 = 390), then applies the eight rulings as explicit deltas (rows
50/105 enter with their struck channels; row 21 enters carrying row
119's missing set, per W-4's "counted in row 119's completion scope";
row 108 moves B → A; row 91 leaves the gap) and recomputes. Results:
**gap 118 = Group A 102 + Group B 16**, disjoint, union exact; census
**Sm 98 · Ta 93 · To 92 · So 72 · Ti 26 · Si 8 = 389**; shipped-set
arithmetic **129 = 9 FULLY PRESENT + 118 gap + 2 resolved**; M3's
amended completion list {12, 108, 111}. **Recount result: PASS on every
check.**

Standing caveat, inherited from the sources: every verdict here is
PROVISIONAL SHIPPING TRACKED. The DERIVED basis of the monster credits
(JC-1 scent-halo-per-kind, JC-2 shared animation) underlies M1's 11 rows
and the 9 remaining FULLY PRESENT monsters alike — played verdicts
settle those; they were not design-word items and the rulings do not
change them.
