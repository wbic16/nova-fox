# Nova Fox — Delivery Cadence Tracker

Per idea/task: **inception → built → shipped**, measured in Exocortical Epochs
(EE = floor((unix − 1795327200)/420)+1; 1 EE = 7 minutes).

- **Inception** — the EE Will stated the idea, or it entered the pipeline.
- **Built** — the EE its build report landed with tests green.
- **Shipped** — the EE it was staged for install (or, for the repo, pushed).
- **Live** — the EE Will's install step put it in front of players.
- Delays: inception→built is our build delay; built→shipped is our pipeline
  delay; shipped→live is Will's install step — measured, never counted as ours.

Machine-readable twin: `cadence-data.md` (one record per item, append-only).
Graph: `cadence-2026-12-11.png`.

Status: updated for 2026-12-11, snapshot at **EE 4093** (previous snapshot EE 3888, 2026-12-10).
Every number comes from a record (build reports, the dated note, the repo log);
a `*` marks a reconstructed inception/built, with its basis named in the Sources.

## 2026-11-26 — the table

| Item | Inception | Built | Shipped | Live | Inception→Built | Built→Shipped | Status |
|---|---|---|---|---|---|---|---|
| Sellable core (demo4) | 898* | 946 | 948 | 948 | 48 | 2 | live |
| Ladder shop (demo5) | 948 | 950 | 974 | 976 | 2 | 24 | shipped-live-unverified |
| Form editor (demo6) | 951 | 961 | 974 | 976 | 10 | 13 | shipped-live-playable |
| Portals — diagnosis + fix (demo7) | 952 | 966 | 974 | 976 | 14 | 8 | shipped-live-playable |
| Loading word trail (demo9) | 954 | 958 | 974 | 976 | 4 | 16 | shipped-live-playable |
| Gravity in subspace + wooze (demo10) | 954 | 959 | 974 | 976 | 5 | 15 | shipped-live-unverified |
| Fox Vision (demo11) | 955 | 963 | 974 | 976 | 8 | 11 | shipped-live-unverified |
| Strike hint (demo12) | 955 | 962 | 974 | 976 | 7 | 12 | shipped-live-unverified |
| Esc menu (demo13) | 955 | 976* | 987 | 1004* | 21 | 11 | shipped-live |
| In-game console (demo15) | 956 | 960 | 974 | 976 | 4 | 14 | shipped-live-playable |
| Speedrun modes (demo16) | 956 | 967 | 987 | 1004* | 11 | 20 | shipped-live |
| Test client (REST/MCP) (engine/testclient) | 958 | 976* | - | - | 18 | - | built, not shipped |
| Script inscription (integration/NARRATION.md) | 958 | 959 | - | - | 1 | - | delivered into the integration tree |
| Joy recording (35 takes) (narration-audio-joy) | 959 | 960 | 987 | 1004* | 1 | 27 | recorded; wired EE 980 |
| Banter wiring (demo17) | 959 | 966 | 987 | 1004* | 7 | 21 | shipped-live |
| Warp text (demo18) | 960 | 963 | 974 | 976 | 3 | 11 | shipped-live-unverified |
| Repo canonical home (wbic16/nova-fox@exo) | 963 | 966 | 966 | 966 | 3 | 0 | shipped |
| Scheme preference — AWEF (demo19) (demo19) | 963 | 976* | 987 | 1004* | 13 | 11 | shipped-live |
| Current ship (merge + stage, demo20) (integration -> awsbox staging) | 967 | 974 | 974 | 976 | 7 | 0 | shipped EE 974, live EE 976 |
| Idea door (dev-loop Item #1) (demo8 -> demo14 -> demo23 -> demo24) | 952 | 955 | 987 | 1004* | 3 | 32 | shipped-live |
| Narration wiring (Joy script + Voice 1) (demo22) | 976* | 980 | 987 | 1004* | 4 | 7 | shipped-live |
| Everything ship (demo24) (integration -> awsbox staging) | 979 | 987 | 987 | 1004* | 8 | 0 | shipped-staged EE 987; live EE 1004 inferred |
| Item #1 harness completion (demo25/demo27) (demo25 -> demo27) | 980 | 992 | - | - | 12 | - | built |
| AWEF canonical mapping fix (demo26) | 990* | 995 | 995 | 1004* | 5 | 0 | shipped-live |
| GTM snippet (fox.phext.io) (demo26 index head) | 1001* | 1002 | 1002 | - | 1 | 0 | built + staged on awsbox, NOT live |
| Phone fix (console touch + tune entry + layout) (demo27 (from demo26)) | 998* | - | - | - | - | - | in flight at snapshot |
| EE 995 feedback batch (11 orders) (demo28) | 1004 | - | - | - | - | - | in flight at snapshot |

## Day summary (EE 1009 snapshot)

- **Items tracked: 27** — 25 built, 22 shipped.
- **Median inception→built: 7 EE** (n=25). At the EE 969 snapshot
  the median was 5 EE (n=15). The rise to 7 EE is a composition effect,
  not a slowdown: long-cycle items that were still in flight at EE 969 have
  since entered the built set (Esc menu 21 EE, test client 18 EE, scheme
  preference 13 EE, Item #1 harness 12 EE), while every item both incepted
  and built inside today's window ran 1–5 EE (GTM 1, narration wiring 4,
  AWEF fix 5, idea door 3).
- **Median inception→shipped: 20 EE** (n=22). At EE 969 this was
  not yet meaningful (n=2: 50 EE and 3 EE). Now, with the EE 974 and EE 987
  ships landed, the day's median ship delay is 20 EE (≈140 minutes).
- **Trend vs the EE 969 baseline:** shipping unblocked — 2 shipped at EE 969
  → 22 shipped at EE 1009. The remaining delay is concentrated in
  built→shipped batching and the staged→live install step, not in building.
- **Shipped→live:** EE 974 ship staged→live 2 EE (live-verified by the
  EE 976–978 feature audit); EE 987 ship + EE 995 AWEF fix staged→live
  17 EE / 9 EE (Will installed demo26 at ~EE 1004, inferred from his
  "EE 995 feedback" header at 21:07 CST — hash verification owed at next ship).
- **In flight at snapshot:** phone fix (demo27, inception EE 998*) and the
  EE 995 feedback batch (demo28, inception EE 1004). GTM (EE 1002) is built
  and staged, awaiting Will's sudo install — not live.

## Delay ledger — 2026-11-26, ranked by EE cost

1. **Ship batching — 124 EE aggregate built→shipped wait on the EE 974
   ship alone** (10 items; largest single wait: ladder shop, built EE 950 →
   shipped EE 974 = 24 EE). Features merge into one integration tree and ship
   as one batch, so every finished build waits for the batch. Across the whole
   day the batching pattern, plus the staged→live install wait (17 EE on the
   EE 987 staging), remains the dominant delay — a pipeline-shape cost, not
   a build cost.
2. **Idea door test loop — 35 EE inception→shipped (952 → 987), the day's
   largest single-item delay.** Its own feature legs passed early (focused
   probe 14/0 at EE 961), but the item cycled: TEST failure EE 955, five
   consecutive e2e deferrals EE 961–966 on hatch-cell contention (sibling
   suites saturating a shared CDP port / 1.5-CPU cell), a second TEST failure
   EE 972, and a 4th TEST failure EE 991 in its dev-loop lineage — while the
   feature itself shipped inside demo24 at EE 987, probe-verified 32/0.
3. **Hatch e2e contention — 13 EE on the portal fix (EE 969 ledger, stands).**
   Nine full-suite attempts defeated by sibling builds on the hatch cell;
   direct cause of the 16:43 rule (hatch not trusted; execution on the ranch)
   and of Will's 18:16 rule (e2e only via ranch Jenkins).
4. **Silent first attempts, recovered — 10 EE on the form editor (stands).**
5. **Execution-risk gate — ≥2 EE (stands):** the EE 974 ship blocked at
   Stage 0 (EE 967), Will's go-ahead EE 968, staging discarded and re-done;
   the same gate class re-appeared on the GTM leg (approval EE 1002).

## Optimizations enacted

- **EE 983 (everything ship):** e2e gate queue moved to ranch Jenkins
  (job `nova-fox-e2e`, private CDP ports 9381+) — no direct e2e after
  Will's 18:16 rule; the contention class in ledger items 2–3 is closed
  at the source for future ships.
- **Private CDP ports as builder default:** demo25 port 9385, demo26 scheme
  9393, demo27 9393 — the shared-port 9335 collision root-caused at EE 961
  (DEV-LOOP-LOG) no longer recurs in new trees.
- **This pass (EE 1009): the cadence graph generator is now data-driven** —
  `make_graph.py` parses `cadence-data.md` instead of carrying a hard-coded
  row list. The EE 969 graph needed two hand-fix commits (EE 969–970);
  regeneration is now one command with no hand edits, shrinking every
  future daily pass.
- **Ruling needed (one line):** staged→live is Will's sudo install step —
  17 EE on the EE 987 staging today; a standing install authority (or a
  fixed install cadence) would remove the day's largest remaining
  pipeline wait.

## Sources

Built/shipped stamps: ECONOMY-BUILD-REPORT (946), LADDER-BUILD-REPORT (950),
FORM-EDITOR-REPORT (961), PORTAL-DIAGNOSIS (953) + PORTAL-FIX-REPORT (966),
LOADING-TRAIL-REPORT (958), GRAVITY-SUBSPACE-REPORT (959), FOX-VISION-REPORT
(963), STRIKE-HINT-REPORT (962), CONSOLE-REPORT (960), SPEEDRUN-REPORT (967),
SCRIPT-INSCRIPTION-REPORT (959), RECORDING-REPORT (960), BANTER-REPORT (966),
WARP-TEXT-REPORT (963), GITHUB-HOME-REPORT (966), SHIP-REPORT (EE 974),
FEATURE-AUDIT + FEATURE-STATUS (EE 976–978), NARRATION-WIRING-REPORT (EE 980),
EVERYTHING-SHIP-REPORT (EE 987), AWEF-FIX-REPORT (EE 995), DEV-LOOP-LOG
(EE 952–991), git log on exo (demo25 6420f87, demo27 630cf54, GTM e0054be).
Inceptions: Will's statement times in the 2026-11-26 dated note and session
record, converted by the EE formula. Live EE 1004 is inferred from Will's
"EE 995 feedback" header (dated note, 21:07 CST) and marked `*` in the data.
\* Reconstructed built stamps: Esc menu and test client carry no EE stamp in
their own reports; EE 976* is the FEATURE-AUDIT verification date (EE 976–978).
AWEF fix inception 990* is computed from Will's ruling time, 19:25 CST.
Phone-fix inception 998* is computed from the playtest time, ~20:21 CST.

## 2026-11-27 — the table

| Item | Inception | Built | Deploy-ready (staged) | Live | Inception→Built | Built→Deploy-ready | Status |
|---|---|---|---|---|---|---|---|
| EE 995 feedback batch (11 orders) (demo29) | 1004 | 1023 | 1023 | - | 19 | 0 | shipped-staged, superseded by demo30 |
| Phone fix (demo28 → demo30) | 998* | 1032 | 1032 | - | 34 | 0 | shipped-staged, hash-verified |
| EE 1023 feedback batch (demo31) | 1024* | 1034 | 1034 | - | 10 | 0 | shipped-staged, hash-verified |
| Full/Lite packaging (demo32) | 1009* | 1037 | 1037 | - | 28 | 0 | shipped-staged |
| EE 1034 feedback batch — gate 1 of 2 (demo34) | 1036* | 1046 | 1046 | - | 10 | 0 | shipped-staged, assets verified |
| EE 1037 feedback batch — gate 2 of 2 (demo35 → demo40) | 1037* | 1051 | 1073 | - | 14 | 22 | shipped-staged; landed EE 1076 after name-collision hold |
| Build 42 producer set (P-1..P-6, S-1..S-3) | 1087 | 1118* | 1198 | 1206* | 31 | 80 | shipped-staged in demo66 |
| Build 42 composition (demo55 → demo65 → demo66) | 1094 | 1179 | 1198 | 1206* | 85 | 19 | shipped-staged, hash-verified both ends |
| F-1/F-2 Libby playtest fixes (demo59 → demo66) | 1129 | 1136 | — | 1206* | 7 | — | **FALSE-READY — reopened (see below)** |
| Build 42 launch set (T-3, W-1..W-5, MP-1, gdial, T-2) | 1136* | 1172* | 1198 | 1206* | 36 | 26 | shipped-staged in demo66 |
| Item #6 — The Cinder Husk (demo67 → demo68) | 1200 | 1203 | 1207 | - | 3 | 4 | shipped-staged, awaiting Will's install |
| Play 1 feedback batch | 1206 | - | - | - | - | - | in flight — requirements window open |

## Day summary (EE 1214 snapshot)

- **Items tracked: 37** — 36 built, 32 deploy-ready (staged, hash-verified where the record names hashes).
- **Median inception→built: 8 EE** (n=36). Previous day (EE 1009): 7 EE (n=25).
- **Median inception→deploy-ready: 21 EE** (n=32). Previous day: 20 EE (n=22, as inception→shipped).
- **Trend:** medians are flat (+1 EE each) while throughput tripled — four feedback batches shipped-staged overnight (EE 1023/1032/1034/1037/1046/1073) and the whole build-42 set landed in one day. Same-day items ran fast: Cinder Husk 3 EE to build / 7 EE to deploy-ready; EE 1023 and EE 1034 batches 10 EE to build. The long tails are composition items (build 42 composition 85 EE inception→built spans its own definition at EE 1094 through the full producer stack).
- **FALSE-READY (plainly):** the F-1/F-2 fixes were staged as deploy-ready in demo66 at EE 1198, and Will's Play 1 (EE 1216, 2026-11-27 21:24 CST) hit the same F-2 defect class on that build — "inverted gravity dropped me into The Nothing just like Libby." Per the measurement rule the EE 1198 ready stamp is **false** for F-1/F-2: the row is reopened above, its shipped stamp is removed from the data, and its delay counts from EE 1129 until a build carrying a working F-2 fix is truly deploy-ready. Retrospective note: demo26 (staged EE 995) likewise failed Will's phone playtest ("DOA on phone") — that failure is what incepted the phone fix (EE 998), which closed it at EE 1032.
- **In flight at snapshot:** Play 1 feedback batch (inception EE 1206, requirements window open, dispatch held by Will's window rule).

## Delay ledger — 2026-11-27, ranked by EE cost

1. **Build-42 batching + ruling wait — 80 EE built→deploy-ready on the producer set** (built EE 1118 → staged EE 1198). Producers finished by late morning; the set waited on consumer composition (complete EE 1179) and on Will's stamp direction (19:35 CST), with the F-1/F-2 contracts and gravity-dial rulings deferred to playtest by Will's own order. Largest single delay cause of the day.
2. **EE 1037 batch ship hold — 22 EE built→deploy-ready** (built EE 1051 → stamp EE 1073, landed EE 1076): `builds/demo35` name collision with the dev loop's live tree held the ship; the tree landed as demo40.
3. **Phone-fix seed chain — 34 EE inception→built** (EE 998 → 1032): the fix waited on and rebased onto demo29 under the "first to ship gets the cake" ruling, after the demo27→demo28 renumber.
4. **Name collisions, recurring class:** demo35 hold (above), demo62 taken by MP-1's producer landing mid-composition (series renamed demo63), and untracked demo63/demo65 copies blocking this pass's fast-forward on the hub (preserved to `~/nf-untracked-preserve-2026-11-27/`, FF then clean).

## Optimizations enacted

- **EE 1214 (this pass): `cadence/check-names.sh` added and committed** — a one-command preflight that fails if a proposed `builds/demoNN` name is taken in the tracked tree or as an untracked hub worktree. Builder/consumer dispatch now checks the name before work starts, closing the collision class in ledger item 4 at the source (demo35 hold, demo62→demo63 rename, today's blocked FF were all the same defect).
- **Hub FF hygiene:** untracked pre-landing copies preserved aside (never deleted) before fast-forward — the cadence clone now sits exactly on origin/exo.
- **Ruling needed (one line):** F-1/F-2 contracts + the gravity-dial nuance are Will's rulings, now informed by Play 1 — a working F-2 fix cannot be marked deploy-ready until those contracts are ruled.

## Sources

PHONE-FIX-REPORT; FEEDBACK-995/1023/1034/1037-REPORTs; DEMO32-REPORT; REQUIREMENTS-EE1087-BATCH; F-PRODUCER-REPORT; FEEDBACK-LIBBY-EE1132; FEEDBACK-PLAY1-EE1206; CLOSEOUT-42; LAUNCH-TRIAGE-EE1136; FEATURE-STATUS (hub repo, EE 1198 ship record); DEV-LOOP-LOG (~/workspace/nova-fox-restructure); git log on exo (demo40 754fdf0, demo66 2c7f826, demo68 6931bc2). Reconstructed stamps (`*`) are computed from stated CST times by the EE formula, as named per row in `cadence-data.md`.

## 2026-11-28 — the table

| Item | Inception | Built | Deploy-ready (staged) | Live | Inception→Built | Built→Deploy-ready | Status |
|---|---|---|---|---|---|---|---|
| Play 1 feedback batch (Build 42 Attempt 2) (demo69) | 1206 | 1273 | 1273 | - | 67 | 0 | shipped-staged |
| Playtest-fix ship — Grok demo69 playtest fixes (demo71) | 1282* | 1290 | 1306 | - | 8 | 16 | shipped-staged |
| World geometry batch (F-GAME-7/8/9) (demo72) | 1245* | 1315 | 1319 | 1323 | 70 | 4 | shipped, live on read-back |
| Music Wiring MW-1..MW-4 (demo73) | 1322 | 1330 | 1333 | - | 8 | 3 | shipped-staged |
| EE 1338 ruling batch + collectibles + X-factor surfaces (demo73) | 1338 | 1351 | 1361 | - | 13 | 10 | shipped-staged |
| F-1/F-2 Libby playtest fixes (demo59 → demo66 → demo73) | 1129 | 1340 | 1361 | - | 211 | 21 | **was FALSE-READY at EE 1198 — truly deploy-ready EE 1361** |
| Monster movement tuning v2 + THE FLICKER (demo77) | 1364 | 1369 | 1390 | - | 5 | 21 | shipped-staged |
| Portal 168 Workshop + #24 harness hardening (demo80) | 1392 | 1401 | 1405 | - | 9 | 4 | shipped-staged |
| THE BRACEHOLD (demo81) | 1408 | 1411 | 1414 | - | 3 | 3 | shipped-staged, hash-verified |
| crossHomeToNova logging instrumentation (demo82) | 1416 | 1418 | - | - | 2 | - | built, in flight |
| EE 1405 playtest feedback batch (F-GAME-50..53) | 1416 | - | - | - | - | - | in flight — requirements window open |

## Day summary (EE 1419 snapshot)

- **Items tracked: 46** — 45 built, 41 deploy-ready (staged, hash-verified where the record names hashes).
- **Median inception→built: 8 EE** (n=45). Previous day (EE 1214): 8 EE (n=36).
- **Median inception→deploy-ready: 23 EE** (n=41). Previous day: 21 EE (n=32).
- **Trend:** medians flat-to-slightly-up on composition, while the day shipped eight times (EE 1273, 1306, 1319, 1333, 1361, 1390, 1405, 1414 — roughly one ship per 18 EE of wall-clock across the snapshot window). Same-day items were fast: Bracehold 3 EE to build / 6 EE to deploy-ready; Workshop+#24 9/13 EE; Music Wiring 8/11 EE. The medians are held up by three long-tail items closing today (Play 1 batch 67 EE, world-geometry 70 EE queue wait, F-1/F-2 232 EE cumulative) — all inception-stamped before today.
- **F-1/F-2 FALSE-READY — closed plainly:** the EE 1198 ready stamp was false (Play 1, EE 1216). The correction contract was ruled EE 1338, produced EE 1340, and the item is **truly deploy-ready at EE 1361** in the demo73 stack; its delay is counted 1129 → 1361 = 232 EE, not 1129 → 1198.
- **Install-layer note (not a game-build false-ready):** the EE 1361 staging's install.sh installed only index.html (F-GAME-40, found EE 1363); install.sh was extended the same day and the slot verified PASS in played form EE 1364, with staged game hashes unchanged.
- **In flight at snapshot:** crossHomeToNova instrumentation (demo82, built EE 1418) and the EE 1405 playtest feedback batch (F-GAME-50..53, requirements window open).

## Delay ledger — 2026-11-28, ranked by EE cost

1. **F-1/F-2 cumulative delay — 232 EE inception→deploy-ready (1129 → 1361), the largest single-item delay on the books.** The false-ready at EE 1198 plus the wait for Will's correction-contract ruling (EE 1338) dominate; today's own segment was 1338 → 1361 = 23 EE (producer + stack landing + two re-gates).
2. **Play 1 / Attempt 2 gate chain — 67 EE inception→shipped (1206 → 1273); ~59 EE of it after the EE 1214 snapshot.** Jenkins #37–#40 cycled 250/9, 240/19, 253/6, 253/6; acceptance fixtures ran stdout-only with zero persisted verdicts (EE 1266–1272), so the gate could not close on them; Grok Packet 4 stayed at explicit zero throughout.
3. **Harness flake re-gates, recurring class — 21 EE built→deploy-ready on demo77 alone (1369 → 1390)** (touch/flip cascade + ladder trio, both harness artifacts), plus the demo80 Jenkins #72 CDP abort re-gate (4 EE built→shipped) and the demo73 stack's wrong-tree gate #54 + Lite PART_NAMES defect + ladder re-gate (~10 EE built→shipped). Same defect class, four ships in one day.
4. **World-geometry queue wait — 70 EE inception→built (1245 → 1315), almost none of it build time.** F-GAME-7/8/9 sat front-of-line from EE 1245 behind Attempt 2, the Grok playtest gate, and the playtest-fix ship; the producers themselves ran EE 1313–1315 and shipped 4 EE later. A pipeline-ordering cost.

## Optimizations enacted

- **EE 1419 (this pass): `cadence/GATE-RULES.md` added and committed** — three consumer-gate defaults closing ledger items 2–3 at the source: (1) the flake rule (one identical re-run confirms a diagnosed harness flake; gate passes on substance — no third/fourth re-proof, as was done by hand at EE 1290/1333/1360/1388); (2) fixture verdicts must persist to files before the gate opens — stdout-only counts as not run; (3) gate-tree HEAD check before any Jenkins trigger (born from #54 gating the wrong tree).
- **Ruling needed:** none new today. Will's install of the EE 1414 staging remains his step and is not counted in the metric.

## Sources

DEV-LOOP-LOG (~/workspace/nova-fox-restructure): Attempt 2 EE 1222–1274, demo71 ship EE 1306, world-geo EE 1313–1323, music wiring EE 1322–1334, EE 1338 ruling batch EE 1338–1362, F-GAME-40 EE 1363–1364, tuning/Flicker EE 1364–1391, Workshop/#24 EE 1392–1407, Bracehold EE 1408–1415, demo82 EE 1416–1418; git log on exo (d53e173, 1742cbf, e12f0bf, 0cd784f, ebd9b62, a253445, f753cdc, 500eb1d, c8e7068); ~/memory/2026-11-28.md statement times. Reconstructed stamps (`*`) are computed from stated CST times by the EE formula, as named per row in `cadence-data.md`.

## 2026-11-29 — the table

| Item | Inception | Built | Deploy-ready (staged) | Live | Inception→Built | Built→Deploy-ready | Status |
|---|---|---|---|---|---|---|---|
| crossHomeToNova logging instrumentation (demo82) | 1416 | 1418 | 1427 | - | 2 | 9 | shipped-staged |
| EE 1405 playtest batch F-GAME-50/51/52 (demo86) | 1416 | 1429 | 1440 | - | 13 | 11 | shipped-staged |
| THE UNDERCUT (demo85 → demo86) | 1429 | 1432 | 1440 | - | 3 | 8 | shipped-staged |
| PLAYER IDENTITY F-GAME-45/46/54–58 (demo87 → demo91) | 1372 | 1443 | 1458 | - | 71 | 15 | shipped-staged |
| EE 1427 playtest batch F-GAME-60/61/62/44 + harness (demo88–91) | 1440 | 1454 | 1458 | - | 14 | 4 | shipped-staged |
| THE STRATUM (demo92) | 1460 | 1463 | 1467 | - | 3 | 4 | shipped-staged |
| crossHomeToNova follow-up (demo93) | 1469 | 1474 | 1477 | - | 5 | 3 | shipped-staged |
| THE THICKET (demo94) | 1480 | 1482 | 1487 | - | 2 | 5 | shipped-staged |
| classifyStroke seam fix (demo95) | 1489 | 1491 | 1494 | - | 2 | 3 | shipped-staged |
| THE WITHE (demo96) | 1496 | 1498 | 1504 | - | 2 | 6 | shipped-staged |
| THE BLOOM (demo97) | 1506 | 1508 | 1513 | - | 2 | 5 | shipped-staged |
| THE REACH (demo98) | 1515 | 1517 | 1522 | - | 2 | 5 | shipped-staged |
| THE PALE (demo99) | 1523 | 1525 | 1532 | - | 2 | 7 | shipped-staged |
| THE PILLAR (demo100 → demo107) | 1534 | 1536 | 1562 | - | 2 | 26 | shipped-staged |
| F-GAME-85/86 voice cues (demo104 → demo107) | 1551 | 1553 | 1562 | - | 2 | 9 | shipped-staged |
| F-GAME-83 attack halving (demo104 → demo107) | 1551 | 1554 | 1562 | - | 3 | 8 | shipped-staged |
| F-GAME-87 Joy hum (demo106 → demo111) | 1551 | 1557 | 1578 | - | 6 | 21 | shipped-staged |
| Quest Givers S1 — Seren (demo112 → demo114) | 1555 | 1578 | 1581 | - | 23 | 3 | shipped-staged |
| THE MESA (demo116 → demo124) | 1583 | 1587 | 1598 | - | 4 | 11 | shipped-staged |
| F-GAME-88 D1 dopamine readout (demo115 → demo124) | 1586 | 1587 | 1598 | - | 1 | 11 | shipped-staged |
| F-GAME-77 XS-1 ExoSand (demo117 → demo124) | 1588 | 1590 | 1598 | - | 2 | 8 | shipped-staged |
| F-GAME-90 Whistler slice 1 (demo119 → demo126) | 1589 | 1591 | 1603 | - | 2 | 12 | shipped-staged |
| XS-2 F-GAME-78/89 (demo118 → demo126) | 1588 | 1592 | 1603 | - | 4 | 11 | shipped-staged |
| THE MOSS (demo127 → demo131) | 1606 | 1610 | 1616 | - | 4 | 6 | shipped-staged |
| ExoSand PRESENCE FIX (demo127 → demo131) | 1609 | 1611 | 1616 | - | 2 | 5 | shipped-staged |
| F-GAME-45 FIX (demo129 → demo131) | 1443 | 1612 | 1616 | - | 169 | 4 | shipped-staged |
| F-GAME-92 hum bound (demo128 → demo135) | 1610 | 1612 | 1621 | - | 2 | 9 | shipped-staged |
| F-GAME-95 strike animation (demo128 → demo135) | 1610 | 1610 | 1621 | - | 0 | 11 | shipped-staged |
| F-GAME-53 (combat fun, played-verdict fixture) | 1416 | - | - | - | - | - | OPEN — verdict EE 1616 spawned F-GAME-97 |
| F-GAME-93 / F-GAME-94 (demo136 / demo137) | 1610 | 1610 | - | - | 0 | - | built, rebased EE 1622–1624, MR pending |
| F-GAME-96 / F-GAME-97 (demo130 / demo132) | 1613 / 1616 | 1613 / 1616 | - | - | 0 | - | built, REBASE-NEEDED open |
| Portal Integration Slice 1 (demo133) | 1617 | 1619 | - | - | 2 | - | built, MR pending (not in EE 1618 queue) |
| Modularization Step 1 — music.js (demo138) | 1622 | 1625 | - | - | 3 | - | built, MR pending |
| Quest Givers S2–S10 (F-GAME-84) | 1555 | - | - | - | - | - | branches built, no MR recorded |

## Day summary (EE 1625 snapshot)

- **Items tracked: 80** — 78 built, 69 deploy-ready (staged, hash-verified where the record names hashes).
- **Median inception→built: 4.5 EE** (n=78). Previous day (EE 1419): 8 EE (n=45).
- **Median inception→deploy-ready: 18 EE** (n=69). Previous day: 23 EE (n=41).
- **Trend:** both medians improved on the biggest ship day on record — 18 consumer ship events (EE 1427, 1440, 1458, 1467, 1477, 1487, 1494, 1504, 1513, 1522, 1532, 1562, 1578, 1581, 1598, 1603, 1616, 1621), 28 items deploy-ready in one day. Same-day loop items ran 0–4 EE inception→built almost without exception (eight monsters: UNDERCUT 3, STRATUM 3, THICKET 2, WITHE 2, BLOOM 2, REACH 2, PALE 2, PILLAR 2, MESA 4, MOSS 4). The medians are held up only by long-tail corrections closing today (F-GAME-45 fix 169 EE to built counted from its original EE 1443 claim; PLAYER IDENTITY 71 EE from its EE 1372 claim; Quest Givers S1 23 EE, 21 of it the cast-list wait).
- **FALSE-READY (plainly):** F-GAME-45 (your account on the board) was counted deploy-ready in the EE 1458 PLAYER IDENTITY ship; at EE 1611 Will's verdict ("no, I don't see my user account anywhere") entered claims-register entry 19 FALSE. Per the measurement rule its delay counts from the original claim EE 1443 to truly deploy-ready EE 1616 in demo131 = **173 EE**. Two played-path defects of the same family, named plainly but not reclassifying their whole ships: the F-GAME-87 hum shipped EE 1578 was unbounded in play (looping note sequence after the first boss, diagnosed EE 1611) — its bounding fix F-GAME-92 is deploy-ready EE 1621; and the ExoSand presence shipped EE 1598/1603 read as "no exo sand to speak of" in Will's EE 1603 played verdict — the PRESENCE FIX is deploy-ready EE 1616, staged unverified-in-play under the falsifiable-loop rule adopted EE 1609.
- **F-GAME-53 did not close:** it is a played-verdict fixture, not a build item; F-GAME-50/51/52 shipped EE 1440 and closed EE 1441, and F-GAME-53's EE 1616 verdict spawned F-GAME-97 (threat presentation), itself built EE 1616 and REBASE-NEEDED at snapshot.
- **In flight at snapshot:** F-GAME-93/94 (built EE 1610, rebased EE 1622–1624, MR pending), F-GAME-96/97 (built, REBASE-NEEDED), Portal Slice 1 (built EE 1619, MR pending), Modularization Step 1 (built EE 1625, MR pending), Quest Givers S2–S10 (branches built, no MR), F-GAME-53 (open fixture).

## Delay ledger — 2026-11-29, ranked by EE cost

1. **E2E harness-premise flakes — the day's dominant cause, ≈71 EE of built→deploy-ready delay across seven ships, zero of it a producer feature defect.** Largest single item: **THE PILLAR — 26 EE built→shipped (1536 → 1562)**: four failed Jenkins TEST runs (#108 fox-vision, #109 menu pair, #110 strike+fox-vision, #111 the menu pin itself raced because pin and check ran as separate evaluates), three harness rebuild trees (demo101/102/103), then a fifth failure at the consumer gate (#113, a deterministic narration-count harness regression — 25 expected vs 27 embedded) and a fourth rebuild (demo107). Runner-up: **F-GAME-87 — 21 EE (1557 → 1578)**, three consecutive consumer gate failures (#115 narration count + slope, #116 slope-probe hp-attrition, #117 console-close frame-pace), each charged by the log to the consumer build's harness state. Plus crossHomeToNova 9 EE (two gate failures, #77/#78), THE PALE 4 EE (#106), THE WITHE 3 EE (#99), THE THICKET 3 EE (#94), and the MESA batch 5 EE (stale harness expectation asserting the pre-D1 extras-gating F-GAME-88 deliberately removed).
2. **F-GAME-45 false-ready — 173 EE cumulative inception→deploy-ready (1443 → 1616)**, the largest single-item delay on the books after F-1/F-2 (232 EE). Today's own segment was short (verdict EE 1611 → fix built EE 1612 → deploy-ready EE 1616); the cost was accrued while the item sat counted-ready from EE 1458.
3. **Merge-anchor collisions / REBASE-NEEDED queue — F-GAME-92 waited 9 EE built→shipped (1612 → 1621)** on a test3.mjs import-line collision with the PRESENCE delta, and at snapshot F-GAME-96/97 sit REBASE-NEEDED on the same class of single-line anchors (world.js hitsTaken, game3.js stance-lean) against F-GAME-95's delta; F-GAME-93/94 cleared their rebases EE 1622–1624 and wait on the consumer.
4. **Quest Givers S1 cast-list wait — 21 of its 23 EE inception→built** was waiting on the Emi Prime giver list / producer slot, not build time (producer ran EE 1576–1578, ship 3 EE later).

## Optimizations enacted

- **EE 1625 (this pass): `cadence/GATE-RULES.md` gains rules 4–5, closing ledger item 1 at the source:** (4) the **single-evaluate premise pin** — any e2e check asserting on asynchronously-mutated state must pin its premise and read it in the SAME synchronous evaluate, with a detail string; a gate failure on an unpinned check is charged to the harness and the pin build goes FIRST, before any re-gate (born EE 1550: the PILLAR's EE 1548–1549 pin failed precisely because pin and check were separate evaluates; the diagnose→rebuild→re-fail cycle cost three trees and ~13 EE on that item alone); (5) **expectations derived, not hard-coded** — counts the harness asserts (narration beats, check totals) must be read from the tree under test, never a literal (the 25-vs-27 and 27-vs-28 narration literals failed gates at EE 1555–1558 and EE 1563–1566 on correct trees).
- **EE 1625 (this pass): the cadence pass itself moves to a standing hub worktree (`~/nf-cadence-wt` on exo)** — the main `~/nf-repo` clone was found on a producer branch (`ee1613-recoil-aggression`) with untracked demo trees, the same blocked-FF class as EE 1214's ledger; the cadence clone now fast-forwards independently and producer work is never preserved-aside or disturbed by this pass.
- **Ruling needed:** none new today. Will's install of the EE 1621 staging remains his step and is not counted in the metric.

## Sources

DEV-LOOP-LOG (~/workspace/nova-fox-restructure), EE 1416–1625 entries as cited per row in `cadence-data.md` (full extraction: ~/workspace/nova-fox-cadence-2026-11-29/extract.md); git log on exo (d115c74, cb394e9, b313975, 8b14131, bbd9f32, b658c76, 22f0e0a, 8d9d5c8, 97d43ad, ffa651f, 5636c50, 33aeda0, dd3e97f, 6e27118, e0d4a67, 4cb8b3a stamps); ~/memory/2026-11-29.md statement times. No reconstructed (`*`) stamps were needed today — every EE above is carried in a log heading or computed from a stated CST time named in its row's source.

## 2026-11-30 — the table (EE 1625 → EE 1830)

| Item | Inception | Built | Shipped | Live | Inception→Built | Built→Shipped | Status |
|---|---|---|---|---|---|---|---|
| F-GAME-93 F1 aggro diagnostic (demo129→demo136→demo141) | 1610 | 1610 | 1630 | - | 0 | 20 | shipped-staged EE 1630 |
| F-GAME-94 HP bars (demo128→demo137→demo141) | 1610 | 1610 | 1630 | - | 0 | 20 | shipped-staged EE 1630 |
| F-GAME-96 recoil + aggression (demo130→demo139→demo141) | 1613 | 1613 | 1630 | - | 0 | 17 | shipped-staged EE 1630 |
| F-GAME-97 threat presentation (demo132→demo140→demo141) | 1616 | 1616 | 1630 | - | 0 | 14 | shipped-staged EE 1630 |
| Modularization Step 1 — music.js (demo138→demo141) | 1622 | 1625 | 1630 | - | 3 | 5 | shipped-staged EE 1630 |
| Portal Integration Slice 1 — F-GAME-52 (demo133→demo142→demo148) | 1617 | 1619 | 1648 | - | 2 | 29 | shipped-staged EE 1648 |
| F-GAME-98 license-key dialog (demo136→demo146→demo148) | 1624 | 1627 | 1648 | - | 3 | 21 | shipped-staged EE 1648 |
| F-GAME-105 dance emote (demo144→demo153) | 1635 | 1640 | 1654 | - | 5 | 14 | shipped-staged EE 1654 |
| ExoSand micro-opt + grains (demo149→demo154) | 1648 | 1653 | 1659 | - | 5 | 6 | shipped-staged EE 1659 |
| Atmosphere stack F-GAME-110/111/112 (demo150/151/152→demo154) | 1649 | 1650 | 1659 | - | 1 | 9 | shipped-staged EE 1659 |
| Historic variants menu F-GAME-113 (demo150→demo154) | 1649 | 1654 | 1659 | - | 5 | 5 | shipped-staged EE 1659 |
| Telemetry emitter F-GAME-115..118 (demo153→demo156) | 1652 | 1653 | 1665 | - | 1 | 12 | shipped-staged EE 1665 |
| F-GAME-119 mobile presentation (demo155→demo156) | 1656 | 1662 | 1665 | - | 6 | 3 | shipped-staged EE 1665 |
| Historic-variants registry regen, pin 1659 (demo157→demo158) | 1677 | 1680 | 1685 | - | 3 | 5 | shipped-staged EE 1685, sha256 both ends |
| The Captain, F-GAME-90 slice 2 (demo159→demo160) | 1688 | 1691 | 1702 | - | 3 | 11 | shipped-staged EE 1702 |
| Variants trim, F-GAME-113 (demo161→demo162) | 1694* | 1698 | 1705 | - | 4 | 7 | shipped-staged EE 1705 |
| The Honeybear, F-GAME-90 slice 3 (demo163→demo164) | 1708 | 1712 | 1717 | - | 4 | 5 | shipped-staged EE 1717 |
| F-GAME-120 standing rift (demo165→demo166) | 1719 | 1723 | 1728 | - | 4 | 5 | shipped-staged EE 1728 |
| F-GAME-119 landscape + grid (demo167→demo168) | 1725* | 1731 | 1734 | - | 6 | 3 | shipped-staged EE 1734 |
| The Long-Ears, F-GAME-90 slice 4 (demo169→demo170) | 1730 | 1738 | 1743 | - | 8 | 5 | shipped-staged EE 1743 |
| F-GAME-114 guardian never enters the wall (demo171→demo172) | 1745 | 1752 | 1757 | - | 7 | 5 | shipped-staged EE 1757 |
| The Prince, F-GAME-90 slice 5 (demo173→demo174) | 1759 | 1763 | 1768 | - | 4 | 5 | shipped-staged EE 1768 |
| Prince ear-flick trigger (demo175→demo176) | 1770 | 1774 | 1779 | - | 4 | 5 | shipped-staged EE 1779 |
| The Bouncer, F-GAME-90 §4 (demo177→demo178) | 1781 | 1787 | 1792 | - | 6 | 5 | shipped-staged EE 1792 |
| The Small One, F-GAME-90 §4 (demo179→demo180) | 1794 | 1802 | 1809 | - | 8 | 7 | shipped-staged EE 1809 (exo head stamp) |

## Day summary (EE 1830 snapshot)

- **Items tracked: 99** — 97 built, 94 deploy-ready (staged; hash-verified where the record names hashes, e.g. EE 1685 full 9868f4c2 both ends).
- **Median inception→built: 4 EE** (n=97). Previous day (EE 1625): 4.5 EE (n=78).
- **Median inception→deploy-ready: 14 EE** (n=94). Previous day: 18 EE (n=69). Baseline EE 1420: 23 EE.
- **Trend:** both medians improved again on a 17-ship day (EE 1630, 1648, 1654, 1659, 1665, 1685, 1702, 1705, 1717, 1728, 1734, 1743, 1757, 1768, 1779, 1792, 1809 — the last is the current exo head stamp, demo180). Same-day loop items ran 0–8 EE inception→built; every Nov-30 monster/engine item shipped 3–15 EE after inception except the two rebase-stack items carried from Nov 29.
- **FALSE-READY:** none new today. No build declared deploy-ready in this window was shown to fail on install or in live play in the day's records. (Will's EE 1652 played verdict on the EE 1648 ship spawned F-GAME-114 as a new fix item — a defect in the guardian's pre-existing wall behaviour, not a failure of the EE 1648 ship's own contents; it is tracked as its own row, shipped EE 1757.)
- **In flight at snapshot:** Quest Givers S2–S10 (branches built, no MR, in the ion-cannon re-land queue), F-GAME-53 (open played-verdict fixture). **The dev loop itself is idle:** HARVEST+CHOOSE has returned NO CHOOSABLE ITEM every tick EE 1812–1830 (monster §4 build order complete, player-idea stream empty, engine yields no concrete remainder).

## Delay ledger — 2026-11-30, ranked by EE cost

1. **REBASE-NEEDED stacking on test3.mjs anchors — the day's largest counted cause: Portal Slice 1 (F-GAME-52), 31 EE inception→deploy-ready (1617 → 1648), 29 EE of it built→shipped.** Three rebases (EE 1631–1632, EE 1633–1635 landed-clean-but-gate-failed, EE 1638–1640), two failed consumer gates (Jenkins #128 2 new names, #129 263/2, same names), a stacked F-GAME-98 rebase behind it (F-GAME-98 itself: 24 EE inception→deploy-ready, 1624 → 1648), and a door-harness fix (EE 1642–1645) for a harness/game contract break F-GAME-52 itself introduced. The EE 1630 partial ship (F-GAME-93/94/96/97 + Modularization, 14–20 EE built→shipped each) is the same cause one step earlier.
2. **Latent queue wait (not counted in any row's inception): F-GAME-114 — Will's played verdict EE 1652 → harvest EE 1745 = 93 EE** sitting in the queue while the monster stream ran ahead of it. Its counted cycle was fast once chosen (1745 → 1757, 12 EE). This is a queue-ordering cost, named here so it does not hide inside a fast row.
3. **Gate flakes charged to the harness/host, ≈15 EE aggregate:** The Captain blocked at Jenkins #138 (EE 1693–1695, 264/1 'guardian encounter again' timeout), diagnosis to EE 1700 confirming harness-environmental (verdict b), shipped EE 1702 — ≈9 EE. The Small One blocked at #159 (EE 1805, 264/1), diagnosed a run-condition flake EE 1806–1807, re-gate shipped EE 1809 — ≈4 EE. Variants trim held EE 1696 at an execution-risk gate and released on Will's go-ahead EE ~1697 — ≈2 EE, plus its consumer wait to EE 1705.
4. **Per-ship legs still blocked (not counted in the metric): Gumroad update on every ship EE 1630–1809 — BLOCKED, connector not connected** (named in every consumer entry); the EE 1659 wiki-sync leg ran late (EE 1662–1663 correction). Deploy-ready here means staged on awsbox, hash-verified, awaiting Will's install — Will's install timing is not measured.

## Optimizations enacted

- **EE 1830 (this pass): `cadence/GATE-RULES.md` gains rule 8 — REBASE-NEEDED gets a partial-ship window, not a queue:** the consumer's next window ships the clean items first (the EE 1630 pattern, now the default rather than an improvisation), a flagged item gets a dedicated rebase+ship window within 10 EE, and a second REBASE-NEEDED flag on the same file anchor auto-splits the ship instead of re-stacking the batch. This closes ledger item 1 at the source: the F-GAME-52 stack's 29 EE built→shipped wait was three rounds of the whole batch waiting on one file's anchor.
- **Ruling needed (one line):** the dev loop has had no choosable item since EE 1812 — monster §4 is complete and the player-idea stream is empty; it needs Will's next build order (or a ruling to land the Quest Givers S2–S10 re-land queue) to move again.

## Sources

DEV-LOOP-LOG (~/workspace/nova-fox-restructure), EE 1622–1830 entries as cited per row in `cadence-data.md`; git log on exo (stamps 24dca11 EE 1809, e3e9c39 EE 1792, 4d88d85 EE 1779, 0736983 EE 1768, bba1e56 EE 1757, bc23c7f EE 1743, 5c3baaa EE 1734, 341ed59 EE 1728, a345728 EE 1717, 9df44ec EE 1705, db9dbb0 EE 1702, 7a64ec3 EE 1685, e284483 EE 1665, 2bbf88d EE 1659, 23ff4ba EE 1654, 50a1987 EE 1648, a55d61d EE 1630); ~/memory/2026-11-30.md (license-key played report; EE 1603 feedback carried into F-GAME-114's origin verdict EE 1652). Reconstructed inceptions marked `*` (Variants trim EE ~1694, F-GAME-119 landscape EE ~1725 — both from 'EE ~' rulings in the log).

## 2026-12-01 — the table (EE 1838 → EE 2037)

| Item | Inception | Built | Deploy-ready (staged) | Live | Inception→Built | Built→Deploy-ready | Status |
|---|---|---|---|---|---|---|---|
| Snapshot/persistence engine, proposals 1+3 (demo181→demo182) | 1838 | 1845 | 1853 | 1853 | 7 | 8 | shipped-staged EE 1853, sha256 both ends; installed + played by Will EE 1853 |
| F-GAME-121 Bouncer chirp 2400→560 Hz (demo183→demo184) | 1856 | 1857 | 1862 | - | 1 | 5 | shipped-staged EE 1862, sha256 both ends |
| F-GAME-122 Bouncer attackability (demo185→demo186) | 1864 | 1867 | 1872 | - | 3 | 5 | shipped-staged EE 1872, sha256 both ends |
| F-GAME-123 mouse auto-capture (demo187→demo189) | 1874 | 1876 | 1886 | - | 2 | 10 | shipped-staged EE 1886 |
| F-GAME-124 Nova Heart fully heals (demo190→demo191) | 1888 | 1889 | 1894 | - | 1 | 5 | shipped-staged EE 1894 |
| F-GAME-125 portals in 168 empty (demo192→demo197) | 1896 | 1898 | 1942 | - | 2 | 44 | shipped-staged EE 1942 |
| Lost-features port — F-GAME-84 seats S2–S10+S-Joi, F-GAME-67..72 (demo195 PR #3→demo197) | 1923 | 1925 | 1942 | - | 2 | 17 | shipped-staged EE 1942 via demo197; PR #3 merged by Will |
| Auto-attack preference, EE 1857 item (demo198→demo200) | 1946 | 1949 | 1957 | - | 3 | 8 | shipped-staged EE 1957 (origin EE 1857; 89 EE queue wait, ledger) |
| True proximity auto-attack, EE 1955 item (demo201→demo205) | 1959 | 1961 | 1977 | - | 2 | 16 | shipped-staged EE 1977 |
| Portal live-view, EE 1915 item (demo206→demo208) | 1979 | 1980 | 1992 | - | 1 | 12 | shipped-staged EE 1992 (origin EE 1915; 64 EE queue wait, ledger) |
| Death-band mechanism fix, F-GAME-44 sibling (demo209→demo210) | 1997 | 2000 | 2008 | - | 3 | 8 | shipped-staged EE 2008 |
| Small One dodge — The Scatter, F-GAME-126 (demo211→demo212) | 2010 | 2013 | 2018 | - | 3 | 5 | shipped-staged EE 2018 (origin ruling EE 1840; 170 EE queue wait, ledger) |
| F-GAME-127 enemy locomotion, never teleport (demo213→demo214) | 2021 | 2026 | - | - | 5 | - | in flight — TEST not green ×2; BUILD return blocked EE 2033–2034 (execution-risk stop) |

## Day summary (EE 2037 snapshot)

- **Items tracked: 112** — 110 built, 106 deploy-ready (staged; hash-verified where the record names hashes, e.g. EE 1853 full 6f3d66db, EE 1862 full 462f7eb2, EE 1942 full 1e167c0a, all verified both ends).
- **Median inception→built: 4 EE** (n=110). Previous day (EE 1830): 4 EE (n=97).
- **Median inception→deploy-ready: 13 EE** (n=106). Previous day: 14 EE (n=94). Baseline EE 1420: 23 EE.
- **Trend:** cumulative medians flat (built) and improving (deploy-ready 14 → 13 EE), on a 12-ship day (EE 1853, 1862, 1872, 1886, 1894, 1942, 1957, 1977, 1992, 2008, 2018, plus the port carried in EE 1942). Today's own items: median inception→built 2 EE, median inception→deploy-ready 11.5 EE (n=12) — the deploy-ready median for the day is held up by one item, F-GAME-125 at 46 EE; without it the day's median is 11 EE and every other item ran ≤19 EE.
- **FALSE-READY:** none new today. The EE 1853 ship was installed and played by Will; his playtest feedback spawned new fixtures F-GAME-121..125 — defects and quality notes on pre-existing behaviour, not a failure of the persistence ship's own contents, so no ready stamp is reopened. All Dec-1 ships are staged, unverified in play; their fixtures close only on Will's played verdicts.
- **In flight at snapshot:** F-GAME-127 (built EE 2026, two TEST failures, BUILD return blocked EE 2033–2034 on an execution-risk stop — see Rule 9). The EE 1856 playtest queue completed 5 of 5 at EE 1942.

## Delay ledger — 2026-12-01, ranked by EE cost

1. **F-GAME-125 harness-staging TEST loop — the day's largest counted cause: 46 EE inception→deploy-ready (1896 → 1942), 44 EE of it built→deploy-ready.** Four failed TEST cycles (Jenkins #173 ERR_MODULE_NOT_FOUND; #174 278/4 death-staging cascade; #175 284/8 staging timeout; #177 291/1 pixel leg) and four BUILD returns (demo193/194/195/196, EE 1900–1936). Every root cause was harness staging, not game code; the pixel leg's root cause (tunnel bore stamps across the viewport arc, in-suite) was found only when the builder ran the section in-suite — the fix that became Rule 10.
2. **Latent queue waits (not counted in any row's inception, per the F-GAME-114 precedent): 323 EE aggregate.** Small One dodge: origin ruling EE 1840 → harvest EE 2010 = 170 EE. Auto-attack preference: EE 1857 → EE 1946 = 89 EE. Portal live-view: EE 1915 → EE 1979 = 64 EE. Same class as Nov-30's 93 EE F-GAME-114 wait: items sat ruled-and-ready while the serial loop worked other items, and the EE 1994–1996 chooser-scope defect (harvest scanning only the ideas scroll, returning 'no choosable item' while this backlog existed) hid part of it until the EE 1997 correction.
3. **Execution-risk stops on already-approved work — four occurrences, ≈1–3 EE direct each plus re-dispatch latency, and the class is NOT closed.** Persistence BUILD blocked EE 1843–1844; proximity TEST blocked EE 1961–1962; death-band TEST blocked EE 2001; F-GAME-127 BUILD return blocked EE 2033–2034 — the last one after the EE 2002 coordinator note restated the standing approval. F-GAME-127 is still parked on it at snapshot; that recurrence is what Rule 9 is built to kill.
4. **Proximity auto-attack TEST loop — 16 EE built→deploy-ready (1961 → 1977):** three consecutive TEST failures (Jenkins #183/#184 298/3, #185 300/1) with three BUILD returns (demo202/203/204) before TEST green at #186. Real game/harness defects, fixed in sequence — the day's second-largest single-item pipeline cost after F-GAME-125.
5. **Per-ship legs still blocked (not counted in the metric): Gumroad update on every ship EE 1853–2018 — BLOCKED, connector not_connected** (named in every consumer entry). Deploy-ready here means staged on awsbox, hash-verified, awaiting Will's install — Will's install timing is not measured (webroot remained EE 1853 through the EE 2009 CLOSE; that is his step, not our delay).

## Optimizations enacted

- **EE 2037 (this pass): `cadence/GATE-RULES.md` gains Rule 9 — standing approval travels in the brief; an execution-risk stop is INCOMPLETE, re-dispatched the same tick.** Every BUILD/TEST brief now carries Will's standing approvals verbatim (wbic16/* clone work, 2026-11-27; build-and-test on aletheia-core, 2026-11-30 23:15 CST); a stopped stage is never recorded as a failure, never re-presented as a fresh consent question, and does not wait for the next tick. Closes ledger item 3 at the mechanism: the EE 2002 note existed and F-GAME-127 still parked — a note in a log is not a brief default.
- **EE 2037 (this pass): Rule 10 — the builder runs the item's own e2e section in-suite before TEST opens,** for any item whose checks stage scenes, portals, or pixels, with the in-suite result carried in the BUILD return. Closes ledger item 1 at the source: F-GAME-125's four TEST cycles were all staging defects the in-suite run (EE 1926–1936) found in one pass.
- **Ruling needed:** none new today. F-GAME-127 resumes under the standing approval per Rule 9 — no fresh go-ahead is required, and none will be re-asked.

## Sources

DEV-LOOP-LOG (~/workspace/nova-fox-restructure), EE 1838–2034 entries as cited per row in `cadence-data.md`; ~/memory/2026-12-01.md statement times (EE 1853 ship + playtest, EE 1856 fixture queue, EE 1923 port + PR #3, EE 1942 / 1957 / 1977 / 1992 / 2008 ship entries); git log on exo (demo182–demo212 stamps). Inception = the EE an item entered the active pipeline (HARVEST/CHOOSE), per the standing convention; where an item's origin ruling is older, the queue wait is named in its row source and in the delay ledger, not hidden in the row. No reconstructed (`*`) stamps were needed today.

## 2026-12-02 — the table

| Item | Inception | Built | Deploy-ready (staged) | Live | Inception→Built | Built→Deploy-ready | Status |
|---|---|---|---|---|---|---|---|
| F-GAME-127 (demo213 -> demo217) | 2021 | 2026 | 2045 | - | 5 | 19 | shipped-staged (row updated: was in-flight at EE 2037) |
| F-GAME-128 (demo218 -> demo219) | 2046 | 2049 | 2054 | 2209 | 3 | 5 | shipped-staged, hash-verified |
| F-GAME-129 (demo220 -> demo222) | 2055 | 2060 | 2069 | 2209 | 5 | 9 | shipped-staged, hash-verified |
| F-GAME-130 (demo223 -> demo224) | 2072 | 2075 | 2081 | 2209 | 3 | 6 | shipped-staged, hash-verified |
| EXE+1 R2 Graphics #1 (demo225 -> demo228) | 2084 | 2086 | 2106 | 2209 | 2 | 20 | shipped-staged, hash-verified |
| EXE+1 R2 Graphics #2 (demo229 -> demo232) | 2108 | 2125 | 2142 | 2209 | 17 | 17 | shipped-staged, hash-verified |
| EXE+1 R2 Graphics #3 (demo233 -> demo234) | 2144 | 2176 | 2180 | 2209 | 32 | 4 | shipped-staged, hash-verified |
| EXE+1 R2 Graphics #4 (demo235 -> demo237) | 2182 | 2187 | 2209 | 2209 | 5 | 22 | shipped-staged, hash-verified, installed |
| EXE+1 R2 Graphics #5 (demo238 -> demo240) | 2212 | 2214 | 2229 | - | 2 | 15 | shipped-staged, hash-verified |
| Studio Battle Royale design | 2198 | - | - | - | - | - | in flight - design only |
| F-GAME-131 (demo241) | 2231 | 2236 | - | - | 5 | - | in flight - TEST not green |
| F-GAME-132 | 2231 | - | - | - | - | - | in flight - queued behind F-GAME-131 |

## Day summary (EE 2242 snapshot)

- **Items tracked: 123** — 119 built, 115 deploy-ready.
- **Median inception→built: 4 EE** (n=119). Previous pass (EE 2037, 2026-12-01): 4 EE (n=110).
- **Median inception→deploy-ready: 14 EE** (n=115). Previous pass: 13 EE (n=106); running baseline EE 1830 was 14 EE, original baseline 23 EE.
- **Trend:** medians flat vs the EE 2037 pass while nine items shipped in one day (EE 2045, 2054, 2069, 2081, 2106, 2142, 2180, 2209, 2229 — one ship per ~23 EE). Same-day fast items: Graphics #1 2 EE to build, Graphics #5 2 EE to build, F-GAME-128 3 EE, F-GAME-130 3 EE. The median is held up by the two gate-blocked Graphics items (#2 17 EE to build, #3 32 EE to build), both of whose build delay is gate wait, not build time.
- **FALSE-READY: none today.** Two played findings were checked against the rule and do NOT reopen a ready stamp: (1) EE 2213 phone busyness — the record itself notes F-GAME-130's panels hid as shipped; the crowding is the always-on button cluster + HUD, outside that fixture's scope, and it incepted the new item F-GAME-131. (2) EE 2231 drag re-capture on the EE 2229 build — a regression against F-GAME-123 (shipped EE 1886), not Graphics #5's ExoSand feature; it incepted F-GAME-132. Both are named here plainly so the check is on the record.
- **Install note (not counted):** Will installed the EE 2209 build (webroot verified EE 2213) and ordered deploy of EE 2229 at EE 2231; install timing is excluded per the measurement rule.
- **In flight at snapshot:** F-GAME-131 (built EE 2236, TEST not green EE 2241), F-GAME-132 (queued behind it), Studio Battle Royale (design only, 12 DERIVED derivations awaiting Will's correction).

## Delay ledger — 2026-12-02, ranked by EE cost

1. **Execution-risk gate + chat-vs-tick gap — 30 EE on Graphics #3 (EE 2146 → 2176), the day's largest delay cause.** BUILD was blocked at EE 2146; ticks EE 2147–2175 scanned only the dated notes and kept reporting 'blocked, unchanged', while Will's go-ahead had been given in chat (13:37 CST). Same class cost 15 EE on Graphics #2 (EE 2110 → 2125) and ~3 EE on Graphics #4 (EE 2184 → 2187): 48 EE of gate wait across the day, against 2–5 EE of actual build time on the fast items.
2. **Graphics #4 rendered-falsifier measurement loop — 22 EE built→deploy-ready (2187 → 2209).** Three TEST rounds on falsifier legs (c)/(d): the route-2 measurement was outside the thermal model's reachable set; the real-GPU route-1 measurement (EE 2199–2207) vindicated the build and closed the legs. A measurement-route cost, not a code cost.
3. **Graphics #1 harness-stale TEST loop — 20 EE built→deploy-ready (2086 → 2106).** Jenkins #207/#208 failures were harness stale / slope-probe defects; game code was correct and probe-proven at EE 2089.
4. **Graphics #5 TEST return — 15 EE built→deploy-ready (2214 → 2229),** one Jenkins #228 failure pair, diagnosed and fixed in the demo239 return (EE 2220–2224).

## Optimizations enacted

- **EE 2242 (this pass): GATE-RULES Rule 11 added and committed** — before a tick reports a stage blocked-unchanged, it must search the day's chat-originated go-ahead records as well as the dated notes; a go-ahead found in either surface dispatches the same tick under Rule 9. This closes ledger item 1 at the mechanism: the Graphics #3 block repeated because the tick's scan surface was one file.
- **Ruling needed:** none new. Studio Battle Royale's 12 DERIVED derivations await Will's correction (already his, from EE 2198).

## Sources

DEV-LOOP-LOG (~/workspace/nova-fox-restructure) EE 2037–2241 entries as named per row in cadence-data.md; ~/memory/2026-12-02.md (EE 2106 Graphics #1 ship, EE 2213/2231 played feedback, EE 2198 Studio Battle Royale); git log on origin/exo (demo217–demo240 stamps, HEAD 67fe4b5 demo240 stamp NF_SHIP_EE:2229).

## 2026-12-03 — the table (EE 2247 → EE 2447)

| Item | Inception | Built | Deploy-ready (staged) | Live | Inception→Built | Built→Deploy-ready | Status |
|---|---|---|---|---|---|---|---|
| F-GAME-131 (demo241→demo243) | 2231 | 2233 | 2247 | - | 2 | 14 | shipped-staged EE 2247 (row updated: was in-flight at EE 2242) |
| F-GAME-132 (demo245→demo246) | 2231 | 2251 | 2254 | - | 20 | 3 | shipped-staged EE 2254, batch with coin audio + F-key layer |
| F-GAME-133 (demo247→demo248) | 2258* | 2258 | 2261 | - | 0 | 3 | shipped-staged EE 2261 |
| F-GAME-134 (demo249→demo250) | 2264* | 2264 | 2269 | - | 0 | 5 | shipped-staged EE 2269 |
| F-GAME-135 (demo251→demo252) | 2273* | 2273 | 2276 | - | 0 | 3 | shipped-staged EE 2276 |
| F-GAME-136+137 (demo253→demo254) | 2281* | 2281 | 2285 | - | 0 | 4 | shipped-staged EE 2285 |
| F-GAME-138 (demo255→demo256) | 2289* | 2289 | 2293 | - | 0 | 4 | shipped-staged EE 2293 |
| F-GAME-139 (demo257→demo258) | 2296* | 2296 | 2302 | - | 0 | 6 | shipped-staged EE 2302 |
| F-GAME-140 (demo259→demo260) | 2306* | 2307 | 2309 | - | 1 | 2 | shipped-staged EE 2309 |
| F-GAME-141 (demo261→demo262) | 2313* | 2314 | 2317 | - | 1 | 3 | shipped-staged EE 2317 |
| F-GAME-142 (demo263→demo264) | 2329* | 2336 | 2340 | - | 7 | 4 | shipped-staged EE 2340 |
| F-GAME-143 (demo265→demo266) | 2345* | 2345 | 2350 | - | 0 | 5 | shipped-staged EE 2350 |
| F-GAME-144 (demo267→demo268) | 2355* | 2355 | 2362 | - | 0 | 7 | shipped-staged EE 2362 |
| EXE+1 R2 Graphics #6 (demo269→demo270) | 2367* | 2367 | 2372 | - | 0 | 5 | shipped-staged EE 2372 |
| EXE+1 R2 Graphics #7 (demo271→demo272) | 2376* | 2376 | 2382 | - | 0 | 6 | shipped-staged EE 2382 |
| EXE+1 R2 Graphics #8 (demo273→demo274) | 2386* | 2386 | 2391 | - | 0 | 5 | shipped-staged EE 2391 |
| EXE+1 R2 Gameplay #1 CX5-1 (demo275→demo276) | 2395* | 2395 | 2399 | - | 0 | 4 | shipped-staged EE 2399 |
| EXE+1 R2 Gameplay #2 CX5-2 (demo277→demo278) | 2404* | 2409 | 2412 | - | 5 | 3 | shipped-staged EE 2412 |
| EXE+1 R2 Gameplay #3 (demo279→demo280) | 2416* | 2416 | 2419 | - | 0 | 3 | shipped-staged EE 2419 |
| EXE+1 R2 Gameplay #4 CX5-3 (demo281→demo282) | 2424* | 2424 | 2427 | - | 0 | 3 | shipped-staged EE 2427 |
| EXE+1 R2 Gameplay #5 (demo283→demo284) | 2430* | 2430 | 2436 | - | 0 | 6 | shipped-staged EE 2436 |
| EXE+1 R2 Gameplay #6 CX5-3 amendment (demo285→demo286) | 2440* | 2440 | 2444 | - | 0 | 4 | shipped-staged EE 2444 (exo head stamp) |

## Day summary (EE 2447 snapshot)

- **Items tracked: 143** — 140 built, 137 deploy-ready.
- **Median inception→built: 3 EE** (n=140). Previous pass (EE 2242, 2026-12-02): 4 EE (n=119).
- **Median inception→deploy-ready: 11 EE** (n=137). Previous pass: 14 EE (n=115); original baseline EE 1420: 23 EE.
- **Trend:** both cumulative medians improved on a 22-ship day (EE 2247–2444, one ship per ~9 EE). Today's own items: median inception→built 0 EE, median inception→deploy-ready 5 EE (n=22) — the producer/consumer pipeline is now running at build-in-the-same-epoch cadence for the F-GAME-133..144 / Graphics #6–#8 / Gameplay #1–#6 stream. Inceptions for today's stream are reconstructed (`*` = producer branch/build EE from the git log; no separate CHOOSE entry exists in the Dec-3 record, so inception→built for those rows is a floor, not a measured queue wait).
- **FALSE-READY: none found today.** No build declared deploy-ready in this window was shown in the day's records to fail on install or in live play. All Dec-3 ships are staged awaiting Will's install; install timing is not counted per the measurement rule.
- **In flight at snapshot:** Studio Battle Royale (design only), Quest Givers S2–S10 re-land, F-GAME-53 (open played-verdict fixture).

## Delay ledger — 2026-12-03, ranked by EE cost

1. **Serial queueing behind F-GAME-131 — the day's largest delay cause: F-GAME-132, 23 EE inception→deploy-ready (2231 → 2254), 20 EE of it inception→built.** It was queued immediately behind F-GAME-131 (Dec-2 record) despite a disjoint surface (mouse drag vs phone UI), and F-GAME-131 itself spent EE 2236–2241 in a TEST-not-green return before shipping EE 2247. Queue order serialised the build, not just the ship.
2. **F-GAME-131 TEST return — 14 EE built→deploy-ready (2233 → 2247):** first TEST not green (long objective occluded by #btn-menu), BUILD return EE 2241 (demo242, #btn-menu to the R3 strip), then ship EE 2247.
3. **F-GAME-142 design/build span — 7 EE inception→built (2329* → 2336),** the largest same-day producer span in today's stream; every other Dec-3 item built in 0–5 EE.

## Optimizations enacted

- **EE 2447 (this pass): `cadence/GATE-RULES.md` gains Rule 13 — queue-behind items build in parallel, only the ship is serial.** A queued item's producer BUILD starts immediately in its own worktree unless it touches the same files as the item ahead of it (named in the queue entry); consumer ships stay in queue order. Closes ledger item 1 at the mechanism: F-GAME-132's 20 EE wait was queue order applied to building, where it never belonged.
- **Ruling needed:** none new today.

## Sources

git log on origin/exo, 2026-12-02 21:54 – 2026-12-03 21:06 CST (producer builds and NF_SHIP_EE stamps demo241–demo286, HEAD 5387be5 stamp EE 2444), as cited per row in `cadence-data.md`; DEV-LOOP-LOG EE 2231 entries for F-GAME-131/132 inceptions. Reconstructed inceptions marked `*`.

## 2026-12-04 — the table (EE 2447 → EE 2653)

| Item | Inception | Built | Deploy-ready (staged) | Live | Inception→Built | Built→Deploy-ready | Status |
|---|---|---|---|---|---|---|---|
| Worldgen: large-scale caves and mountains (demo287 -> demo288) | 2446 | 2448 | 2456 | 2456 | 2 | 8 | SHIPPED AND DEPLOYED LIVE EE 2456 |
| Presence rectification Q1 scent-colour vocabulary + signature voices (demo289 -> demo290) | 2458 | 2460 | 2464 | 2464 | 2 | 4 | SHIPPED AND DEPLOYED LIVE EE 2464; PROVISIONAL SHIPPING TRACKED (played verdict owed) |
| Presence rectification Q2 touch to sound (impactSound vocabulary) (demo291 -> demo292) | 2467 | 2469 | 2476 | 2476 | 2 | 7 | SHIPPED AND DEPLOYED LIVE EE 2476; PROVISIONAL |
| Presence rectification Q3 voice/UI/travel sound (demo293 -> demo294) | 2480 | 2482 | 2495 | 2495 | 2 | 13 | SHIPPED AND DEPLOYED LIVE EE 2495; PROVISIONAL |
| Presence rectification Q4 shape language (taste to shape) (demo295 -> demo296) | 2498 | 2500 | 2504 | 2504 | 2 | 4 | SHIPPED AND DEPLOYED LIVE EE 2504; PROVISIONAL |
| Presence rectification Q5 visual tells for audio-only features (demo297 -> demo298) | 2506 | 2508 | 2514 | 2514 | 2 | 6 | SHIPPED AND DEPLOYED LIVE EE 2514; PROVISIONAL |
| Presence rectification Q6 internal set surfaces (demo299 -> demo300) | 2516 | 2518 | 2523 | 2523 | 2 | 5 | SHIPPED AND DEPLOYED LIVE EE 2523; PROVISIONAL |

## Day summary (EE 2653 snapshot)

- **Items tracked: 150** — 147 built, 144 deploy-ready.
- **Median inception→built: 3 EE** (n=147). Previous pass (EE 2447, 2026-12-03): 3 EE (n=140).
- **Median inception→deploy-ready: 11 EE** (n=144). Previous pass: 11 EE (n=137). Original baseline EE 1420: 23 EE.
- **Trend: flat at the improved level.** Today's own 7 items (Worldgen + Q1–Q6) ran median 2 EE inception→built and 8 EE inception→deploy-ready, and every one deployed live at its ship EE — built→live is now 0 EE across the whole day's set. The pipeline's build/ship machinery is no longer the delay; what remains is queue supply (ledger item 1).
- **FALSE-READY: none found today.** No build declared deploy-ready was shown to fail on install or in live play. Q1–Q6 are explicitly PROVISIONAL SHIPPING TRACKED — staged, deployed live, played verdicts owed; that status is named in their rows, not absorbed into a verified claim. Jenkins e2e/CDP/stress legs on the Q-series ran on executable legs only where the stop-browsers rule allows; the blocked legs are named in the DEV-LOOP-LOG ship entries.
- **In flight at snapshot:** nothing. The queue is empty — see ledger item 1.

## Delay ledger — 2026-12-04, ranked by EE cost

1. **Idle queue after Q6 — 129 EE and counting (EE 2524–2653, ≈15.1 h), the day's largest delay cause by an order of magnitude.** Q6 shipped EE 2523 (demo300, deployed live); since then 128 consecutive HARVEST+CHOOSE ticks chose nothing. Every stream is empty or ruling-blocked: the EE 2461 candidate fixtures await Will's per-item ruling, DESIGN-PROGRAM D-rows are gated on his word, the player-idea stream is empty. This is a ruling wait, not a build, gate, or harness cost — and it is the only delay that grew today.
2. **Q3's build span — 13 EE built→deploy-ready (2482 → 2495), the day's largest in-pipeline cost:** a 10 EE producer build (EE 2482–2492, no failure or gate named) plus the consumer window. Every other item today built→shipped in 3–8 EE.
3. **Q1's coordination seam — 3 EE (EE 2463–2465):** Q1 shipped through the 10-present programme's own consumer while the dev loop stood aside for three claim-recheck ticks; the ship landed on time (EE 2464) but was recorded as a programme entry, not a CONSUMER header — a record-shape cost, found and closed by this pass's extraction.

## Optimizations enacted

- **EE 2653 (this pass): cadence extraction now scans programme entries as well as CONSUMER headers.** Q1 (EE 2464, demo290) was invisible to a header-only scan — the same miss class that dropped it from the expected-ship list. The pass's working extraction (DEV-LOOP-LOG full-text, EE 1416–2652) is saved with the pass notes, and Q1's row names its record shape so the next pass greps for it. No gate rule change needed: the defect was in this pass's own measurement, and it is fixed in the measurement.
- **Ruling needed (one line):** the pipeline is idle-complete — Will's per-item ruling on the EE 2461 candidate fixtures (or a D-row go-ahead, or a newly named item) is the only thing that unblocks the next ship; 129 EE of idle queue rides on it.

## Sources

DEV-LOOP-LOG (~/workspace/nova-fox-restructure), EE 2446–2652 entries as cited per row in `cadence-data.md`; git log on origin/exo (demo288–demo300 stamps, HEAD 2526c80 = EE 2523 stamp + minimizer merge). No reconstructed (`*`) stamps were needed today — every inception is a named CHOOSE entry.

## 2026-12-05 — the table (EE 2653 → EE 2859)

| Item | Inception | Built | Deploy-ready (staged) | Live | Inception→Built | Built→Deploy-ready | Status |
|---|---|---|---|---|---|---|---|
| CAND-FH2-1 phantom-attacker dist fix (demo300 -> demo301) | 2816 | 2816 | - | - | 0 | - | BUILT, landed on exo EE 2820; NOT deploy-ready — ship HELD at gate |
| M1 signatureVoice extension (demo301 -> demo302) | 2818 | 2822 | - | - | 4 | - | BUILT, landed on exo; NOT deploy-ready — ship HELD at gate |
| Lighting L2 Glass Catches the Sun (demo300 -> demo304) | 2820 | 2820 | - | - | 0 | - | BUILT, landed on exo; NOT deploy-ready — merge-ready only, not staged |
| Lighting L1 Sun-True Faces (demo300 -> demo305) | 2820 | 2826 | - | - | 6 | - | BUILT, landed on exo EE 2830; NOT deploy-ready — falsifier (b) FAILED, recorded |

## Day summary (EE 2859 snapshot)

- **Items tracked: 154** — 151 built, 144 deploy-ready.
- **Median inception→built: 3 EE** (n=151). Previous pass (EE 2653, 2026-12-04): 3 EE (n=147).
- **Median inception→deploy-ready: 11 EE** (n=144). Previous pass: 11 EE (n=137→144 unchanged set). Original baseline EE 1420: 23 EE.
- **Trend: cumulative medians flat; the day's shape changed completely.** Today's 4 items ran median 2 EE inception→built (0/4/0/6) — build speed held — but **zero** reached deploy-ready: every ship is held at the e2e/stress gate (ledger item 1). Deploy-ready count is unchanged at 144 for the first pass in this series, and NF_SHIP_EE on awsbox still reads 2523 (verified in DEV-LOOP-LOG ticks through EE 2858: webroot + staging, exactly once each).
- **FALSE-READY: none.** Nothing was declared deploy-ready today, so nothing could be falsely ready. L1's falsifier (b) FAILED (max |Δ| 0.562 vs ±0.02 bar) was recorded in its MR entry at merge-ready, not forced and not hidden; L1 is counted built-only. All 4 items stand PROVISIONAL — landed on exo, not shipped — until a consumer window can run the blocked legs green.
- **Also landed today, outside this repo's table:** CAND-FH2-2 nf_audio_state MCP tool (wbic16/nova-fox-mcp, built EE 2816, consumer-landed EE 2820) and the wikibox private-books launch leg (wbic16/wikibox, consumer-landed EE 2820) — counted in their own repos' records, named here so the day's output is not understated.
- **In flight at snapshot:** nothing mid-pipeline; MR queue empty (DEV-LOOP-LOG EE 2844+ ticks); L3 (Glow That Gives Light) is DESIGN-complete only, gated on Neon's perf read — not a built item, not counted.

## Delay ledger — 2026-12-05, ranked by EE cost

1. **Ship gate blocked — built→deploy-ready open-ended, the day's largest delay cause.** All 4 built items wait on Jenkins e2e + stress, both BLOCKED under Will's standing browser stop (2026-12-02) and held to the EE 2448 zero-failures standard: CAND-FH2-1 built EE 2816 has waited 43 EE at snapshot; M1 37 EE; L2 39 EE; L1 33 EE — and the count grows every epoch. This replaced the idle queue as the binding delay the moment building resumed.
2. **Queue-supply idle — 163 EE today (EE 2653–2816; cumulative EE 2524–2816 = 292 EE), now closed.** Yesterday's ledger item 1 kept growing until Will fed Feedback Harvest 2 (EE 2751) and the road-to-ship dispatch landed the first DESIGN/BUILD at EE 2816. Closed by Will's input, not by the pipeline.
3. **L1 build span — 6 EE inception→built (2820 → 2826), the day's largest in-pipeline cost,** including the EE 2829 add/add rebase fix: L1's root DIAGNOSIS.md collided with L2's root DIAGNOSIS.md when both landed — a bare-filename collision, fixed by renaming to DIAGNOSIS-L1-ee2826.md (content byte-identical). Shrink enacted below (Gate Rule 14).

## Optimizations enacted

- **EE 2859 (this pass): GATE-RULES Rule 14 — item-named root docs from creation.** Producer root documents are created under item-named filenames (DIAGNOSIS-<item>-ee<EE>.md, MR-ENTRY-<item>-ee<EE>.md), never bare DIAGNOSIS.md / MR-ENTRY.md, so parallel producer branches cannot collide add/add at consumer time. Born from the L1 EE 2829 rebase fix (ledger item 3). Mechanical harness hygiene, enacted in cadence/GATE-RULES.md with this commit.
- **Ruling needed (one line):** Will — lift or re-scope the 2026-12-02 browser stop for the Jenkins e2e/stress legs (or rule an exception to the EE 2448 zero-failures standard): 4 built items and 0 deploy-ready ride on it, 43 EE and counting on the oldest.

## Sources

DEV-LOOP-LOG (~/workspace/nova-fox-restructure), EE 2816–2858 entries as cited per row in `cadence-data.md`; MR-ENTRY-L1-ee2826.md and MR-ENTRY-L2-ee2820.md in the repo root; git log on origin/exo (9686fd5..294a706). No reconstructed (`*`) stamps were needed today — every inception is a named DESIGN/QUEUE entry; L1/L2 inception is the Lighting DESIGN entry EE 2820 under Will's EE 2819 direction, named in both rows' sources.

## 2026-12-06 — the table (EE 2859 → EE 3065)

| Item | Inception | Built | Deploy-ready (staged) | Live | Inception→Built | Built→Deploy-ready | Status |
|---|---|---|---|---|---|---|---|
| CAND-FH2-1 phantom-attacker dist fix (demo306) | 2816 | 2816 | 2887 | 2887 | 0 | 71 | shipped-staged, deployed live (row updated: was HELD at EE 2859) |
| M1 signatureVoice extension (demo307) | 2818 | 2822 | 2893 | 2893 | 4 | 71 | shipped-staged, deployed live (row updated) |
| Lighting L2 Glass Catches the Sun (demo308) | 2820 | 2820 | 2896 | 2896 | 0 | 76 | shipped-staged, deployed live (row updated) |
| Lighting L1 Sun-True Faces (demo309) | 2820 | 2826 | 2899 | 2899 | 6 | 73 | shipped-staged, deployed live (row updated; PIN-L1-b re-based per EE 2832) |
| M3 scent atlas (Total Immersion) (demo310) | 2816* | 2869* | 2902 | 2902 | 53 | 33 | shipped-staged, live where the ship record names it |
| M6 shape identity (Total Immersion) (demo311) | 2816* | 2873 | 2908 | 2908 | 57 | 35 | shipped-staged, live where the ship record names it |
| M4 touch to sound (Total Immersion) (demo312) | 2816* | 2870* | 2911 | 2911 | 54 | 41 | shipped-staged, live where the ship record names it |
| M5 sound assignments (Total Immersion) (demo313) | 2816* | 2870* | 2914 | 2914 | 54 | 44 | shipped-staged, live where the ship record names it |
| Whistler carrier W-1 THE KEEPING (Total Immersion) (demo314) | 2816* | 2875 | 2917 | 2917 | 59 | 42 | shipped-staged, live where the ship record names it |
| Melt sound W-2 (Total Immersion) (demo315) | 2816* | 2872 | 2921 | 2921 | 56 | 49 | shipped-staged, live where the ship record names it |
| Lighting L3 Glow That Gives Light (Total Immersion) (demo316) | 2816* | 2879 | 2924 | 2924 | 63 | 45 | shipped-staged, live where the ship record names it |
| M5b sound remainder (demo317) | 2972* | 2972* | 2974 | 2974 | 0 | 2 | shipped-staged, live where the ship record names it |
| M4b touch remainder (demo318) | 2972* | 2972* | 2982 | 2982 | 0 | 10 | shipped-staged, live where the ship record names it |
| L6 nocturnal - The Breathing Day + nocturnal enemies (demo319) | 2972* | 2972* | 2989 | 2989 | 0 | 17 | shipped-staged, live where the ship record names it |
| BA-1 proving-report surfaces (demo320) | 2972* | 2992 | 2992 | 2992 | 20 | 0 | shipped-staged, live where the ship record names it |
| Bioluminescence at night (Wave 2) (demo321) | 3007 | 3007 | 3032 | 3032 | 0 | 25 | shipped-staged, live where the ship record names it |
| BA-2 world surfaces (rows 14/60/32) (demo322) | 3007 | 3007 | 3035 | 3035 | 0 | 28 | shipped-staged, live where the ship record names it |
| BA-3 the sand kept quick (row 64) (demo323) | 3007 | 3007 | 3039 | 3039 | 0 | 32 | shipped-staged, live where the ship record names it |
| B-c grains (row 65, W-6) (demo324) | 3007 | 3007 | 3046 | 3046 | 0 | 39 | shipped-staged, live where the ship record names it |
| M2 batch 1 - time carriers (rows 118/95/43/37) (demo325) | 2972* | 3007 | 3051 | 3051 | 35 | 44 | shipped-staged, live where the ship record names it |
| CAND-LEGS-1 the cheap completions (rows 12/108/111/109, 28/54) (demo326) | 3044* | 3044* | 3052 | 3052 | 0 | 8 | shipped-staged, live where the ship record names it |
| WATER - oceanic water (demo327) | 3044 | 3044 | 3059 | 3059 | 0 | 15 | shipped-staged, live where the ship record names it |
| WHISTLER-REWORK - the stop struck, the prowl built (demo328) | 3044 | 3044 | 3064 | 3064 | 0 | 20 | shipped-staged, deployed live EE 3064 (Ship 23 entry landed after the EE 3065 snapshot) |
| SCENT-SPACED-REPETITION - pads replay on a spaced-repetition schedule (demo329) | 3044 | 3044 | 3066 | - | 0 | 22 | landed + stamped EE 3066 (ship 24); stage/live legs not yet in DEV-LOOP-LOG at EE 3067 - deploy-ready on the stamp per the EE 3065 precedent, live unverified |

## Day summary (EE 3065 snapshot)

- **Items tracked: 174** — 171 built, 168 deploy-ready. (EE 3067 re-run: +1 item vs the EE 3065 snapshot — Ship 24 SCENT-SPACED, below.)
- **Median inception→built: 3 EE** (n=171). Previous pass (EE 2859, 2026-12-05): 3 EE (n=151).
- **Median inception→deploy-ready: 13 EE** (n=168). Previous pass: 11 EE (n=144). Original baseline EE 1420: 23 EE.
- **Trend: cumulative medians rose on composition, while the day cleared the entire held stack.** 23 ships in one day (demo306–demo328, NF_SHIP_EE 2887–3064): the 11-ship Total Immersion stack held at EE 2859, the ee2972 remainder (ships 12–15), and the Wave-2 pass (ships 16–23). Today's own items: median inception→built 0 EE, median inception→deploy-ready 71 EE (n=23) — the deploy-ready figure is dominated by the held stack's gate wait (ledger item 1) and by Wave-2 items whose producers were merge-ready at EE 3007/3044 and waited on the serial consumer (25–57 EE built→deploy-ready).
- **FALSE-READY: none.** No build counted deploy-ready before today was shown to fail on install or in live play. Two install-layer events are named plainly and do NOT reopen a stamp: (1) M5b (demo317) deploy SMOKE FAILED at EE 2974–2976 — an external awsbox nginx vhost change 404'd all static-extension files while the game artifact verified both ends; Ship 12 closed EE 2980 after the vhost fix, stamp unchanged. (2) L1's falsifier (b), FAILED at merge-ready on Dec 5, was resolved by re-basing PIN-L1-b to the sun-true table under Will's EE 2832 ruling before it ever shipped — it was never deploy-ready in its failed form.
- **In flight at snapshot (EE 3065; updated EE 3067):** WHISTLER-REWORK's Ship 23 entry has since landed in DEV-LOOP-LOG (EE 3064–3066: deploy SMOKE PASS, webroot hashes == slot) — demo328 stands live, NF_SHIP_EE:3064. SCENT-SPACED (demo329, Ship 24) is landed + stamped EE 3066; its stage/live legs and ship entry are not yet in DEV-LOOP-LOG at EE 3067 and are owed by the standing consumer. All other Dec-6 ships are recorded staged and live in their ship entries, PROVISIONAL SHIPPING TRACKED (played verdicts owed).

## Immersion status — 2026-12-06 (EE 3067 re-run; Will, 2026-12-06: "cadence must track immersion status")

- **FULLY PRESENT at day end: 62 of 129** shipped-census rows (strict six-channel reading), last verified at **EE 3064–3066** (Ship 23 re-score, +0 verified). Remaining gap: **67 rows**.
- **Day's movement: +53** (9 at day start, verified EE 2817/2868 → 62 at day end). No count here is estimated or carried forward unverified — every step below is a ship entry's per-row re-score in DEV-LOOP-LOG.
- **Live build: demo329 landed + stamped on exo (NF_SHIP_EE:3066); the last build with a verified live deploy in a ship entry is demo328 (NF_SHIP_EE:3064).** Ship 24 (SCENT-SPACED) has no ship entry, stage/deploy record, or re-score in DEV-LOOP-LOG at EE 3067, so it books no immersion movement and demo329's live state is unverified at snapshot.
- Movement by ship (re-score of record): Ship 1 dist fix +0 (9) · Ship 2 M1 +11 → 20 (rows 16, 20, 25, 34, 36, 38, 39, 40, 41, 42, 48) · Ship 3 L2 +0 (20) · Ship 4 L1 +0 (20) · Ship 5 M3 +3 → 23 (rows 12, 108, 111) · Ship 6 M6 +0 at ship time, held pending the pass-end re-score (23) · Ship 7 M4 +1 → 24 (row 47) · Ship 8 M5 +4 → 28 (rows 2, 84, 89, 96; row 117 does NOT complete — no act for its dismissal) · Ship 9 Whistler W-1 +1 → 29 (row 50) · Ship 10 Melt W-2 +1 → 30 (row 105) · Ship 11 L3 +0 itself; the pass-end M6 re-score credited +13 → **43** (rows 18, 33, 44, 45, 55, 56, 57, 58, 83, 88, 93, 124, 127) · Ship 12 M5b: recount deferred by the pass plan, count stands 43 · Ship 13 M4b recount +4 → **47** (rows 51, 59, 79, 125) · Ship 14 L6 +0 (47) · Ship 15 BA-1 +4 → **51** (rows 15, 17, 19, 62; caveats of record: Ta data-only for all four, row 15's To is a DERIVED reading) · Ship 16 BIOLUM +0 (51) · Ship 17 BA-2 +3 → **54** (rows 14, 60, 32) · Ship 18 BA-3 +1 → **55** (row 64) · Ship 19 B-c grains +1 → **56** (row 65) · Ship 20 M2 batch 1 +0 verified (56; rows 118/95/43/37 each still miss a non-Ti leg, named per row in the ship entry) · Ship 21 CAND-LEGS-1 +6 → **62** (rows 12, 108, 111, 109, 28, 54; row 29 does NOT complete — its So leg is unlocatable as designed, a design question for Will) · Ship 22 WATER +0 verified (62) · Ship 23 WHISTLER-REWORK +0 verified (62; the Whistler's row was already FULLY PRESENT from Ship 9 — the rework replaces its Ti carrier).
- **Contradictions reported plainly (both numbers stand):** (1) M6 was booked at +29 in its design (and +68 was stated earlier on Dec 5); its verified pass-end yield is **+13** — the +29 was conditional on legs that landed partially (M4 wired 38/77, M5 landed 23/55 plus design gaps, M3 left rows 11/13/109's Sm legs unmapped). (2) M5 was booked at +5; its verified yield is **+4** (row 117 does not complete). (3) **Overlap between re-scores:** Ship 5's M3 re-score credited rows 12, 108, 111 as completed (20 → 23), and Ship 21's CAND-LEGS-1 re-score credits the same three rows again inside its +6, stating the day-end total as 62 — its own caveat says those rows' Sm legs in Ship 21 are accountability records beside values M3 already placed. The recorded day-end total of **62/129** is the last ship entry's verified statement (EE 3064–3066, +0); the named-row overlap means the two re-scores do not reconcile row-by-row, and no silent adjustment has been made here — a census-level recount is the fix, and it has not been run.

## Delay ledger — 2026-12-06, ranked by EE cost

1. **Held-gate wait on the Dec-5 stack — 71–79 EE inception→deploy-ready on each of the four items held at EE 2859 (CAND-FH2-1 2816→2887, M1 2818→2893, L2 2820→2896, L1 2820→2899; ≈291 EE aggregate built→deploy-ready).** The Jenkins e2e failure set was inherited from the live build; it sat untriaged from the EE 2868 hold until the EE 2869–2886 triage passes cleared it (328/0/0 twice), after which the whole 11-ship stack shipped in 37 EE. The day's largest delay cause — a triage-start wait, not a build or gate cost.
2. **Serial consumer queue on Wave 2 — 25–57 EE built→deploy-ready per item.** Producers for BIOLUM/BA-2/BA-3/B-c/M2 were merge-ready at EE 3007 (M2 designed EE 2972) and for CAND-LEGS/WATER/WHISTLER at EE 3044; each waited on the one-at-a-time consumer composition ahead of it (BIOLUM 25 EE, BA-2 28, BA-3 32, B-c 39, M2 44, WATER 15, WHISTLER 20). Pipeline ordering, not build time.
3. **TI remainder producer wait — M3/M6/M4/M5/W-1/W-2/L3 built EE 2869–2879, shipped EE 2902–2924 (23–55 EE built→deploy-ready each),** waiting on the same consumer stack behind ships 1–4; and the ee2972 remainder items (M5b/M4b/L6/BA-1) waited from their merge-ready state to ships at EE 2974–2992.
4. **M5b deploy smoke failure — ≈6 EE (EE 2974–2980)** plus Ship 13 held behind it: external nginx vhost change on awsbox (see Day summary). An install-layer cost, charged to the surface, not to the build.
5. **BA-1 e2e triage — 8 EE (EE 2992–3000):** Ship 15 stopped on e2e RED; triage found the four palette checks were pre-L6 expectations against a phase-by-design game; harness made phase-aware, re-gate green at day and dusk.

## Optimizations enacted

- **EE 3065 (this pass): `cadence/GATE-RULES.md` gains Rule 16 — a held ship starts its inherited-failure triage in the same consumer window.** The baseline (live-build) failure-set run is part of the hold, not a next-day follow-up. Closes ledger item 1 at the mechanism: the EE 2868 hold's 71–79 EE per item was triage-start latency, and the triage itself, once started, cleared in ~18 EE.
- **Also enacted today in the pipeline (recorded, not this pass's work):** GATE-RULES Rule 15 (EE 3010, briefs name only files committed to exo or placed on the seat's node), and the L6 phase-aware e2e harness (EE 3000 triage) that closes the BA-1 failure class at the source.
- **Ruling needed:** none new today. Played verdicts on the day's PROVISIONAL ships remain Will's step and are not counted in the metric.

## Sources

DEV-LOOP-LOG (~/workspace/nova-fox-restructure), EE 2868–3063 entries as cited per row in `cadence-data.md`; git log on exo (demo306–demo328 stamps, HEAD 1e4ce21 stamp EE 3064); MR-ENTRY files in the repo root (BIOLUM/BA2/BA3/BC-GRAINS/M2B1 ee3007; WATER/WHISTLER-REWORK ee3044); ~/memory/2026-12-06.md statement times. Reconstructed stamps (`*`) are programme/branch EEs as named per row in `cadence-data.md`.

## 2026-12-07 — the table (items completed since the EE 3067 snapshot)

| Item | Inception | Built | Shipped | Live | Inception→Built | Built→Shipped | Status |
|---|---|---|---|---|---|---|---|
| GUARDIAN-DORMANCY (demo330) | 3049 | 3049 | 3069 | 3069 | 0 | 20 | shipped-live, PROVISIONAL (Ship 25) |
| ACTIVE-SLEEP (demo331) | 3050 | 3050 | 3072 | 3072 | 0 | 22 | shipped-live, PROVISIONAL (Ship 26) |
| KEYFRAME-ANIM (demo332) | 3052 | 3052 | 3074 | 3074 | 0 | 22 | shipped-live, PROVISIONAL (Ship 27) |
| DARK-BASE (demo333) | 3051 | 3056 | 3076 | 3076 | 5 | 20 | shipped-live, PROVISIONAL (Ship 28) |
| SLIDE-ON-PICKUP (demo334) | 3051 | 3051* | 3078 | 3078 | 0 | 27 | shipped-live, PROVISIONAL (Ship 29) |
| SPARKS (demo335) | 3051 | 3051* | - | - | 0 | - | NOT DEPLOY-READY — stamp EE 3086 FALSE-READY (see below) |
| BOSS-IMMUNITY (demo335→demo341→demo345) | 3051 | 3125 | 3153 | 3153 | 74 | 28 | shipped-live, PROVISIONAL (Ship with FIX-FORWARD-b302) |
| FIX-FORWARD-b302 (demo342→demo345) | 3130 | 3142 | 3153 | 3153 | 12 | 11 | shipped-live, PROVISIONAL |

## Day summary (EE 3270 snapshot)

- **Items tracked: 182** — 179 built, 175 deploy-ready.
- **Median inception→built: 3 EE** (n=179). Previous snapshot (EE 3067): 3 EE. Unchanged.
- **Median inception→deploy-ready: 14 EE** (n=175). Previous snapshot: 13 EE. Trend: +1 EE, a composition effect — BOSS-IMMUNITY entered the deploy-ready set at 102 EE and the five Wave-3 ships at 20–27 EE built→shipped, all above the old median; same-day producer builds still ran 0–5 EE inception→built.
- **Ships closing in this window:** demo330–demo334 (Ships 25–29, EE 3069–3078, closing after the EE 3065 snapshot) and demo345 (EE 3153, BOSS-IMMUNITY + FIX-FORWARD-b302). No ship closed after EE 3153; the loop ran HARVEST+CHOOSE idle-complete EE 3155–3270 with no choosable item.
- **FALSE-READY (two, reported plainly):** (1) SPARKS demo335 — stamped NF_SHIP_EE:3086 but never staged or deployed; parked at EE 3103 after five Jenkins FAILURE gates (b289–b293, 322/6/0). Its stamp is marked false in cadence-data.md; delay counts open: 219 EE inception→EE 3270. (2) BOSS-IMMUNITY demo341 — stamped NF_SHIP_EE:3128 but Jenkins b302 FAILED 320/8/0 and nothing was staged; reopened, rebased EE 3125, and counted until its true deploy-ready at demo345, EE 3153 (102 EE inception→deploy-ready).

## Total Immersion status (2026-12-07)

- **FULLY PRESENT: 26 of 129** — last verified at **EE 3080** (immersion-census-ee3080/RESULT.md, sha256 21a57b31…, re-verified unchanged in the loop ticks through EE 3270). No ship closing today carried a verified per-row re-score, so the count stands at that last verified value; it is not carried forward as a new verification.
- **Day movement: +0 verified.** demo345 (the day's only closing ship) carries no per-row re-score in its ship entry.
- **Contradiction, reported plainly:** the per-ship re-scores at Ships 16–21 (EE 3032–3059) booked FULLY PRESENT rising to **62 of 129**; the EE 3080 census, verified row-by-row against the live build, found **26 of 129**. The 62 was over-credited by per-ship scores; 26 is the count of record. Difference: −36 rows.
- **Live build:** demo345, NF_SHIP_EE:3153, staged and deployed live, PROVISIONAL (unverified in play).
- **Remaining gap: 103 rows** not fully present (129 − 26). Census gap by leg (EE 3080): shape 87, smell 79, time 36, touch 34, sound 27, sight 2; 16 rows miss exactly one leg.

## Delay ledger — 2026-12-07, ranked by EE cost

1. **Consumer-gate failure stack — the day's largest cause.** SPARKS: 219 EE and open (inception EE 3051 → EE 3270, never deploy-ready; the standing 6-name Jenkins failure set held demo335 through b289–b293 and it was parked EE 3103). BOSS-IMMUNITY: 102 EE inception→deploy-ready (3051 → 3153), of which the EE 3051→3125 producer-to-rebase wait is 74 EE and the b302 8-name gate failure (EE 3127–3152) is ~25 EE before FIX-FORWARD-b302 cleared it.
2. **Wave-3 built→shipped queue wait, 20–27 EE per item** (Ships 25–29): producer builds finished at inception (0–5 EE) and then waited in the single-consumer ship queue — GUARDIAN-DORMANCY 20 EE, ACTIVE-SLEEP 22, KEYFRAME-ANIM 22, DARK-BASE 20, SLIDE-ON-PICKUP 27.
3. **Idle loop after EE 3153 — 117 EE (EE 3153→3270) with no choosable item:** the census gap list (103 rows) exists as a queue source but no item was selected/scoped from it in any record read; that selection is a CHOOSE act the loop did not take. Named, not absorbed.

## Optimizations enacted

- **EE 3270 (this pass): `cadence/GATE-RULES.md` gains Rule 17 — a stamp is not a ship.** An NF_SHIP_EE stamp alone never counts an item deploy-ready in this tracker: deploy-ready requires the stage leg (awsbox staging, hash-verified both ends) recorded in the same ship window. A stamped-but-unstaged item is marked FALSE-READY in cadence-data.md the same day and its delay keeps counting. Born from SPARKS demo335 (stamp EE 3086, parked EE 3103, never staged) and BOSS-IMMUNITY demo341 (stamp EE 3128, gate-failed, never staged) — two stamps in one window that the old counting would have read as ships.
- **Ruling needed:** none new. Selecting the first item from the EE 3080 census gap list is the loop's CHOOSE act, not a ruling; played verdicts on the PROVISIONAL ships remain Will's step and are not counted in the metric.

## Sources

DEV-LOOP-LOG.md EE 3066–3270 entries (Ships 25–30, EE 3103 park, EE 3125 rebase, EE 3127/3130–3152 fix-forward, EE 3152 ship, EE 3155–3270 idle ticks, immersion-census-ee3080 re-verifications); git log origin/exo (stamps demo330 86bfa80, demo331 4db3220, demo332 c3b98c8, demo333 8e32ae2, demo334 88e0a9a, demo335 fc8d397, demo345 42e6084); MR-ENTRY files ee3049/ee3050/ee3051/ee3052 at the repo root; ~/memory/2026-12-07.md (EE 3080 census: 26 of 129, superseding 62). Reconstructed stamps (`*`) are the ee3051 producer batch, as named per row in cadence-data.md.

## 2026-12-08 — the table (items completed since the EE 3270 snapshot)

| Item | Inception | Built | Shipped | Live | Inception→Built | Built→Shipped | Status |
|---|---|---|---|---|---|---|---|
| SPARKS (demo335) — Ship 30 close | 3051 | 3051* | 3407 | 3407 | 0 | 356 | **truly deploy-ready EE 3407** — stamp EE 3086 was FALSE-READY (see below); staged + webroot-installed, sha-verified both ends, PROVISIONAL |
| Ship 30 consumer-gate harness fixes #2–#16 (demo346→demo361) | 3300 | 3404 | 3404 | - | 104 | 0 | landed on exo per fix; cleared the Ship 30 gate (b323 SUCCESS 337/0/0) |
| ROW-47-SM — Row 47 Smell leg (demo357→demo362→demo363) | 3272 | 3408 | 3412 | 3412 | 136 | 4 | shipped-live, PROVISIONAL (Ship Row 47 SM) |
| Row 95 countdown reader (demo364) | 3285 | 3420 | 3423 | 3423 | 135 | 3 | shipped-live, PROVISIONAL (Ship 31) |
| TRAVEL-VOCAB — dry Workshop arrival (demo365→demo367→demo368) | 3286 | 3434 | 3436 | 3436 | 148 | 2 | shipped-live, PROVISIONAL (stamp 3436; stage/deploy legs completed EE 3451–3452) |
| SEAS-IN-EVERY-REALM (demo369) | 3287 | 3454 | 3460 | 3460 | 167 | 6 | shipped-live, PROVISIONAL |

## Day summary (EE 3476 snapshot)

- **Items tracked: 187** — 184 built, 181 deploy-ready. (EE 3270: 182 / 179 / 175.)
- **Median inception→built: 3 EE** (n=184). Previous snapshot: 3 EE. Unchanged.
- **Median inception→deploy-ready: 15 EE** (n=181). Previous snapshot: 14 EE. Trend: +1 EE, a composition effect — all six of today's deploy-ready completions ran 104–356 EE inception→deploy-ready (long-waiting items closing), while same-day producer builds still ran 0–5 EE inception→built.
- **Ships closing today:** demo335 (Ship 30 SPARKS close, EE 3407), demo363 (Row 47 SM, EE 3412), demo364 (Row 95, EE 3423), demo368 (TRAVEL-VOCAB, EE 3436), demo369 (Seas, EE 3460). After EE 3460 the loop stands idle-complete: 35 consecutive verified harvests with player ideas genuinely empty through EE 3489.
- **FALSE-READY — closed plainly:** SPARKS demo335's EE 3086 stamp, marked false at EE 3103, is now **truly deploy-ready at EE 3407**: Jenkins b323 SUCCESS 337/0/0 (EE 3405–3406), staged hub→awsbox with sha256 verified at both ends, webroot-installed under the retained 3086 stamp, Gumroad PASS. Its delay counts 3051 → 3407 = **356 EE** inception→deploy-ready, the largest single-item delay on the books. Named alongside: deploy.sh exited FATAL on its own packageUrl smoke parse *after* installing the file and passing 5/5 HTTP smokes — a deploy-script defect recorded in the ship entry, not an artifact failure; the artifact verified at both ends, and the FATAL did not recur at EE 3412 under the assets/<EE>/ stamp mechanism. TRAVEL-VOCAB's EE 3436 stamp is **not** a false-ready under Rule 17: its stage/deploy legs were blocked EE 3437–3449 by the hatch-egress-proxy tailnet failure and completed EE 3451–3452 on the unchanged stamp with gates of record intact.

## Total Immersion status (2026-12-08)

- **FULLY PRESENT: 26 of 129** — last verified at **EE 3080** (immersion-census-ee3080/RESULT.md). No ship closing today carried a verified per-row re-score, so the count stands at that last verified value; it is not carried forward as a new verification.
- **Day movement: +0 verified.** Three candidate completions shipped legs today and are booked as no movement until a strict re-score verifies them: **row 47** (its only census-missing leg, Sm, shipped EE 3412 in demo363), **row 95** (its census defect — a state-only countdown with no reader — shipped its reader EE 3423 in demo364), **row 23** (removed from FULLY PRESENT only by Grok's travel-vocabulary audit; the travel-vocabulary fix shipped EE 3436 in demo368).
- **Median inception→fully-present: 264 EE** (n=26; every completed row verified at the EE 3080 census on the programme inception EE 2816*, reconstructed — the per-row ledger now stands in `cadence-data.md` under "Immersion ledger").
- **Oldest open rows:** all 103 not-fully-present rows carry the programme inception EE 2816* in the ledger — age **660 EE** at this snapshot (EE 3476). Nearest completions: the 15 one-leg rows named in the ledger (rows 2, 12, 14, 18, 31, 47, 65, 66, 84, 87, 94, 96, 102, 124, B-1); row 47's missing leg has shipped and awaits only its re-score.
- **Live build:** demo369, NF_SHIP_EE:3460, staged and deployed live, PROVISIONAL (unverified in play) — verified in the EE 3489 loop tick: awsbox staging == webroot at NF_SHIP_EE:3460, fox.phext.io HTTP 200 byte-identical to the lite artifact.
- **Remaining gap: 103 rows** not fully present (129 − 26). Census gap by leg (EE 3080): shape 87, smell 79, time 36, touch 34, sound 27, sight 2.

## Delay ledger — 2026-12-08, ranked by EE cost

1. **No re-score on census-row ships — the day's largest delay cause against the headline target.** Three ships landed exactly the legs three census rows were missing (rows 47, 95, 23) and none carried a per-row re-score, so verified FULLY PRESENT movement is +0 and the count's last verification (EE 3080) is 396 EE old at snapshot. The 103 open rows aged 207 EE since the EE 3270 pass with zero verified movement — the delay is in the verification leg of the pipeline, not in building: the three items themselves ran 2–6 EE built→shipped once built.
2. **Ship 30 consumer-gate marathon — 356 EE inception→deploy-ready (SPARKS, 3051 → 3407), the largest single-item delay on the books.** Today's segment was EE 3270 → 3407 = 137 EE, of which harness fixes #2–#16 (EE 3300–3404, demo346→demo361, fifteen fix builds) cleared a standing Jenkins failure set that was never charged to the SPARKS feature itself; the gate passed only at b323 (337/0/0). The feature was built at inception (0 EE inception→built); the entire delay is gate/harness.
3. **TRAVEL-VOCAB ship blocked by the hatch egress failure — ~13 EE (EE 3437–3449).** Stamped and gate-green at EE 3436, the ship's stage/deploy legs could not run while hatch-egress-proxy closed every tailnet CONNECT; they completed EE 3451–3452 when the tunnel restored. An infrastructure delay, charged to the surface, not the build.
4. **Idle queue after the Seas ship — 16 EE at snapshot (EE 3460 → 3476) and counting.** The directed behind-queue is fully consumed (Row 95, TRAVEL-VOCAB, Seas all shipped today; Row 90 was no-build) and player ideas stand genuinely empty across 35 consecutive verified harvests. A queue-emptiness wait, as on 2026-12-07 — smaller today because the queue had work until EE 3460.

## Optimizations enacted

- **EE 3476 (this pass): `cadence/GATE-RULES.md` gains Rule 18 — a census-row ship carries its row's re-score.** A ship whose item names or touches a Total Immersion census row records that row's strict six-channel re-score in its ship entry; without it the ship books no FULLY PRESENT movement and the cadence pass names the unbooked rows. Closes ledger item 1 at the mechanism: the legs are already being built and shipped — the missing step was the re-score riding the same ship entry, which costs one seat-pass per ship instead of a 396-EE-stale census.
- **Also enacted in this pass's bookkeeping:** the per-row immersion ledger now stands in `cadence-data.md` (26 fully-present rows with fully-present EE 3080 and span 264 EE; 103 open rows with age), so the headline metric is computed from the data file, not re-derived per pass.
- **Ruling needed:** none new. Played verdicts on the PROVISIONAL ships remain Will's step and are not counted in the metric; the stress rung-4 clean HELD re-run (host-charged at EE 3412/3423/3436/3460) remains owed by the loop.

## Sources

DEV-LOOP-LOG.md EE 3270–3489 entries (Ship 30 gate series EE 3300–3407, Row 47 SM EE 3407–3412, Row 95 EE 3418–3426, TRAVEL-VOCAB EE 3426–3452, Seas EE 3453–3461, idle ticks EE 3461–3489); git log origin/exo (stamps demo363 da78bb9, demo364 7808a3b, demo368 eddcbcb, demo369 ce058ca, HEAD ce058ca); immersion-census-ee3080/RESULT.md + ROWLIST.md (26 fully-present rows, one-leg list, gap by leg); ~/memory/2026-12-08.md ship lines. Reconstructed stamps (`*`) as named per row in `cadence-data.md`.

## 2026-12-09 — the table (items completed since the EE 3476 snapshot)

| Item | Inception | Built | Deploy-ready (staged) | Live | Inception→Built | Built→Deploy-ready | Status |
|---|---|---|---|---|---|---|---|
| BOSS-IMMUNITY restoration patch (Grok, demo369 base) | 3513 | 3526 | - | - | 13 | - | BUILT, NOT LANDED — patch ready for review; commit to grok-tools exo outstanding (see below) |

## Day summary (EE 3682 snapshot)

- **Items tracked: 188** — 185 built, 181 deploy-ready. (EE 3476: 187 / 184 / 181.)
- **Median inception→built: 3 EE** (n=185). Previous snapshot: 3 EE. Unchanged.
- **Median inception→deploy-ready: 15 EE** (n=181). Previous snapshot: 15 EE. Unchanged — no item reached deploy-ready today.
- **Trend: a zero-ship day.** No ship closed, no item was chosen, and origin/exo did not move (HEAD 8b42fb4, unmoved since EE 3504 per the loop's hub-verified ticks): the dev loop ran HARVEST+CHOOSE idle-complete all day — 414 consecutive verified harvests with player ideas genuinely empty at the last tick read (log label EE 3868, computed EE 3682). The day's only completed pipeline item is Grok's BOSS-IMMUNITY restoration patch, built outside the loop and stranded at its landing leg (ledger item 2).
- **FALSE-READY: none new.** Nothing was declared deploy-ready today. Two played findings from Grok's fun pass 25 on the live demo369 are named plainly and do NOT reopen a ready stamp, per the F-GAME-123 precedent (a regression in a later lineage incepts its own item): BOSS-IMMUNITY is missing from demo364–demo369 (a demo335 fork — demo345's boss gate/shutter/bounds/Heart crouch absent), and the SPARKS trail is not visible in play on demo369. The BOSS-IMMUNITY restoration is tracked as its own item above; no SPARKS restoration item stands in any record read today.
- **In flight at snapshot:** the BOSS-IMMUNITY restoration patch (built EE 3526, not landed); Will's fun-pass-25 sign-offs (below).

## Total Immersion status (2026-12-09)

- **FULLY PRESENT: 26 of 129** — last verified at **EE 3080** (immersion-census-ee3080/RESULT.md). No ship closed today and no re-score ran, so the count stands at that last verified value; it is not carried forward as a new verification.
- **Day movement: +0 verified.** The three candidate completions named at EE 3476 (row 47 Sm leg shipped EE 3412, row 95 reader shipped EE 3423, row 23 travel-vocabulary fix shipped EE 3436) still stand unrescored — 602 EE since the census verification.
- **Median inception→fully-present: 264 EE** (n=26, unchanged — no row completed verification today).
- **Oldest open rows:** all 103 not-fully-present rows carry the programme inception EE 2816* in the ledger — age **866 EE** at this snapshot (EE 3682), +206 EE since the EE 3476 pass. Nearest completions remain the one-leg rows named in the ledger; rows 47/95/23 await only their re-score.
- **Live build:** demo369, NF_SHIP_EE:3460 — verified in the loop ticks through the last tick read: awsbox staging == webroot at NF_SHIP_EE:3460, fox.phext.io HTTP 200 byte-identical to the lite artifact.
- **Remaining gap: 103 rows** not fully present (129 − 26). Census gap by leg (EE 3080): shape 87, smell 79, time 36, touch 34, sound 27, sight 2.

## Delay ledger — 2026-12-09, ranked by EE cost

1. **Idle queue + no re-score — the day's largest delay cause against the headline target: 222 EE since the last ship (EE 3460 → EE 3682) with zero verified immersion movement.** The directed behind-queue is fully consumed, player ideas stand genuinely empty across 414 consecutive verified harvests, and the loop does not select an item from the census gap list (the same CHOOSE gap named at EE 3270). The 103 open rows aged +206 EE today; the three shipped-but-unrescored candidate completions are the cheapest movement available and the re-score leg is what is missing — Rule 19, enacted below.
2. **BOSS-IMMUNITY restoration stranded at its landing leg — 156 EE built→not-landed at snapshot and counting (built EE 3526 → EE 3682).** Grok returned the patch ready for review (test3 4100/0, PIN-BOSS 4/0), but his box has no push credentials, his grok-tools clone has diverged (ahead1/behind1), and he ran out of disk space pushing data (destination unknown, per Will) — so the bundle (sha256 9b225024…) sits outside exo and no consumer can pick it up. A transport/credential cost, not a build cost: the build itself ran 13 EE inception→built.
3. **Queue supply blocked on Will's fun-pass-25 sign-offs — pending since EE 3513 (169 EE).** Seven items named for his ruling in Grok's pass (holding the Joy objective past wake / patch 07 startIntro; widening the objective gate / stopping offers until wake; Workshop music silence; S-GLIMMER colour replacement; sign-in card removal; cutting AWEF/coin; adding the demo345 boss gate or post-168 ships to the 168) — no ruling recorded today in any record read.

## Optimizations enacted

- **EE 3682 (this pass): `cadence/GATE-RULES.md` gains Rule 19 — a re-score-only window does not wait for a ship.** When shipped-but-unrescored census legs stand and no ship has closed for 100 EE, the next consumer window runs the strict re-score of exactly those rows against the live build as its own entry — no build or ship required. Closes ledger item 1's verification leg at the mechanism: Rule 18 attached the re-score to ships, and a zero-ship day showed the re-score then never happens at all.
- **Ruling needed (one line):** Will — the fun-pass-25 sign-offs (ledger item 3) are the only queue supply standing; the BOSS-IMMUNITY patch's grok-tools commit is a cloud-side landing leg, not a ruling.

## Sources

DEV-LOOP-LOG.md EE 3489–3868 entries (all HARVEST+CHOOSE idle-complete, player ideas genuinely empty; hub-verified collision checks: origin/exo == 8b42fb4 unmoved since EE 3504, awsbox staging == webroot at NF_SHIP_EE:3460); git log origin/exo (HEAD 8b42fb4, the EE 3476 cadence commit — no new commits today); ~/memory/2026-12-09.md (Grok fun pass 25 EE 3513; BOSS-IMMUNITY restoration dispatch 2026-12-09 02:12 CST and patch return EE 3526 with bundle sha256 9b225024d6ae9ad8f789269017e9742159bb0d8b4937d19de22c94e898427939, test3 4100/0, PIN-BOSS 4/0; Grok disk-space note); immersion-census-ee3080/RESULT.md (26 of 129, last verified EE 3080). Reconstructed stamps (`*`): the restoration dispatch EE 3515* is computed from its stated 02:12 CST time; it is named in the data row's source and is not used in any median (the item's inception is the EE 3513 fun pass that identified the regression).

## 2026-12-10 — the table (items completed since the EE 3682 snapshot)

| Item | Inception | Built | Deploy-ready (staged) | Live | Inception→Built | Built→Deploy-ready | Status |
|---|---|---|---|---|---|---|---|
| Strict re-score EE 4012 (Rule 19 window) — rows 47 + 23 FULLY PRESENT, row 95 NOT | 3682 | 3774 | - | - | 92 | - | verification only, no ship; headline 26→28/129 |
| BOSS-IMMUNITY restoration patch (Grok, demo369 base) | 3513 | 3526 | 3787 | 3787 | 13 | 261 | shipped-live EE 3787; no FULLY PRESENT movement (not readable in play per fun pass 26) |
| ROW-124-TA | 3272 | 3792 | 3795 | 3795 | 520 | 3 | shipped-live; row 124 FULLY PRESENT (29/129) |
| ROW-31-TA | 3272 | 3799 | 3801 | 3801 | 527 | 2 | shipped-live; row 31 FULLY PRESENT (30/129) |
| ROW-66-TA | 3272 | 3805 | 3813 | 3813 | 533 | 8 | shipped-live after b334 flaky failure + b335 re-fire; row 66 FULLY PRESENT (31/129) |
| ROW-102-TA | 3272 | 3817 | 3841 | 3841 | 545 | 24 | shipped-live after b336/b337/b338 failures + rift fix; row 102 FULLY PRESENT (32/129) |
| Rift-straight crossing trigger fix | 3830 | 3836 | 3841 | 3841 | 6 | 5 | shipped inside the ROW-102-TA ship |
| ROW-B1-TA | 3272 | 3846 | 3853 | 3853 | 574 | 7 | shipped-live after b340 failure + b341 re-fire; row B-1 FULLY PRESENT (33/129) |
| ROW-2-SM | 3272 | 3857 | 3859 | 3859 | 585 | 2 | shipped-live; row 2 FULLY PRESENT (34/129) |
| ROW-12-TI | 3272 | 3863 | 3871 | 3871 | 591 | 8 | shipped-live after b343+b344 failures (rule (c) reported) + b345; row 12 FULLY PRESENT (35/129) |
| ROW-14-TI | 3272 | 3876 | 3879 | 3879 | 604 | 3 | shipped-live after b346 failure + b347; row 14 FULLY PRESENT (36/129) |
| ROW-18-TA | 3272 | 3883 | 3884 | 3884 | 611 | 1 | shipped-live, first-fire pass; row 18 FULLY PRESENT (37/129) |
| ROW-65-TA | 3272 | 3887 | - | - | 615 | - | BUILT, MERGED ON EXO, NOT SHIPPED — exo tip == a5ddc19 at snapshot; consumer ship next |

Inceptions for the row items are the EE 3272 producer programme that first built each mechanism (the same basis as the ROW-47-SM item at EE 3272); today's built stamps are the demo369 ports' merge-ready EEs (true EE from the DEV-LOOP-LOG entries, not the sequential log labels).

## Day summary (EE 3888 snapshot)

- **Items tracked: 200** — 197 built, 192 deploy-ready. (EE 3682: 188 / 185 / 181.)
- **Median inception→built: 4 EE** (n=197). Previous snapshot: 3 EE — a +1 EE composition move as the built set grew (185→197) with today's long-span row items (EE 3272 programme inceptions, ~520–615 EE inception→built each, all far above the median).
- **Median inception→deploy-ready: 15 EE** (n=192). Previous snapshot: 15 EE. Unchanged — see above.
- **Trend: the serial-completion day.** Will cancelled the 210-second dev loop this morning and replaced it with one serial completion every 14 minutes aimed only at Total Immersion. The result is the largest single-day immersion movement in the record: **+11 rows FULLY PRESENT** (26→37), 8 ships live, 1 re-score-only verification (Rule 19's first use), zero idle-harvest theatre after the loop change. The previous day, under the old loop, moved +0 in 414+ empty harvests.
- **FALSE-READY: none.** No build declared deploy-ready today failed on install or in live play. One plain caveat, not a false-ready: BOSS-IMMUNITY shipped live EE 3787 with all gates green, but Grok's fun pass 26 (EE 3836) could not read it in play (no Heart glow, no crouch observed) — the restore is in code and not yet visible to a player; it books no FULLY PRESENT movement and never claimed one.
- **In flight at snapshot:** ROW-65-TA (built EE 3887, merged on exo at a5ddc19, unstamped; consumer ship is the next serial step); row 95 stands NOT after its re-score (four legs missing — a build item, not a verification item).

## Total Immersion status (2026-12-10)

- **FULLY PRESENT: 37 of 129** — verified today by strict six-channel re-scores: the EE 4012 re-score-only entry (true EE 3774) and the Rule 18 re-scores carried in each ship entry (EE 4023, 4026, 4032, 4046, 4052, 4055, 4060, 4063, 4065). Last verified EE: 3884 (the ROW-18-TA ship entry).
- **Day movement: +11.** Rows completed, in order: 47 and 23 (re-score, EE 3774), 124 (EE 3795), 31 (EE 3801), 66 (EE 3813), 102 (EE 3841), B-1 (EE 3853), 2 (EE 3859), 12 (EE 3871), 14 (EE 3879), 18 (EE 3884).
- **Median inception→fully-present: 264 EE** (n=37). Unchanged: the 26 census completions (span 264 EE each) still form the median block; today's 11 completions span 958–1068 EE (median of today's cohort alone: 1025 EE) — they waited 602 EE for a re-score mechanism (census EE 3080 → Rule 19 EE 3682) and then for the serial pipeline.
- **Oldest open rows:** all 92 not-fully-present rows carry the programme inception EE 2816* in the ledger — age **1072 EE** at this snapshot (EE 3888). Nearest completions: row 65 (Ta; built, ship next), then the four remaining one-leg rows 84 (Sm), 87 (To), 94 (To), 96 (Sm).
- **Live build:** demo369, NF_SHIP_EE:3884 — verified live in the EE 4065 ship entry (fox.phext.io byte-identical to the stamped lite artifact, sha256 76986d4d…fcc29) and unchanged at the EE 4066 producer close (21:27 CST).
- **Remaining gap: 92 rows** not fully present (129 − 37). Census gap by leg at EE 3080, less today's completions: shape, smell, time, touch, sound legs all reduced by the Ta/Sm/Ti completions above; a fresh full census is the only source for updated leg counts and none ran today — the EE 3080 leg counts are not carried forward as current.

## Delay ledger — 2026-12-10, ranked by EE cost

1. **Jenkins e2e flaky / pre-existing failures, paid serially — the day's largest delay cause against the headline target.** Nine Jenkins builds failed today on checks every diagnosis called FLAKY / PRE-EXISTING (b330 Boss, b334 Row 66, b336/b337/b338 Row 102, b340 Row B-1, b343/b344 Row 12, b346 Row 14). The costliest single item: **Row 102, 24 EE built→deploy-ready (EE 3817→3841)** — three failed builds, two diagnoses, one trigger investigation and a fix, all in strict serial sequence. Across the day the failure→diagnosis→re-fire cycles cost roughly 70 EE of serial pipeline time (Row 66: 8 EE; Row 12: 8 EE; Row B-1: 7 EE; Boss: b330 failure at EE ~3779 to ship EE 3787; Row 14: b346 inside its 3 EE built→ship span). The rows still moved — this cost is delay, not blockage — but it is the largest single shrinkable cost standing.
2. **The 602 EE verification wait behind today's completions (census EE 3080 → Rule 19 EE 3682 → first re-score EE 3774).** Already named and shrunk on 2026-12-09 (Rule 19); today is the day it paid out (+2 with no ship). It does not recur for rows shipped under Rule 18, whose re-score rides the ship entry.
3. **ROW-65-TA built→not-shipped — 1 EE at snapshot and counting (built EE 3887, merged on exo).** Normal serial queue position (its consumer ship is the next serial step), named so the wait is visible, not a defect.
4. **Row 95 is a build item wearing a verification item's clothes — open at age 1072 EE.** Its re-score (EE 3774) showed four missing legs (To/Sm/Ta/Ti); no re-score will move it. It re-enters the queue as ordinary multi-leg build work, cheapest-first among the multi-leg rows.

## Optimizations enacted

- **EE 3888 (this pass): `cadence/GATE-RULES.md` gains Rule 20 — diagnosis starts at the first e2e failure, in parallel.** Ledger item 1's mechanism: the failure→diagnosis→re-fire sequence no longer waits in the serial queue as three separate runs; the base-tree diagnosis of a failing check starts in the same run that records the failure.
- **EE 3888 (this pass): cadence worktree separation.** The main ~/nf-repo clone stood on the producer branch ee4066-row65-ta at pass time (serial work in flight); this pass ran in a dedicated git worktree on origin/exo instead of requiring the main clone to be on exo — cadence no longer collides with, or waits for, the serial consumer's checkout.
- **The day's structural shrink stands as enacted by Will's direction this morning:** the 210-second dev loop (410 runs/day, 550+ consecutive empty harvests by 07:54 CST) was cancelled and replaced by the 14-minute serial-completion job; headline movement went from +0/day to +11/day. Recorded here because the cadence ledger is where its effect is measured.
- **Ruling needed:** none. Row 95's four-leg build and the remaining one-leg rows are already in the serial queue's scope (census gap list, cheapest-first).

## Sources

DEV-LOOP-LOG.md EE 4012–4066 entries (2026-12-10; true EEs as stated in each entry — the sequential labels run ~+180–240 ahead of true EE and are never used as stamps here); ~/memory/2026-12-10.md (serial-completion day summary; loop cancellation and 14-minute replacement; BOSS-IMMUNITY, ROW-124/31/66/102/B1/2/12/14/18 ship lines with NF_SHIP_EE stamps; Grok fun pass 26 EE 3836); rescore-ee4012/RESULT.md (rows 47/23 FULLY PRESENT, row 95 NOT); immersion-census-ee3080/RESULT.md + its 2026-12-10 addenda (headline 28→37 across the day's ship entries); git log origin/exo on aletheia-core (stamp commits 040b58f NF_SHIP_EE:3884, d02428c :3879, 4c93a1b :3871; producer branch ee4066-row65-ta @ a5ddc19, merged to exo — exo tip == a5ddc19 at snapshot, ls-remote verified). Reconstructed stamps: row-item inceptions are the EE 3272 producer programme (the basis named in the table note); census-row inception EE 2816* is reconstructed, as in every prior pass, and is the basis of the fully-present spans.

## 2026-12-11 — the table (items completed since the EE 3888 snapshot)

| Item | Inception | Built | Deploy-ready (staged) | Live | Inception→Built | Built→Deploy-ready | Status |
|---|---|---|---|---|---|---|---|
| ROW-65-TA | 3272 | 3887 | 3889 | 3889 | 615 | 2 | shipped-live; row 65 FULLY PRESENT |
| ROW-84-SM | 3272 | 3893 | 3896 | 3896 | 621 | 3 | shipped-live; row 84 FULLY PRESENT |
| ROW-96-SM | 3272 | 3913 | 3918 | 3918 | 641 | 5 | shipped-live; row 96 FULLY PRESENT |
| ROW-1-SMTA | 3272 | 3923 | 3926 | 3926 | 651 | 3 | shipped-live; row 1 FULLY PRESENT |
| ROW-15-TATI | 3272 | 3929 | 3932 | 3932 | 657 | 3 | shipped-live; row 15 FULLY PRESENT |
| ROW-17-TATI | 3272 | 3934 | 3947 | 3947 | 662 | 13 | shipped-live; row 17 FULLY PRESENT |
| ROW-19-TATI | 3272 | 3950 | 3954 | 3954 | 678 | 4 | shipped-live; row 19 FULLY PRESENT |
| ROW-33-SMTA | 3272 | 3958 | 3961 | 3961 | 686 | 3 | shipped-live; row 33 FULLY PRESENT |
| ROW-37-TOSM | 3272 | 3964 | 3966 | 3966 | 692 | 2 | shipped-live; row 37 FULLY PRESENT |
| ROW-43-SMTA | 3272 | 3969 | 3971 | 3971 | 697 | 2 | shipped-live; row 43 FULLY PRESENT |
| ROW-45-SMTA | 3272 | 3975 | 3979 | 3979 | 703 | 4 | shipped-live; row 45 FULLY PRESENT |
| ROW-49-SMTA | 3272 | 3982 | 3986 | 3986 | 710 | 4 | shipped-live; row 49 FULLY PRESENT |
| ROW-51-SMTA | 3272 | 3990 | 3993 | 3993 | 718 | 3 | shipped-live; row 51 FULLY PRESENT |
| ROW-55-SMTA | 3272 | 3997 | 3999 | 3999 | 725 | 2 | shipped-live; row 55 FULLY PRESENT |
| ROW-56-SMTA | 3272 | 4002 | 4008 | 4008 | 730 | 6 | shipped-live; row 56 FULLY PRESENT |
| ROW-57-SMTA | 3272 | 4010 | 4013 | 4013 | 738 | 3 | shipped-live; row 57 FULLY PRESENT |
| ROW-58-SMTA | 3272 | 4016 | 4018 | 4018 | 744 | 2 | shipped-live; row 58 FULLY PRESENT |
| ROW-59-SMTA | 3272 | 4021 | 4023 | 4023 | 749 | 2 | shipped-live; row 59 FULLY PRESENT |
| ROW-60-SMTA | 3272 | 4027 | 4045 | 4045 | 755 | 18 | shipped-live; row 60 FULLY PRESENT |
| ROW-61-SMTA | 3272 | 4048 | 4050 | 4050 | 776 | 2 | shipped-live; row 61 FULLY PRESENT |
| ROW-64-TATI | 3272 | 4053 | 4055 | 4055 | 781 | 2 | shipped-live; row 64 FULLY PRESENT |
| ROW-74-SMTA | 3272 | 4058 | 4060 | 4060 | 786 | 2 | shipped-live; row 74 FULLY PRESENT |
| ROW-79-SMTA | 3272 | 4064 | 4066 | 4066 | 792 | 2 | shipped-live; row 79 FULLY PRESENT |
| ROW-82-SMTA | 3272 | 4070 | 4072 | 4072 | 798 | 2 | shipped-live; row 82 FULLY PRESENT |
| ROW-83-SMTA | 3272 | 4076 | 4077 | 4077 | 804 | 1 | shipped-live; row 83 FULLY PRESENT |
| ROW-85-SMTA | 3272 | 4080 | 4083 | 4083 | 808 | 3 | shipped-live; row 85 FULLY PRESENT |
| ROW-88-SMTA | 3272 | 4087 | 4090 | 4090 | 815 | 3 | shipped-live; row 88 FULLY PRESENT |
| Strict re-score Row 87 (To) — already complete in live tree | 3888 | 3899 | - | - | 11 | - | verification only, no ship; row 87 FULLY PRESENT (40/129) |
| Strict re-score Row 94 (To) — already complete in live tree | 3888 | 3909 | - | - | 21 | - | verification only, no ship; row 94 FULLY PRESENT (41/129) |
| ROW-92-SMTA | 3272 | 4092 | - | - | 820 | - | BUILT, MERGE-READY branch ee4091-row92-smta @ 17a151e, NOT SHIPPED — consumer ship next |

Inceptions for the row items are the EE 3272 producer programme, as in every prior pass; built stamps are the producer merge-ready EEs and deploy-ready stamps are the NF_SHIP_EE stamps, all from DEV-LOOP-LOG entries of 2026-12-11 (true EEs — the log labels and true EEs coincide again from EE 3911 onward).

## Day summary (EE 4093 snapshot)

- **Items tracked: 229** — 226 built, 219 deploy-ready. (EE 3888: 200 / 197 / 192.)
- **Median inception→built: 5 EE** (n=226). Previous snapshot: 4 EE — a +1 EE composition move as 29 long-span row items (EE 3272 programme inceptions, 615–820 EE inception→built each) entered the built set.
- **Median inception→deploy-ready: 20 EE** (n=219). Previous snapshot: 15 EE. The +5 EE move is the same composition effect, not a per-item slowdown: today's own shipped items ran a median of 3 EE built→deploy-ready.
- **Trend: the largest single-day immersion movement in the record, again.** +29 rows FULLY PRESENT (37→66), 27 ships live and 2 re-score-only verifications, all serial, all Rule 18 re-scored in their ship entries. Yesterday's record was +11.
- **FALSE-READY: none.** No build declared deploy-ready today failed on install or in live play.
- **In flight at snapshot:** ROW-92-SMTA (built EE 4092, merge-ready @ 17a151e; consumer ship is the next serial step, expected 67/129).

## Total Immersion status (2026-12-11)

- **FULLY PRESENT: 66 of 129** — verified today by strict six-channel Rule 18 re-scores in each ship entry and the two producer-check re-scores (rows 87, 94). Last verified EE: 4090 (the ROW-88-SMTA ship entry).
- **Day movement: +29.** Rows completed, in order: 65 (EE 3889), 84 (3896), 87 (re-score, 3899), 94 (re-score, 3909), 96 (3918), 1 (3926), 15 (3932), 17 (3947), 19 (3954), 33 (3961), 37 (3966), 43 (3971), 45 (3979), 49 (3986), 51 (3993), 55 (3999), 56 (4008), 57 (4013), 58 (4018), 59 (4023), 60 (4045), 61 (4050), 64 (4055), 74 (4060), 79 (4066), 82 (4072), 83 (4077), 85 (4083), 88 (4090).
- **Median inception→fully-present: 1040 EE** (n=66). Previous: 264 EE (n=37) — the median crossed into today's cohort because the 26 census-verified rows (span 264 EE each) no longer form a majority; today's 29 completions span 1073–1274 EE (median of today's cohort alone: 1183 EE), the cost of the 602 EE verification wait and the serial queue behind them, now paid.
- **Oldest open rows:** all 63 not-fully-present rows carry the programme inception EE 2816* in the ledger — age **1277 EE** at this snapshot (EE 4093). Nearest completion: row 92 (Sm+Ta; built, ship next).
- **Live build:** demo369, NF_SHIP_EE:4090 — verified live in the ROW-88 ship entry (EE 4087–4091).
- **Remaining gap: 63 rows** not fully present (129 − 66).

## Delay ledger — 2026-12-11, ranked by EE cost

1. **The straight-probe gate and its deterministic stalls — the day's largest delay cause against the headline target.** Row 60 cost the most: built EE 4027 → shipped EE 4045 (**18 EE built→deploy-ready**) — Jenkins b377 + b378 both failed the sole straight-probe check, Rule (c) triggered, and the stall was run down through an investigation (EE 4031–4032), a probe-trace series (EE 4033–4034, mechanism named: WALL-WEDGE — lat pinned 1.200, along frozen ~19 s), a stopped fix attempt (EE 4035–4038, diagnosis gap), and a live dump (EE 4039–4041) that named the layer: an inscribed override SCAR at (-43,16,-51) re-sealing a bore, before the bore re-assertion fix shipped. Row 17 paid the same class of cost (**13 EE**, built 3934 → shipped 3947; b356/b357 failures, probe-trace instrumentation landed EE 3941–3945 before b359 went green). Row 19 paid 4 EE the same way (b360). The flaky/pre-existing failures on other rows (96: b352; 45, 51, 56 gates) each cost single-digit EE under Rule 20's parallel diagnosis.
2. **Row 92 built→not-shipped — 1 EE at snapshot and counting (built EE 4092, merge-ready).** Normal serial queue position; named so the wait is visible, not a defect.
3. **Row 95 — four-leg build item, open at age 1277 EE.** No re-score will move it; it stands in the multi-leg queue, cheapest-first.

## Optimizations enacted

- **EE 4093 (this pass): `cadence/GATE-RULES.md` gains Rule 21 — a second straight-probe failure fires the probe-trace + live-dump in the same run.** Ledger item 1's mechanism: Rows 17 and 60 each spent multiple separate serial runs (investigate → trace → verdict → dump → fix) after the second failure of the same check. From this rule, the second failure of the same e2e check on an unchanged tree starts the probe-trace series and the live world dump at the wedge box in that same run — the instrumentation (PROBE-TRACE series, LIVE-DUMP) already exists in the harness from EE 4033/4039; what changes is that it no longer waits for separately dispatched investigation runs.
- **Ruling needed:** none. Row 92's ship and the remaining multi-leg rows are already in the serial queue's scope, cheapest-first.

## Sources

DEV-LOOP-LOG.md entries EE 4067–4092 (2026-12-10 21:28 CST – 2026-12-11 21:22 CST; true EEs as stated in each entry); ~/memory/2026-12-11.md (ROW-65/84 ship lines at NF_SHIP_EE:3889/3896, headline 39/129; Row 94 re-score headline 40→41/129 at true EE 3909, live build NF_SHIP_EE:3896 unchanged); git log origin/exo on aletheia-core (stamp commits NF_SHIP_EE:3918–4090, exo tip 17a151e = ROW-92 producer at snapshot). Reconstructed stamps: census-row inception EE 2816* is reconstructed, as in every prior pass, and is the basis of the fully-present spans; row-item inceptions are the EE 3272 producer programme.

## 2026-12-12 — the table (items completed since the EE 4093 snapshot)

| Item | Inception | Built | Deploy-ready (staged) | Live | Inception→Built | Built→Deploy-ready | Status |
|---|---|---|---|---|---|---|---|
| ROW-92-SMTA | 3272 | 4092 | 4094 | 4094 | 820 | 2 | shipped-live; loop Rule 18 booking struck EE 4212 |
| ROW-93-SMTA | 3272 | 4098 | 4100 | 4100 | 826 | 2 | shipped-live; loop booking struck |
| ROW-100-SMTA | 3272 | 4104 | 4107 | 4107 | 832 | 3 | shipped-live; loop booking struck |
| ROW-106-SMTA | 3272 | 4110 | 4112 | 4112 | 838 | 2 | shipped-live; loop booking struck |
| ROW-112-SMTA | 3272 | 4115 | 4117 | 4117 | 843 | 2 | shipped-live; loop booking struck |
| ROW-113-SMTA | 3272 | 4120 | 4122 | 4122 | 848 | 2 | shipped-live; loop booking struck |
| ROW-119-SMTA | 3272 | 4126 | 4128 | 4128 | 854 | 2 | shipped-live; loop booking struck |
| ROW-125-SMTA | 3272 | 4133 | 4135 | 4135 | 861 | 2 | shipped-live; loop booking struck |
| ROW-127-SMTA | 3272 | 4140 | 4142 | 4142 | 868 | 2 | shipped-live; loop booking struck |
| ROW-D2-SMTA | 3272 | 4145 | 4147 | 4147 | 873 | 2 | shipped-live; loop booking struck |
| ROW-98-SOTO | 3272 | 4152 | 4154 | 4154 | 880 | 2 | shipped-live; loop booking struck |
| ROW-103-SOTO | 3272 | 4157 | 4159 | 4159 | 885 | 2 | shipped-live; loop booking struck |
| ROW-104-TOTA | 3272 | 4163 | 4165 | 4165 | 891 | 2 | shipped-live; loop booking struck |
| ROW-109-TATI | 3272 | 4169 | 4172 | 4172 | 897 | 3 | shipped-live; Shelly audit confirms FULLY PRESENT |
| ROW-7-TOSMTA | 3272 | 4175 | 4177 | 4177 | 903 | 2 | shipped-live; Shelly audit confirms FULLY PRESENT |
| ROW-9-SMTATI | 3272 | 4180 | 4184 | 4184 | 908 | 4 | shipped-live after b405 failure + b406 SUCCESS; Shelly audit confirms FULLY PRESENT |
| ROW-10-SMTATI | 3272 | 4188 | 4190 | 4190 | 916 | 2 | shipped-live; loop booking struck |
| ROW-11-TOSMTI | 3272 | 4194 | 4196 | 4196 | 922 | 2 | shipped-live; loop booking struck |
| ROW-35-ALL6 | 3272 | 4194 | 4200 | 4200 | 922 | 6 | shipped-live; Shelly audit confirms FULLY PRESENT |
| ROW-62-ALL6 | 3272 | 4194 | 4204 | 4204 | 922 | 10 | shipped-live; Shelly audit confirms FULLY PRESENT |
| ROW-13-SOTOSMTATI | 3272 | 4194 | 4208 | 4208 | 922 | 14 | shipped-live; Shelly audit lists FULLY PRESENT |
| ROW-69-SOTOSMTATI | 3272 | 4194 | 4213 | 4213 | 922 | 19 | shipped-live; NO headline booked per EE 4212 ruling |
| ROW-75-SOTOSMTATI | 3272 | 4194 | - | - | 922 | - | BUILT, NOT SHIPPED — PR #53 open, blocked (see Delay ledger) |
| ROW-114-SOTOSMTATI | 3272 | 4194 | - | - | 922 | - | BUILT, merge-ready @ 200868c, queued behind Row 75 |

Inceptions for the row items are the EE 3272 producer programme (rows 11/35/62/13/69/75/114: the EE 4193 wave dispatch, built EE 4194), as in every prior pass; built stamps are the producer merge-ready EEs and deploy-ready stamps are the NF_SHIP_EE stamps, all from DEV-LOOP-LOG entries of 2026-12-12. A separate merge lane also landed PRs #42–#48, #50, #51, #52 and #54 to exo today (Shelly per-head approvals; leg-level bookings only, no ship, no NF_SHIP_EE change — live stayed 4213); those are not deploy-ready items and are not counted in the table.

## Day summary (EE 4299 snapshot)

- **Items tracked: 252** — 249 built, 241 deploy-ready. (EE 4093: 229 / 226 / 219.)
- **Median inception→built: 6 EE** (n=249, recomputed from cadence-data.md with today's items added). Previous snapshot: 5 EE.
- **Median inception→deploy-ready: 22 EE** (n=241). Previous snapshot: 20 EE. The +1/+2 EE moves are the same composition effect as yesterday: today's 22 shipped row items carry programme inceptions at EE 3272 (822–941 EE inception→deploy-ready each); today's own built→deploy-ready ran a median of 2 EE.
- **Trend: the pipeline shipped fast and the rating was struck.** 22 consumer ships went live in EE 4094–4213 (demos 395–416), then at EE 4212 Will struck the loop's self-scored immersion headline and seated Shelly's independent audit as the count of record. No ship has closed since EE 4213; the rest of the day (EE 4215–4299) was consumed by the Row 75 ship block (below).
- **FALSE-READY: none.** No build declared deploy-ready today failed on install or in live play. The Row 75 attempts (b413/b414/b415) never stamped or staged, so no false stamp stands.

## Total Immersion status (2026-12-12)

- **FULLY PRESENT: 31 of 129** — Shelly's independent audit (EE 4209, pinned exo 9060e3e / builds/demo369 / NF_SHIP_EE:4204), made the count of record by Will's EE 4212 ruling (verbatim: "Shelly's rating stands. Your inflated numbers do not."). Under her stricter bar the count is **26 of 129**. Last verified EE: 4209.
- **Contradiction, reported plainly:** the loop's Rule 18 ship-entry re-scores booked the headline rising 66 → 87 today (rows 92, 93, 100, 106, 112, 113, 119, 125, 127, D-2, 98, 103, 104, 109, 7, 9, 10, 11, 35, 62, 13), and Row 69's ship at EE 4213 booked no movement under the ruling. Shelly's audit, re-scoring all 129 rows independently, passes 31: of the 85 rows claimed at EE 4205, 25 pass her repo bar and 34 fail, with failing legs listed per row in her table; she newly passes rows 7, 9, 13, 35, 62, 109 among today's ships. **Day movement under the count of record: −35 vs the EE 4093 booked 66 (66 → 31), a rating correction, not a regression in the build** — the same defect class as the EE 3080 census correction (62 → 26): the shipping seat grading its own work by code-path reads, not played witnesses. The EE 4216 validator census roots out Rule 18 re-scores as rating authority on exactly this ground.
- **Median inception→fully-present: 1068 EE** (n=31, Shelly-confirmed rows; derivation in cadence-data.md's immersion ledger). Previous booked median (struck basis): 1040 EE (n=66).
- **Oldest open rows:** all 98 not-fully-present rows carry the programme inception EE 2816* — age **1483 EE** at this snapshot (EE 4299). Nearest completion: row 75 (built, PR #53 awaiting Shelly approval on a rebased head; Jenkins re-fire authorized EE 4277 once it merges).
- **Live build:** demo416, NF_SHIP_EE:4213 — verified unchanged in every serial run through EE 4298 (fox.phext.io 11,071 B, sha256 8ae2d1ac…f40f, NF_SHIP_EE:4213 ×1).
- **Remaining gap: 98 rows** not fully present (129 − 31), including rows 6 and 8 (RESOLVED record rows).

## Delay ledger — 2026-12-12, ranked by EE cost

1. **The Row 75 serial block — the day's largest delay cause against the headline target.** Row 75 (all-six, producer built EE 4194) has consumed the serial pipeline from its first ship attempt at EE 4215 to this snapshot: **105 EE built→not-deploy-ready and counting**, and no new row item has started since EE 4215 (84 EE of zero new-item throughput). Inside the block: Jenkins b413 (334/3/0) and b414 (335/2/0) failures (flute shift-drag fluteY=0, straight-probe rift), the EE 4230 diagnosis, pin collisions from the parallel merge lane advancing exo five times under the ship (PRs #46, #48, #50, #51, #52 — each advance voiding the verified composition), pinfix (EE 4239) and pinfix2 (EE 4251, direct-pushed 0870f11, accepted by Shelly on content), b415's third flute failure (EE 4253), the harness flute fix (EE 4255) and standings fix (EE 4259), two consumed/voided re-fire authorizations (EE 4230, EE 4263), the EE 4265 re-verify (unit 4670/0), and finally PR #53 — open since EE 4266, **33 EE of pure approval wait at snapshot**, with exo's EE 4280 advance (PR #54) requiring a rebase that no run performed (EE 4280–4298 were state-verification-only).
2. **The verification gap behind the struck headline.** 21 rows shipped today with Rule 18 self re-scores; under the count of record only 6 of today's shipped rows (7, 9, 13, 35, 62, 109) are confirmed FULLY PRESENT, and Shelly's leg-level bookings in the merge lane (rows 80, 28, 37, 47, 84, 96, 14) close individual legs as PARTIAL — shape legs drawn as proxies (glow/outline, not the figure) are the recurring failing leg. The 98 open rows aged 206 EE since the EE 4093 pass with zero verified FULLY PRESENT movement after EE 4209.
3. **Row 114 built→not-shipped — 105 EE at snapshot (built EE 4194).** Queued behind Row 75 under the serial rule; named so the wait is visible.

## Optimizations enacted

- **EE 4299 (this pass): `cadence/GATE-RULES.md` gains Rule 22 — a ship PR that exo advances under is rebased and re-verified in the same run that finds the advance.** Ledger item 1's tail: PR #53 sat EE 4280–4299 with a known required rebase onto ce02961 while ten consecutive serial runs only re-verified the unchanged state. From this rule, the run that finds the advance does the rebase, re-runs the unit suite on the rebased tree, and files Shelly's approval ask for the new head in that same run.
- **Ruling needed (one line):** Shelly's per-head approval of PR #53 on its rebased head — the EE 4277 Jenkins re-fire authorization is already granted and fires once that merge lands; no other ruling is needed.

## Sources

DEV-LOOP-LOG.md entries EE 4093–4298 (2026-12-11 21:23 CST – 2026-12-12 21:25 CST, hatch record copy at ~/workspace/nova-fox-restructure/DEV-LOOP-LOG.md); ~/memory/2026-12-12.md (Shelly independent audit EE 4209: 31/129 repo bar, 26/129 strict, pinned 9060e3e / NF_SHIP_EE:4204; Will's EE 4212 ruling; validator census EE 4216; merge-lane PR #42–#54 approvals and leg bookings; PR #53 status through EE 4298); Shelly's audit CSV (audits/shelly-ti-audit-2026-12-12.csv, branch cursor/shelly-ti-audit-d9e0 — repo-bar FULLY PRESENT rows enumerated in cadence-data.md); git log on aletheia-core (PR merges #42–#54, exo tip ce02961 at snapshot; hub clone ~/nf-repo on branch ee4265-row75-reverify @ 6f13aaa, left untouched by this pass — cadence committed from a separate worktree). Reconstructed stamps: census-row inception EE 2816* and row-item inception EE 3272 are programme inceptions, as in every prior pass.

## 2026-12-13 — the table (items completed since the EE 4299 snapshot)

| Item | Inception | Built | Deploy-ready (staged) | Live | Inception→Built | Built→Deploy-ready | Status |
|---|---|---|---|---|---|---|---|
| (none) | - | - | - | - | - | - | No item reached deploy-ready today; no ship closed. Merge-lane leg work only (below), which by the EE 4299 precedent is not counted as deploy-ready items. |

Merge lane today (leg bookings only, no ship, no NF_SHIP_EE change): PR #56 (the 2026-12-12 cadence pass) merged EE 4317 (192c9c6); PR #55 (row 47 giver figure) merged EE 4339 (50b3e60) after ten Shelly review rounds — booking "row 47 Ta CLOSED (giver form by archetype; 3-class limit noted)"; PR #57 (row 96 Small One figure) held twice by Shelly (first at bdcb781, base 50b3e60) — row 96 Ta stays PARTIAL. PR #53 (Row 75) remains held for its standings-race pin + rebase.

## Day summary (EE 4505 snapshot)

- **Items tracked: 252** — 249 built, 241 deploy-ready. (EE 4299: 252 / 249 / 241.) Unchanged: no new deploy-ready items.
- **Median inception→built: 6 EE** (n=249). Previous snapshot: 6 EE. Unchanged.
- **Median inception→deploy-ready: 22 EE** (n=241). Previous snapshot: 22 EE. Unchanged.
- **Trend: a leg-closing day with zero headline movement.** The merge lane closed row 47's last named leg (Ta) after ten review rounds, and row 96's figure PR was held twice on pin/witness grounds. The serial ship lane did not move: no ship, no re-score, live build unchanged all day.
- **FALSE-READY: none.** Nothing was declared deploy-ready today, and no earlier stamp failed.

## Total Immersion status (2026-12-13)

- **FULLY PRESENT: 31 of 129** — the count stands at its last verified value, Shelly's independent audit at **EE 4209** (repo bar; 26 of 129 under her stricter bar). No ship closed today and no strict re-score ran, so no new verification is claimed; Dec 13 evening records still name Shelly's 31/129 as the count of record.
- **Day movement: +0 verified.** Leg movement, not booked as full rows: row 47 Ta CLOSED (PR #55, EE 4339) — a leg booking under Shelly's stated line; a strict six-channel re-score of row 47 against a shipped build has not run, so row 47 is not booked FULLY PRESENT. Row 96 Ta stays PARTIAL (PR #57 held twice).
- **Median inception→fully-present: 1068 EE** (n=31, unchanged — no row completed verification today).
- **Oldest open rows:** all 98 not-fully-present rows carry the programme inception EE 2816* — age **1689 EE** at this snapshot (EE 4505), +206 EE since the EE 4299 pass. Nearest completion: row 75 (built EE 4194; PR #53 awaiting its standings-race pin, a rebase onto exo 50b3e60, and Shelly's per-head approval; Jenkins re-fire authorized once it merges).
- **Live build:** demo416, NF_SHIP_EE:4213 — verified live this pass from aletheia-core (fox.phext.io HTTP 200, 11,071 B, NF_SHIP_EE:4213 — byte size identical to the EE 4299 verification).
- **Remaining gap: 98 rows** not fully present (129 − 31), including rows 6 and 8 (RESOLVED record rows).

## Delay ledger — 2026-12-13, ranked by EE cost

1. **The Row 75 serial block, day two — the day's largest delay cause against the headline target: 311 EE built→not-shipped and counting (built EE 4194 → EE 4505), of which the PR #53 approval wait alone is 239 EE (open EE 4266 → EE 4505).** Exo advanced three times under PR #53 (PR #54 EE 4280, PR #56 EE 4317, PR #55 EE 4339); each advance moves the rebase target, and the rebase + race-pin leg Rule 22 assigned to "the run that finds the advance" was not executed today — the evening record still reads "PR #53 awaiting pin and rebase before her approval." Row 114 (built EE 4194) queues behind it at the same 311 EE. Every other lane moved today; the headline lane did not.
2. **Row 96 review rounds — PR #57 held twice in one day** (ear cut and seating unpinned, tail claim not in the live record, geometry-builder throw unpinned, per-frame rebuild GPU leak). The same review-round cost class as PR #55's ten rounds (row 47: first hold EE ~4260s → merge EE 4339): witness/pin completeness is being bought serially, one hold at a time.
3. **No re-score window ran — 296 EE since the count's last verification (EE 4209 → EE 4505).** Row 47's Ta close is exactly the shipped-but-unrescored case Rule 19 covers; no Rule 19 window was taken today, so the leg close books no headline movement.

## Optimizations enacted

- **EE 4505 (this pass): `cadence/GATE-RULES.md` gains Rule 23 — after the second exo advance, a ship PR's rebase leg leaves the serial lane.** The cadence pass itself (or the first free seat) executes rebase + unit re-verify + approval ask in the run that finds the second advance; a third un-rebased advance is named as a cadence delay. Closes ledger item 1's mechanism at the point Rule 22 left it: Rule 22 assigned the leg to a serial run, and the serial runs are the blocked lane itself.
- **Ruling needed (one line):** Shelly's per-head approval of PR #53 once its race pin lands and it is rebased onto 50b3e60 — Will's Jenkins re-fire authorization (2026-12-12, conditioned on that merge) already stands behind it.

## Sources

~/memory/2026-12-13.md (PR #55 rounds 7–10, approval at head c8dee95 and merge 50b3e60 with booking "row 47 Ta CLOSED (giver form by archetype; 3-class limit noted)"; PR #57 holds at bdcb781, row 96 Ta PARTIAL; PR #56 merge 192c9c6; Dec 13 evening: Shelly's 31/129 stands as count of record, PR #53 awaiting pin and rebase); git log origin/exo on aletheia-core (exo tip 50b3e60, fetched this pass; PR #55 merge 2026-12-13 02:08 CST = EE 4339; PR #56 merge 2026-12-12 23:37 CST = EE 4317); live fetch of fox.phext.io from aletheia-core this pass (HTTP 200, 11,071 B, NF_SHIP_EE:4213). Hub clone ~/nf-repo left untouched (on ee4265-row75-reverify) — cadence committed from the dedicated worktree ~/nf-cadence-wt-20261213 at origin/exo, per the EE 3888 worktree-separation shrink. Reconstructed stamps: census-row inception EE 2816*, as in every prior pass.

## 2026-12-15 — the table (items completed since the EE 4505 snapshot; the EE 4710 pass of 2026-12-14 was blocked on hub transport and landed no commit — its Row 75 ship is folded in here)

| Item | Inception | Built | Deploy-ready (staged) | Live | Inception→Built | Built→Deploy-ready | Status |
|---|---|---|---|---|---|---|---|
| ROW-75-SOTOSMTATI | 3272 | 4194 | 4517 | 4517 | 922 | 323 | shipped-live demo417, NF_SHIP_EE:4517 (Jenkins e2e #416 SUCCESS 337/0, smoke PASS); stamp PR #58 merged EE 4522; ship-entry re-score Si+Ti PRESENT, So/To/Sm/Ta NOT PRESENT — NOT fully present |
| ROW-96-TA-CLOSE (PR #57) | 3272 | 4885 | 4895 | 4895 | 1613 | 10 | shipped-live demo418, NF_SHIP_EE:4895; merged EE 4891 at Shelly's APPROVE of record (she merged at Will's direction); live verified EE 4901–4902 (lite sha256 1440d049 == manifest); Row 96 FULLY CLOSED — headline +1 |

Inceptions are the EE 3272 producer programme, as in every prior pass. Row 96's built stamp is its stage-2 verified merge-ready head (971eb85, EE 4885, non-producer check on quacked-hill); its first producer build (EE 3913, loop ship EE 3918) was struck as a rating at EE 4212 and is not the built stamp of record for this close. Deploy-ready stamps are the NF_SHIP_EE stamps. This pass ran on quacked-hill (the ship node of record) because aletheia-core did not answer (fleet-ssh timeout, exit 124, this run) — per Will's EE 4872 ruling the hub never blocks Nova Fox work; the 2026-12-14 pass (EE 4710) parked on the hub and landed nothing, and that lost day is recorded in its run file, not smoothed over.

## Day summary (EE 4916 snapshot)

- **Items tracked: 255** — 252 built, 243 deploy-ready. (EE 4505 summary: 252 / 249 / 241; the data file itself carried 253 item lines at that base — this pass recounts from cadence-data.md, so the tracked count moves +3 on paper while +2 items were actually added.)
- **Median inception→built: 6 EE** (n=252). Previous snapshot: 6 EE.
- **Median inception→deploy-ready: 23 EE** (n=243). Previous snapshot: 22 EE. The two items added since EE 4505 carry programme inceptions at EE 3272 (922 EE and 1613 EE inception→built); the day's own built→deploy-ready legs ran 323 EE (Row 75, its long approval/ship block finally closing) and 10 EE (Row 96, merge EE 4891 → ship EE 4895).
- **Trend: the headline moved for the first time since Shelly's EE 4209 audit — +1 (Row 96), the one-PR-to-full-close pattern Will directed on 2026-12-15.** The rest of the day's throughput went to making the queue confirmable: PRs #63–#73 rebased onto exo 8e24ec8 and stage-2 re-verified oldest-first (each suite green x2 on quacked-hill), with a checked packet batch (PR #115 stamp + PR #63) sent to Shelly at EE 4904.
- **FALSE-READY: none.** The EE 4895 ship passed live verification (lite sha256 == ship manifest, assets 200); no earlier stamp failed today.

## Total Immersion status (2026-12-15)

- **FULLY PRESENT: 32 of 129** — movement +1: Row 96, booked on Shelly's verdict of record (her APPROVE cited in the PR #57 merge commit; she merged at Will's direction) with the consumer ship live at NF_SHIP_EE:4895 and live-verified EE 4901–4902. The other 31 stand on her EE 4209 audit. Under her stricter bar the pre-today count was 26; Row 96's booking is on her verdict, not the loop's re-score.
- **Day movement: +1** (Row 96). Yesterday (2026-12-14): +0 — Row 75's ship re-score read NOT PRESENT on four legs, and the cadence pass itself was hub-blocked.
- **Median inception→fully-present: 1070.5 EE** (n=32). Previous: 1068 EE (n=31). Row 96's span is 2079 EE (2816* → 4895), the largest in the ledger.
- **Oldest open rows:** all 97 not-fully-present rows carry the programme inception EE 2816* — age **2100 EE** at this snapshot (EE 4916), +411 EE since the EE 4505 pass. Nearest completion: row 31 (PR #63, stage-2 PASS, awaiting Shelly's ruling on head e1e5702).
- **Live build:** demo418, NF_SHIP_EE:4895 — verified live EE 4914 (fox.phext.io lite 11,071 B, sha256 1440d049…, NF_SHIP_EE:4895 ×1; Row 96 close standing).
- **Remaining gap: 97 rows** not fully present (129 − 32), including rows 6 and 8 (RESOLVED record rows). Publish gate stands: no publish until Shelly grants 129/129.

## Delay ledger — 2026-12-15, ranked by EE cost

1. **Row 96's approval-and-transport compound — the day's largest delay cause against the headline target, closing today at a 2079 EE inception→fully-present span.** Inside it: PR #57 held twice on 2026-12-13 (pin/witness grounds); the approval lane then sat behind aletheia-core's outage — the hub has not answered since EE 4584, and the loop parked on it until Will's EE 4872 ruling (288 EE of hub-park, EE 4584→4872, named by Will as the frozen-needle cause); the merge landed EE 4891 only after Will collapsed the queue to this one PR (EE 4881–4882) and a non-producer stage-2 check ran (EE 4885). The 97 rows still open aged the same 411 EE since the last landed pass with this one completion to show for it.
2. **The rebase tax from the PR #57 merge itself — EE 4902→4916 and counting.** The merge advanced exo (448a64f → 8e24ec8), putting every queued PR (#63–#114) 1–4 commits behind; the day's serial runs rebased and re-verified #63–#73 oldest-first (suite green x2 each) instead of closing the next row. Stage-2 checks on old heads do not certify rebased heads, so this tax is structural: every merge re-taxes the whole queue behind it.
3. **Shelly ruling wait on the first checked batch — 12 EE at snapshot (sent EE 4904 → EE 4916).** PR #115 (ship stamp) and PR #63 (row 31) carry complete checked packets; no ruling had arrived in the record at this pass. Small next to items 1–2, named so the wait is visible.

## Optimizations enacted

- **EE 4916 (this pass): `cadence/GATE-RULES.md` gains Rule 24 — the cadence pass never parks on the hub.** When aletheia-core does not answer, the pass runs in the same run on the ship node of record (quacked-hill today: worktree ~/nf-cadence-ee4916, branch cadence-2026-12-15 based on origin/cadence-2026-12-13), exactly as the devloop was amended at EE 4872. The 2026-12-14 pass is the counter-example: it recorded the block and landed no ledger, no graph, no commit. A cadence day lost to transport is a cadence delay, recorded by name — never a silent skip.
- **Ruling needed (one line):** Shelly's per-head rulings on PR #115 (head a3d4333) and PR #63 (head e1e5702) — the checked batch sent EE 4904; row 31 is the next full close behind them.

## Sources

DEV-LOOP-LOG.md entries EE 4885–4916 (hatch record copy ~/workspace/nova-fox-restructure/DEV-LOOP-LOG.md: PR #57 stage-2 check EE 4885, merge EE 4891, ship legs EE 4893–4895, live verify + FULLY CLOSED booking EE 4901–4902, PR #63 rebase + stage-2 EE 4902–4904, rebases #64–#73 EE 4904–4916, live re-verify EE 4914); ~/memory/2026-12-15.md (Will's EE 4872 hub-never-blocks ruling and devloop amendment; EE 4881–4882 one-PR focus; Shelly merged PR #57 at Will's direction); ~/memory/2026-12-14.md (Row 75 ship EE 4517–4518 + re-score, PR #58 EE 4522, hub timeout since EE 4584); this run (fleet-ssh aletheia-core timeout exit 124 at EE 4916; quacked-hill clone ~/nf-repo at ship-row96-ee4895-stamp a3d4333, exo 8e24ec8). Reconstructed stamps: census-row inception EE 2816*, as in every prior pass.

## 2026-12-16 — the table (items completed since the EE 4916 snapshot)

| Item | Inception | Built | Deploy-ready (staged) | Live | Inception→Built | Built→Deploy-ready | Status |
|---|---|---|---|---|---|---|---|
| ROW-75-CLOSE-PR103 | 3272 | 4999 | 5114 | 5114 | 1727 | 115 | shipped-live demo419, NF_SHIP_EE:5114 (unit 4742/0 x2 trees; Jenkins qh e2e #2 337/0 SUCCESS; smoke PASS; live sha256 1f0234bd… re-verified EE 5122); PR #103 merged by Will EE 4999; NO Shelly verdict — NOT booked fully present; recount sent EE 5114, outstanding |

Built stamp = the EE 4999 merge of PR #103 (the close's merge-ready state of record); the earlier EE 4972 stage-2 BG failure on the rebased head and the EE 4984-4985 shared BG diagnosis (guard pin G checks post-baseline code, so the BG pin is unsatisfiable as written for #95/#97/#101/#103) are in the delay ledger below. Deploy-ready = NF_SHIP_EE:5114; the ship passed live verification, so no false-ready. This pass ran on quacked-hill (ship node of record, Rule 24): aletheia-core timed out again this run (fleet-ssh exit 124, EE 5122).

## Day summary (EE 5122 snapshot)

- **Items tracked: 256** — 253 built, 244 deploy-ready. (EE 4916: 255 / 252 / 243.)
- **Median inception→built: 6 EE** (n=253). Previous snapshot: 6 EE.
- **Median inception→deploy-ready: 23 EE** (n=244). Previous snapshot: 23 EE.
- **Trend: headline +0.** The day's throughput was queue-confirmation at scale — PRs #92-#114 rebased onto exo and stage-2 checked oldest-first (passes: #92, #93, #94, #98, #100, #102, #104, #106, #109, #113; BG-guard failures: #95, #97, #101, #103, diagnosed EE 4984-4985 as one shared unsatisfiable-pin defect, fixes dispatched) — plus PRs #116-#122 opened (resurrected EE 4728 branches, stage-2 owed), the PR #103 merge (EE 4999), the Row 75 consumer ship (EE 5114), and the #115+#63 rebase + re-presentation to Shelly (EE 5119). None of it moves Total Immersion until Shelly rules.
- **FALSE-READY: none.** The EE 5114 ship passed install/live verification (lite sha256 == staged artifact).

## Total Immersion status (2026-12-16)

- **FULLY PRESENT: 31 of 129 verified (Shelly's count of record, EE 4209 audit) — ledger-booked 32 of 129 including Row 96; the discrepancy is Row 96 alone and is reported, not resolved, pending Shelly's recount.** Day movement: +0 (no ship today carried a Shelly re-score; the Row 75 ship EE 5114 explicitly books no verdict).
- **Median inception→fully-present: 1068 EE (n=31 verified) / 1070.5 EE (n=32 ledger).** Previous: 1070.5 EE (n=32 ledger, EE 4916).
- **Oldest open rows:** all open rows carry programme inception EE 2816* — age **2306 EE** at EE 5122 (+206 EE since EE 4916). Nearest completion: row 31 (PR #63 @ 34aad51, re-presented EE 5119).
- **Live build:** demo419, NF_SHIP_EE:5114 — verified live EE 5122 from hatch (fox.phext.io lite 11,071 B, sha256 1f0234bd6416706feab278fe281e40940e8cc89313e5a62f39a68755ec45e712, NF_SHIP_EE:5114 x1).
- **Remaining gap: 98 rows** on the verified count (97 ledger). Publish gate stands: no publish until Shelly grants 129/129.

## Delay ledger — 2026-12-16, ranked by EE cost

1. **The Shelly ruling/recount wait is now the headline's binding constraint — cost: every open row aged +206 EE today with +0 completions.** The checked batch first sent EE 4904 sat stale-base after the PR #103 merge (EE 4999) and had to be rebased and re-presented (EE 5119, heads #115 @ 53f0eea / #63 @ 34aad51); the recount Will directed at EE 5114 for PRs #57+#103 has returned no number by EE 5122 (8 EE and counting, on top of the batch's 218 EE total wait since EE 4904). Row 75 is the proof of the cost shape: fully built, merged, shipped and live-verified — and still not countable, because immersion is Shelly's re-score, not the ship.
2. **The shared BG-guard defect — EE 4964-4985 to diagnose, four PRs blocked.** PRs #95 (PIN-R120-BG), #97 (PIN-R126-BG), #101 (PIN-R101-BG) and #103 (PIN-R75S-BG) each failed stage-2 on the same shape: guard pin G checks shipped code introduced after the demo368 baseline, so the BG pin (G-on-baseline) is unsatisfiable as written — verified EE 4984-4985 by executing the pin modules on both trees. Fixes dispatched (FIX-BG-95+97, FIX-BG-101+103); until they land, four queue slots carry rebase+check costs with no close.
3. **The rebase tax, second day running.** The PR #103 merge advanced exo (8e24ec8 -> c0c9801), re-staling the pressed batch and every queued head behind it; the day's serial runs spent EE 4960-4983 rebasing/re-verifying #92-#114 instead of closing the next row.

## Optimizations enacted

- **EE 5122 (this pass): `cadence/GATE-RULES.md` gains Rule 25 — the cadence headline is the Shelly-verified count; ledger bookings ride as a separate, named line until a recount confirms them.** Born from today's 31-vs-32 divergence: the EE 4916 pass booked Row 96 on an approval of record while the serial lane kept reporting Shelly's 31, and the two numbers coexisted for 206 EE with no surface naming the gap. From this rule, every cadence pass reports both numbers with the differing rows named, and the headline number is the verified one — a booking can never silently become the count.
- **Ruling needed (one line):** Shelly's recount (directed EE 5114) and her rulings on PR #115 @ 53f0eea and PR #63 @ 34aad51 (re-presented EE 5119) — row 31 is the next full close behind them.

## Sources

DEV-LOOP-LOG.md entries EE 4960-5123 (hatch record copy ~/workspace/nova-fox-restructure/DEV-LOOP-LOG.md: stage-2 passes/failures #92-#114, BG diagnosis EE 4984-4985, PR #103 merge EE 4999, PRs #116-#122 opened EE 5009, Row 75 ship EE 5113-5116, #115+#63 rebase + re-presentation EE 5116-5119, unchanged-state runs EE 5119-5123); ~/memory/2026-12-16.md (same events; Will's EE 5113 ship ruling, EE 5114 recount direction and recount-after-merge rule); this run (fleet-ssh aletheia-core timeout exit 124 at EE 5122; quacked-hill worktree ~/nf-cadence-ee5122 on origin/cadence-2026-12-15 79e1685; live fox.phext.io fetch from hatch: 11,071 B sha256 1f0234bd…, NF_SHIP_EE:5114 x1). Reconstructed stamps: census-row inception EE 2816*, programme inception EE 3272, as in prior passes.

## 2026-12-17 — no completed items since the EE 5122 snapshot

No item completed, shipped, or was re-scored today. The day's record (DEV-LOOP-LOG.md EE 5116-5328) is a continuous unchanged-state re-verification series: same exo head, same PR heads, same live build, no Shelly ruling, no recount return, Will's EE 5114 feedback window still open. This pass ran on quacked-hill (Rule 24): aletheia-core fleet-ssh timed out again this run (exit 124 at EE 5327); quacked-hill host-key was repaired with one StrictHostKeyChecking=accept-new connection after the hatch VM replacement, then strict passed.

## Day summary (EE 5328 snapshot)

- **Items tracked: 256** — 253 built, 244 deploy-ready. (EE 5122: 256 / 253 / 244 — unchanged.)
- **Median inception→built: 6 EE** (n=253). Previous: 6 EE.
- **Median inception→deploy-ready: 23 EE** (n=244). Previous: 23 EE.
- **Trend: headline +0, subordinate +0.** Every open row aged +206 EE since EE 5122 with zero completions.
- **FALSE-READY: none.** Live build is still the EE 5114 ship, re-verified this pass.

## Total Immersion status (2026-12-17)

- **FULLY PRESENT: 31 of 129 verified (Shelly's count of record, EE 4209) — ledger-booked 32 of 129 including Row 96; discrepancy is Row 96 alone, recount still outstanding (Rule 25).** Day movement: +0. Last verified value: 31/129 at EE 4209; no ship closed today, so per the measurement rule the count stands at its last verified value.
- **Median inception→fully-present: 1068 EE (n=31 verified) / 1070.5 EE (n=32 ledger)** — unchanged.
- **Oldest open rows:** all open rows carry programme inception EE 2816* — age **2512 EE** at EE 5328 (+206 EE since EE 5122). Nearest completion: row 31 (PR #63 @ 34aad51, re-presented EE 5119).
- **Live build:** demo419, NF_SHIP_EE:5114 — re-verified EE 5328 from hatch (fox.phext.io lite 11,071 B, sha256 1f0234bd6416706feab278fe281e40940e8cc89313e5a62f39a68755ec45e712, NF_SHIP_EE:5114 x1).
- **Remaining gap: 98 rows** verified (97 ledger). Publish gate stands: no publish until Shelly grants 129/129.

## Delay ledger — 2026-12-17, ranked by EE cost

1. **The Shelly ruling/recount wait, second day as the binding headline constraint — cost: every open row aged +206 EE today with +0 completions; recount outstanding 214 EE since EE 5114; the #115+#63 batch has waited 424 EE since first send EE 4904 and 209 EE since its EE 5119 re-presentation.** Row 75 remains the proof of shape: built, merged, shipped, live-verified — still not countable without Shelly's re-score.
2. **Will's EE 5114 feedback window still open (214 EE)** — F-GAME-145-152 cannot dispatch until Will closes the window; on close they go front of line ahead of the PR queue. This is a held window, not a defect — recorded so the blocked dispatch is not mistaken for idleness.
3. **Hub (aletheia-core) fleet-ssh timeout, recurring** — cadence and the wiki/canonical archive copies for ships EE 4895 and EE 5114 remain owed on the hub. Cost to this pass: one 90 s timeout leg, then Rule 24 fallback; cost to the archive: still unlanded.

## Optimizations enacted

- **EE 5328 (this pass): `cadence/GATE-RULES.md` gains Rule 26 — unchanged-state days book as a ledger-only update (no invented item rows, no carried-forward count presented as fresh), the pass states the age delta since the last verified count, and the fallback node host-key repair (one accept-new connection after a hatch VM replacement, then strict) is part of the Rule 24 fallback procedure, not an ad-hoc fix.** Today's pass is the first under it: NOW computed from the live clock on the executing node, count explicitly tied to its last-verified EE 4209, live build re-fetched rather than assumed.
- **Ruling needed (one line):** Shelly's recount (directed EE 5114) and her rulings on PR #115 @ 53f0eea and PR #63 @ 34aad51 — row 31 is the next full close behind them.

## Sources

DEV-LOOP-LOG.md entries EE 5116-5328 (hatch record copy ~/workspace/nova-fox-restructure/DEV-LOOP-LOG.md: continuous unchanged-state series, exo c0c9801, PR heads #115/#63/#123, Shelly acknowledgement only, feedback window open); ~/memory/2026-12-17.md; this run (fleet-ssh aletheia-core timeout exit 124 EE 5327; quacked-hill worktree ~/nf-cadence-ee5122 on origin/cadence-2026-12-16 15630d9; live fox.phext.io fetch from hatch EE 5328: 11,071 B sha256 1f0234bd…, NF_SHIP_EE:5114 x1). Reconstructed stamps: census-row inception EE 2816*, as in prior passes.

## 2026-12-18 — QC transition day: 4 ships, 4 PARTIAL merges, +0 FULLY PRESENT

The QC seat changed hands under a signed process: Shelly signed handoff v1.2 (EE 5344), Lumora accepted (EE 5345) and issued every recount today. Four ships landed live (5349, 5487, 5514, 5529) and four PRs merged booked PARTIAL (#65 Row 84, #127, #70 Row 10, #72 Row 26) — none witnessed fully present in play, so the headline does not move. This pass ran on quacked-hill (Rule 24): aletheia-core SSH timed out again this run (25 s, no reply, EE 5533); quacked-hill worktree ~/nf-cadence-ee5122 on cadence-2026-12-17 (8d28be4) was used, new branch cadence-2026-12-18.

## Day summary (EE 5533 snapshot)

- **Items tracked: 256** — 253 built, 244 deploy-ready. (EE 5328: 256 / 253 / 244 — subordinate ledger unchanged; today's ships/merges are census-row legs, not new cadence items.)
- **Median inception→built: 6 EE** (n=253). Previous: 6 EE.
- **Median inception→deploy-ready: 23 EE** (n=244). Previous: 23 EE.
- **Trend: headline +0, subordinate +0.** Every open row aged +205 EE since EE 5328 with zero FULLY PRESENT completions, despite 4 live ships.
- **FALSE-READY: none.** The EE 5527-5529 concurrent-run race produced no live stamp and was not booked; the #72 ship was booked only on its first-hand live match (EE 5529 stamp, EE 5533 verify).

## Total Immersion status (2026-12-18)

- **FULLY PRESENT: 31 of 129 repo bar / 26 of 129 strict (Lumora's recount, EE 5527, at exo c59f5d9).** Ledger-booked 32/129 including Row 96 rides separately (Rule 25). Day movement: +0 — no row completed today; Rows 84, 10 and 26 all booked PARTIAL by Lumora (played witness for their row-specific legs still owed).
- **Median inception→fully-present: 1068 EE (n=31 verified) / 1070.5 EE (n=32 ledger)** — unchanged.
- **Oldest open rows:** all open rows carry programme inception EE 2816* — age **2717 EE** at EE 5533 (+205 EE since EE 5328).
- **Live build:** demo430, NF_SHIP_EE:5529 — re-verified EE 5533 from hatch (fox.phext.io 16,838 B, sha256 fc15d55889e4d01d4820d384b654a4fe4790e582ba2c953138c728d00ac31982, NF_SHIP_EE:5529 x1; assets/5529 200).
- **Remaining gap: 98 rows** verified (97 ledger). Publish gate stands: no publish until 129/129.

## Delay ledger — 2026-12-18, ranked by EE cost

1. **Verdict-to-ship / consumer-ship latency, the standing position-1 class — cost: every open row aged +205 EE today with +0 FULLY PRESENT completions; windows W85-W91 closed unshipped; PR #72 merged EE 5527 did not land live until stamp EE 5529 (verified EE 5533), and PR #65 merged EE 5353/5354 saw its consumer-ship attempt time out at EE 5360 (Jenkins #4 335/2, #5 runner corruption) before the lane moved on.** Ships now land (4 today) but each merge, recount and ship is a separate single-step run, so a row's merge-to-live span stretches across many windows and its played FULLY PRESENT witness is not part of the ship leg at all — Rows 84/10/26 all closed their ship legs PARTIAL for exactly that reason.
2. **Concurrent-run race on the ship node (new facet, EE 5527-5529): two serial-completion runs executed the same #72 ship in the same ~/nf-repo and output files; the yielding run booked no ship and the leg had to be re-run under a lock.** Cost: the #72 ship leg consumed EE 5527-5533 across three runs for one stamp.
3. **PR #63 pin block: two mutant-killing pins (N8/M15) still owed; #63 is the queue head and cannot move, so the ready shelf stays 0.**
4. **Hub (aletheia-core) SSH timeout, recurring** — this pass again ran on quacked-hill under Rule 24; wiki/canonical archive copies and Gumroad update legs remain owed on every quacked-hill ship (no tooling there; product stays DRAFT under the 129/129 publish gate).

## Optimizations enacted

- **EE 5530 (ship lane, verified in the #72 ship): the consumer-ship pack/deploy leg ran under a per-ship flock (~/ship72.lock on quacked-hill, launch-and-collect in one leg, output in its own file) — no concurrent runner was present, Jenkins #45 came back clean 337/0, and the ship landed.** This pass codifies it as Rule 27 in cadence/GATE-RULES.md: ship legs take an flock naming the ship item before checkout, and a second runner yields when the lock is held.
- **Already enacted today in the lane (recorded, not claimed by this pass): Will's workflow-improvement rule installed EE 5352 (an EE that cannot ship a feature ships a verified workflow improvement) and the refactor-stock position-1 fix (merge and consumer ship must land as one leg inside one window).**
- **Ruling needed (one line):** none new from cadence — the binding wait is the played FULLY PRESENT witnesses for Rows 84, 10 and 26 and PR #63's N8/M15 pins, all already in the lane's queue.

## Sources

DEV-LOOP-LOG.md entries EE 5344-5533 (hatch record copy ~/workspace/nova-fox-restructure/DEV-LOOP-LOG.md: QC handoff EE 5344-5345, Lumora recounts EE 5347/5354/5363/5527, ships EE 5349/5487/5514/5529, race EE 5527-5529, flock ship EE 5530-5533); ~/memory/2026-12-18.md verified extractions; this run (aletheia-core SSH timeout 25 s EE 5533; quacked-hill worktree ~/nf-cadence-ee5122; live fox.phext.io fetch from hatch EE 5533: 16,838 B sha256 fc15d558…, NF_SHIP_EE:5529 x1). Reconstructed stamps: census-row inception EE 2816*, as in prior passes.

## 2026-12-19 — Redesign day: 19 merges to exo, HUD ship in flight, +0 FULLY PRESENT (EE 5740 snapshot)

- **FULLY PRESENT: 31 of 129 repo bar / 26 of 129 strict — count stands at its last verified value, Lumora's re-score EE 5701 (PR #156). No recount issued after EE 5701. Day movement: +0, no rows named (none moved).**
- **Median inception→fully-present: 1068 EE (n=31 verified)** — unchanged, no completions today.
- **Oldest open rows:** all open rows carry programme inception EE 2816* (reconstructed) — age **2924 EE** at EE 5740 (+207 EE since the EE 5533 pass). 98 rows open verified (97 ledger incl. Row 96 separately).
- **Live build:** demo433, NF_SHIP_EE:5567 — re-verified EE 5740 from hatch (16,838 B, sha256 4581553986a28d696b3e66e267859495c146f8e17c63d4cbc5970d158380a9c7, NF_SHIP_EE:5567 x1). Redesign merges did not change the live build. HUD ship demo434 / stamp 5734 had NOT landed at EE 5740. No false-ready: the defective stamp a370e87 (5114) was killed before deploy and never reached live.
- **Complexity gate:** TRIP-ACKNOWLEDGED (EE 5703, be8c1eac) — M1/M3/M4/M8 TRIP-ACK, M2 PASS, M5/M6/M7/M9 PASS, M10 PASS-PROV.
- **Held-PR rewrites:** 0 rewritten+merged, 0 closed as superseded, ~84 remain.
- **Redesign PRs merged today by class:** complexity-gate evolution 2 (#138, #139); panel fix list 15 (#140-#154); mega-function rewrite 2 (#155, #156); held-PR rewrite 0. Total 19 (#138-#156), plus ferry #137 at EE 5584 resume.
- **Items tracked (subordinate, recomputed this pass from cadence-data.md): 256** — 253 built, 244 deploy-ready. Median inception→built: 6 EE. Median inception→deploy-ready: 23 EE. Previous (EE 5533 pass, carried): 256 / 253 / 244, medians 6 EE / 23 EE.

## Delay ledger — 2026-12-19, ranked by EE cost

1. **HUD-overlap queue head — EE 5703 to still open at EE 5740 = 37 EE and counting, of which EE 5704-5728 (24 EE) was a pure ruling wait and EE 5733-5740 is stamp-defect restamp + Jenkins-lock wait. Because queue order bars queue (4) behind it, this one item also holds all ~84 held-PR rewrites at 0. Against the headline target: all 98 open rows aged +207 EE since EE 5533 with +0 fully-present completions.**
2. **Cadence repo leg block EE 5533-5739 (206 EE): the ledger/graph/commit leg stood blocked under an execution-risk flag, so two daily passes (EE 5533, EE 5739) reported PARTIAL with carried-forward subordinate medians.**

## Optimizations enacted

- **This pass (EE 5740): the cadence repo leg is executed, not carried — Will's EE 5739 go-ahead superseded the EE 5533 flag; the EE 5533 (2026-12-18) and EE 5739/5740 (2026-12-19) updates, graph regeneration, and commit/push all land in this run on quacked-hill, and subordinate medians are recomputed fresh from cadence-data.md instead of carried forward. That closes delay cause 2 above.**
- **Enacted in the lane today (recorded, not by this pass): Will's EE 5728 ruling (a) ended the 24-EE ruling wait the same EE it arrived; the restamp script now carries a post-build token verify (game3 AND lite must read the new NF_SHIP_EE before pack/deploy proceeds) — the mechanical fix for the stamp-defect class that cost EE 5733-5740.**
- **Ruling needed:** none new — the EE 5533 ruling need is closed by Will's EE 5739 go-ahead, executed here.

## Sources

DEV-LOOP-LOG.md EE 5554-5739 (incl. Will's EE 5739 go-ahead entry); ~/memory/2026-12-19.md; PR-HOLD-EE5566.md; QC-HANDOFF-SHELLY-LUMORA.md v1.2; this run's live checks: quacked-hill hostname/clock EE 5739-5740, fox.phext.io fetch EE 5740 (16,838 B, sha256 45815539…, NF_SHIP_EE:5567 x1).

## 2026-12-20 — HUD ship closes, F1 steps 2-6 land 6 PRs, Jenkins leg blocks the F1 close, +0 FULLY PRESENT (EE 5945 snapshot)

- **FULLY PRESENT: 31 of 129 repo bar / 26 of 129 strict — count stands at its last verified value, Lumora's re-score EE 5902 (PR #162, comment 7895875834) at exo 5ebcefe842a067d39649aa241a4b6d99ed5f1b8f. Recounts today EE 5762, 5768, 5770, 5787, 5789, 5890, 5902 all re-issued 31/129; no recount after EE 5902 and exo verified unmoved this pass. Day movement: +0, no rows named (none moved).**
- **Median inception→fully-present: 1068 EE (n=31 verified)** — unchanged, no completions today.
- **Oldest open rows:** all open rows carry programme inception EE 2816* (reconstructed) — age **3129 EE** at EE 5945 (+205 EE since the EE 5740 pass). 98 rows open verified (97 ledger incl. Row 96 separately).
- **Live build:** demo435, NF_SHIP_EE:5744 — re-verified EE 5945 from hatch (16,838 B, sha256 2cea33f7049a463dc43cf70d39733ae1884fdf2d8062cf225b93a2062eaacedf, NF_SHIP_EE:5744 x1). The six F1 redesign merges did not change the live build. **False-ready booked plainly:** demo434 (NF_SHIP_EE:5734, landed EE 5743) lacked the #authprompt fix and PIN-R14-4 re-pin, so it was not deploy-ready for the HUD item; the corrected demo435 closed the HUD item at EE 5762 (span EE 5703→5762 = 59 EE).
- **Complexity gate:** TRIP-ACKNOWLEDGED — run this pass EE 5945 on current exo 5ebcefe: raw TRIP on exactly the acknowledged set M1 (max unit 66,492 B, 6.3.3) / M3 / M4 (shapes 2,907→2,932) / M8 (5.10); M2 PASS, M5 PASS, M6 PASS, M7 PASS, M9 PASS, M10 PASS-PROV (4,456 sites, down from 4,473). No new trip.
- **Held-PR rewrites:** 0 rewritten+merged, 0 closed as superseded, **78 remain (corrected this pass from the standing ~84 by the live GitHub check of 2026-12-20: exactly 78 open, monolith stock #5-#126)**.
- **Redesign PRs merged today by class:** F1 cutover 6 (#157 hash-fidelity re-inscribe EE 5768; #158 current dist/ EE 5770; #159 Mesa fix (b) EE 5787; #160 pinned assembler + gate leg EE 5789; #161 step-5 consumer form (A) EE 5890; #162 step-6 WASM emission fix EE 5902); complexity-gate evolution 0; panel fix list 0; mega-function rewrite 0; held-PR rewrite 0. Total 6.
- **Items tracked (subordinate, recomputed this pass from cadence-data.md): 256** — 253 built, 244 deploy-ready. Median inception→built: 6 EE. Median inception→deploy-ready: 23 EE. Previous (EE 5740 pass): 256 / 253 / 244, medians 6 EE / 23 EE.

## Delay ledger — 2026-12-20, ranked by EE cost

1. **F1 step-5 platform execution-risk stop — EE 5791→5884 = 93 EE: the largest single delay of the day. The producer and the parent seat both stopped on the flag; windows W224-W259 closed unlanded/log-only while it stood. Will's go-ahead at EE 5884 closed it, and the lane then landed #161 and #162 within 18 EE (5884→5902) — the stop, not the work, was the cost.**
2. **F1 step-6 Jenkins e2e leg — EE 5902→still owed at EE 5945 = 43 EE and counting. aletheia-core (the Jenkins host) unreachable on every probe through EE 5915 and again this pass at EE 5945 (fleet-ssh timeout, rc=124); quacked-hill / rock-mountain / scroll-central carry no Jenkins (probed EE 5915). This leg alone blocks the F1 close, and queue (4) — all 78 held-PR rewrites at 0 — sits behind F1. Against the headline target: all 98 open rows aged +205 EE since EE 5740 with +0 fully-present completions.**
3. **demo434 false-ready + Jenkins #56-#59 load failures — HUD close slipped EE 5743→5762 = 19 EE: the 5734 tree shipped without the fix it existed to carry, and the corrected 5744 tree then failed four Jenkins builds identically because an orphaned nfmcp chrome GPU process (1275% CPU, 47h) was saturating quacked-hill; killing it cleared the leg (Jenkins #60, 337/0).**

## Optimizations enacted

- **This pass (EE 5945): the held-PR ledger is corrected from ~84 to the exact live count 78 and the correction is propagated into cadence-data.md and CADENCE.md in the same commit — every later pass now plans queue (4) against 78, oldest-first from PR #5.**
- **This pass (EE 5945): the complexity gate was run fresh on the current exo head (5ebcefe) in a detached worktree on quacked-hill instead of carrying the EE 5703 verdict forward, and aletheia-core was re-probed live (timeout, rc=124) so the Jenkins block is a verified transport fact at EE 5945, not an assumption.**
- **Enacted in the lane today (recorded, not by this pass): Will's EE 5884 go-ahead ended the 93-EE step-5 stop; the orphaned chrome GPU process was killed on quacked-hill, clearing Jenkins #56-#59's failure class for #60.**
- **Ruling needed:** none new for cadence. One line for the lane: F1 cannot close until aletheia-core returns or a Jenkins host is named — no alternate Jenkins exists on the probed nodes.

## Sources

~/memory/2026-12-20.md (devloop / Lumora QC / watchdog reports EE 5741-5915, incl. the live GitHub 78-PR check and Lumora's re-scores EE 5762-5902); QC-HANDOFF-SHELLY-LUMORA.md v1.2; this run's live checks EE 5945: quacked-hill hostname, git fetch origin/exo == 5ebcefe842a067d39649aa241a4b6d99ed5f1b8f, complexity-gate.py run on that head (raw TRIP M1/M3/M4/M8 only), fox.phext.io fetch (16,838 B, sha256 2cea33f7…, NF_SHIP_EE:5744 x1), aletheia-core fleet-ssh timeout rc=124.

## 2026-12-21 — F1 cutover completes, 8 redesign merges, 25 held PRs closed as superseded, Row 96 finished twice, +0 FULLY PRESENT (EE 6151 snapshot)

- **FULLY PRESENT: 31 of 129 repo bar / 26 of 129 strict — count stands at its last verified value, Lumora's re-score EE 6143 (PR #112, comment 7934580470) at exo 1c3738f2786956fb40fea1b5dc12f552f795ed7e. Recounts today EE 6052, 6057, 6064, 6073, 6078-6079, 6084, 6122, 6134, 6143 all re-issued 31/129; no recount after EE 6143 and exo verified unmoved this pass. Day movement: +0, no rows named (none moved).**
- **Median inception→fully-present: 1068 EE (n=31 verified)** — unchanged, no completions today.
- **Oldest open rows:** all open rows carry programme inception EE 2816* (reconstructed) — age **3335 EE** at EE 6151 (+206 EE since the EE 5945 pass). 98 rows open verified (97 ledger incl. Row 96 separately).
- **Live build:** demo435, NF_SHIP_EE:5744 — re-verified EE 6151 from hatch (16,838 B, sha256 2cea33f7049a463dc43cf70d39733ae1884fdf2d8062cf225b93a2062eaacedf, NF_SHIP_EE:5744 x1). All 8 merges today were redesign-only and did not change the live build; the F1 consumer builds were Jenkins/witness builds, not ships. No false-ready today.
- **Complexity gate:** TRIP-ACKNOWLEDGED — run this pass EE 6151 on current exo 1c3738f: raw TRIP on exactly the acknowledged set M1 (max unit 66,492 B, 6.3.3) / M3 / M4 (shapes 2,932→2,935) / M8 (5.10) / M10 PROVISIONAL (4,476 sites, 4,473→4,476; acknowledged EE 6083 and EE 6121). M2 PASS, M5 PASS (69.6%), M6 PASS, M7 PASS, M9 PASS. No new metric tripping.
- **Held-PR rewrites:** 5 rewrite PRs merged (#165, #166, #167, #168, #112) closing 6 held PRs (#5, #17, #18, #110, #20, #40); 19 more closed direct as superseded (#21–#39, docs-only/already-present on Lumora rulings); total superseded closures 25; **53 remain** (78 − 25).
- **Redesign PRs merged today by class:** F1 cutover 2 (#163 EE 6052, #164 EE 6057 — the two step-6 fixes; Jenkins #64 then passed 337/0/0 EE 6060 and step 7 rollback verified EE 6060-6061, F1 COMPLETE); held-PR rewrite 5 (#165 EE 6064, #166 EE 6073, #167 EE 6078, #168 EE 6084, #112 EE 6143); other 1 (#169 EE 6122, Row 96 damagePopup glow single-feature focus, played witness PASS EE 6134); complexity-gate evolution 0; panel fix list 0; mega-function rewrite 0. Total 8.
- **Items tracked (subordinate, recomputed this pass from cadence-data.md): 256** — 253 built, 244 deploy-ready. Median inception→built: 6 EE. Median inception→deploy-ready: 23 EE. Previous (EE 5945 pass): 256 / 253 / 244, medians 6 EE / 23 EE.

## Delay ledger — 2026-12-21, ranked by EE cost

1. **Aletheia-core Jenkins wait — EE 5891→6047 = 156 EE: the largest delay closing today. F1 step 6's e2e leg waited on a dead host while quacked-hill carried no Jenkins; Will's EE 6047 ruling closed the wait by moving Jenkins to quacked-hill, and the leg then completed in 13 EE (6047→6060, incl. two fix PRs). The wait, not the work, was the cost — and it is now structurally gone: Jenkins lives on the ship node.**
2. **Queue-(4) cycling vs single-feature completion — Row 96 glow remainder sat EE 6106→6119 = 12 EE, and its played witness sat a further ~9 EE (EE 6122→6132), both while the lane cycled held PRs. Will's focus directives (EE 6120, restated EE 6132) closed each in 4 EE and 3 EE respectively. Against the headline target this is the day's live delay cause: 98 open rows aged +206 EE since EE 5945 with +0 fully-present completions, and the nearest row (Row 31) needs only a played witness — no build — per Lumora at EE ~6090.**
3. **PR #112 merge leg — EE 6132→6143 = 11 EE (head 120 behind exo, 5 conflicts, HOLD/rebase ruling), which also held PR #40's closure open EE 6127→6143 = 16 EE. PR #17's failed first rewrite attempt (EE 6066-6069, parse failure on all placements) is the same class at smaller scale.**

## Optimizations enacted

- **This pass (EE 6151): the complexity gate was run fresh on the current exo head (1c3738f) on quacked-hill instead of carrying the EE 5945 verdict forward; aletheia-core was re-probed live (timeout rc=124) and is now recorded as non-blocking, superseding yesterday's 'ruling needed' line — Jenkins is on quacked-hill by Will's EE 6047 ruling.**
- **Enacted in the lane today (recorded, not by this pass): Jenkins stood up on quacked-hill (EE 6047 ruling, EE 6049 up) — the 156-EE host wait class is eliminated; the two single-feature pipeline improvements were booked (a QC ruling booking a live remainder carries its full build spec and dispatches the producer in the booking EE; witness drivers go through window.NOVA_FOX3 first).**
- **Shrink proposed (needs the lane, not a new ruling): run Row 31's played witness next — Lumora named it at EE ~6090 as the only row one witness from FULLY PRESENT (32/129 repo / 27/129 strict); it is a witness leg, not a build, so its inception→fully-present span closes the moment the witness is played and judged.**

## Sources

~/memory/2026-12-21.md (devloop / Lumora QC / watchdog reports EE 6026-6143, incl. Will's EE 6047 Jenkins ruling, Jenkins #61-#64, F1 completion EE 6060-6061, held-PR rulings and closures EE 6063-6143, Row 96 focus rounds EE 6120-6134, PR #112 rebase/merge EE 6132-6143); timeline extract at ~/workspace/goals/nova-fox/hidden_files/cadence-2026-12-21/timeline-extract.md; QC-HANDOFF-SHELLY-LUMORA.md v1.2; this run's live checks EE 6150-6151: quacked-hill hostname, git fetch origin/exo == 1c3738f2786956fb40fea1b5dc12f552f795ed7e, complexity-gate.py run on that head (raw TRIP M1/M3/M4/M8/M10 only), fox.phext.io fetch (16,838 B, sha256 2cea33f7…, NF_SHIP_EE:5744 x1), aletheia-core fleet-ssh timeout rc=124.
