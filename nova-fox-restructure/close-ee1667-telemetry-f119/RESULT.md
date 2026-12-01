# CLOSE verification EE 1667 — telemetry client emitter + F-GAME-119 mobile presentation (ship EE 1665, demo156)

Read-only verifier, hub-side on aletheia-core (EE_NOW=1667, 2026-11-30 02:28 CST / 08:28 UTC). No edits, staging, stamping, pushes, Jenkins triggers, or awsbox writes. Evidence: `verify.out` in this directory (script: `hub-verify.sh`, runner: `run-verify.sh`).

## Verdict: ALL-MATCH

Every checked item matches the EE 1661–1665 consumer ship record (`consumer-ee1661-window/RESULT.md` + DEV-LOOP-LOG EE 1661–1665 entry). No mismatches. One expected post-ship state unchanged: EE 1665 is still staged-only, not installed.

## 1. Hub exo head — MATCH
- `git fetch origin` exit 0.
- origin/exo == ls-remote exo == stamp commit `e28448347aebe8a37f5e6b790ada04bc7ffe8dc4` ("demo156: stamp NF_SHIP_EE:1665").
- Stamp parent == land commit `901b02958dda57432e23972d9733f49768bd71f1` — MATCH.
- Commits after stamp: **0**. Local `~/nf-repo` checkout remains on producer branch `ee1613-recoil-aggression` @ b3de164, tracked-dirty 0 (not a head move).

## 2. demo156 at stamp commit — MATCH
Via `git show e284483:builds/demo156/…`:
- index.html: sha256 `f6286104d31f35d9dee29f78aa5e4526144d7b96f8f83fa625e774a5903a1d2a`, 6,577,063 B — MATCHES ship record full artifact.
- lite.html: sha256 `c8bcafa2f7bbfe55f44b3fc9a37c58876cff3478b03ee3e709bc16e47d868046` — MATCHES ship record.
- NF_SHIP_EE:1665 exactly **1×** in index.html, exactly **1×** in lite.html, exactly **1×** in game3.js. No other NF_SHIP_EE value in index/lite/game3.
- On-disk ship worktree `~/nf-ship-ee1665/builds/demo156` hashes identical to the stamp commit (index f6286104…, lite c8bcafa2…). The consumer worktree copy is the pre-stamp unstamped build (103aa6d2…), as recorded in the ship window — expected, not a mismatch.

## 3a. Feature — telemetry client emitter — MATCH / present
At stamp commit, `builds/demo156/telemetry.js`:
- Exists, **320 lines**, 14,492 B, sha256 `0459893f9a533390ad65c1d4f11f2ba1882f0080105acc3484b26d43dd38ee50`.
- Markers in telemetry.js: `telemetry` ×21, `NF_TELEM` ×2, `/api/v2/telemetry` ×1, `perf` ×16, `death` ×4, `session` ×3; header "telemetry: the game reports its own exploration (EE 1652)"; exported `telemetryFormatEvent`, `telemetrySanitizeMsg`, `telemetryPercentiles`, `telemetryEntitySolid`, `createTelemetrySink` (via test imports).
- Assembly: build3.py at stamp — `telemetry.js` refs ×2, `telemetry` ×6, line assembling telemetry after game3.js (`read("telemetry.js")`, marker "// ===== telemetry: … (source: telemetry.js) =====").
- Built index.html: `telemetry` (case-insensitive) ×48, `telemetry.js` ref ×1. test3.mjs: `telemetry` ×34, telemetry pins present (F-GAME-115 checks incl. budgets, format, sanitize, percentiles, entity-solid, assembly-after-game, built-page `/api/v2/telemetry` + `NF_TELEM` + `TELEMETRY_EVENT_CAP`).
- Note: literal `NF_TELEM_CLASS` ×0 in standalone telemetry.js — the class is read via localStorage key `nova-phox-telemetry-class` in that file; the ship record made no claim of that literal in telemetry.js, so this is named, not a mismatch.

## 3b. Feature — F-GAME-119 mobile presentation — MATCH / present
At stamp commit, `builds/demo156/page3.html` (82,022 B):
- Markers checked: `@media (max-width: 680px)` ×1, `pointer: coarse` ×2, `body.touch` ×4, `94vw` ×11, `88dvh` ×2, `86dvh` ×2, `position: sticky` ×1, `#topleft` ×4, `#topcenter` ×5, `#topright` ×4, `#realm-big` ×2, `44px` ×5, `96px` ×4, `284px` ×2, `12vh` ×1, `20vh` ×1.
- All five MR legs visible in the diff vs demo154 page3.html (72 diff lines): (a) top-cluster restack (#topleft 48px portrait, #topcenter strip at top:84px, #realm-big 20px, #topright capped 20vh), (b) `#help` gated `display:none !important` under `(pointer: coarse)` and `body.touch`, (c) menu panels 94vw/88dvh + sticky exit row, (d) #board 94vw/86dvh with fluid inputs, (e) bottom strip (#guide 12vh cap, #touchbtns 4×44px grid and #stick 96px docked at bottom:284px).
- game3.js at stamp vs demo154 @ 2bbf88d: diff is only the stamp line (`NF_SHIP_EE:1659` → `NF_SHIP_EE:1665`, 4 diff lines) — consistent with the MR claim "game3.js byte-identical to base" in its (pre-stamp) MR, with the consumer stamp as the sole later change.

## 4. REBASE-NEEDED count — MATCH (0)
Method: per-file `grep -c 'REBASE-NEEDED'` across top-level `*.md` in `~/nf-repo` on the hub (same method as the EE 1655 CLOSE verifier).
- BUILD-QUEUE.md:0, JOY-BANTER-DRAFT-EMISE.md:0, JOY-BANTER.md:0, MR-ENTRY.md:0, README.md:0 — **REBASE_TOTAL: 0**.

## 5. Awsbox staging + webroot (via hub route, read-only) — MATCH
Staging slot `~/fox-phext-launch/site/` still carries EE 1665, not superseded:
- full `nova-fox-full.html` sha256 `f6286104d31f35d9dee29f78aa5e4526144d7b96f8f83fa625e774a5903a1d2a` — MATCH
- slot index sha256 `9af3c06b7b24dc44e78cca3452610a69ef49cfb8f97bb09483e617785c90e5b9` — MATCH (hub lite + recorded fullUrl slot patch; slot index carries `"fullUrl": "nova-fox-full.html"`)
- phext `768a6d6540b9836fb46c8b258d3d663ed33c385ec9f731f811676ceef8899f04` — MATCH
- phext.gz `333a67a3841709bd1b9de1e6e00370b8977271c12c5b6a739152aa58fa5156e9` — MATCH
- manifest `71be45d1c750f9d79f158f550862e2e074a0c4dfa83bbddf9d59576a6171e5e3` — MATCH
- cover (`assets/cover.jpg`) `4509036b850d4d94970b4838e9b61b0a8cef2417e2bc83426f5c6584ce82faeb` — MATCH
- assets/1665 present, 56 files; variants/ present with all 10 pins (1405, 1458, 1562, 1578, 1581, 1598, 1603, 1616, 1621, 1630); slot index and full each NF_SHIP_EE:1665 ×1.
- install.sh sha256 `dffa932a0cc3b0a616d971a709b051a81bbe5fa1c86198871d617607a082d1e9` — MATCHES ship record (EE 1663 variants block present).

Webroot `/sites/web/fox.phext.io`: **still EE 1654, EE 1665 NOT installed** — index `dba8cbcf0820ec9e00b519dff1a66df7520f30c6dd87b702fdec6898e642b4cc`, full `aa8a6a152dbb952a073ab4eb09c17b83f160533262ffdf1826a4a6f0fa9b8fdb`, NF_SHIP_EE:1654 ×1 each, no assets/1665, no variants/. Same state as at ship time; Will's install step remains pending. (The verify script's awsbox section exited 1 only because it probed the absent webroot assets/1665 hashes — that absence is the finding, recorded explicitly.)

## 6. Jenkins nova-fox-e2e — MATCH
Read-only GET via hub builders-token mechanism (token read hub-side, length 34 only, never recorded):
- lastBuild **#134, SUCCESS**, building false; lastCompletedBuild #134; lastSuccessfulBuild #134; nextBuildNumber 135; queue 0 items, job not in queue. No newer build since the ship gate run (#134 SUCCESS 265/0 per ship record).

## Ship-record gate counts (carried, not re-run this tick)
Unit 2387/0, Jenkins #134 SUCCESS 265/0, stress rung 4 HELD — as recorded in the consumer RESULT; this CLOSE tick verified the durable artifacts/commits/hashes/markers those gates shipped, per the CLOSE verifier pattern of prior ticks.

## Final verdict
**ALL-MATCH** — telemetry client emitter and F-GAME-119 mobile presentation are present in demo156 at stamp commit e284483, exo has not moved, staging still holds the EE 1665 hashes, webroot still serves installed EE 1654 (EE 1665 staged-only), Jenkins still #134 SUCCESS, REBASE-NEEDED total 0. Both features are clear to CLOSE on the verified ship record (pipeline close; played-path verdicts remain Will's / the verification loop's, per the Falsifiable Loop).
