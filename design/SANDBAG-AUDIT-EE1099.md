# Nova Fox — baseline marker audit (EE 1099, 2026-11-27)

Read-only audit, hub-side on aletheia-core, of `~/nf-repo/builds/demo41`
(baseline, a42d858) and `~/nf-repo/builds/demo42` (baseline + G1 port,
7d2ec4a). Method: marker greps over each tree's game files (index.html,
lite.html, game3.js, world.js, economy.js, forms.js, ideas.js, scheme.js,
speedrun.js, banter.js) plus section reads where a grep alone could not
settle the claim. No commits, pushes, or tree edits were made.

Module identity across the trees: game3.js, economy.js, scheme.js,
speedrun.js and ideas.js are byte-identical (same sha256) in demo41 and
demo42. The ONLY game-code difference is forms.js (demo41 `35245d01…`,
32,888 B; demo42 `24fbde19…`, 41,551 B). Every verdict below is therefore
identical for both trees except item 11's G1 half.

| # | Feature | demo41 | demo42 | Marker / evidence | Gap note |
|---|---------|--------|--------|-------------------|----------|
| 1 | Esc menu | PRESENT | PRESENT | index.html:916–923 buttons: `menu-newgame` "Start a New Game", `menu-lan` "Open to LAN", `menu-savephext` "Save the world to .phext", `menu-merge` "Merge the local game to fox.phext.io", `menu-keys` "Key bindings", `menu-video`, `menu-audio`, `menu-quit`; handlers game3.js:6498–6809 | All seven entries exist (the merge entry's exact label is "Merge the local game to fox.phext.io", not "Merge local game"); "Open to LAN" honestly reports in-line that this build has no LAN transport yet (game3.js:6809) |
| 2 | AWEF scheme preference | PRESENT | PRESENT | scheme.js: `SCHEME_PREF_KEY = "nf.scheme"`; resolution order stored pref → v5 legacy record → coin flip, resolved value written back to both stores; game3.js:985, N-03 variant selection game3.js:461–462 | None — persistence is real, not just a toggle |
| 3 | Idea door | PRESENT | PRESENT | game3.js:1168 `ideaCoord: "1.1.1/1.1.7/1.1.1"` (also in index/lite); ideas.js (pure logic, caps 80/1000); game3.js:5781 `submitIdea`, outbox `nova-phox-idea-outbox` | Coordinate is CORRECT (1.1.7). The 1.1.1/1.1.6/1.1.1 hit nearby is `formCoord` (game3.js:1167) — forms, not ideas; not a defect |
| 4 | Joy narration wiring | PRESENT | PRESENT | Canonical texts in code: GUIDE lines game3.js:4901 ff. ("Wake up, Fox! … I'm Joy, your aperture shift"), BEAT_LINES game3.js:740–756 verbatim incl. BEAT-quest "(gasp)"; audio: `narration.play`/`playBeat` (game3.js:517/673), Full embeds 35 clips as `NARRATION_AUDIO` data URIs in index.html (N-01…N-09 incl. both N-03 variants, 15 BEATs, 10 JOY banter), Lite fetches the same 35 via the NF_LITE manifest → `assets/1081/` (hash-verified fetch, game3.js:422–452) | See the two sub-verdicts below |
| 4a | — BEAT-guardian-kill plays/speaks | PRESENT (code) | PRESENT (code) | `playBeat("BEAT-guardian-kill")` fired at game3.js:3716 and 3829; `beat-guardian-kill.mp3` (109,182 B) is in both the Full embed and the Lite manifest; the kill site also toasts the BEAT_LINES text (game3.js:3730) | Whether the MP3 itself vocalizes the parenthetical cannot be settled from code — that is an audio-content question, not a wiring one |
| 4b | — "(Winds of Change)" | TEXT ONLY | TEXT ONLY | The phrase appears in exactly two places: BEAT_LINES game3.js:753 (the displayed toast line) and the tree's NARRATION.md:138. No other code, UI, or asset reference | It is a stage direction carried in the shown text; nothing in code treats it as a separate cue |
| 5 | Speedrun modes | PRESENT (single mode) | PRESENT (single mode) | speedrun.js: RUN_KIND/RUN_START_RULE/RUN_FINISH_RULE/RUN_SPLITS (Ashfall → Barrow → Shadow Falls, finish at the Deep Stone); panel `#speedrun` (index.html:866), HUD button `btn-speedrun` (index.html:729), `speedrunArm`/`speedrunAbort`/`speedrunTick` game3.js:8137–8411 | There is ONE run definition — no multiple modes/categories in code; entry is the HUD button, not the Esc menu; speedrun.js's own header says the definition is "stated for Will's ratification" |
| 6 | In-game console | PRESENT, UNGATED | PRESENT, UNGATED | Backquote or `btn-console` opens `#nfconsole` for anyone (game3.js:7774–7807); `NF_COMMANDS` game3.js:8028–8043: help, where, gravity, purse, version, state, portal, geometry, bridge, rift-straight, rift-veer, rift-slope, runall, clear; `nfConsoleRun` (8044) does a bare name lookup — no entitlement/flag check anywhere in the dispatch | Ships open to every player, exactly as flagged before: the access decision is still Will's, and no gate exists in code to flip |
| 7 | Leaderboard | PRESENT (two boards) | PRESENT (two boards) | Purchase record: economy.js:421–444 `parsePurchaseBoard` — claims on scroll 1.1.1/1.1.3/1.1.1 (game3.js:1164) numbered by arrival order in the scroll = purchase number; read back game3.js:1436–1441, rendered in the purse panel (game3.js:5430 ff., "№ N on the written record") | The board PANEL's all-time list (renderBoard, game3.js:5356) is a different board — score-ordered standings from scroll 1.1.1/1.1.2/1.1.1. "Leaderboard ordered by purchase number" is true of the purchase record, not of the score board |
| 8 | Sellable core | PRESENT | PRESENT | Key field + `redeemKeyFromField` game3.js:5459, `btn-redeem` game3.js:7176; gift keys (NFG-…) via `redeemGiftKey` + eco ledger 1.1.1/1.1.4/1.1.1; Gumroad keys via `verifyGumroadKey` → POST `https://api.gumroad.com/v2/licenses/verify` (economy.js:56, 384); purse HUD `#purse` game3.js:5286–5295 + purse panel 5426; Fork B faucets all implemented: `dailyPrizeDraw` (economy.js:260), `convertTokens` 50:1 (275), `sendHanddown`/`applyHanddowns` (296/306) | Client-side paths are complete; a real-key end-to-end redemption remains untested by definition until the product publishes (Will's first-key test) |
| 9 | Gravity | PRESENT (no dial) | PRESENT (no dial) | Shift is the G key: `flipGravityHere` past `gravityShiftAllowed(records, realm, player, day)` (world.js:1481; game3.js:4826), record `gravityShiftLine` → scroll 1.1.1/1.1.5/1.1.1; warp text `WARP_TEXT = "GRAVITY INVERSION!!"` (game3.js:4782); wooze 0.5×/5 s (4729) | There is NO gravity dial UI anywhere — the word "dial" does not occur in any game file (the Grok gravity-dial question starts from zero). The refusal toast is REAL copy, not placeholder: "This realm's gravity has already been shifted today — one shift per realm per day." (game3.js:4827) |
| 10 | Chisel Degree shop text | FIXED | FIXED | Ladder copy in economy.js:479–525 is degree-based throughout: "Chisel, First Degree — Shape a block down one degree before it breaks", Second Degree (510), Fine Degree (524). No "three strokes" / "3 strokes" text exists in any game file (the only stroke copy left is PLAN.md, an internal doc, and the tutorial's "One stroke carves it through", game3.js:4979 — which describes the single-click carve, not the degrees) | The stale three-stroke shop copy flagged at demo31 is gone from the baseline; nothing to fix |
| 11 | Roadmap panel + customizable forms (G1) | Roadmap PRESENT; forms PRESENT, G1 ABSENT | Roadmap PRESENT; forms PRESENT, G1 PRESENT | Roadmap: `renderRoadmap` game3.js:5674 into `#board-roadmap`, rows carry the suggester's name (`ideaRowEl(idea.name, …)`) and shipped rows show state incl. ship EE (`roadmapSplit`/`ideaStateText`, game3.js:5635). Forms: forms.js in both trees (sanitizeSvg, frame-svg, formCoord 1.1.6). G1: demo42's forms.js adds the ~200-line "svg content bounds: the render, not the canvas" block (svgContentBounds/svgPathBounds, fail-closed to declared size) that demo41's forms.js does not contain — confirmed by direct diff (220 diff lines, single hunk region) | The known divergence is exactly one feature wide: G1 only. Everything else in the two trees is the same code |
| 12 | Solver / credit generation | PARTIAL | PARTIAL | Credit-generation skill is REAL code: `accrue(eco, seconds)` economy.js:220–253 — free token drip for everyone; for generators (paid) a spew of tokens at ECO_RATES.SPEW_TOKENS_PER_HOUR with credits minted at 1 per 10 spewed. "Solver" as a system: the only hit is a ladder rung, `{ id: "solvers-spool", name: "Solver's Spool", price: 20, effect: "While your solver runs at 30%, your spew runs richer." }` (economy.js:491) | The SOLVER.md contribute-cycles system (donate compute at 30% load → credits) has NO code — no contribution client, no cycle accounting, nothing beyond the spool rung's flavor text. Credit generation ≠ the solver |

## Silent-by-design beats (verified while auditing item 4)

- BEAT-border-down: a `playBeat` call exists (game3.js:3184) but no audio
  key and no BEAT_LINES entry exist for it in either tree, so
  `narration.ready()` is false and nothing plays or shows — the canonical
  SILENT ruling holds in effect.
- BEAT-strike-hold: same shape (call at game3.js:3735, no entry) — silent,
  per the NO DIALOGUE ruling.
- BEAT-contact: no fire site at all — retired, as ruled.

## Headline findings

1. **The baseline is more built than the claims said.** Esc menu, AWEF
   persistence, idea door (correct 1.1.7 coordinate), full Joy wiring
   (35 clips, Full-embedded and Lite-fetched), sellable core (gift +
   Gumroad verification paths, purse, all three Fork B faucets),
   purchase-number record, roadmap panel, and gravity with real refusal
   copy are all PRESENT in demo41 already — none of them needs a build-42
   feature slot.
2. **demo41 vs demo42 differ by exactly one thing: G1.** Every other
   module is byte-identical. Composing 42 from demo42 costs nothing
   extra in audit surface.
3. **The genuinely open items are decisions and one absence, not
   half-built features:** the console ships UNGATED (Will's call);
   speedrun has one unratified run definition, entered from the HUD not
   the menu; the Solver contribute-cycles system has no code at all
   (credit generation is a different, finished thing); there is no
   gravity dial for a license to unlock (G-key shift only).
4. **Two claims dissolve on inspection:** the idea door does NOT write
   to 1.1.6 (that's forms; ideas write 1.1.7 as ruled), and the chisel
   shop text no longer describes three strokes.
5. **"(Winds of Change)" is text, not a cue** — it lives in the toast
   line and the script; BEAT-guardian-kill's audio plays from a real
   109 KB MP3 in both artifacts, but code cannot say whether the
   parenthetical was vocalized.
