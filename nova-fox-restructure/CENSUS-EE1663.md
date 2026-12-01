# Nova Fox — Constraint Census + Initial-Release Completion Estimate

- **Stamp:** EE 1624 by the standing clock formula (EE = floor((unix − 1795327200)/420)+1; unix 1796009042 at census start). Filed under the task label CENSUS-EE1663 per the dispatch name; the formula value governs.
- **Question (Will, EE ~1663 tasking):** "consider how many constraints we've placed upon nova fox so far and estimate percent complete for the initial release"
- **Method:** counted from the registers, not summaries — `ACCEPTANCE-FIXTURES.md` (3,575 lines), `CLAIMS-REGISTER.md` (45 entries), `design.6duml` (graph + Appendices A–D), `DEV-LOOP-LOG.md` (ship entries through EE 1623). Every fixture below was classified from its own Status/annotation lines in the fixtures register, cross-checked against the claims register and the log's ship entries.
- **Scope note:** F-CW-1 (Crazy Wisdom upload cap; PASS annotation EE 1555) and F-FONT-1/2 (Penny font programme; F-FONT-1 PASS at the measured ceiling, F-FONT-2 open) sit in the same fixtures file but are **not Nova Fox game constraints** — excluded from all totals below and named here so the file's full contents are accounted for: 114 `###` fixture headers + F-GAME-33 (`##` header) = 115 entries = 112 Nova Fox + 1 CW + 2 font.

---

## 1. CONSTRAINT CENSUS

### 1(a) Fixtures by state — 112 Nova Fox fixtures (F-GAME 96, F-WIKI 8, F-GROK 8)

| State | Count | Fixtures |
|---|---|---|
| **Played-path PASS** | **36** | F-GAME-1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 26, 27, 28, 29, 30, 31, 32, 40, 47, 50, 51 · F-WIKI-1, 2, 3, 4, 5, 7 · F-GROK-7, 8, 9, 10, 11, 12, 13, 14 |
| **Partial** (one leg proven, played leg open or contradicted) | **23** | F-GAME-12, 13, 14, 16, 17, 18, 19, 20, 21, 22, 23, 24 (gateway/backend halves PASS, played halves unchecked — claims register entries 4–14), 44 (HELD-WITH-RESIDUE, Will EE ~1622: "mostly fixed, but I still get notices"), 48, 49 (backend PASS, played open), 52 (mechanism HELD, integration PLAYED-PATH FAILED, slice 1 built), 53 (Will: improved, not landed), 61 (pacing FOR, difficulty contradicted EE 1603), 64 (ExoSand umbrella: XS-1/2 shipped, XS-3..6 not), 84 (S1/Seren shipped EE 1581; S2–S-Joi built, awaiting consumer window), 88 (D1 shipped EE 1598; D2–D7 designed), 90 (Whistler shipped EE 1603; five redesigns remain) · F-WIKI-6 (index/search live; signed-in edit leg awaits a real sign-in) |
| **Shipped, awaiting played verdict** | **19** | F-GAME-45 (fix shipped EE 1616), 46, 54, 55, 56, 57, 58 (identity/Hardcore cluster, shipped EE 1458, claims entries 20–25 UNVERIFIED), 60, 62 (BUILT→shipped EE 1458), 73, 77, 78 (presence fix shipped EE 1616 after played-path FALSE), 83, 85, 86, 87 (shipped EE 1562/1578), 89 (shipped EE 1603), 92, 95 (shipped EE 1621) · F-WIKI-8 (forum live-verified EE 1616–1618; bar is Will's played verdict) |
| **Built, awaiting ship** | **10** | F-GAME-67, 68, 69, 70, 71, 72 (EE 1522 fix batch, branch `ee1522-fixes`, unit 1882/0, MRs awaiting a consumer window since EE 1534), 93 (rebased, merge-ready EE 1621+), 94, 96, 97 (built; REBASE-NEEDED at EE 1621, conflicts named in the log) |
| **Designed, not built** | **9** | F-GAME-59 (Aria candidate extracted; unratified — no notes pinned in code), 66 (Hall approach design recorded; 3 questions open), 74, 75 (designs delivered; 2 questions each open), 79, 80, 81, 82 (ExoSand XS-3..XS-6, designed EE 1536), 91 (cutscenes design delivered; S-1 not built) |
| **Open** (no build; includes design-owed and parked) | **15** | F-GAME-15 (collectibles surface: "no client surface exists"), 25 (PARKED EE 1340 — wiki has no user-profile surface), 33 (monster aggression; tuning v2 line), 34, 35, 36, 37, 38, 39 (character-audio wiring leg, never dispatched), 41, 42, 43 (monster movement tuning v2), 63 (graphics-2027 design pass owed), 65 (realm-readability design pass owed), 76 (guardian pathing; fix not dispatched) |
| **Total** | **112** | 36 + 23 + 19 + 10 + 9 + 15 = 112 ✓ |

Cross-checks: claims register holds 45 entries — 3 HELD (entries 1, 45 + F-WIKI-3 line), 3 FALSE (entries 2, 19, 35 — ExoSand presence, player ID, warm sand; none deleted), the remaining 39 UNVERIFIED, which maps onto the partial/shipped rows above. F-GAME-78 has no header of its own — it is carried inside F-GAME-77/89's entries (fixtures file lines 2222, 2392, 3008) and is counted once, in shipped-awaiting.

### 1(b) Rulings not fixtured — counted individually

These bind the game but live in design docs, the log, and design.6duml's appendices rather than as fixtures:

| Ruling set | Count | Source |
|---|---|---|
| Collectibles roster — every declared proper noun collectible; roster of record | **609** | COLLECTIBLES-DESIGN / EE 1333 rulings; index at phext 1.1.1/1.1.6/1.1.1 (Joy IS collectible, k=90) |
| X-factor registry rows — per-account OG/era classification of record | **1,232** | registry at 1.1.1/1.1.7/1.1.1 (og:true 446 after EE 1339 re-dating; 416 unknown-era; 35 DM-only awaiting a ruling) |
| Identity letter table (a apple … z zebra) | **26** | PLAYER-IDENTITY-DESIGN (Will, EE ~1370, verbatim) |
| Portal codes ruled | **6** | 666 → blade-guide · 867 → jenny-codex · 539 → jenny-codex · 314 → origin crossing · 168 → Workshop · 1-4-9 bridge |
| Discrete design/economy rulings | **~40** | price $7.99 (Gumroad, license keys ON) · gift key = 100 credits · convertTokens 50:1 · FLUX_PER_DEFEAT = 10 · MELT_FLUX_COST = 5 · OG credit_multiplier 2 · solver ≤30% load / ~2.45 credits per honest hour · decade ladder 10→10B · 5 friend codes × first 1,000 buyers · giveaway cap 100 · flight = purchase/grant only · monster ceilings 1.939275 / 3.16875 · arrival EE + monotonic $N (root = $1 at 1.11/1.1.1/1.1.1) · home coordinate 9 components, each 1–999 · digits spelled as words · 12-track music set (10 realm roots + fight + traversal, −16 LUFS) · email limits 3 claims/IP/hour, 1-hour hold, 60 mails/hour global · Workshop lights follow OS preference, toggle on Quote |
| **Subtotal, non-fixture rulings** | **≈ 1,913** | dominated by the two registries (609 + 1,232 = 1,841 individually ruled rows) + ~72 discrete rulings |

### 1(c) Feedback corpus

From the design.6duml consolidation (Coordinator A, EE 1622): **31 distinct playtest/verdict events** and **≈ 420 feedback items** folded verbatim — ~262 items from 27 file batches, 112 Will messages from this chat's history, 16 main-chat entries, 16 Choir mailbox files, 12 dated-note entries. design.6duml itself: **56 graph nodes, 37 typed edges, 27 lexicon words**, corpus in Appendices A–D (lines 168–2320).

### Census headline

- **Constraint-bearing units placed on Nova Fox to date: ≈ 2,025** — 112 fixtures + ≈ 1,913 non-fixture rulings (of which 1,841 are individually ruled registry/roster rows).
- Excluding registry rows, the hand-placed design constraint count is **≈ 184** (112 fixtures + ~72 discrete rulings).

---

## 2. RELEASE SCOPE — "initial release" as the record defines it

The record's definition, assembled from its own gates (nothing added):

1. **Go-live gates:** the EE 1034 + EE 1037 feedback batches shipped and playable (standing go-live gate; Nova Fox has no go-live until both batches are satisfied).
2. **The playable Beat 1 arc end-to-end:** guide chain N-01..N-09 → the Unexpected Hall → the guardian → the Deep Stone (first piece of Nova's heart) — the storyline of record (Will's canon, 2026-11-26: rescuing the world by collecting the heart's pieces).
3. **The ruled launch feature set:** player identity + Hardcore + Workshop/168, collectibles + X-factor, the coin economy and giveaway at the **$7.99** Gumroad price.
4. **Publish sequence:** Will's playtest precedes his publish click; the product stays DRAFT until then (the EE 1623 Gumroad leg updates files on every deploy; publishing is never automated).

**In scope (101 of the 112 fixtures):** every fixture except the 11 excluded below — all core playability (movement, portals, combat, monsters, Joy, music), the Beat 1 arc, identity/Hardcore/Workshop, collectibles/X-factor played legs, economy/giveaway, the wiki surface, and the EE 1522 fix batch.

**Excluded from the release denominator, with the record's justification:**

| Item | Placement | Justification from the record |
|---|---|---|
| Beat 2 / the dragon | Post-release | Dated deliverable 2026-12-25 in the record; exists in code only as an unsettable `dragonKilled` flag |
| F-GAME-79..82 (ExoSand XS-3..XS-6) | Post-release queue | Designed EE 1536 as slices behind XS-1/2; no launch ruling names them release content |
| F-GAME-91 (cutscenes beyond the design) | **UNRULED** | Design delivered; no build or launch ruling on file — excluded, not assumed in or out |
| Dopamine D2–D7 (inside F-GAME-88) | Post-D1 queue | Design queues them behind D1; F-GAME-88 itself stays in scope on its D1 slice |
| Five remaining monster redesigns (inside F-GAME-90) | Post-Whistler queue | Build order in MONSTER-REDESIGN-UNCANNY §4 runs them after the Whistler is judged; F-GAME-90 stays in scope on the Whistler slice |
| F-GAME-74, 75 (book visual, video tuning) | **UNRULED** | Designs delivered with two open questions each; no launch ruling |
| F-GAME-63, 65 (graphics 2027, realm readability) | **UNRULED** | Design passes still owed; no launch ruling |
| F-GAME-59 (the Aria as the 168 tune) | **UNRULED** | Candidate extracted; Will has not ratified either render; chord question (item 17) also unruled |
| F-GAME-25 (halo on the wiki) | Parked | Register state PARKED (EE 1340) — the wiki has no user-profile surface to carry it |

Excluded fixtures: 79, 80, 81, 82, 91, 74, 75, 63, 65, 59, 25 = **11**. **Release-scope denominator: 112 − 11 = 101 fixtures.** (Non-fixture rulings are not in the percentage denominator — the registries' 1,841 rows are data of record, already loaded and gateway-live, not build work.)

---

## 3. ESTIMATE — percent complete for the initial release

### (i) WRITTEN — release-scope constraints whose code exists

Code exists for: played-path PASS (36) + shipped awaiting verdict (19) + built awaiting ship (10) + partial (23 — every partial fixture has a working leg in code: gateway/backend halves, shipped fixes, built slices).

**36 + 19 + 10 + 23 = 88 → 88 / 101 = 87% WRITTEN.**
(Fully-finished-written subset, excluding partials: 65 / 101 = 64%.)

### (ii) VERIFIED — release-scope constraints at played-path PASS (the falsifiable loop's standard)

Only the 36 played-path PASS fixtures qualify — producer counts, gateway probes, and staged builds do not (claims register: 39 of 45 entries still UNVERIFIED; 3 claims have already fallen FALSE at this standard).

**36 / 101 = 36% VERIFIED.**

The gap between 87% and 36% is the story of the project right now: the code is largely written; the proof in play is not.

### Top five items standing between here and release (VERIFIED measure)

1. **Will's install + played verdicts on what's already staged.** The webroot still serves EE 1616; EE 1621 is staged over it. 19 shipped fixtures (45, 46, 54–58, 60, 62, 73, 77, 78, 83, 85–87, 89, 92, 95, F-WIKI-8) convert to PASS or FALSE only on his played verdicts — the largest single block in the gap.
2. **The EE 1522 fix batch's consumer window.** F-GAME-67..72 (Joy pulse, Penny v1 font in-game, sword damage 2, galaxy drift, popup cap, Joy waypoint lean) have been built and merge-ready since EE 1534 and still have not shipped — six fixtures stuck at the consumer gate.
3. **The paid path walked end-to-end, once.** The test grant (claim `gw-d19a8263`) stands minted and unclaimed, its key in Will's Gmail spam folder; the EIP swap that fixes mail placement is inventoried but not executed. *(EE 1651 addendum: the swap was DROPPED by Will's word and is no longer a step or a blocker — mail placement is mitigated gateway-side, see mail-mitigation-ee1651/RESULT.md; the end-to-end walk itself remains the open item.)* Until a key is claimed in play, F-GAME-45/46, the whole Hardcore cluster (54–58), and F-GAME-49's played half are all unverifiable — roughly a dozen fixtures behind one walk.
4. **The combat verdict cluster.** F-GAME-53 (Will: improved, not landed), F-GAME-61 (difficulty leg contradicted in play EE 1603), F-GAME-44 (residue: "I still get notices"), and the built responses 93/94/96/97 — two of them still REBASE-NEEDED after EE 1621. Combat is Beat 1's core loop; it does not verify until these land and are judged in play.
5. **The collectibles / X-factor played halves.** Fourteen fixtures (12–24 cluster + 15 + 48) sit at backend-PASS only, and F-GAME-15 has no client surface at all — the collection surface must exist in the client before any of them can be played, let alone passed.

**Bottom line for Will's question:** ≈ 2,025 constraints placed (≈ 184 hand-placed design constraints + 1,841 ruled registry rows); the initial release stands at **87% written, 36% verified** — and the distance between those numbers is mostly verdicts and two consumer windows, not unwritten code.
