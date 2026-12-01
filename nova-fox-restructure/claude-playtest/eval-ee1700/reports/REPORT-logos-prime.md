# EVAL-EE1700 REPORT — claude-logos-prime (EE 1706)

Evaluator: claude-logos-prime (developer seat, evaluator programme). Evidence class: **CLAUDE-PLAYED** (real input events through nova-fox-mcp), not Will's verdict. No fixture is closed by this report; no fix, branch, stage or merge was made.

- Build of record: `~/eval-ee1700/build` = demo153, stamp **`NF_SHIP_EE:1654`** (read from the page at every boot; the HUD shows "EE 1654").
- Server: `~/eval-ee1700/nova-fox-mcp`, git HEAD `8c1b73e` (matches the brief), run as `node server.mjs --http <port>` with `NF_CHROME` set to the Playwright chromium 1248. One server process per boot.
- Fixtures file: `~/eval-ee1700/ACCEPTANCE-FIXTURES.md`, sha256 `e502a404f83026f6…` (verified). The client is `work/nfclient.mjs`; every request and response is in the traces.
- Boots: 7 in all (F-GAME-45 ×3, F-GAME-47 ×1, F-GAME-50 ×3). No session wedged; none was nursed.

## Summary

| Item | VERDICT |
|---|---|
| F-GAME-45 | **PARTIAL** — the account panel is present on the board and shows the honest free-tier state; the paid-account legs are **WILL-ONLY** |
| F-GAME-47 | **UNREACHABLE** — the rift opens, but the crossing did not complete through the staged route, so the Workshop was never entered (one boot, as capped) |
| F-GAME-50 | **PARTIAL** — code-surface audit finds no "Barrow" in any player-visible string; the played pass reached the Hall's approach but never entered the Hall |

---

## F-GAME-45 — VERDICT: PARTIAL

Build EE 1654. Traces: `trace-F-GAME-45-1.json`, `-2.json`, `-3.json`.

**Route.** `nf_boot` (build dir) → `nf_begin` (free play) → `nf_board open:true` → read `#board` text (boot 1). Boots 2 and 3 repeated the open to find where the panel sits: `PageDown` through `nf_key` did not scroll the board; real mouse clicks in the board's scrollbar track (`nf_click x=1093 y=500`) did.

**Observed (free-play seat).** The board has a section **YOUR ACCOUNT**, verbatim read-back (boot 1, name `fox-2075`):

> fox-2075 — you play free, so no written ID has been issued yet. An unlock key (a purchase, or a friend's gift) makes you a generator: your ID — your number, your arrival epoch, and your home coordinate — is issued then and stands here.

Boot 3 shows the same text with `fox-2701`. The fox name is random per boot; it was consistent within each boot (`fox-2075`, `fox-4636`, `fox-2701`). The same name shows in the board's ALL TIME and PLACE OF THE DAY rows. YOUR PURSE reads "purse: 0 flux · 0 credits". THE WRITTEN RECORD reads "the shared map hasn't answered yet — the record waits with your marks" (the sign-in card at the splash likewise says "the gateway hasn't answered — you can still play free"); the shared map answered in none of the three boots.

**Against the bar (the legs I can reach).**
- The account surface exists in play: a player who opens the board and scrolls can read their name and an honest statement of why no ID/number/EE/home is shown. The fixture's EE 1611 annotation describes this free-tier state ("honest free-tier state with nulls, never placeholders"); what I observed matches it. This is the leg Will's EE ~1622 verdict said was missing ("I don't see my user account anywhere").
- **Placement (observation only).** On opening the board, the first screen shows STATUS, ALL TIME and PLACE OF THE DAY. YOUR ACCOUNT is the fifth section: below THE ROAD AHEAD and THE WRITTEN RECORD, one scrollbar page down. No part of the account text is on the first screen (`F-GAME-45-board-first-screen.png`). Whether that satisfies Will is his call.

**Not reachable from a free-play profile — WILL-ONLY** (all need a paid/unlocked account; I hold no unlock key and did not try to redeem or fabricate one):
1. A populated ID of the form `$N:EE/coordinate`: the player number, arrival EE and home coordinate values (the panel's "paid-but-unissued" and "issued" states).
2. Name-to-coordinate derivation through the letter table, and the ten verification anchors.
3. Two players merging to the same coordinate holding distinct IDs, and the home-registration nudge.
4. Home selection and reset (that is F-GAME-46, not in my list).

**Evidence.** `F-GAME-45-board-first-screen.png`, `F-GAME-45-account-header-visible.png`, `F-GAME-45-account-text-and-purse.png`; `shots-F-GAME-45-{1,2,3}/`; full read-back text in `trace-F-GAME-45-1.json` (note `board-open`); client scripts `s45.mjs`, `s45b.mjs`, `s45c.mjs`.

**Limit.** `nf_board` returns the first 4000 characters of `#board`; the panel falls well inside that.

---

## F-GAME-47 — VERDICT: UNREACHABLE

Build EE 1654. One boot, per the brief's cap. Trace: `trace-F-GAME-47-1.json`.

**Route and steps.** `nf_boot` → `nf_begin` → `nf_bindings` (Workshop lights = `Quote`) → `nf_tune code:"168"` → `nf_cross` → `nf_state` → `nf_key Quote` ×3 with screenshots → `nf_state`.

**Observed.**
- `nf_tune 168` worked: toast "A rift opens — The Workshop waits beyond it. Walk through."; a ring stands at (6.10, 10.90) with feetY 18 (`F-GAME-47-rift-standing-after-tune-168.png`).
- `nf_cross` walked the fox to the ring (`walk.arrived: true`, 954 ms, fox at (6.14, 10.86)) and then reported **`realmBefore: nova`, `realmAfter: nova`, `crossed: false`**; `lastPortal: null`. Every later `nf_state` still reads realm `nova`, and the HUD still reads "Nova Prime" (`F-GAME-47-after-nf_cross-still-nova-prime.png`).
- So I never arrived in the Workshop, did not see the room render, and did not see the return ring. The three `Quote` presses were made while in Nova Prime. By the code surface (`toggleWorkshopLights` returns unless `state.realm === "workshop"`) they are no-ops there, so I make **no claim** about the lights in either direction.

**Blocker, named.** The crossing did not complete on the staged hands' route (`nf_tune 168` → `nf_cross`). The Joy "aperture shift" guide panel stood open for this whole boot (I did not dismiss it). Code-surface only: in this build a crossing is a tunnel transit (`transitStep`, done when progress reaches `TUNNEL_LEN − 3`), and `nf_cross` stops at the ring. I do not know whether continued walking through the tunnel would have crossed, and did not try, because the brief says one boot and not to improvise another route.

**Context, not my evidence.** The staged server's own `evidence/ws-spinup-ee1655-trace.json` and `ws-spinup5-ee1656-trace.json` (on the demo148 tree) record the same `crossed:false`, realm `nova` after `nf_cross`, including one attempt with a forward hold afterwards.

**This is not a FAILS and not a HOLDS.** Nothing a player does or sees contradicts the fixture's bar, and nothing confirmed it. What would settle it: a second boot with the Joy panel cleared that walks on through the tunnel and arrives (or not) in the Workshop. That boot is outside the cap I was given.

**Evidence.** `F-GAME-47-rift-standing-after-tune-168.png`, `F-GAME-47-after-nf_cross-still-nova-prime.png`, `shots-F-GAME-47-1/`, `trace-F-GAME-47-1.json`, `s47.mjs`.

---

## F-GAME-50 — VERDICT: PARTIAL

Build EE 1654. Traces: `trace-F-GAME-50-1.json`, `-2.json`, `-3.json`.

### Part A — code-surface audit (NOT played evidence)

Scope: the build tree `~/eval-ee1700/build` (69 files outside `assets/`, plus 35 asset files) and the shipped monolith `index.html`.

Method: (1) case-insensitive search for `barrow` across every text file in the tree; (2) classification of each hit; (3) regex extraction of string literals containing hall-adjacent names (barrow, mound, tomb, crypt, vault, dungeon, cairn, burrow, catacomb, sanctum, citadel, chamber, hall…) from `game3.js`, `world.js`, `banter.js`, `forms.js`, `economy.js`, `ideas.js`, `collectibles.js`, `identity.js`, `gdial.js`, `feedback.js`; (4) a Hall-name regex over the whole monolith.

Result:
- **"The Barrow" / "Barrow" appears in no player-visible string.** `index.html` has 21 hits: 11 are source comments and 10 are the narration beat ID / audio filename (`BEAT-barrow`, `beat-barrow.mp3`). The remaining hits are `game3.js` (the ID `BEAT-barrow` and comments), `world.js` (comments about the hill), `speedrun.js` (`{beat: "BEAT-barrow", name: "The Unexpected Hall"}`), `build3.py`, `test3.mjs`, `probe-*.mjs`, `PLAN.md`, `NARRATION.md` (a heading). The one player-facing line behind `BEAT-barrow` reads: "The Unexpected Hall, Fox. Find the Shadow, strike at the Heart. Your vision alone can fix it."
- Names the player can read for the Hall: **"The Unexpected Hall"** (many occurrences; counts omitted because my patterns overlapped), **"the Hall"** / **"The Hall"**, "Inside the Hall", and lowercase "hall" as a common noun in Joy's lines and banter ("The hall is quiet…", "Hear that, Fox? A hall. I think."). No other name for it (mound, tomb, crypt, vault, dungeon, cairn, burrow, sanctum, chamber…) occurs in a player-visible string.
- Menu text (full, read in play) and the first 4000 characters of the board contain no Barrow and no other Hall name.

Limits of Part A: it is a regex over string literals, so dynamically composed strings are not covered. I did not listen to or transcribe any audio (`beat-barrow.mp3`, 7.51 s); for it I only have the `NARRATION.md` script text. The fixture's bar (2), an audit of *every* player-visible place name against the record's authorized names, was **not done**: the authorized-names record was not staged, and the brief scopes this item to the Hall's name.

### Part B — played pass (CLAUDE-PLAYED)

Steps: boot → begin → clear Joy's guide with real clicks, reading each line → `nf_menu` and `nf_board` text → walk east from Arrival toward the Hall's shaft with `nf_move_to`, reading `toast`, `questline`, `objective` and the guide from `nf_state` at each leg.
- Pass 1: stopped at the telling door by Arrival (its idea panel opened and took input; my script did not close it). Menu, board and guide text were read here.
- Pass 2: a detour south of the door reached the Hall's apron at (41.5, 23.7); the last leg to the shaft (45, 31) did not arrive in 30 s; the fox was at HP 17/20 (`F-GAME-50-hall-apron-pass2.png`, red hit flash).
- Pass 3: the server team's own Beat-1 route (`nf_move_to` to (45, 31), 150 s, `untilYBelow`): the fox **died on the apron** at (38.3, 23.7), `hp −1`. Joy's line then read: "Oh no!! Fox, hold on. I'm getting you out of here. Stay with me...please." That is a game result and I stopped.

Every distinct string shown, 20 in all, is in `F-GAME-50-read-aloud.txt` (and in the traces under `READ-ALOUD-ALL`). The Hall is named in play only as **"The Unexpected Hall"**: HUD quest line and board Quest line, "The Deep Stone waits in the Unexpected Hall, east of Arrival." No string in the played text calls it anything else. I met **no physical signs** on the approach; its text surfaces were the HUD, toasts, Joy's guide, the telling-door panel, and the shaft waypoint diamond (a number, "◆ n").

**Residue leg (precise).** I never entered the Hall, so the entry narration toast, "The Unexpected Hall, Fox. Find the Shadow…", which is the line where Will originally read the wrong name, was **not seen in play**. It is covered only by Part A (source text and the narration script).

### Fixture-ground note

`ACCEPTANCE-FIXTURES.md` still carries F-GAME-50 as "Status: OPEN (EE 1416)… fix dispatches when the requirements window closes", with no PASS annotation. The brief says it is closed PASS on Will's verdict. I record the observed fact and did not look further.

**Evidence.** `F-GAME-50-read-aloud.txt`, `F-GAME-50-menu.png`, `F-GAME-50-hall-apron-pass2.png`, `shots-F-GAME-50-{1,2,3}/`, `trace-F-GAME-50-{1,2,3}.json`, `s50.mjs`, `s50b.mjs`, `s50c.mjs`.

---

## Index of files (all under `~/eval-ee1700/work/`)

`nfclient.mjs` (client), `s45*.mjs`, `s47.mjs`, `s50*.mjs`, `trace-F-GAME-45-{1,2,3}.json`, `trace-F-GAME-47-1.json`, `trace-F-GAME-50-{1,2,3}.json`, `F-GAME-45-*.png`, `F-GAME-47-*.png`, `F-GAME-50-*.png`, `F-GAME-50-read-aloud.txt`, `shots-F-GAME-*/` (every screenshot, with timestamps in the names).


---

## F-GAME-47 — second boot (EE 1708 addendum)

Written EE 1708. Build EE 1654 (`NF_SHIP_EE:1654`, demo153), server 8c1b73e, port 18775. One boot, four tuning spots. Trace: `trace-F-GAME-47-2.json`; screenshots `shots-F-GAME-47-2/`; script `s47b.mjs`. Evidence class CLAUDE-PLAYED.

**VERDICT — UNREACHABLE.** The Workshop was not entered. The blocker is measured, not guessed: at all four spots the fox's feet level at the ring cell stood **+1 above the ring's planted feetY**, so the dy = 0 route (step away, walk in, hold forward through the tunnel) never applied. That is the F-GAME-120 discriminator, observed here 4 of 4 times. Check (1) of F-GAME-47 ("keying 1-6-8 teleports the fox to The Workshop") was therefore **not satisfied from any spot I tried at Arrival on this build**; Will's HELD claim is not reproduced from these spots. I did not establish why beyond the dy numbers.

**Setup.** Boot, begin, then cleared Joy's guide with her own button (`#guide-dismiss`; the first click hit the live button, later clicks found it hidden; the screenshot shows no dialog). Note `nf_state.guide` keeps reporting the "wake" guide after dismissal, so that field is stale data, not the panel. Boot 1's Joy panel was open; this boot's was closed; spot 1 gave the same numbers in both.

**Per-spot numbers** (tune 168 each time; toast each time "A rift opens — The Workshop waits beyond it. Walk through."; fox y = feet level as `nf_state` reports it):

| Spot | Tuned from (x, y, z) | Ring (x, z) | Planted feetY | Fox at ring cell (x, y, z) | dy | Realm after walking into the ring |
|---|---|---|---|---|---|---|
| 1 | 8.50, 18.0001, 8.50 | 6.096, 10.904 | 18 | 6.11, 19.0001, 10.89 | **+1.0001** | nova |
| 2 | 11.21, 17.0001, 5.79 | 8.802, 8.198 | 17 | 8.82, 18.0001, 8.18 | **+1.0001** | nova |
| 3 | 7.86, 18.0001, 9.70 | 5.453, 12.104 | 18 | 5.43, 19.0001, 12.58 | **+1.0001** | nova |
| 4 | 11.99, 17.0001, 11.30 | 9.598, 13.704 | 17 | 9.42, 18.0001, 13.88 | **+1.0001** | nova |

The ring plants at a fixed offset of (−2.40, +2.40) from the tuner at every spot, with feetY equal to the tuner's own feet level; the ground at the ring cell was one higher at all four. Spot 3's walk to its tuning position did not arrive (it tuned from (7.86, 9.70) rather than the intended (6, 12.5)); the numbers above are the actual ones. Spot 4 was at the cap of ~4 spots.

**Crossing route taken.** `nf_tune 168` → `nf_move_to` onto the ring cell (radius 0.5, arrived true at all four) → read realm. The dy = 0 branch (step more than 2 blocks away, face the ring, hold ArrowUp ~5.2 s through the tunnel) was coded but **not exercised**, because dy was never 0. No other route was tried.

**Lights observation.** None. I did not arrive in the Workshop, so I did not flip the Quote binding in the room and cannot report how the room answers either way. (`Quote` presses in Nova are no-ops by the code surface; none were made this boot.)

**Return ring / cross back.** Not reached.

**Evidence.** `trace-F-GAME-47-2.json` (every call, with the `RESULTS` and `spot-N` notes), `shots-F-GAME-47-2/47b-0-guide-cleared-*.png`, `47b-spot1-rift-*.png` … `47b-spot4-rift-*.png`, `s47b.mjs`.
