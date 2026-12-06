# Nova Fox Total Immersion enhancement pass — INKLING work package results (EE 2972)

**Route used.** Hub aletheia-core (100.88.154.1) via the standing SSH recipe; per-node
llama-server `http://127.0.0.1:8090/v1/chat/completions` (OpenAI-compatible), reached by
hub→node SSH. Tooling of record `wbic16/inkling` verified at hub `~/inkling`
(README / AVAILABILITY.md: seats are per-node llama-server on :8090, mailbox + SQ carried
self; the inkling runtime has no filesystem access, so the dispatcher supplied the
grep/branch evidence in each prompt — every inkling return says so itself).
Budget law honoured: all three jobs sent with `max_tokens: 4096` (gameplay class).
No inference ran on this VM. Tree of record: hub `~/nf-repo` @ `79f74dd`, builds/demo316.

**Health sweep (hub→node SSH, `curl :8090/health`).**
OK (`{"status":"ok"}`): elven-path, orchid-flow, ni-knight, quacked-hill,
lighthouse-omen, halycon-vector.
No answer (SSH/curl returned empty): ashfall-haven, logos-prime, west-lincoln.
yeet-max: SSH connection timed out — tailscale status on the hub shows it
**offline, last seen 5d ago**. Those four nodes served nothing; named as failures below.

---

## Job 1 — B-d locate sweep, rows 22 / 69 / 86

**Served by:** inkling-elven-path (Q4_K) — and, because of a dispatcher payload race
(see Failures), the identical job was also answered independently by
inkling-orchid-flow (Q4_K) and inkling-ni-knight (Q4_K). **All three seats agreed on
all three verdicts.** Usage: elven-path 3217 completion tokens, orchid-flow 1941,
ni-knight 2780.

### Row 22 — F-GAME-50 Hall name → **LOCATED (as a purge / absence)**
- Inkling verdict (×3, unanimous): the feature is a naming purge, realised as absence.
  `grep "F-GAME-50"` in builds/demo316 = 0 hits; no fixture tag in-tree.
  Player-visible text reads "The Unexpected Hall": game3.js:3205 (the internal
  `BEAT-barrow` id, whose line reads "The Unexpected Hall, Fox. Find the Shadow…"),
  3209, 3220, 3221. `realmName()` at game3.js:249; HUD at 14521–14522.
- Dispatcher synthesis (mine, hub-verified): the definition lives in the design record —
  `design/FEEDBACK-PLAY-EE1405.md`: "stop calling The Hall 'The Barrow'"; shipped EE 1440
  (`design/SIGNOFF-LIST-EE1603.md`, consumer-ee1438 RESULT: producer commit e198dd7,
  landed 374a6da). In demo316, capital-`Barrow` count is **0** in game3.js, test3.mjs and
  index.html; lower-case "barrow" survives only in terrain/geology senses (the barrow
  hill/shaft, test3.mjs:699/2657/2675) and the internal `BEAT-barrow` id, whose split
  name is pinned as "The Unexpected Hall" at test3.mjs:2740. State: **live and complete
  as a purge; no F-GAME-50-tagged fixture in demo316** (the fixture text lives in
  ACCEPTANCE-FIXTURES.md, outside the tree build).

### Row 69 — F-GAME-119 mobile presentation (first form) → **LOCATED**
- Inkling verdict (×3, unanimous): live CSS in the HTML shells, not game3.js —
  index.html:703, 1018, 1025, 1067, 1076, 1094, 1105, 1117, 1159, 1202 and the identical
  page3.html lines (phone / landscape / short-height rules, EE 1725);
  test3.mjs:16907–16962 full fixture checks (legs 1–4 + grid); verify-grid-119.mjs
  present (the EE 1725 grid driver).
- Dispatcher synthesis (mine): this **refutes the EE 2816 scoping note** for the current
  tree — the tag was absent in demo300's game3.js-centred search because the feature
  lives in page3.html/index.html CSS. The program's warning that F-GAME-130 mobile code
  is a different row stands, but it is not the whole mobile story: F-GAME-119's own
  code is present and fixture-pinned in demo316.

### Row 86 — F-GAME-124 Nova Heart fully heals → **LOCATED**
- Inkling verdict (×3, unanimous): live mechanism — game3.js animate() quest branch,
  **game3.js:18779 `state.hp = state.maxHp;`** as the FIRST effect inside the
  checkQuest-true branch, before `recordSnapshot("quest")`. Fixture pins
  test3.mjs:17266–17280; played check cdp_test3.mjs:1289–1300 ("collecting the Nova
  Heart fully heals immediately — hp === maxHp and HUD reads HP 20 / 20").
  The second `state.hp = state.maxHp` at game3.js:19615 is `speedrunArm()`'s clean
  start, NOT this feature.
- Dispatcher synthesis (mine): the program RESULT §B-d note is confirmed in substance —
  the only mechanism is the instant set; its Ti problem is real (no heal-over-time).
  The "transition explicitly killed" detail sits at game3.js:14517 (F-GROK-9 (c):
  the low-HP wash renders with `transition = "none"`, as flashDamage kills #dmg's).

**Job 1 headline: 3/3 LOCATED, 0 NOT-IN-TREE** — two of the three (69, 86) with
fixture + mechanism in-tree; row 22 located as a completed purge with no in-tree tag.

---

## Job 2 — Cheap-completions audit (all judgments DERIVED)

**Served by:** inkling-quacked-hill (Q4_K), 2250 completion tokens. Its ranked list
agrees line-for-line with the dispatcher's independent ranking from gap_table.md
(mine, checked after the return arrived). Rule applied: cheap = every missing leg
supplied by an already-shipped system, no new mechanism — Sm→M3 scent classes,
Ta→M6 shape keys, To→M4 touch seams, So→M5 sound assignments (M1 signatureVoice
only where the leg is a monster voice).

### Ranked list (DERIVED throughout)
**1 leg missing (3 rows)**
- 12 Collectibles encounter — Sm → M3
- 108 Coin/credit audio + collection identity — Sm → M3
- 111 F-GAME-134 click to place blocks — Sm → M3 († Ti credit is audit-thin; if it
  falls, 111 leaves this tier)

**2 legs missing (11 rows)**
- 33, 44, 88, 93, 124, 127, B-1 — Sm → M3 · Ta → M6
- 47 Quest Givers S1 (Seren) — To → M4 · Sm → M3
- 84 F-GAME-122 Bouncer can be attacked — So → M5 · Sm → M3
- 66 Atmosphere stack, 102 Graphics #2 — To → M4 · Ta → M6

**3 legs missing (21 rows)**
- 2, 89, 96, 117 — So → M5 · To → M4 · Sm → M3
- 7, 10, 23, 61, 67, 70, 72, 83, 100, 106, 109, 113, 115, 116, 119, 120, 123 —
  To → M4 · Sm → M3 · Ta → M6

**Dispatcher extension (mine, DERIVED, beyond the packet sent to the inkling):**
the same rule extends to the 4-leg PARTIAL rows whose missing set is exactly
{So, To, Sm, Ta} — rows 1, 5, 11, 13, 18(So,To,Ta only — 3 legs, M5/M4/M6),
24, 28, 29, 30, 31, 45, 49, 51, 53, 54, 55, 56, 57, 58, 59, 63, 68, 74, 77, 79, 82,
85, 92, 94, 97, 99, 103, 104, 107, 110, 121, 122, 125, 126, D-2 and 161's
{So,To,Sm} subset — all formally cheap by the stated rule, at 4 legs each.
NOT cheap under the rule: every row with a Ti leg missing (Ti needs a designed
mechanism — rows 9, 22, 26, 27, 35, 43(Ti), 65, 69, 75, 86, 87, 90, 95, 101, 114,
118 and the INTERNAL rows), and the monster rows 16/20/25/34/36/38–42/48 whose
blocker is the strict-reading audio INDIRECT leg, not a channel an assignment
system supplies. Caveat the inkling did not flag and I do (DERIVED): "cheap" here
means *assignment-shaped*, not *verified-site-exists* — Job 3 shows M4b/M5b
producers failed to find discrete sites for many such rows, so several of these
will drop out at site-search time exactly as rows did in M5b.

---

## Job 3 — Verification slice: M6-RESCORE's 16 candidates vs the M4b/M5b branches

**Served by:** inkling-halycon-vector (IQ2_M) — with a defect: it burned the full
4096-token budget in `reasoning_content` (11,272 chars) and returned **empty
`content`** (finish_reason: length). Its reasoning contains a complete per-candidate
analysis, quoted in substance below and labelled as reasoning-only; the final table
below is the dispatcher's synthesis, verified directly against the branch code
(hub `git show` of both branch tips), which is the ground truth either way.

Branch evidence (dispatcher-verified):
- **M5b** `origin/ee2875-m5b-sound-remainder` (demo309): landed rows 11 (partial),
  31, 37, 49, 51, 53, 59+125 (one site), 74, 79 — DIAGNOSIS-M5B-ee2875.md +
  PIN-M5B pins in demo309/test3.mjs. Candidates 5, 13, 24, 28, 29, 54, 77, 97, 104
  are on its NOT-LOCATED list.
- **M4b** `origin/ee2876-m4b-touch-remainder` (demo310): `M4B_ASSIGN` table at
  demo310/game3.js:348–379 — landed 28, 54, 109 (among candidates); `seam: null`
  (confirmed unseamed) 11, 13, 46; candidates 5, 24, 77, 97, 104 **absent from the
  table entirely** (the inkling called these CANNOT TELL; the branch code resolves
  them — no entry, no `m4bTouch` call — to NOT LANDED).

### Per-candidate verdicts (legs the RESCORE said ride M4b/M5b)
| Row | Needed | Verdict per leg | Candidate tally |
|---|---|---|---|
| 5 | So (M5b), To (M4b) | So NOT LANDED (M5b not-located: no discrete reveal act) · To NOT LANDED (absent from M4B_ASSIGN) | none landed |
| 11 | So, To (+Sm, M3-unmapped, outside both branches) | So **LANDED, partial** (PIN-M5B-11: uiSound "preview" at showMonsterIntro portrait display; banter portrait unassigned) · To NOT LANDED (M4B_ASSIGN seam: null — portraits have no click/selection listener) | partial |
| 13 | So, To (+Sm) | So NOT LANDED (not-located: no open/close act) · To NOT LANDED (seam: null — network answer as toast, no contact point) | none landed |
| 24 | So, To | So NOT LANDED (not-located: no discrete acceleration event) · To NOT LANDED (absent from M4B_ASSIGN) | none landed |
| 28 | So, To | So NOT LANDED (not-located: challenge already carries shipped captainRoar, not forced) · To **LANDED** (M4B_ASSIGN 28: A2 at the guardian's own landed-hit branch) | partial |
| 29 | So | So NOT LANDED (not-located: stepJoy is per-frame, no discrete "stay" event) | none landed |
| 46 | To | To NOT LANDED (seam: null — the hum is Joy's own sounding; the fox touches nothing) | none landed |
| 51 | So | So **LANDED** (PIN-M5B-51: uiSound "fold" on trySandSet success path) | **all needed legs landed** |
| 54 | So, To | So NOT LANDED (not-located: post-boss pull already sounds travelSound "sliders") · To **LANDED** (M4B_ASSIGN 54: A2 at beginSlidersPull, the grip beat) | partial |
| 59 | So | So **LANDED** (PIN-M5B-59: signatureVoice at the monsterThreatStance rising edge, one site for rows 59+125) | **all needed legs landed** |
| 77 | So, To | So NOT LANDED (not-located: monster movement lives in world.js _monsterMove) · To NOT LANDED (absent from M4B_ASSIGN) | none landed |
| 79 | So | So **LANDED** (PIN-M5B-79: signatureVoice "mesa" at the stepPrince ear-flick edge) | **all needed legs landed** |
| 97 | So, To | So NOT LANDED (not-located: render interpolation only, no spawn-in-hearing event) · To NOT LANDED (absent from M4B_ASSIGN) | none landed |
| 104 | So, To | So NOT LANDED (not-located: no display act beyond the skills line) · To NOT LANDED (absent from M4B_ASSIGN) | none landed |
| 109 | To (+Sm, M3-unmapped, outside both branches) | To **LANDED** (M4B_ASSIGN 109: A4 at fireBarEntry + #btn-recall) | partial (its Sm leg rides neither branch) |
| 125 | So | So **LANDED** (the shared PIN-M5B-59 site) | **all needed legs landed** |

### Tally
- **Per candidate: 4 all-needed-legs landed (51, 59, 79, 125) · 4 partial
  (11, 28, 54, 109) · 8 none landed (5, 13, 24, 29, 46, 77, 97, 104).**
- Per leg: So legs — 5 landed of 14 needed (11 partial-counted as landed,
  51, 59, 79, 125), 9 not landed. To legs — 3 landed of 11 needed
  (28, 54, 109), 8 not landed (3 explicitly `seam: null` in-branch:
  11, 13, 46; 5 absent from the branch: 5, 24, 77, 97, 104).
- No CANNOT TELL survives in the final table: the one class the inkling left
  open (rows absent from M4b's target set) is settled by the branch's own
  M4B_ASSIGN table — absence from both branches' code is NOT LANDED, not
  unknown. Note these four "all landed" candidates still do not complete as
  FULLY PRESENT on this evidence alone: 51, 59, 79, 125 also carry Sm/Ta legs
  from the main pass (M3/M6), which are outside this slice's scope.

---

## Failures, by name
1. **yeet-max** — offline (tailscale: last seen 5d ago); SSH timed out. Served nothing.
2. **ashfall-haven, logos-prime, west-lincoln** — health probe returned empty
   (no `{"status":"ok"}` from :8090/health via hub SSH). Not used; cause not
   diagnosed further (server down vs. slow start not distinguished).
3. **Dispatcher payload race (my error)** — the first parallel launch built all
   three payloads to the same hub filename `/tmp/payload.json`; job 1's payload
   won for all three seats. Consequence, honestly labelled: job 1 received three
   independent inkling returns (elven-path, orchid-flow, ni-knight — all used
   above); jobs 2 and 3 were re-dispatched with per-job payload files to
   quacked-hill and halycon-vector respectively.
4. **inkling-halycon-vector (job 3)** — returned empty `content` at the 4096-token
   cap (finish_reason: length); its full analysis survived only in
   `reasoning_content`. Used as reasoning-only evidence, never presented as a
   finished inkling table; the published table is dispatcher-verified against
   the branch code.
5. **fleet-ssh.sh path** — the copy named in TOOLS.md (`~/workspace/bickford-llama-ranch/…`)
   does not exist on the hub; copies exist under `~/awsbox-safeguard/deploy/` etc.
   Work proceeded by direct hub→node SSH with the tailnet IPs from the hub's own
   `tailscale status`, so this did not block any job.

*Evidence classes: inkling returns are report-class (seats worked from
dispatcher-supplied evidence and said so); every file:line and branch claim in
the synthesis sections was read back hub-side this session (grep / sed /
git show on ~/nf-repo @ 79f74dd and both branch tips).*
